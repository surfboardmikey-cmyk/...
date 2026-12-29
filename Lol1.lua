--// RandomahhDev Full Game Exporter
--// Rayfield UI only
--// Saves a Studio-importable .rbxlx place file into Delta workspace

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "RandomahhDev Game Exporter",
	LoadingTitle = "RandomahhDev Exporter",
	LoadingSubtitle = "Full repository dump",
	ConfigurationSaving = {
		Enabled = false
	},
	KeySystem = false
})

local Tab = Window:CreateTab("Exporter", 4483362458)
local Status = Tab:CreateParagraph({Title = "Status", Content = "Idle"})
local LogBox = Tab:CreateParagraph({Title = "Log", Content = ""})

local logs = {}
local function addLog(msg)
	table.insert(logs, 1, tostring(msg))
	if #logs > 12 then
		table.remove(logs)
	end
	LogBox:Set({Title = "Log", Content = table.concat(logs, "\n")})
end

local function setStatus(msg)
	Status:Set({Title = "Status", Content = tostring(msg)})
end

local FRAME_BUDGET = 0.005
local lastPause = os.clock()
local function breathe()
	if os.clock() - lastPause >= FRAME_BUDGET then
		task.wait()
		lastPause = os.clock()
	end
end

local function safeName(name)
	name = tostring(name or "Instance")
	name = name:gsub("[^%w%._%- ]", "_")
	if name == "" then
		name = "Instance"
	end
	return name
end

local function xmlEscape(value)
	value = tostring(value)
	value = value:gsub("&", "&amp;")
	value = value:gsub("<", "&lt;")
	value = value:gsub(">", "&gt;")
	value = value:gsub('"', "&quot;")
	value = value:gsub("'", "&apos;")
	return value
end

local function canReadInstance(inst)
	if not inst then
		return false
	end

	local ok = pcall(function()
		return inst.Name
	end)
	if not ok then
		return false
	end

	local classOk = pcall(function()
		return inst.ClassName
	end)
	if not classOk then
		return false
	end

	return true
end

local function getSource(scriptObj)
	local ok, src = pcall(function()
		return scriptObj.Source
	end)

	if ok and type(src) == "string" and src ~= "" then
		return src
	end

	if decompile then
		local okDecomp, decompiled = pcall(decompile, scriptObj)
		task.wait()
		lastPause = os.clock()
		if okDecomp and type(decompiled) == "string" and decompiled ~= "" then
			return decompiled
		end
	end

	return nil
end

local classProps = {}

local function serializeProperties(inst, indent)
	local lines = {}
	local known = classProps[inst.ClassName]
	local readable = {}
	local props = known or {
		"Name",
		"ClassName",
		"Archivable",
		"Anchored",
		"CanCollide",
		"Transparency",
		"Reflectance",
		"CastShadow",
		"Material",
		"BrickColor",
		"Color",
		"Position",
		"Orientation",
		"CFrame",
		"Size",
		"Shape",
		"Visible",
		"Enabled",
		"Disabled",
		"Text",
		"TextScaled",
		"TextSize",
		"TextColor3",
		"BackgroundColor3",
		"BackgroundTransparency",
		"BorderSizePixel",
		"Image",
		"ImageColor3",
		"ScaleType",
		"Value",
		"Brightness",
		"Range",
		"Angle",
		"Face",
		"RollOffMode",
		"Looped",
		"Playing",
		"Volume",
		"PlaybackSpeed",
		"SoundId",
		"MeshId",
		"TextureID",
		"CollisionFidelity",
		"RenderFidelity",
		"Locked",
		"MaxActivationDistance",
		"MaxForce",
		"MaxSpeed",
		"Responsiveness",
		"Power",
		"TurnSpeed",
		"WalkSpeed",
		"JumpPower",
		"JumpHeight",
		"Health",
		"MaxHealth",
		"CameraOffset",
		"FieldOfView",
		"Ambient",
		"OutdoorAmbient",
		"Brightness",
		"ClockTime",
		"GeographicLatitude",
		"ShadowSoftness",
		"Technology",
		"FogColor",
		"FogEnd",
		"FogStart",
		"WaterColor",
		"WaterWaveSize",
		"WaterWaveSpeed",
		"WaterTransparency",
		"WaterReflectance"
	}

	for _, prop in ipairs(props) do
		local ok, value = pcall(function()
			return inst[prop]
		end)

		if ok and not known then
			table.insert(readable, prop)
		end

		if ok and value ~= nil then
			local valueType = typeof(value)
			local serialized

			if valueType == "string" then
				serialized = '<string name="' .. prop .. '">' .. xmlEscape(value) .. '</string>'
			elseif valueType == "number" or valueType == "int" or valueType == "float" then
				serialized = '<float name="' .. prop .. '">' .. tostring(value) .. '</float>'
			elseif valueType == "boolean" then
				serialized = '<bool name="' .. prop .. '">' .. tostring(value) .. '</bool>'
			elseif valueType == "BrickColor" then
				serialized = '<BrickColor name="' .. prop .. '">' .. tostring(value.Number) .. '</BrickColor>'
			elseif valueType == "Color3" then
				serialized = '<Color3 name="' .. prop .. '"><R>' .. tostring(value.R) .. '</R><G>' .. tostring(value.G) .. '</G><B>' .. tostring(value.B) .. '</B></Color3>'
			elseif valueType == "Vector3" then
				serialized = '<Vector3 name="' .. prop .. '"><X>' .. tostring(value.X) .. '</X><Y>' .. tostring(value.Y) .. '</Y><Z>' .. tostring(value.Z) .. '</Z></Vector3>'
			elseif valueType == "UDim2" then
				serialized = '<UDim2 name="' .. prop .. '"><XS>' .. tostring(value.X.Scale) .. '</XS><XO>' .. tostring(value.X.Offset) .. '</XO><YS>' .. tostring(value.Y.Scale) .. '</YS><YO>' .. tostring(value.Y.Offset) .. '</YO></UDim2>'
			elseif valueType == "CFrame" then
				local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = value:GetComponents()
				serialized = '<CoordinateFrame name="' .. prop .. '"><X>' .. tostring(x) .. '</X><Y>' .. tostring(y) .. '</Y><Z>' .. tostring(z) .. '</Z><R00>' .. tostring(r00) .. '</R00><R01>' .. tostring(r01) .. '</R01><R02>' .. tostring(r02) .. '</R02><R10>' .. tostring(r10) .. '</R10><R11>' .. tostring(r11) .. '</R11><R12>' .. tostring(r12) .. '</R12><R20>' .. tostring(r20) .. '</R20><R21>' .. tostring(r21) .. '</R21><R22>' .. tostring(r22) .. '</R22></CoordinateFrame>'
			elseif valueType == "EnumItem" then
				serialized = '<token name="' .. prop .. '">' .. tostring(value.Value) .. '</token>'
			elseif valueType == "Content" then
				serialized = '<Content name="' .. prop .. '"><url>' .. xmlEscape(tostring(value)) .. '</url></Content>'
			end

			if serialized then
				table.insert(lines, indent .. serialized)
			end
		end
	end

	if not known then
		classProps[inst.ClassName] = readable
	end

	return lines
end

local function isScriptLike(inst)
	local className = inst.ClassName
	return className == "Script"
		or className == "LocalScript"
		or className == "ModuleScript"
end

local function shouldSkipClass(className)
	return className == "Script"
end

local function serializeInstance(inst, indent, visited, out)
	if not canReadInstance(inst) then
		return
	end

	if visited[inst] then
		return
	end
	visited[inst] = true

	local className = inst.ClassName
	local safeInstName = xmlEscape(safeName(inst.Name))
	local pad = string.rep("  ", indent)
	local pad1 = string.rep("  ", indent + 1)

	out.add(pad .. '<Item class="' .. xmlEscape(className) .. '" referent="RBX' .. tostring(math.random(100000000, 999999999)) .. '">')
	out.add(pad1 .. '<Properties>')
	out.add(pad1 .. '  <string name="Name">' .. safeInstName .. '</string>')

	for _, line in ipairs(serializeProperties(inst, pad1 .. "  ")) do
		out.add(line)
	end

	if isScriptLike(inst) and not shouldSkipClass(className) then
		local source = getSource(inst)
		if source then
			out.add(pad1 .. '  <ProtectedString name="Source">' .. xmlEscape(source) .. '</ProtectedString>')
		end
	end

	out.add(pad1 .. '</Properties>')

	local childrenOk, children = pcall(function()
		return inst:GetChildren()
	end)

	if childrenOk and type(children) == "table" then
		for _, child in ipairs(children) do
			serializeInstance(child, indent + 1, visited, out)
		end
	end

	out.add(pad .. '</Item>')
end

local function createPlaceholderFolder(name, note)
	return {
		'<Item class="Folder" referent="RBX' .. tostring(math.random(100000000, 999999999)) .. '">',
		'  <Properties>',
		'    <string name="Name">' .. xmlEscape(name) .. '</string>',
		'    <string name="RandomahhDevNote">' .. xmlEscape(note) .. '</string>',
		'  </Properties>',
		'</Item>'
	}
end

local function buildPlaceXml(out)
	local visited = {}
	out.add('<roblox version="4">')
	out.add('  <External>null</External>')
	out.add('  <External>nil</External>')

	local services = {
		"Workspace",
		"Lighting",
		"ReplicatedStorage",
		"ReplicatedFirst",
		"StarterGui",
		"StarterPack",
		"StarterPlayer",
		"SoundService",
		"Chat",
		"Teams",
		"LocalizationService",
		"MaterialService",
		"PhysicsService",
		"RunService",
		"TweenService",
		"UserInputService",
		"ContextActionService",
		"CollectionService",
		"MarketplaceService",
		"Players",
		"Debris",
		"HttpService",
		"InsertService",
		"JointsService",
		"BadgeService",
		"TeleportService",
		"DataStoreService",
		"MemoryStoreService",
		"MessagingService",
		"PolicyService",
		"SocialService",
		"VoiceChatService",
		"TextChatService",
		"AvatarEditorService",
		"CaptureService",
		"ContentProvider",
		"GuiService",
		"HapticService",
		"PathfindingService",
		"ProximityPromptService",
		"ReplicatedScriptService",
		"ScriptContext",
		"Selection",
		"SessionService",
		"SharedTableRegistry",
		"SpawnerService",
		"StarterPlayerScripts",
		"StarterCharacterScripts",
		"StudioService",
		"TaskScheduler",
		"TestService",
		"TextService",
		"ThirdPartyUserService",
		"TimerService",
		"TouchInputService",
		"VRService",
		"Visit",
		"Workspace",
		"ServerScriptService",
		"ServerStorage",
		"ScriptService",
		"NetworkServer",
		"NetworkClient"
	}

	local added = {}
	for _, serviceName in ipairs(services) do
		if not added[serviceName] then
			added[serviceName] = true
			local service = game:FindFirstChild(serviceName)
			if service and canReadInstance(service) then
				serializeInstance(service, 1, visited, out)
			else
				for _, line in ipairs(createPlaceholderFolder(serviceName, "Unreadable from client. Placeholder left for full repository structure.")) do
					out.add("  " .. line)
				end
			end
		end
	end

	local extraPlaceholders = {
		"ServerScriptService",
		"ServerStorage",
		"ScriptService",
		"NetworkServer"
	}

	for _, serviceName in ipairs(extraPlaceholders) do
		if not added[serviceName] then
			added[serviceName] = true
			for _, line in ipairs(createPlaceholderFolder(serviceName, "Server-side only from client. Placeholder left intentionally.")) do
				out.add("  " .. line)
			end
		end
	end

	out.add('</roblox>')
end

local CHUNK_SIZE = 262144

local function openExporterFile(fileName)
	local out = {}
	local buffer = {}
	local size = 0
	local canStream = writefile ~= nil and appendfile ~= nil
	local writeOk = writefile ~= nil

	if canStream then
		writeOk = pcall(writefile, fileName, "")
	end

	local function flush()
		if #buffer == 0 then
			return
		end
		local chunk = table.concat(buffer, "\n") .. "\n"
		buffer = {}
		size = 0
		if writeOk then
			writeOk = pcall(canStream and appendfile or writefile, fileName, chunk)
		end
	end

	function out.add(line)
		table.insert(buffer, line)
		size = size + #line + 1
		if canStream and size >= CHUNK_SIZE then
			flush()
		end
		breathe()
	end

	function out.close()
		flush()
		return writeOk
	end

	return out
end

local exporting = false
local function runExport(callback)
	if exporting then
		addLog("Export already running")
		return
	end
	exporting = true
	lastPause = os.clock()
	local ok, err = pcall(callback)
	exporting = false
	if not ok then
		setStatus("Export failed while building XML")
		addLog("Build error: " .. tostring(err))
	end
end

Tab:CreateButton({
	Name = "Export Full Game Repository",
	Callback = function() runExport(function()
		setStatus("Building full repository dump...")
		addLog("Started full game export")

		local fileName = "RandomahhDev_FullGameExport.rbxlx"
		local out = openExporterFile(fileName)
		buildPlaceXml(out)
		local saved = out.close()

		if saved then
			setStatus("Saved " .. fileName .. " to Delta workspace")
			addLog("Saved: " .. fileName)
			addLog("Open Roblox Studio → File → Open From File")
			addLog("Choose the .rbxlx file from Delta workspace")
		else
			setStatus("writefile is not available in this executor")
			addLog("Save failed: writefile missing")
		end
	end) end
})

Tab:CreateButton({
	Name = "Export Workspace Only",
	Callback = function() runExport(function()
		setStatus("Building Workspace dump...")
		addLog("Started Workspace export")

		local visited = {}
		local fileName = "RandomahhDev_WorkspaceExport.rbxlx"
		local out = openExporterFile(fileName)
		out.add('<roblox version="4">')
		out.add('  <External>null</External>')
		out.add('  <External>nil</External>')

		serializeInstance(workspace, 1, visited, out)

		out.add('</roblox>')

		local saved = out.close()

		if saved then
			setStatus("Saved " .. fileName .. " to Delta workspace")
			addLog("Saved: " .. fileName)
		else
			setStatus("writefile is not available in this executor")
			addLog("Save failed: writefile missing")
		end
	end) end
})

Tab:CreateButton({
	Name = "Export Decompiled Scripts Only",
	Callback = function() runExport(function()
		setStatus("Building decompiled script dump...")
		addLog("Started script-only export")

		local visited = {}
		local fileName = "RandomahhDev_DecompiledScripts.rbxlx"
		local out = openExporterFile(fileName)
		out.add('<roblox version="4">')
		out.add('  <External>null</External>')
		out.add('  <External>nil</External>')
		out.add('  <Item class="Folder" referent="RBX' .. tostring(math.random(100000000, 999999999)) .. '">')
		out.add('    <Properties>')
		out.add('      <string name="Name">RandomahhDev_DecompiledScripts</string>')
		out.add('    </Properties>')

		local scriptRoots = {
			workspace,
			game:GetService("ReplicatedStorage"),
			game:GetService("ReplicatedFirst"),
			game:GetService("StarterGui"),
			game:GetService("StarterPack"),
			game:GetService("StarterPlayer")
		}

		local function walk(inst)
			breathe()
			if not canReadInstance(inst) then
				return
			end

			if visited[inst] then
				return
			end
			visited[inst] = true

			if isScriptLike(inst) and inst.ClassName ~= "Script" then
				local source = getSource(inst)
				if source then
					out.add('    <Item class="' .. xmlEscape(inst.ClassName) .. '" referent="RBX' .. tostring(math.random(100000000, 999999999)) .. '">')
					out.add('      <Properties>')
					out.add('        <string name="Name">' .. xmlEscape(safeName(inst.Name)) .. '</string>')
					out.add('        <ProtectedString name="Source">' .. xmlEscape(source) .. '</ProtectedString>')
					out.add('      </Properties>')
					out.add('    </Item>')
				end
			end

			local childrenOk, children = pcall(function()
				return inst:GetChildren()
			end)
			if childrenOk and type(children) == "table" then
				for _, child in ipairs(children) do
					walk(child)
				end
			end
		end

		for _, root in ipairs(scriptRoots) do
			walk(root)
		end

		out.add('  </Item>')
		out.add('</roblox>')

		local saved = out.close()

		if saved then
			setStatus("Saved " .. fileName .. " to Delta workspace")
			addLog("Saved: " .. fileName)
		else
			setStatus("writefile is not available in this executor")
			addLog("Save failed: writefile missing")
		end
	end) end
})

setStatus("Ready")
addLog("Exporter loaded")
addLog("Author: RandomahhDev")
