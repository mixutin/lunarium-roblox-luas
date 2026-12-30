# Volt Drawing API and ESP Patterns

## Verified Behavior (Volt 2.0.54, live test)

`Drawing.new(kind)` creates persistent overlay objects rendered above the game viewport.

| Kind | Properties |
| --- | --- |
| `Line` | `From`, `To`, `Thickness` |
| `Square` | `Position` (top-left), `Size` (Vector2), `Thickness`, `Filled` |
| `Circle` | `Position` (center), `Radius`, `NumSides`, `Thickness`, `Filled` |
| `Triangle` | `PointA`, `PointB`, `PointC`, `Thickness`, `Filled` |
| `Text` | `Text`, `TextBounds` (read-only), `Font`, `Size` (number), `Position`, `Center`/`Centered`, `Outline`/`Outlined`, `OutlineColor`, `OutlineOpacity` |
| `Quad` | `PointA`..`PointD`, `Thickness`, `Filled` |
| `Image` | `Data`, `Size`, `Position`, `Rounding`, `Loaded` (read-only) |

All objects: `Visible`, `ZIndex`, `Transparency`, `Color`, `__OBJECT_EXISTS`; methods `Remove()` / `Destroy()`.
Fonts: `Drawing.Fonts.UI = 0`, `System = 1`, `Plex = 2`, `Monospace = 3`.

**Transparency is opacity on Volt:** `1` = fully visible, `0` = invisible, `0.2` = faint. This was tested live:
- filled red square `Transparency = 1` -> solid
- filled green square `Transparency = 0` -> invisible
- filled blue square `Transparency = 0.2` -> faint blue
- yellow text `Transparency = 1` -> visible; cyan text `Transparency = 0` -> invisible

Do not assume other executors behave the same (some sUNC-strict executors use true transparency: 0 = opaque, 1 = transparent). If targeting another executor, verify or avoid depending on `Transparency`.

Other notes:
- Objects default hidden; always set `Visible = true`.
- `Square.Position` is top-left; `Text.Position` with `Center = true` is the center point.
- `Outline = true` draws a black outline; set `OutlineColor`/`OutlineOpacity` if needed.
- Multi-line text via `\n` works for labels.
- Objects persist until `:Remove()`; script exit does not clean them. Do not create objects inside `RenderStepped`.
- `DrawingImmediate.GetPaint(zIndex):Connect(fn)` draws transient primitives per frame (`DrawingImmediate.Line`, `Rectangle`, `Text`, ...); useful for graphs/tracers, but persistent Drawing objects are simpler for ESP.
- `cleardrawcache()` removes **all** drawings, including ones owned by other scripts; avoid it in shared environments.

## Wrapper Pattern

```lua
local hasDrawing = Drawing ~= nil and type(Drawing.new) == "function"

local function makeDrawing(kind, props)
    if not hasDrawing then return nil end
    local ok, obj = pcall(Drawing.new, kind)
    if not ok or not obj then return nil end
    for k, v in pairs(props or {}) do
        pcall(function() obj[k] = v end)
    end
    return obj
end

local function removeDrawing(obj)
    if not obj then return end
    if not pcall(function() obj:Remove() end) then
        pcall(function() obj:Destroy() end)
    end
end
```

Create one set per tracked entity: filled `Square` (opacity 0.15-0.2), outline `Square` (`Filled = false`, `Transparency = 1`), `Line` tracer, name/dist/arrow `Text`, `Triangle` arrow. Hide with `Visible = false`; remove on despawn/unload.

## ESP Geometry

- **Anchor on the moving part.** In Fisch, the fish model's `Hitbox` part is welded to the fish and matches its bounds. `Model:GetPivot()` was stale in the dump. Use `hitbox.CFrame`/`hitbox.Position`.
- **Box projection:** transform 8 local corners `(±sx/2, ±sy/2, ±sz/2)` through `cf:PointToWorldSpace`, project with `cam:WorldToViewportPoint(wp)`. If any `sp.Z <= 0.05`, treat as not fully on-screen (fall back to center-estimated box for near targets, or off-screen arrow). Take min/max X/Y, clamp to viewport + padding, ensure minimum 8px size, skip if entirely off-screen.
- **Near fallback:** if the center is in front (`sp.Z > 0`) but a corner crosses the near plane, estimate a box:
  `scale = vpY / (2 * tan(rad(cam.FieldOfView)/2) * max(sp.Z, 0.1))`, width from `max(size.X, size.Z) * scale`, height from `size.Y * scale`.
- **Off-screen arrows:** direction `dx = to:Dot(camCF.RightVector)`, `dy = to:Dot(camCF.UpVector)`; normalize; screen direction `(dx/len, -dy/len)`; if near zero, point down when target is behind. Place arrow at viewport center + direction * (vpX*0.36, vpY*0.36), triangle points outward, label offset along direction.
- **Range tint:** compare distance to the game's real weapon range; tint box/name/distance/tracer/arrow and Highlight green when within range.
- **Highlight (chams):** `Instance.new("Highlight")`, `DepthMode = Enum.HighlightDepthMode.AlwaysOnTop`, `Adornee = model`, parented to `model`; set `FillColor`, `OutlineColor`, `FillTransparency` (~0.5-0.65), `OutlineTransparency = 0`. Invisible hitbox parts do not draw; adorn the parent model. Destroy on unload.

## Detection Pattern

```lua
local TAG = "RoamingFishHitbox"
local tracked = {} -- [part] = entry

local function consider(hb)
    if not hb or tracked[hb] or not hb:IsA("BasePart") then return end
    if not hb.Parent or not hb:IsDescendantOf(workspace) then return end
    local name = hb:GetAttribute("FishName")
    if type(name) ~= "string" or #name == 0 then
        local model = hb.Parent
        name = model and (string.match(model.Name, "^(.-)_%x+$") or model.Name) or nil
    end
    -- filter wanted name(s) here
end
```

- Refresh from `CollectionService:GetTagged(TAG)` and the known container path (`Workspace.active.roamingFish.<Rarity>.<Model>.Hitbox`).
- Connect `GetInstanceAddedSignal`/`GetInstanceRemovedSignal` with `task.defer(refresh)` and add a periodic rescan (~0.75s) for streaming safety.
- Derive rarity from the parent folder (which may be a `Folder` or `Model`), excluding `Workspace` and the container folder; fall back to known rarity when needed.
- Remove tracked entries when the part leaves `Workspace`; hide drawings when disabled/out of range.

## Idempotent Lifecycle Pattern

```lua
local SCRIPT_NAME = "MyScript"
local genv = (type(getgenv) == "function" and getgenv()) or _G
local running = true
local connections = {}
local tracked = {}
local ui = nil
local api = {}

function api.Unload()
    if not running then return end
    running = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    for key in pairs(tracked) do removeEntry(key) end
    table.clear(tracked)
    if ui then pcall(function() ui:Destroy() end) ui = nil end
    if genv[SCRIPT_NAME] == api then genv[SCRIPT_NAME] = nil end
end

if type(genv[SCRIPT_NAME]) == "table" and type(genv[SCRIPT_NAME].Unload) == "function" then
    pcall(genv[SCRIPT_NAME].Unload)
end
genv[SCRIPT_NAME] = api
```

- `while running do task.wait(...) ... end` loops must check `running` after each wait so `Unload()` stops them promptly.
- Wrap `RenderStepped` callback body in `pcall` and warn once so one bad frame does not spam errors.
- Save config with `writefile` debounced by a token; clamp numbers after `JSONDecode`.

## UI Patterns

- `ScreenGui`: `ResetOnSpawn = false`, `IgnoreGuiInset = true`, `ZIndexBehavior = Sibling`, `DisplayOrder = 9999`.
- Auto-height panel: `Frame` with `AutomaticSize = Y` + `UIListLayout`; content frame also `AutomaticSize = Y` + `UIListLayout` + `UIPadding`.
- Compact sizes to fit 768p: header ~46, status ~24, section headers ~22, toggle rows ~26, slider rows ~42, button rows ~26, list padding 2. A 22-row panel lands around 700-725px tall.
- Toggle: row Frame + label + switch Frame + knob Frame + transparent `TextButton` overlay; on click flip config, refresh visuals, save.
- Slider: row + label + value + track + fill + knob + `TextButton` overlay. On `InputBegan` set `activeSlider = setFromX`; `UserInputService.InputChanged` (MouseMovement/Touch) calls it; `InputEnded` clears it. Compute from `track.AbsolutePosition.X` / `track.AbsoluteSize.X`, snap to step.
- Dragging: `dragArea.InputBegan` records input position and panel offset; `InputChanged` updates `panel.Position` via `UDim2.fromOffset`.
- Hotkey: `UserInputService.InputBegan` checking `input.KeyCode == Enum.KeyCode.RightShift` and `not gameProcessed`.
- Toast: Frame + TweenService; guard delayed hides with an incrementing token so a newer toast is not hidden by an older timer.
- Destroy the ScreenGui on unload; also clear drag/slider state.

## Testing Drawing/Overlay Changes

1. Run a tiny semantics test first if unsure about property behavior (e.g. Transparency, Text centering). Put colored squares/text at known coordinates, screenshot, then remove.
2. Run the real script; verify logs for load errors.
3. Screenshot with Roblox foreground; check box alignment, name, distance, range color, panel fit, toast.
4. Test off-screen/behind behavior with a local fake tagged part moved around the camera; confirm arrows and alert trigger; destroy it.
5. Call `getgenv().<Name>.Unload()`, verify UI and drawings are gone, then re-run to verify idempotent reload.
