local CFG = {
  root               = "volt_game_dumps",
  properties         = true,
  fullProperties     = true,
  attributes         = true,
  tags               = true,
  bytecode           = true,
  strings            = true,
  stringsSkipCore    = true,
  source             = true,
  assets             = true,
  chunkBytes         = 2 * 1024 * 1024,
  treeLimit          = 300000,
  maxStringsPerScript = 400,
  maxStringBytes      = 60000,
  minStringLength     = 3,
}
if type(getgenv) == "function" then
  local g = getgenv()
  if type(g) == "table" and type(g.VoltDumpConfig) == "table" then
    for k, v in pairs(g.VoltDumpConfig) do CFG[k] = v end
  end
end

local CFG_CORE_SKIP = { "CorePackages.", "CoreGui.", "RobloxReplicatedStorage." }

local function commas(n)
  local s = tostring(math.floor(tonumber(n) or 0))
  local out = s:reverse():gsub("(%d%d%d)", "%1,")
  out = out:reverse():gsub("^,", "")
  return out
end

local function fmtBytes(n)
  n = tonumber(n) or 0
  if n < 1024 then return string.format("%d B", math.floor(n)) end
  local units = { "KB", "MB", "GB" }
  local i = 0
  repeat
    n = n / 1024
    i = i + 1
  until n < 1024 or i >= #units
  return string.format("%.2f %s", n, units[i])
end

local function fmtSecs(s)
  if s < 1 then return string.format("%dms", math.floor(s * 1000 + 0.5)) end
  if s < 60 then return string.format("%.2fs", s) end
  return string.format("%dm%02ds", math.floor(s / 60), math.floor(s % 60))
end

local function trunc(s, n)
  s = tostring(s)
  if #s <= n then return s end
  return s:sub(1, n - 1) .. "~"
end

local function r3(x)
  x = tonumber(x) or 0
  return math.floor(x * 1000 + 0.5) / 1000
end

local function rateOf(n, dt)
  if dt <= 0 then return "0/s" end
  return commas(math.floor(n / dt)) .. "/s"
end

local function progressLine(name, done, total, elapsed)
  local pct = total > 0 and math.min(done / total, 1) or 1
  local rate = elapsed > 0 and (done / elapsed) or 0
  local eta = rate > 0 and ((total - done) / rate) or 0
  return string.format("  %-18s %s/%s (%5.1f%%) %s eta %s",
    trunc(name, 18), commas(done), commas(total), pct * 100, rateOf(done, elapsed),
    eta < 0.05 and "0s" or fmtSecs(eta))
end

local TOTAL_PHASES = 7
local PHASE = 0
local function phase(name)
  PHASE = PHASE + 1
  print("")
  print(string.format("[%d/%d] %s", PHASE, TOTAL_PHASES, name))
end

local FS = {
  write  = type(writefile) == "function" and writefile or nil,
  append = type(appendfile) == "function" and appendfile or nil,
  mkdir  = type(makefolder) == "function" and makefolder or nil,
  isDir  = type(isfolder) == "function" and isfolder or nil,
}

local madeDirs = {}
local function mkdirp(path)
  local acc = ""
  for seg in path:gmatch("[^/]+") do
    if acc == "" then acc = seg else acc = acc .. "/" .. seg end
    if not madeDirs[acc] then
      local exists = false
      if FS.isDir then
        local ok, r = pcall(FS.isDir, acc)
        exists = ok and r
      end
      if not exists then pcall(FS.mkdir, acc) end
      madeDirs[acc] = true
    end
  end
  return path
end

local function safeWrite(path, data)
  local ok = pcall(FS.write, path, data)
  return ok
end

local function safeName(s, maxLen)
  s = tostring(s or "unnamed")
  s = s:gsub('[\\/:*?\"<>|%c]', "_")
  s = s:gsub("^%s+", ""):gsub("%s+$", "")
  maxLen = maxLen or 60
  if #s > maxLen then s = s:sub(1, maxLen) end
  if s == "" or s == "." or s == ".." then s = "_" end
  return s
end

local function openSink(path)
  local s = { path = path, buf = {}, pending = 0, bytes = 0, opened = false, dead = false, lines = 0 }
  local limit = (FS.append and CFG.chunkBytes) or math.huge

  function s:add(line)
    local b = self.buf
    b[#b + 1] = line
    self.pending = self.pending + #line + 1
    self.lines = self.lines + 1
    if self.pending >= limit then self:flush() end
  end

  function s:flush()
    if #self.buf == 0 then return end
    local data = table.concat(self.buf, "\n") .. "\n"
    self.buf = {}
    self.pending = 0
    if self.dead then return end
    local ok
    if not self.opened then
      ok = pcall(FS.write, self.path, data)
      if ok then self.opened = true end
    else
      local fn = FS.append or FS.write
      ok = pcall(fn, self.path, data)
    end
    if ok then
      self.bytes = self.bytes + #data
    else
      self.dead = true
    end
  end

  return s
end

local ESC = {
  ['\"'] = '\\\"', ["\\"] = "\\\\", ["\b"] = "\\b", ["\f"] = "\\f",
  ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t",
}

local function jstr(s)
  s = tostring(s)
  return '"' .. s:gsub('[%c\"\\]', function(ch)
    return ESC[ch] or string.format("\\u%04x", ch:byte())
  end) .. '"'
end

local function isArray(t)
  local n = #t
  if n == 0 then return false end
  local count = 0
  for k in pairs(t) do
    if type(k) ~= "number" or k < 1 or k > n or k % 1 ~= 0 then return false end
    count = count + 1
  end
  return count == n
end

local encode
encode = function(v)
  local tv = type(v)
  if tv == "nil" then return "null" end
  if tv == "number" then
    if v ~= v or v == math.huge or v == -math.huge then return "null" end
    if v == math.floor(v) and math.abs(v) < 9007199254740992 then
      return string.format("%d", v)
    end
    return tostring(v)
  end
  if tv == "string" then return jstr(v) end
  if tv == "boolean" then return v and "true" or "false" end
  if tv == "table" then
    if isArray(v) then
      local out = {}
      for i = 1, #v do out[i] = encode(v[i]) end
      return "[" .. table.concat(out, ",") .. "]"
    end
    local out = {}
    local n = 0
    for k, val in pairs(v) do
      if type(k) == "string" then
        n = n + 1
        out[n] = jstr(k) .. ":" .. encode(val)
      end
    end
    return "{" .. table.concat(out, ",") .. "}"
  end
  return jstr(tostring(v))
end

local function encVal(v)
  local t = typeof(v)
  if t == "number" or t == "string" or t == "boolean" then return v end
  if t == "Vector3" then return { x = r3(v.X), y = r3(v.Y), z = r3(v.Z) } end
  if t == "Vector2" then return { x = r3(v.X), y = r3(v.Y) } end
  if t == "CFrame" then
    local out = {}
    local ok, pos = pcall(function() return v.Position end)
    if ok and pos then out.x, out.y, out.z = r3(pos.X), r3(pos.Y), r3(pos.Z) end
    local ok2, rx, ry, rz = pcall(function()
      local a, b, c = v:ToEulerAnglesXYZ()
      return a, b, c
    end)
    if ok2 then out.rx, out.ry, out.rz = r3(rx), r3(ry), r3(rz) end
    return out
  end
  if t == "Color3" then return { r = r3(v.R), g = r3(v.G), b = r3(v.B) } end
  if t == "Vector3int16" or t == "Vector2int16" then
    local out = {}
    local okv, vals = pcall(function() return { v.X, v.Y, v.Z } end)
    if okv then out.x, out.y, out.z = vals[1], vals[2], vals[3] end
    return out
  end
  if t == "NumberRange" then return { min = r3(v.Min), max = r3(v.Max) } end
  if t == "NumberSequence" then
    local out = {}
    for i, k in ipairs(v.Keypoints) do out[i] = { time = r3(k.Time), value = r3(k.Value), envelope = r3(k.Envelope or 0) } end
    return out
  end
  if t == "ColorSequence" then
    local out = {}
    for i, k in ipairs(v.Keypoints) do out[i] = { time = r3(k.Time), color = encVal(k.Value) } end
    return out
  end
  if t == "Rect" then return { min = { x = r3(v.Min.X), y = r3(v.Min.Y) }, max = { x = r3(v.Max.X), y = r3(v.Max.Y) } } end
  if t == "UDim" then return { scale = r3(v.Scale), offset = r3(v.Offset) } end
  if t == "UDim2" then
    return {
      xs = r3(v.X.Scale), xo = r3(v.X.Offset), ys = r3(v.Y.Scale), yo = r3(v.Y.Offset),
    }
  end
  if t == "EnumItem" or t == "BrickColor" then return tostring(v) end
  if t == "Instance" then return v:GetFullName() end
  if t == "table" then
    local ok, enc = pcall(encode, v)
    if ok then return enc end
  end
  return tostring(v)
end

local assetSeen = {}
local assetLines = {}
local function noteAsset(val, path, prop)
  if type(val) ~= "string" then return end
  if not val:find("rbxasset", 1, true) and not val:find("http", 1, true) then return end
  local ids = {}
  for id in val:gmatch("rbxassetid://(%d+)") do ids[#ids + 1] = "rbxassetid://" .. id end
  for id in val:gmatch("rbxassetid:(%d+)") do ids[#ids + 1] = "rbxassetid://" .. id end
  for u in val:gmatch("(https?://[%w%._%-/%%:%?&=#]+)") do ids[#ids + 1] = u end
  if #ids == 0 then ids[1] = val end
  for i = 1, #ids do
    local key = ids[i]
    if not assetSeen[key] then
      assetSeen[key] = true
      assetLines[#assetLines + 1] = key .. " | " .. path .. "." .. tostring(prop)
    end
  end
end

local function getIndex(inst, prop)
  return inst[prop]
end

local function readList(inst, list, out, path)
  for i = 1, #list do
    local p = list[i]
    local ok, v = pcall(getIndex, inst, p)
    if ok and v ~= nil then
      out[p] = encVal(v)
      if CFG.assets and type(v) == "string" then noteAsset(v, path, p) end
    end
  end
end

local PROPS_PART     = { "Position", "Size", "CFrame", "Anchored", "CanCollide", "CanQuery", "CanTouch", "Material", "Color", "Transparency", "Reflectance", "Shape", "CastShadow", "Massless", "CollisionGroup", "AssemblyLinearVelocity", "AssemblyAngularVelocity" }
local PROPS_MESH     = { "MeshId", "TextureId", "Scale", "Offset", "VertexColor", "MeshType" }
local PROPS_MESHPART = { "MeshId", "TextureID", "Texture", "DoubleSided", "RenderFidelity", "CollisionFidelity" }
local PROPS_DECAL    = { "Texture", "Color3", "Transparency", "Face", "ZIndex" }
local PROPS_PARTICLE = { "Texture", "Color", "Rate", "Lifetime", "Speed", "SpreadAngle", "Acceleration", "Drag", "Enabled", "LightEmission", "Size", "Transparency", "EmissionDirection", "Rotation", "RotSpeed", "ZOffset" }
local PROPS_BEAM     = { "Attachment0", "Attachment1", "Color", "LightEmission", "Texture", "Width0", "Width1", "Enabled", "Transparency", "CurveSize0", "CurveSize1", "Segments", "FaceCamera" }
local PROPS_TRAIL    = { "Attachment0", "Attachment1", "Color", "Texture", "Lifetime", "MinLength", "Enabled", "Transparency", "LightEmission", "FaceCamera" }
local PROPS_ANIM     = { "AnimationId" }
local PROPS_ATTACH   = { "CFrame", "Position", "Orientation", "Visible", "WorldCFrame" }
local PROPS_HUMANOID = { "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "RigType", "DisplayName", "MoveDirection", "HipHeight", "NameDisplayDistance", "HealthDisplayDistance", "DisplayDistanceType", "UseJumpPower", "AutoJumpEnabled", "PlatformStand", "Sit", "Jump" }
local PROPS_SOUND    = { "SoundId", "Volume", "Looped", "TimePosition", "PlaybackSpeed", "Playing", "PlaybackRegionMin", "PlaybackRegionMax", "RollOffMinDistance", "RollOffMaxDistance", "RollOffMode", "SoundGroup" }
local PROPS_LIGHT    = { "Brightness", "Range", "Color", "Enabled", "Angle", "Shadows", "Face" }
local PROPS_GUI      = { "Position", "Size", "AnchorPoint", "Visible", "Rotation", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "BorderColor3", "ZIndex", "LayoutOrder", "ClipsDescendants", "AutomaticSize" }
local PROPS_TEXT     = { "Text", "TextScaled", "TextTransparency", "TextColor3", "TextWrapped", "TextSize", "Font", "TextXAlignment", "TextYAlignment", "RichText", "TextStrokeTransparency", "TextStrokeColor3" }
local PROPS_IMAGE    = { "Image", "ImageTransparency", "ImageColor3", "ImageRectOffset", "ImageRectSize", "ScaleType", "SliceCenter", "ResampleMode" }
local PROPS_BUTTON   = { "AutoButtonColor", "Modal", "Selected" }
local PROPS_SCREEN   = { "Enabled", "ResetOnSpawn", "IgnoreGuiInset", "DisplayOrder", "ZIndexBehavior", "ScreenInsets" }
local PROPS_CAMERA   = { "FieldOfView", "CFrame", "CameraType", "Focus", "CameraSubject" }
local PROPS_SPAWN    = { "Neutral", "Duration", "Enabled", "TeamColor" }
local PROPS_TOOL     = { "ToolTip", "RequiresHandle", "CanBeDropped", "Enabled", "TextureId", "Grip", "GripPos", "GripForward", "GripRight", "GripUp" }
local PROPS_LIGHTING = { "Brightness", "ClockTime", "TimeOfDay", "Ambient", "OutdoorAmbient", "FogEnd", "FogStart", "FogColor", "GlobalShadows", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "ShadowSoftness", "Technology", "ColorShift_Top", "ColorShift_Bottom" }
local PROPS_SKY      = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SunAngularSize", "MoonAngularSize", "StarCount", "SunTextureId", "MoonTextureId" }
local PROPS_ATMO     = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" }
local PROPS_POST     = { "Enabled", "Intensity", "Size", "Brightness", "Contrast", "Saturation", "Threshold", "TintColor" }
local PROPS_PROMPT   = { "ActionText", "ObjectText", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "KeyboardKeyCode", "GamepadKeyCode", "Enabled", "Style", "UIOffset", "Exclusivity", "ClickablePrompt" }
local PROPS_CLICK    = { "MaxActivationDistance", "CursorIcon", "MouseIcon" }
local PROPS_BILLBOARD = { "Adornee", "AlwaysOnTop", "Enabled", "MaxDistance", "ExtentsOffset", "ExtentsOffsetWorldSpace", "StudsOffset", "StudsOffsetWorldSpace", "Size", "Brightness", "LightInfluence", "Active", "ClipsDescendants", "DistanceLowerLimit", "DistanceUpperLimit" }
local PROPS_SURFACEGUI = { "Adornee", "AlwaysOnTop", "Enabled", "Face", "SizingMode", "Size", "CanvasSize", "Brightness", "LightInfluence", "Active", "ClipsDescendants", "PixelsPerStud", "ZIndexBehavior" }
local PROPS_JOINT    = { "Part0", "Part1", "C0", "C1", "Enabled", "Collision" }
local PROPS_MOTOR6D  = { "Part0", "Part1", "C0", "C1", "CurrentAngle", "DesiredAngle", "MaxVelocity", "Transform" }
local PROPS_MOTOR    = { "Part0", "Part1", "C0", "C1", "CurrentAngle", "DesiredAngle", "MaxVelocity", "MaxTorque" }
local PROPS_WELD     = { "Part0", "Part1", "C0", "C1" }
local PROPS_WELDCON  = { "Part0", "Part1", "Enabled" }
local PROPS_TERRAIN  = { "WaterColor", "WaterTransparency", "WaterWaveSize", "WaterWaveSpeed", "DecorationColor", "GrassLength", "WaterReflectance" }
local PROPS_PLAYER   = { "Team", "TeamColor", "DisplayName", "UserId", "AccountAge", "Character", "CameraMode", "CameraMinZoomDistance", "CameraMaxZoomDistance", "Neutral", "FollowUserId" }
local PROPS_WORKSPACE = { "Gravity", "FallenPartsDestroyHeight", "StreamingEnabled", "StreamingMinRadius", "StreamingTargetRadius", "CurrentCamera", "Terrain", "DistributedGameTime" }
local PROPS_CONSTRAINT = { "Attachment0", "Attachment1", "Enabled", "Strength", "Length", "LimitsEnabled", "UpperAngle", "LowerAngle", "Radius", "Restitution", "Friction", "TargetPosition", "Position", "Angle", "Mode", "MaxForce", "MaxTorque", "Responsiveness", "ReactionForceEnabled", "AngularVelocity", "LinearVelocity", "PrimaryAxis", "SecondaryAxis" }

local classInfo = {}
local function infoFor(inst, cls)
  local info = classInfo[cls]
  if info then return info end
  local function isa(c)
    local ok, r = pcall(inst.IsA, inst, c)
    return ok and r
  end
  info = {
    part      = isa("BasePart"),
    model     = isa("Model"),
    humanoid  = isa("Humanoid"),
    value     = isa("ValueBase"),
    sound     = isa("Sound"),
    light     = isa("Light"),
    gui       = isa("GuiObject"),
    text      = isa("TextLabel") or isa("TextButton") or isa("TextBox"),
    image     = isa("ImageLabel") or isa("ImageButton"),
    button    = isa("TextButton") or isa("ImageButton"),
    screen    = isa("ScreenGui"),
    camera    = isa("Camera"),
    spawn     = isa("SpawnLocation"),
    team      = isa("Team"),
    atmo      = isa("Atmosphere"),
    post      = isa("PostEffect"),
    sky       = isa("Sky"),
    mesh      = isa("SpecialMesh"),
    meshpart  = isa("MeshPart"),
    decal     = isa("Decal") or isa("Texture"),
    particle  = isa("ParticleEmitter"),
    beam      = isa("Beam"),
    trail     = isa("Trail"),
    anim      = isa("Animation"),
    attach    = isa("Attachment"),
    tool      = isa("Tool"),
    prompt    = isa("ProximityPrompt"),
    click     = isa("ClickDetector"),
    billboard = isa("BillboardGui"),
    surface   = isa("SurfaceGui"),
    joint     = isa("JointInstance"),
    constraint = isa("Constraint"),
    terrain   = isa("Terrain"),
    player    = isa("Player"),
  }
  classInfo[cls] = info
  return info
end

local classPropCache = {}
local SKIP_PROPS = { Name = true, ClassName = true, Parent = true, RobloxLocked = true, Archivable = true }
local function intrinsicProps(inst, cls)
  local list = classPropCache[cls]
  if list then return list end
  list = {}
  local ok, props = pcall(function() return inst:GetProperties() end)
  if ok and type(props) == "table" then
    for i = 1, #props do
      local p = props[i]
      local name = type(p) == "table" and (p.Name or p.name) or p
      if type(name) == "string" and not SKIP_PROPS[name] then
        list[#list + 1] = name
      end
    end
  end
  classPropCache[cls] = list
  return list
end

local function addProps(inst, cls, out, path)
  local info = infoFor(inst, cls)
  if info.part then readList(inst, PROPS_PART, out, path) end
  if info.meshpart then readList(inst, PROPS_MESHPART, out, path) end
  if info.mesh then readList(inst, PROPS_MESH, out, path) end
  if info.decal then readList(inst, PROPS_DECAL, out, path) end
  if info.particle then readList(inst, PROPS_PARTICLE, out, path) end
  if info.beam then readList(inst, PROPS_BEAM, out, path) end
  if info.trail then readList(inst, PROPS_TRAIL, out, path) end
  if info.anim then readList(inst, PROPS_ANIM, out, path) end
  if info.attach then readList(inst, PROPS_ATTACH, out, path) end
  if info.model then
    readList(inst, { "WorldPivot", "PrimaryPart" }, out, path)
  end
  if info.humanoid then readList(inst, PROPS_HUMANOID, out, path) end
  if info.value then readList(inst, { "Value" }, out, path) end
  if info.sound then readList(inst, PROPS_SOUND, out, path) end
  if info.light then readList(inst, PROPS_LIGHT, out, path) end
  if info.gui then readList(inst, PROPS_GUI, out, path) end
  if info.text then readList(inst, PROPS_TEXT, out, path) end
  if info.image then readList(inst, PROPS_IMAGE, out, path) end
  if info.button then readList(inst, PROPS_BUTTON, out, path) end
  if info.screen then readList(inst, PROPS_SCREEN, out, path) end
  if info.camera then readList(inst, PROPS_CAMERA, out, path) end
  if info.spawn then readList(inst, PROPS_SPAWN, out, path) end
  if info.team then readList(inst, { "TeamColor" }, out, path) end
  if info.atmo then readList(inst, PROPS_ATMO, out, path) end
  if info.post then readList(inst, PROPS_POST, out, path) end
  if info.tool then readList(inst, PROPS_TOOL, out, path) end
  if info.prompt then readList(inst, PROPS_PROMPT, out, path) end
  if info.click then readList(inst, PROPS_CLICK, out, path) end
  if info.billboard then readList(inst, PROPS_BILLBOARD, out, path) end
  if info.surface then readList(inst, PROPS_SURFACEGUI, out, path) end
  if info.joint then readList(inst, PROPS_JOINT, out, path) end
  if info.constraint then readList(inst, PROPS_CONSTRAINT, out, path) end
  if info.terrain then readList(inst, PROPS_TERRAIN, out, path) end
  if info.player then readList(inst, PROPS_PLAYER, out, path) end
  if cls == "Lighting" then readList(inst, PROPS_LIGHTING, out, path) end
  if cls == "Sky" then readList(inst, PROPS_SKY, out, path) end
  if cls == "Motor6D" then readList(inst, PROPS_MOTOR6D, out, path) end
  if cls == "Motor" or cls == "Motor6D" then readList(inst, PROPS_MOTOR, out, path) end
  if cls == "Weld" then readList(inst, PROPS_WELD, out, path) end
  if cls == "WeldConstraint" then readList(inst, PROPS_WELDCON, out, path) end
  if cls == "Workspace" then readList(inst, PROPS_WORKSPACE, out, path) end
  if cls == "Terrain" then readList(inst, PROPS_TERRAIN, out, path) end
  if CFG.fullProperties then
    local names = intrinsicProps(inst, cls)
    for i = 1, #names do
      local p = names[i]
      if out[p] == nil then
        local okp, v = pcall(getIndex, inst, p)
        if okp and v ~= nil then
          out[p] = encVal(v)
          if CFG.assets and type(v) == "string" then noteAsset(v, path, p) end
        end
      end
    end
  end
end

local function collectAttrs(inst, path)
  local out = {}
  local ok, attrs = pcall(inst.GetAttributes, inst)
  if ok and type(attrs) == "table" then
    for k, v in pairs(attrs) do
      local ev = encVal(v)
      if ev ~= nil then
        out[tostring(k)] = ev
        if CFG.assets and type(v) == "string" then noteAsset(v, path, k) end
      end
    end
  end
  return out
end

local function extractStrings(data, limit, maxBytes)
  local out = {}
  local seen = {}
  local cur = {}
  local clen = 0
  local count = 0
  local total = 0
  local minLen = tonumber(CFG.minStringLength) or 3
  local n = #data
  local function flush()
    if clen >= minLen then
      local s = table.concat(cur, "", 1, clen)
      if not seen[s] then
        seen[s] = true
        out[count + 1] = s
        count = count + 1
        total = total + clen + 3
      end
    end
    clen = 0
  end
  for i = 1, n do
    local b = string.byte(data, i)
    if b >= 32 and b <= 126 then
      clen = clen + 1
      cur[clen] = string.char(b)
    else
      flush()
      if count >= limit or total >= maxBytes then
        return table.concat(out, " | ")
      end
    end
  end
  flush()
  return table.concat(out, " | ")
end

local function isCorePath(path)
  for i = 1, #CFG_CORE_SKIP do
    if path:sub(1, #CFG_CORE_SKIP[i]) == CFG_CORE_SKIP[i] then return true end
  end
  return false
end

local function main()
  print("volt game dumper v1.4")

  phase("boot")
  if not FS.write or not FS.mkdir then
    print("error: executor lacks writefile/makefolder, cannot dump to disk")
    return
  end

  local executorName = "unknown"
  if type(identifyexecutor) == "function" then
    local ok, n = pcall(identifyexecutor)
    if ok and n then executorName = tostring(n) end
  end

  local placeId, jobId, gameName = 0, "", "game"
  pcall(function() placeId = game.PlaceId end)
  pcall(function() jobId = game.JobId end)
  pcall(function() gameName = game.Name or gameName end)
  local localPlayerInfo = {}
  pcall(function()
    local lp = game:GetService("Players").LocalPlayer
    if lp then
      localPlayerInfo = {
        name = lp.Name,
        displayName = lp.DisplayName,
        userId = lp.UserId,
        team = lp.Team and lp.Team.Name or nil,
        teamColor = lp.TeamColor and tostring(lp.TeamColor) or nil,
      }
    end
  end)

  local stamp = os.date("%Y%m%d_%H%M%S")
  local folderName = safeName(gameName, 40) .. "_" .. tostring(placeId) .. "_" .. stamp
  local root = CFG.root .. "/" .. folderName
  local dirs = {
    root     = root,
    services = root .. "/services",
    remotes  = root .. "/remotes",
    scripts  = root .. "/scripts",
    bytecode = root .. "/scripts/bytecode",
    source   = root .. "/scripts/source",
  }
  for _, d in pairs(dirs) do mkdirp(d) end

  local wsPath = nil
  if type(getworkspace) == "function" then
    local ok, p = pcall(getworkspace)
    if ok and type(p) == "string" and p ~= "" then wsPath = p end
  end
  local fullPath = root
  if wsPath then
    local base = wsPath:gsub("[/\\]+$", "")
    fullPath = base .. "/" .. root
  end

  print("executor: " .. executorName .. " | game: " .. trunc(gameName, 32) .. " | place: " .. tostring(placeId))
  print("root: " .. fullPath)

  phase("scan")
  local services = {}
  local totalInstances = 0
  local okKids, gameKids = pcall(game.GetChildren, game)
  if not okKids or type(gameKids) ~= "table" then gameKids = {} end
  for _, svc in ipairs(gameKids) do
    local count = 1
    local okD, desc = pcall(svc.GetDescendants, svc)
    if okD and type(desc) == "table" then count = #desc + 1 end
    totalInstances = totalInstances + count
    services[#services + 1] = { inst = svc, name = svc.Name, class = svc.ClassName, count = count }
  end
  table.sort(services, function(a, b) return a.count > b.count end)
  print(string.format("services: %s | instances: %s", commas(#services), commas(totalInstances)))
  local tops = {}
  for i = 1, math.min(3, #services) do
    tops[#tops + 1] = services[i].name .. " " .. commas(services[i].count)
  end
  if #tops > 0 then print("top: " .. table.concat(tops, ", ")) end

  phase("dump")
  local BIG = 250
  local state = {
    remotes = {}, scripts = {}, classCounts = {}, remoteCounts = {}, tagMap = {},
    tree = {}, errors = 0, instances = 0, savedBytes = 0,
  }
  local serviceStats = {}
  state.tree[1] = "Game (DataModel)"
  local startedAt = os.clock()
  local dumpStart = os.clock()

  for idx, svc in ipairs(services) do
    local sink = openSink(dirs.services .. "/" .. safeName(svc.name, 60) .. ".jsonl")
    local total = svc.count
    local done = 0
    local t0 = os.clock()
    local lastPrint = t0
    local show = total >= BIG

    local stack = {}
    stack[1] = { inst = svc.inst, prefix = "", isLast = (idx == #services), showConn = true, depth = 1 }

    while #stack > 0 do
      local node = stack[#stack]
      stack[#stack] = nil
      local inst = node.inst

      local okNode = pcall(function()
        local cls = inst.ClassName
        local name = inst.Name
        local path = inst:GetFullName()

        if #state.tree < CFG.treeLimit then
          local conn = node.showConn and (node.isLast and "`- " or "|- ") or ""
          state.tree[#state.tree + 1] = node.prefix .. conn .. name .. " (" .. cls .. ")"
        end

        local rec = { p = path, c = cls, n = name }
        if CFG.properties then
          local props = {}
          addProps(inst, cls, props, path)
          if next(props) ~= nil then rec.pr = props end
        end
        if CFG.attributes then
          local at = collectAttrs(inst, path)
          if next(at) ~= nil then rec.at = at end
        end
        if CFG.tags then
          local okT, tags = pcall(inst.GetTags, inst)
          if okT and type(tags) == "table" and #tags > 0 then
            rec.tg = tags
            for ti = 1, #tags do
              local tag = tostring(tags[ti])
              local ent = state.tagMap[tag]
              if not ent then ent = { count = 0, paths = {} }; state.tagMap[tag] = ent end
              ent.count = ent.count + 1
              if #ent.paths < 300 then ent.paths[#ent.paths + 1] = path end
            end
          end
        end

        sink:add(encode(rec))

        state.instances = state.instances + 1
        state.classCounts[cls] = (state.classCounts[cls] or 0) + 1
        done = done + 1

        if cls:find("Remote", 1, true) or cls == "BindableEvent" or cls == "BindableFunction" then
          state.remotes[#state.remotes + 1] = { path = path, name = name, class = cls, at = rec.at, tg = rec.tg }
          state.remoteCounts[cls] = (state.remoteCounts[cls] or 0) + 1
        end
        if cls == "Script" or cls == "LocalScript" or cls == "ModuleScript" then
          state.scripts[#state.scripts + 1] = { inst = inst, path = path, name = name, class = cls }
        end

        local okK, kids = pcall(inst.GetChildren, inst)
        if okK and type(kids) == "table" then
          local childPrefix = node.prefix .. (node.showConn and (node.isLast and "   " or "|  ") or "")
          local n = #kids
          for i = n, 1, -1 do
            stack[#stack + 1] = {
              inst = kids[i], prefix = childPrefix,
              isLast = (i == n), showConn = true, depth = node.depth + 1,
            }
          end
        end
      end)

      if not okNode then state.errors = state.errors + 1 end

      if show then
        local now = os.clock()
        if now - lastPrint >= 1.0 then
          lastPrint = now
          print(progressLine(svc.name, done, total, now - t0))
        end
      end
    end

    sink:flush()
    if sink.dead then
      state.errors = state.errors + 1
      print("  warn: write failed for service " .. svc.name)
    end
    state.savedBytes = state.savedBytes + sink.bytes
    serviceStats[#serviceStats + 1] = {
      s = svc.name, c = svc.class, i = done, b = sink.bytes,
    }
    local elapsed = os.clock() - t0
    if show then
      print(string.format("  %-18s done: %s instances, %s, %s",
        trunc(svc.name, 18), commas(done), fmtBytes(sink.bytes), fmtSecs(elapsed)))
    end
  end

  print(string.format("dumped %s instances across %s services in %s (%s), errors: %d",
    commas(state.instances), commas(#services), fmtSecs(os.clock() - dumpStart),
    fmtBytes(state.savedBytes), state.errors))

  phase("remotes")
  local rsink = openSink(dirs.remotes .. "/remotes.jsonl")
  local rlines = {}
  for _, r in ipairs(state.remotes) do
    local rec = { p = r.path, n = r.name, c = r.class }
    if r.at then rec.at = r.at end
    if r.tg then rec.tg = r.tg end
    rsink:add(encode(rec))
    rlines[#rlines + 1] = "[" .. r.class .. "] " .. r.path
  end
  rsink:flush()
  if rsink.dead then state.errors = state.errors + 1 end
  table.sort(rlines)
  local rtext = table.concat(rlines, "\n") .. (#rlines > 0 and "\n" or "")
  if not safeWrite(dirs.remotes .. "/remotes.txt", rtext) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + rsink.bytes + #rtext
  print(string.format("remotes: %s -> remotes/remotes.jsonl, remotes/remotes.txt", commas(#state.remotes)))

  phase("scripts")
  local bytecodeFn = nil
  if type(getscriptbytecode) == "function" then
    bytecodeFn = getscriptbytecode
  else
    local g = type(getgenv) == "function" and getgenv() or nil
    if type(g) == "table" and type(g.getscriptbytecode) == "function" then
      bytecodeFn = g.getscriptbytecode
    end
  end

  local function tryBytecode(inst)
    if not bytecodeFn then return nil, "no_fn" end
    local ok, bc = pcall(bytecodeFn, inst)
    if not ok then return nil, "call_err" end
    if bc == nil then return nil, "nil" end
    local t = type(bc)
    if t == "string" then
      if #bc == 0 then return nil, "empty" end
      return bc, nil
    elseif t == "function" then
      if type(string.dump) == "function" then
        local okd, dumped = pcall(string.dump, bc)
        if okd and type(dumped) == "string" and #dumped > 0 then return dumped, nil end
      end
      return nil, "func_undumpable"
    end
    return nil, "type_" .. t
  end

  local isink = openSink(dirs.scripts .. "/index.jsonl")
  local ssink = nil
  if CFG.strings then
    ssink = openSink(dirs.scripts .. "/strings.txt")
  end
  local sourceDirReady = false

  local scriptStats = { total = #state.scripts, captured = 0, failed = 0, bytes = 0, source = 0, strings = 0 }
  local totalS = #state.scripts
  local tS = os.clock()
  local lastS = tS

  if CFG.bytecode and not bytecodeFn and totalS > 0 then
    print("note: getscriptbytecode unavailable, scripts indexed only")
  end

  for i = 1, totalS do
    local s = state.scripts[i]
    local base = string.format("%05d_%s", i, safeName(s.name, 48))
    local fileRel = nil
    local size = 0
    local er = nil
    local srcRel = nil
    local data = nil

    if CFG.bytecode and bytecodeFn then
      data, er = tryBytecode(s.inst)
      if data then
        local rel = base .. ".luac"
        local okW = pcall(FS.write, dirs.bytecode .. "/" .. rel, data)
        if okW then
          fileRel = "scripts/bytecode/" .. rel
          size = #data
          scriptStats.captured = scriptStats.captured + 1
          scriptStats.bytes = scriptStats.bytes + size
        else
          er = "write_failed"
          scriptStats.failed = scriptStats.failed + 1
        end
      else
        scriptStats.failed = scriptStats.failed + 1
      end
    end

    if CFG.strings and ssink and data then
      if not (CFG.stringsSkipCore and isCorePath(s.path)) then
        local strs = extractStrings(data, CFG.maxStringsPerScript, CFG.maxStringBytes)
        if strs ~= "" then
          ssink:add("==== " .. s.path .. " ====")
          ssink:add(strs)
          scriptStats.strings = scriptStats.strings + 1
        end
      end
    end

    if CFG.source then
      local okS, src = pcall(getIndex, s.inst, "Source")
      if okS and type(src) == "string" and #src > 0 then
        if not sourceDirReady then mkdirp(dirs.source); sourceDirReady = true end
        local rel = base .. ".lua"
        if pcall(FS.write, dirs.source .. "/" .. rel, src) then
          srcRel = "scripts/source/" .. rel
          scriptStats.source = scriptStats.source + 1
          scriptStats.bytes = scriptStats.bytes + #src
        end
      end
    end

    local rec = { p = s.path, c = s.class, f = fileRel, sz = size }
    if er then rec.er = er end
    if srcRel then rec.s = srcRel end
    local okD, dv = pcall(getIndex, s.inst, "Disabled")
    if okD and type(dv) == "boolean" then
      rec.d = dv
    elseif not okD then
      local okE, ev = pcall(getIndex, s.inst, "Enabled")
      if okE and type(ev) == "boolean" then rec.d = not ev end
    end
    local okR, rv = pcall(getIndex, s.inst, "RunContext")
    if okR and rv ~= nil then rec.rn = tostring(rv) end
    isink:add(encode(rec))

    local now = os.clock()
    if now - lastS >= 1.0 or i == totalS then
      lastS = now
      if totalS >= BIG or i == totalS then
        print(progressLine("bytecode", i, totalS, now - tS))
      end
    end
  end
  isink:flush()
  if isink.dead then state.errors = state.errors + 1 end
  if ssink then
    ssink:flush()
    if ssink.dead then state.errors = state.errors + 1 end
    state.savedBytes = state.savedBytes + ssink.bytes
  end
  state.savedBytes = state.savedBytes + isink.bytes + scriptStats.bytes
  print(string.format("scripts: %s total, %s bytecode captured, %s failed, %s source, %s strings in %s",
    commas(totalS), commas(scriptStats.captured), commas(scriptStats.failed),
    commas(scriptStats.source), commas(scriptStats.strings),
    fmtBytes(scriptStats.bytes + (ssink and ssink.bytes or 0))))

  phase("extras")
  local serviceIndexText = {}
  for i = 1, #serviceStats do
    serviceIndexText[i] = encode(serviceStats[i])
  end
  local sit = table.concat(serviceIndexText, "\n") .. "\n"
  if not safeWrite(dirs.services .. "/index.jsonl", sit) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #sit

  local tagNames = {}
  for name in pairs(state.tagMap) do tagNames[#tagNames + 1] = name end
  table.sort(tagNames, function(a, b)
    if state.tagMap[a].count ~= state.tagMap[b].count then
      return state.tagMap[a].count > state.tagMap[b].count
    end
    return a < b
  end)
  local tagLines = {}
  for i = 1, #tagNames do
    local name = tagNames[i]
    local ent = state.tagMap[name]
    tagLines[#tagLines + 1] = name .. " (" .. tostring(ent.count) .. ")"
    local lim = math.min(#ent.paths, 300)
    for j = 1, lim do tagLines[#tagLines + 1] = "  " .. ent.paths[j] end
    if ent.count > lim then tagLines[#tagLines + 1] = "  ... " .. tostring(ent.count - lim) .. " more" end
  end
  local tagText = table.concat(tagLines, "\n") .. (#tagLines > 0 and "\n" or "")
  if not safeWrite(dirs.root .. "/tags.txt", tagText) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #tagText
  print(string.format("tags: %s tags, %s -> tags.txt", commas(#tagNames), fmtBytes(#tagText)))

  table.sort(assetLines)
  local assetText = table.concat(assetLines, "\n") .. (#assetLines > 0 and "\n" or "")
  if not safeWrite(dirs.root .. "/assets.txt", assetText) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #assetText
  print(string.format("assets: %s -> assets.txt", commas(#assetLines)))

  local treeTruncated = #state.tree >= CFG.treeLimit
  local treeText = table.concat(state.tree, "\n") .. "\n"
  if not safeWrite(dirs.root .. "/tree.txt", treeText) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #treeText

  local runtime = {
    localPlayer = localPlayerInfo,
    capabilities = {},
    loadedModules = {},
  }
  local capNames = {
    "getscriptbytecode", "getloadedmodules", "getgc", "getsenv", "getrenv",
    "getconnections", "hookfunction", "hookmetamethod", "getnamecallmethod",
    "setclipboard", "getworkspace", "identifyexecutor", "gethui", "protectgui",
    "queue_on_teleport", "firetouchinterest", "fireclickdetector",
  }
  for i = 1, #capNames do
    local g = type(getgenv) == "function" and getgenv() or nil
    local fn = nil
    local okG, v = pcall(function() return rawget(_G, capNames[i]) end)
    if okG then fn = v end
    if fn == nil and type(g) == "table" then
      local okV, v2 = pcall(function() return g[capNames[i]] end)
      if okV then fn = v2 end
    end
    runtime.capabilities[capNames[i]] = type(fn) == "function"
  end
  if type(getloadedmodules) == "function" then
    local okM, mods = pcall(getloadedmodules)
    if okM and type(mods) == "table" then
      for i = 1, #mods do
        local m = mods[i]
        local label = tostring(m)
        pcall(function()
          if typeof(m) == "Instance" then
            label = m:GetFullName() .. " [" .. m.ClassName .. "]"
          end
        end)
        runtime.loadedModules[#runtime.loadedModules + 1] = label
      end
    end
  end
  local runtimeText = encode(runtime) .. "\n"
  if not safeWrite(dirs.root .. "/runtime.json", runtimeText) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #runtimeText
  print(string.format("runtime: %s loaded modules, %s capabilities -> runtime.json",
    commas(#runtime.loadedModules), commas(#capNames)))

  local elapsedTotal = os.clock() - startedAt
  local manifest = {
    tool = "volt-game-dumper",
    version = "1.4.0",
    generatedAt = os.date("%Y-%m-%dT%H:%M:%S"),
    executor = executorName,
    game = { name = gameName, placeId = placeId, jobId = jobId },
    localPlayer = localPlayerInfo,
    elapsedSec = r3(elapsedTotal),
    treeTruncated = treeTruncated,
    counts = {
      services = #services,
      instances = state.instances,
      remotes = #state.remotes,
      loadedModules = #runtime.loadedModules,
      remoteClasses = state.remoteCounts,
      scripts = totalS,
      bytecodeCaptured = scriptStats.captured,
      bytecodeFailed = scriptStats.failed,
      sourceCaptured = scriptStats.source,
      stringsScripts = scriptStats.strings,
      stringsBytes = ssink and ssink.bytes or 0,
      tags = #tagNames,
      assets = #assetLines,
      errors = state.errors,
      byClass = state.classCounts,
    },
    files = {
      services = "services/<Service>.jsonl",
      servicesIndex = "services/index.jsonl",
      remotes = "remotes/remotes.jsonl",
      remotesTxt = "remotes/remotes.txt",
      scriptIndex = "scripts/index.jsonl",
      bytecode = "scripts/bytecode/<seq>_<name>.luac",
      source = "scripts/source/<seq>_<name>.lua",
      strings = "scripts/strings.txt",
      tags = "tags.txt",
      assets = "assets.txt",
      tree = "tree.txt",
      runtime = "runtime.json",
    },
  }
  local mtext = encode(manifest) .. "\n"
  if not safeWrite(dirs.root .. "/manifest.json", mtext) then state.errors = state.errors + 1 end
  state.savedBytes = state.savedBytes + #mtext

  phase("done")
  elapsedTotal = os.clock() - startedAt
  local line = string.rep("-", 52)
  print(line)
  print("  DUMP COMPLETE")
  print("  root      : " .. root)
  print("  instances : " .. commas(state.instances))
  print("  remotes   : " .. commas(#state.remotes))
  print("  scripts   : " .. commas(totalS) .. " (" .. commas(scriptStats.captured) .. " bytecode, " .. commas(scriptStats.source) .. " source)")
  print("  strings   : " .. commas(scriptStats.strings) .. " scripts, " .. fmtBytes(ssink and ssink.bytes or 0))
  print("  assets    : " .. commas(#assetLines) .. " | tags: " .. commas(#tagNames))
  print("  tree      : " .. commas(#state.tree) .. " lines" .. (treeTruncated and " (truncated)" or ""))
  print("  size      : " .. fmtBytes(state.savedBytes))
  print("  time      : " .. fmtSecs(elapsedTotal))
  print("  errors    : " .. tostring(state.errors))
  print(line)
  print("saved to: " .. fullPath)

  if type(setclipboard) == "function" then
    local okc = pcall(setclipboard, fullPath)
    if okc then print("path copied to clipboard") end
  end

  if type(getgenv) == "function" then
    pcall(function()
      getgenv().VoltDumpLast = {
        root = root,
        fullPath = fullPath,
        instances = state.instances,
        remotes = #state.remotes,
        scripts = totalS,
        bytecode = scriptStats.captured,
        source = scriptStats.source,
        strings = scriptStats.strings,
        assets = #assetLines,
        tags = #tagNames,
        savedBytes = state.savedBytes,
        elapsed = elapsedTotal,
      }
    end)
  end
end

local ok, err = pcall(main)
if not ok then
  print("DUMP FAILED: " .. tostring(err))
end
