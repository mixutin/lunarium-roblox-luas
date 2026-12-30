# WindUI wide window + horizontally scrollable top tabs

WindUI's default layout puts tabs in a vertical left sidebar (`Window.UIElements.SideBar` inside `SideBarContainer`) and shrinks `MainBar` by `SideBarWidth` (200 px). We transform it after `CreateWindow` without editing the WindUI mirror.

## What WindUI exposes (minified names from the mirror)

- `Window.UIElements.SideBar` — `ScrollingFrame` (vertical list, contains a child `Frame` with the tab buttons and a vertical `UIListLayout`). `Window:Tab(spec)` sets `spec.Parent = SideBar.Frame`.
- `Window.UIElements.SideBarContainer` — left column frame (~200 px) holding the `SideBar` and the search button.
- `Window.UIElements.MainBar` — content area, `Size = (1, -SideBarWidth, 1, -Topbar.Height)`, anchored bottom-right `(1,1)`, position `(1,0,1,0)`.
- `Window.UIElements.Main.Main` — the main window frame containing `SideBarContainer`, `MainBar`, `Topbar`.
- `Window:Tab(spec)` → tab object with `tab.UIElements.Main` (tab button) and `tab.Index`.
- `Window:SelectTab(index)` → `TabModule:SelectTab(index)` (still works unchanged).
- `Window:SetToggleKey(Enum.KeyCode.X)` for keybind changes.

## Layout function (run once after `CreateWindow`)

```lua
local TAB_BAR_HEIGHT = 42
local addTab

do
	local ui = Window.UIElements
	local side = ui.SideBar
	local container = ui.SideBarContainer
	local mainBar = ui.MainBar
	local mainFrame = ui.Main.Main
	local topbar = mainFrame:FindFirstChild("Topbar")
	local topH = 44
	if topbar and topbar:IsA("GuiObject") then
		topH = topbar.AbsoluteSize.Y > 0 and topbar.AbsoluteSize.Y or topH
	end

	container.Visible = false
	container.Size = UDim2.new(0, 0, 1, -topH)
	mainBar.Size = UDim2.new(1, 0, 1, -(topH + TAB_BAR_HEIGHT))
	mainBar.Position = UDim2.new(1, 0, 1, 0)

	side.Parent = mainFrame
	side.Name = "TopTabs"
	side.AnchorPoint = Vector2.new(0, 0)
	side.Position = UDim2.new(0, 0, 0, topH)
	side.Size = UDim2.new(1, -64, 0, TAB_BAR_HEIGHT) -- leave 64px for arrows
	side.BackgroundTransparency = 1
	side.BorderSizePixel = 0
	side.ScrollingDirection = Enum.ScrollingDirection.X
	side.AutomaticCanvasSize = Enum.AutomaticSize.X
	side.CanvasSize = UDim2.new(0, 0, 0, 0)
	side.CanvasPosition = Vector2.new(0, 0)
	side.ScrollBarThickness = 3
	side.ScrollBarImageColor3 = Color3.fromHex("#2563eb")
	side.ScrollBarImageTransparency = 0.2
	side.ElasticBehavior = Enum.ElasticBehavior.Never
	side.ClipsDescendants = true
	side.ZIndex = 2

	local pad = side:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.PaddingTop = UDim.new(0, 0)
		pad.PaddingBottom = UDim.new(0, 0)
	end

	local frame = side:FindFirstChild("Frame")
	if frame then
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.new(0, 0, 0, 0)
		frame.Size = UDim2.new(0, 0, 1, 0)
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = false
		local list = frame:FindFirstChildOfClass("UIListLayout")
		if list then
			list.FillDirection = Enum.FillDirection.Horizontal
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.HorizontalAlignment = Enum.HorizontalAlignment.Left
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0, 4)
		end
	end

	local function scrollTabs(delta)
		local maxScroll = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
		local nextX = math.clamp(side.CanvasPosition.X + delta, 0, maxScroll)
		side.CanvasPosition = Vector2.new(nextX, 0)
	end

	local arrows = Instance.new("Frame")
	arrows.Name = "TabScrollArrows"
	arrows.BackgroundTransparency = 1
	arrows.AnchorPoint = Vector2.new(1, 0)
	arrows.Position = UDim2.new(1, -8, 0, topH + 5)
	arrows.Size = UDim2.new(0, 52, 0, 32)
	arrows.ZIndex = 6
	arrows.Parent = mainFrame

	local arrowList = Instance.new("UIListLayout")
	arrowList.FillDirection = Enum.FillDirection.Horizontal
	arrowList.SortOrder = Enum.SortOrder.LayoutOrder
	arrowList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	arrowList.VerticalAlignment = Enum.VerticalAlignment.Center
	arrowList.Padding = UDim.new(0, 4)
	arrowList.Parent = arrows

	local function makeArrow(text, order, delta)
		local btn = Instance.new("TextButton")
		btn.Name = order == 1 and "ScrollLeft" or "ScrollRight"
		btn.LayoutOrder = order
		btn.Size = UDim2.new(0, 24, 0, 32)
		btn.BackgroundColor3 = Color3.fromHex("#142544")
		btn.BackgroundTransparency = 0.1
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromHex("#93c5fd")
		btn.TextSize = 20
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = true
		btn.ZIndex = 6
		btn.Parent = arrows
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn
		btn.Activated:Connect(function()
			scrollTabs(delta)
		end)
		return btn
	end
	makeArrow("<", 1, -190)
	makeArrow(">", 2, 190)

	addTab = function(spec)
		local tab = Window:Tab(spec)
		local btn = tab and tab.UIElements and tab.UIElements.Main
		if btn then
			local title = tostring(spec.Title or tab.Title or "")
			local width = math.clamp(58 + #title * 7.8, 86, 196)
			btn.Size = UDim2.new(0, width, 0, 0)
			btn.AutomaticSize = Enum.AutomaticSize.Y
			btn.LayoutOrder = tab.Index or 0
			btn.ZIndex = 4
			local tabFrame = btn:FindFirstChild("Frame")
			local label = tabFrame and tabFrame:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextWrapped = false
				label.TextTruncate = Enum.TextTruncate.None
			end
		end
		return tab
	end
end
```

Then create every tab with `local myTab = addTab({ Title = "Overview", Icon = "house" })`, and after all tabs are built call:

```lua
pcall(function()
	Window:SelectTab(1)
end)
```

## Pitfalls

- **Do not change tab creation to `Window:Tab` after the surgery without compacting** — WindUI still creates the button at `Size = UDim2.new(1, -7, 0, 0)` (full width) inside `SideBar.Frame`; that's why every tab must go through `addTab`.
- **Keep the `Frame` name and parent** — `Window:Tab` looks up `aw.UIElements.SideBar.Frame`. Rename the ScrollingFrame (`TopTabs`) but leave the child named `Frame`.
- **`SideBarContainer` must stay in the hierarchy** (just `Visible = false`) so WindUI internals don't error; no search button appears once hidden.
- **Arrow buttons** are parented to `Main.Main`, not inside `SideBar`, so they stay visible while tabs scroll. Leave 64 px on the right (`Size = (1, -64, 0, TAB_BAR_HEIGHT)`).
- **Scroll clamping** uses `side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X`.
- **Auto-select** with `Window:SelectTab(1)` after tab creation; otherwise `Window.CurrentTab` is `nil` and the content area starts blank.
- **Verify layout properties in live probes:** `Main.Size`, `MainBar.Size`, `TopTabs.AbsoluteWindowSize` vs `AbsoluteCanvasSize`, each tab button's AbsolutePosition/Size, `Window.CurrentTab`, `TabModule.Tabs[i].Selected`.
- **Window size** changed from `UDim2.fromOffset(620, 540)` to `UDim2.fromOffset(760, 580)` to keep content height after adding the 42 px tab bar.
