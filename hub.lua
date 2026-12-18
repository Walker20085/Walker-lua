do
	local TweenService = game:GetService("TweenService")
	local CoreGui = game:GetService("CoreGui")
	local Players = game:GetService("Players")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")
	local SoundService = game:GetService("SoundService")

	local SCRIPT_NAME = "Walker"
	local IMAGE_ID = "129000855972181"
	local IMAGE_ASSET = "rbxthumb://type=Asset&id=" .. IMAGE_ID .. "&w=420&h=420"
	local BAN_LIST_URL = "https://raw.githubusercontent.com/Walker20085/Walker-bans/4ae427e87fa31935c70fa273f61304539f6efcad/bans.txt"

	local OWNER_NAMES = {
		["jaafargjgs"] = true,
		["walker_20085"] = true,
	}

	local COLOR_ACTIVE = Color3.fromRGB(138, 43, 226)
	local COLOR_ACTIVE_DARK = Color3.fromRGB(95, 25, 165)
	local COLOR_PANEL_DARK = Color3.fromRGB(18, 16, 24)
	local COLOR_ITEM_DARK = Color3.fromRGB(26, 22, 36)
	local COLOR_STROKE = Color3.fromRGB(165, 95, 255)
	local COLOR_TEXT = Color3.fromRGB(255, 255, 255)
	local COLOR_OWNER = Color3.fromRGB(215, 165, 255)

	local LocalPlayer = Players.LocalPlayer
	local userId = tostring(LocalPlayer.UserId or "")

	local function addStroke(parentObj, color, thickness, transparency)
		local stroke = Instance.new("UIStroke")
		stroke.Color = color or COLOR_STROKE
		stroke.Thickness = thickness or 1.2
		stroke.Transparency = transparency or 0.25
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = parentObj
		return stroke
	end

	local function isOwnerPlayer(plr)
		if not plr then
			return false
		end
		local lowerName = string.lower(plr.Name or "")
		local lowerDisplay = string.lower(plr.DisplayName or "")
		return OWNER_NAMES[lowerName] == true or OWNER_NAMES[lowerDisplay] == true
	end

	local isScriptOwner = isOwnerPlayer(LocalPlayer)

	local httpReq = (syn and syn.request)
		or (http and http.request)
		or http_request
		or request
		or (getgenv and getgenv().request)

	local function fetchBanListText()
		local bodyText = nil
		if httpReq then
			pcall(function()
				local res = httpReq({
					Url = BAN_LIST_URL,
					Method = "GET"
				})
				if res and res.Body and res.Body ~= "" then
					bodyText = res.Body
				end
			end)
		end
		if not bodyText then
			pcall(function()
				local raw = game:HttpGet(BAN_LIST_URL)
				if raw and raw ~= "" then
					bodyText = raw
				end
			end)
		end
		return bodyText
	end

	local function checkGitHubBan()
		if isScriptOwner or userId == "" then
			return
		end
		pcall(function()
			local body = fetchBanListText()
			if not body or body == "" then
				return
			end
			for line in string.gmatch(body, "[^\r\n]+") do
				local cleanId = line:match("^%s*(.-)%s*$")
				if cleanId ~= "" and cleanId == userId then
					LocalPlayer:Kick("Banned from Walker")
					return
				end
			end
		end)
	end

	task.spawn(function()
		checkGitHubBan()
		while task.wait(15) do
			checkGitHubBan()
		end
	end)

	local function makeDraggable(gui)
		local dragging = false
		local dragInput, dragStart, startPos

		gui.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = gui.Position
				local conn
				conn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if conn then
							conn:Disconnect()
						end
					end
				end)
			end
		end)

		gui.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				gui.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)
	end

	local parent = (gethui and gethui())
		or (pcall(function() return CoreGui end) and CoreGui)
		or LocalPlayer:WaitForChild("PlayerGui")

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "WalkerGUI"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = parent

	local ToggleButton = Instance.new("ImageButton")
	ToggleButton.Name = "ToggleButton"
	ToggleButton.Parent = ScreenGui
	ToggleButton.BackgroundColor3 = COLOR_ACTIVE_DARK
	ToggleButton.Position = UDim2.new(0.02, 0, 0.4, 0)
	ToggleButton.Size = UDim2.new(0, 50, 0, 50)
	ToggleButton.Image = IMAGE_ASSET
	ToggleButton.Active = true
	ToggleButton.Visible = true
	makeDraggable(ToggleButton)
	Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(0, 12)
	addStroke(ToggleButton, COLOR_STROKE, 1.5, 0.15)

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Parent = ScreenGui
	MainFrame.BackgroundColor3 = Color3.fromRGB(10, 9, 14)
	MainFrame.Position = UDim2.new(0.5, -280, 0.5, -115)
	MainFrame.Size = UDim2.new(0, 560, 0, 230)
	MainFrame.Active = true
	MainFrame.ClipsDescendants = true
	MainFrame.Visible = true
	makeDraggable(MainFrame)
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)
	addStroke(MainFrame, COLOR_STROKE, 1.5, 0.2)

	local UiScale = Instance.new("UIScale", MainFrame)
	UiScale.Scale = 1

	local BackgroundGlow = Instance.new("Frame", MainFrame)
	BackgroundGlow.Size = UDim2.new(1, 0, 1, 0)
	BackgroundGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	BackgroundGlow.ZIndex = 1
	Instance.new("UICorner", BackgroundGlow).CornerRadius = UDim.new(0, 16)

	local Gradient = Instance.new("UIGradient", BackgroundGlow)
	Gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 10, 18)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(62, 18, 105)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(32, 10, 58)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 9, 14))
	})
	Gradient.Rotation = 45

	local Sidebar = Instance.new("Frame", MainFrame)
	Sidebar.Size = UDim2.new(0, 130, 1, -24)
	Sidebar.Position = UDim2.new(0, 12, 0, 12)
	Sidebar.BackgroundTransparency = 1
	Sidebar.ZIndex = 2

	local UIList = Instance.new("UIListLayout", Sidebar)
	UIList.SortOrder = Enum.SortOrder.LayoutOrder
	UIList.Padding = UDim.new(0, 4)

	local OwnerBadge = Instance.new("TextLabel", Sidebar)
	OwnerBadge.Name = "OwnerBadge"
	OwnerBadge.Size = UDim2.new(1, 0, 0, 22)
	OwnerBadge.BackgroundColor3 = Color3.fromRGB(28, 14, 45)
	OwnerBadge.Text = isScriptOwner and (SCRIPT_NAME .. " | OWNER") or (SCRIPT_NAME .. " HUB")
	OwnerBadge.TextColor3 = COLOR_OWNER
	OwnerBadge.Font = Enum.Font.GothamBold
	OwnerBadge.TextSize = 11
	OwnerBadge.LayoutOrder = 0
	OwnerBadge.ZIndex = 3
	Instance.new("UICorner", OwnerBadge).CornerRadius = UDim.new(0, 6)
	addStroke(OwnerBadge, COLOR_STROKE, 1, 0.35)

	local ContentArea = Instance.new("Frame", MainFrame)
	ContentArea.Name = "ContentArea"
	ContentArea.Size = UDim2.new(1, -166, 1, -24)
	ContentArea.Position = UDim2.new(0, 154, 0, 12)
	ContentArea.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ContentArea.BackgroundTransparency = 0
	ContentArea.ClipsDescendants = true
	ContentArea.ZIndex = 2
	Instance.new("UICorner", ContentArea).CornerRadius = UDim.new(0, 14)
	addStroke(ContentArea, COLOR_STROKE, 1.2, 0.25)

	local ContentImageBg = Instance.new("ImageLabel", ContentArea)
	ContentImageBg.Name = "ContentImageBg"
	ContentImageBg.Size = UDim2.new(1, 0, 1, 0)
	ContentImageBg.BackgroundTransparency = 1
	ContentImageBg.Image = IMAGE_ASSET
	ContentImageBg.ScaleType = Enum.ScaleType.Stretch
	ContentImageBg.ZIndex = 1

	local pages = {}
	local buttons = {}
	local tabTitles = { "سبام", "نسخ الكل (غامض)", "حمايه", "تعديل النسخ", "سكربتات" }

	for i = 1, 5 do
		local btn = Instance.new("TextButton", Sidebar)
		btn.Name = "Button_" .. i
		btn.LayoutOrder = i
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = (i == 1) and COLOR_ACTIVE or COLOR_PANEL_DARK
		btn.Text = tabTitles[i]
		btn.TextColor3 = COLOR_TEXT
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = ((i == 2 or i == 4) and 12) or 14
		btn.TextStrokeTransparency = 1
		btn.ZIndex = 3
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		addStroke(btn, COLOR_STROKE, 1, (i == 1) and 0.1 or 0.45)

		local page = Instance.new("Frame", ContentArea)
		page.Name = "Page_" .. i
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.Visible = (i == 1)
		page.ClipsDescendants = true
		page.ZIndex = 3

		pages[i] = page
		buttons[i] = btn

		btn.MouseButton1Click:Connect(function()
			for j = 1, 5 do
				pages[j].Visible = (j == i)
				buttons[j].BackgroundColor3 = (j == i) and COLOR_ACTIVE or COLOR_PANEL_DARK
			end
		end)
	end

	local excludedPlayers = {}

	local function sendRemoteArgs(args, isPublicMode)
		if isPublicMode then
			local remote1
			pcall(function()
				remote1 = ReplicatedStorage:FindFirstChild("RemoteEvents")
					and ReplicatedStorage.RemoteEvents:FindFirstChild("Gvbnpu")
			end)
			if remote1 then
				pcall(function()
					remote1:FireServer(unpack(args))
				end)
			end
		end
		pcall(function()
			local remote2 = ReplicatedStorage:FindFirstChild("HDAdminHDClient")
				and ReplicatedStorage.HDAdminHDClient:FindFirstChild("Signals")
				and ReplicatedStorage.HDAdminHDClient.Signals:FindFirstChild("RequestCommandModification")
			if remote2 then
				remote2:InvokeServer(unpack(args))
			end
		end)
	end

	local function setupPageContent(targetPage, enableRemotes, isMysteryMode)
		local posY_row1 = isMysteryMode and 0.05 or 0.08
		local posY_row2 = isMysteryMode and 0.25 or 0.32

		local MultBtn = Instance.new("TextButton", targetPage)
		MultBtn.Name = "MultBtn"
		MultBtn.Size = UDim2.new(0.28, 0, 0, 32)
		MultBtn.Position = UDim2.new(0.02, 0, posY_row1, 0)
		MultBtn.BackgroundColor3 = COLOR_PANEL_DARK
		MultBtn.Font = Enum.Font.GothamBold
		MultBtn.Text = "تدبيل النسخ"
		MultBtn.TextColor3 = COLOR_TEXT
		MultBtn.TextSize = 13
		MultBtn.TextStrokeTransparency = 1
		MultBtn.ZIndex = 4
		Instance.new("UICorner", MultBtn).CornerRadius = UDim.new(0, 8)
		addStroke(MultBtn, COLOR_STROKE, 1, 0.35)

		local is20xActive = false
		MultBtn.MouseButton1Click:Connect(function()
			is20xActive = not is20xActive
			MultBtn.BackgroundColor3 = is20xActive and COLOR_ACTIVE or COLOR_PANEL_DARK
		end)

		local SearchBox = Instance.new("TextBox", targetPage)
		SearchBox.Name = "SearchBox"
		SearchBox.Size = UDim2.new(0.42, 0, 0, 32)
		SearchBox.Position = UDim2.new(0.32, 0, posY_row1, 0)
		SearchBox.BackgroundColor3 = COLOR_PANEL_DARK
		SearchBox.Font = Enum.Font.GothamBold
		SearchBox.PlaceholderText = "اكتب النص هنا..."
		SearchBox.PlaceholderColor3 = Color3.fromRGB(185, 175, 205)
		SearchBox.Text = ""
		SearchBox.TextColor3 = COLOR_TEXT
		SearchBox.TextSize = 15
		SearchBox.TextStrokeTransparency = 1
		SearchBox.ClearTextOnFocus = false
		SearchBox.TextXAlignment = Enum.TextXAlignment.Center
		SearchBox.ZIndex = 4
		SearchBox.ClipsDescendants = true
		SearchBox.TextTruncate = Enum.TextTruncate.AtEnd
		Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 8)
		addStroke(SearchBox, COLOR_STROKE, 1, 0.35)

		local SpeedBox = Instance.new("TextBox", targetPage)
		SpeedBox.Name = "SpeedBox"
		SpeedBox.Size = UDim2.new(0.22, 0, 0, 32)
		SpeedBox.Position = UDim2.new(0.76, 0, posY_row1, 0)
		SpeedBox.BackgroundColor3 = COLOR_PANEL_DARK
		SpeedBox.Font = Enum.Font.GothamBold
		SpeedBox.PlaceholderText = "0"
		SpeedBox.PlaceholderColor3 = Color3.fromRGB(185, 175, 205)
		SpeedBox.Text = "0"
		SpeedBox.TextColor3 = COLOR_TEXT
		SpeedBox.TextSize = 15
		SpeedBox.TextStrokeTransparency = 1
		SpeedBox.ClearTextOnFocus = false
		SpeedBox.TextXAlignment = Enum.TextXAlignment.Center
		SpeedBox.ZIndex = 4
		SpeedBox.ClipsDescendants = true
		SpeedBox.TextTruncate = Enum.TextTruncate.AtEnd
		Instance.new("UICorner", SpeedBox).CornerRadius = UDim.new(0, 8)
		addStroke(SpeedBox, COLOR_STROKE, 1, 0.35)

		local CopyPublicBtn = Instance.new("TextButton", targetPage)
		CopyPublicBtn.Name = "CopyPublicBtn"
		CopyPublicBtn.Size = UDim2.new(0.46, 0, 0, 32)
		CopyPublicBtn.Position = UDim2.new(0.02, 0, posY_row2, 0)
		CopyPublicBtn.BackgroundColor3 = COLOR_ACTIVE
		CopyPublicBtn.Text = "نسخ عام"
		CopyPublicBtn.TextColor3 = COLOR_TEXT
		CopyPublicBtn.Font = Enum.Font.GothamBold
		CopyPublicBtn.TextSize = 15
		CopyPublicBtn.TextStrokeTransparency = 1
		CopyPublicBtn.ZIndex = 4
		Instance.new("UICorner", CopyPublicBtn).CornerRadius = UDim.new(0, 8)
		addStroke(CopyPublicBtn, COLOR_STROKE, 1, 0.25)

		local CopyHiddenBtn = Instance.new("TextButton", targetPage)
		CopyHiddenBtn.Name = "CopyHiddenBtn"
		CopyHiddenBtn.Size = UDim2.new(0.46, 0, 0, 32)
		CopyHiddenBtn.Position = UDim2.new(0.52, 0, posY_row2, 0)
		CopyHiddenBtn.BackgroundColor3 = COLOR_PANEL_DARK
		CopyHiddenBtn.Text = "نسخ مخفي"
		CopyHiddenBtn.TextColor3 = COLOR_TEXT
		CopyHiddenBtn.Font = Enum.Font.GothamBold
		CopyHiddenBtn.TextSize = 15
		CopyHiddenBtn.TextStrokeTransparency = 1
		CopyHiddenBtn.ZIndex = 4
		Instance.new("UICorner", CopyHiddenBtn).CornerRadius = UDim.new(0, 8)
		addStroke(CopyHiddenBtn, COLOR_STROKE, 1, 0.35)

		local isPublicMode = true
		CopyPublicBtn.MouseButton1Click:Connect(function()
			isPublicMode = true
			CopyPublicBtn.BackgroundColor3 = COLOR_ACTIVE
			CopyHiddenBtn.BackgroundColor3 = COLOR_PANEL_DARK
		end)

		CopyHiddenBtn.MouseButton1Click:Connect(function()
			isPublicMode = false
			CopyHiddenBtn.BackgroundColor3 = COLOR_ACTIVE
			CopyPublicBtn.BackgroundColor3 = COLOR_PANEL_DARK
		end)

		if isMysteryMode then
			local ExcludeBtn = Instance.new("TextButton", targetPage)
			ExcludeBtn.Name = "ExcludeBtn"
			ExcludeBtn.Size = UDim2.new(0.96, 0, 0, 32)
			ExcludeBtn.Position = UDim2.new(0.02, 0, 0.45, 0)
			ExcludeBtn.BackgroundColor3 = COLOR_ITEM_DARK
			ExcludeBtn.Text = "استبعاد شخص من النسخ"
			ExcludeBtn.TextColor3 = COLOR_TEXT
			ExcludeBtn.Font = Enum.Font.GothamBold
			ExcludeBtn.TextSize = 15
			ExcludeBtn.TextStrokeTransparency = 1
			ExcludeBtn.ZIndex = 4
			Instance.new("UICorner", ExcludeBtn).CornerRadius = UDim.new(0, 8)
			addStroke(ExcludeBtn, COLOR_STROKE, 1, 0.35)

			local ExcludeFrame = Instance.new("Frame", targetPage)
			ExcludeFrame.Name = "ExcludeFrame"
			ExcludeFrame.Size = UDim2.new(1, 0, 1, 0)
			ExcludeFrame.Position = UDim2.new(0, 0, 0, 0)
			ExcludeFrame.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
			ExcludeFrame.BackgroundTransparency = 0
			ExcludeFrame.Visible = false
			ExcludeFrame.ZIndex = 50
			Instance.new("UICorner", ExcludeFrame).CornerRadius = UDim.new(0, 14)
			addStroke(ExcludeFrame, COLOR_STROKE, 1.2, 0.25)

			local ExcludeSearch = Instance.new("TextBox", ExcludeFrame)
			ExcludeSearch.Name = "ExcludeSearch"
			ExcludeSearch.Size = UDim2.new(0.72, 0, 0, 30)
			ExcludeSearch.Position = UDim2.new(0.03, 0, 0.05, 0)
			ExcludeSearch.BackgroundColor3 = COLOR_ITEM_DARK
			ExcludeSearch.Font = Enum.Font.GothamBold
			ExcludeSearch.PlaceholderText = "اكتب بداية الاسم للاستبعاد..."
			ExcludeSearch.PlaceholderColor3 = Color3.fromRGB(165, 155, 185)
			ExcludeSearch.Text = ""
			ExcludeSearch.TextColor3 = COLOR_TEXT
			ExcludeSearch.TextSize = 14
			ExcludeSearch.TextXAlignment = Enum.TextXAlignment.Center
			ExcludeSearch.ZIndex = 51
			ExcludeSearch.ClipsDescendants = true
			ExcludeSearch.TextTruncate = Enum.TextTruncate.AtEnd
			Instance.new("UICorner", ExcludeSearch).CornerRadius = UDim.new(0, 8)
			addStroke(ExcludeSearch, COLOR_STROKE, 1, 0.35)

			local CloseExcludeBtn = Instance.new("TextButton", ExcludeFrame)
			CloseExcludeBtn.Name = "CloseExcludeBtn"
			CloseExcludeBtn.Size = UDim2.new(0.2, 0, 0, 30)
			CloseExcludeBtn.Position = UDim2.new(0.77, 0, 0.05, 0)
			CloseExcludeBtn.BackgroundColor3 = COLOR_ACTIVE
			CloseExcludeBtn.Font = Enum.Font.GothamBold
			CloseExcludeBtn.Text = "رجوع"
			CloseExcludeBtn.TextColor3 = COLOR_TEXT
			CloseExcludeBtn.TextSize = 14
			CloseExcludeBtn.ZIndex = 51
			Instance.new("UICorner", CloseExcludeBtn).CornerRadius = UDim.new(0, 8)

			local ScrollList = Instance.new("ScrollingFrame", ExcludeFrame)
			ScrollList.Name = "ScrollList"
			ScrollList.Size = UDim2.new(0.94, 0, 0.78, 0)
			ScrollList.Position = UDim2.new(0.03, 0, 0.18, 0)
			ScrollList.BackgroundTransparency = 1
			ScrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
			ScrollList.ScrollBarThickness = 4
			ScrollList.ScrollBarImageColor3 = COLOR_ACTIVE
			ScrollList.ZIndex = 51

			local ScrollLayout = Instance.new("UIListLayout", ScrollList)
			ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
			ScrollLayout.Padding = UDim.new(0, 4)

			local function refreshPlayerList(autoScroll)
				for _, child in ipairs(ScrollList:GetChildren()) do
					if child:IsA("TextButton") or child:IsA("TextLabel") then
						child:Destroy()
					end
				end

				local query = ExcludeSearch.Text:lower():gsub("%s+", "")
				local count = 0

				if query ~= "" then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer then
							local pName = plr.Name
							if string.sub(pName:lower(), 1, #query) == query then
								count = count + 1
								local isExcluded = excludedPlayers[pName] == true
								local pBtn = Instance.new("TextButton", ScrollList)
								pBtn.Size = UDim2.new(1, -6, 0, 28)
								pBtn.BackgroundColor3 = isExcluded and COLOR_ACTIVE_DARK or COLOR_ITEM_DARK
								pBtn.Font = Enum.Font.GothamBold
								pBtn.Text = pName .. (isExcluded and " [مستبعد]" or " [إضافة للاستبعاد]")
								pBtn.TextColor3 = COLOR_TEXT
								pBtn.TextSize = 14
								pBtn.ZIndex = 52
								pBtn.ClipsDescendants = true
								pBtn.TextTruncate = Enum.TextTruncate.AtEnd
								Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)
								addStroke(pBtn, COLOR_STROKE, 1, 0.4)

								pBtn.MouseButton1Click:Connect(function()
									excludedPlayers[pName] = not excludedPlayers[pName]
									ExcludeSearch.Text = ""
									refreshPlayerList(true)
								end)
							end
						end
					end
				end

				local hasExcluded = false
				for _, isEx in pairs(excludedPlayers) do
					if isEx then
						hasExcluded = true
						break
					end
				end

				if hasExcluded then
					count = count + 1
					local lbl = Instance.new("TextLabel", ScrollList)
					lbl.Size = UDim2.new(1, -6, 0, 24)
					lbl.BackgroundTransparency = 1
					lbl.Text = "--- قائمة المستبعدين حالياً ---"
					lbl.TextColor3 = COLOR_OWNER
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 14
					lbl.ZIndex = 52

					for pName, isExcluded in pairs(excludedPlayers) do
						if isExcluded then
							count = count + 1
							local pBtn = Instance.new("TextButton", ScrollList)
							pBtn.Size = UDim2.new(1, -6, 0, 28)
							pBtn.BackgroundColor3 = Color3.fromRGB(75, 20, 125)
							pBtn.Font = Enum.Font.GothamBold
							pBtn.Text = pName .. " (إزالة من الاستبعاد)"
							pBtn.TextColor3 = COLOR_TEXT
							pBtn.TextSize = 14
							pBtn.ZIndex = 52
							pBtn.ClipsDescendants = true
							pBtn.TextTruncate = Enum.TextTruncate.AtEnd
							Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)
							addStroke(pBtn, COLOR_STROKE, 1, 0.35)

							pBtn.MouseButton1Click:Connect(function()
								excludedPlayers[pName] = nil
								refreshPlayerList(false)
							end)
						end
					end
				end

				ScrollList.CanvasSize = UDim2.new(0, 0, 0, count * 32)
				if autoScroll then
					task.defer(function()
						ScrollList.CanvasPosition = Vector2.new(0, ScrollList.AbsoluteCanvasSize.Y)
					end)
				end
			end

			ExcludeSearch:GetPropertyChangedSignal("Text"):Connect(function()
				refreshPlayerList(false)
			end)
			ExcludeBtn.MouseButton1Click:Connect(function()
				ExcludeSearch.Text = ""
				refreshPlayerList(false)
				ExcludeFrame.Visible = true
			end)
			CloseExcludeBtn.MouseButton1Click:Connect(function()
				ExcludeFrame.Visible = false
			end)
		end

		local ToggleStateBtn = Instance.new("TextButton", targetPage)
		ToggleStateBtn.Name = "ToggleStateBtn"
		ToggleStateBtn.Size = UDim2.new(0.96, 0, 0, 34)
		ToggleStateBtn.Position = UDim2.new(0.02, 0, isMysteryMode and 0.65 or 0.58, 0)
		ToggleStateBtn.BackgroundColor3 = COLOR_PANEL_DARK
		ToggleStateBtn.Text = "تشغيل"
		ToggleStateBtn.TextColor3 = COLOR_TEXT
		ToggleStateBtn.Font = Enum.Font.GothamBold
		ToggleStateBtn.TextSize = 16
		ToggleStateBtn.TextStrokeTransparency = 1
		ToggleStateBtn.ZIndex = 4
		Instance.new("UICorner", ToggleStateBtn).CornerRadius = UDim.new(0, 8)
		addStroke(ToggleStateBtn, COLOR_STROKE, 1, 0.3)

		local isRunning = false
		local loopToken = 0

		ToggleStateBtn.MouseButton1Click:Connect(function()
			isRunning = not isRunning
			loopToken += 1
			local currentToken = loopToken

			if isRunning then
				ToggleStateBtn.Text = "ايقاف"
				ToggleStateBtn.BackgroundColor3 = COLOR_ACTIVE

				if enableRemotes then
					task.spawn(function()
						while isRunning and loopToken == currentToken do
							local speedDelay = math.max(tonumber(SpeedBox.Text) or 0, 0)

							if isMysteryMode then
								local currentPlayers = {}
								for _, p in ipairs(Players:GetPlayers()) do
									if p ~= LocalPlayer and not excludedPlayers[p.Name] and not isOwnerPlayer(p) then
										table.insert(currentPlayers, p.Name)
									end
								end

								if #currentPlayers > 0 then
									for i = #currentPlayers, 2, -1 do
										local j = math.random(i)
										currentPlayers[i], currentPlayers[j] = currentPlayers[j], currentPlayers[i]
									end

									local chunkSize = 3
									for i = 1, #currentPlayers, chunkSize do
										if not isRunning or loopToken ~= currentToken then
											break
										end
										local chunk = {}
										for j = i, math.min(i + chunkSize - 1, #currentPlayers) do
											table.insert(chunk, currentPlayers[j])
										end
										local namesGroup = table.concat(chunk, ",")
										local formattedInput = string.gsub(SearchBox.Text, "(%S+)", "%1 " .. namesGroup)
										if is20xActive then
											formattedInput = string.rep(formattedInput, 3)
										end
										sendRemoteArgs({ formattedInput }, isPublicMode)
										task.wait(speedDelay)
									end
								else
									task.wait(0.5)
								end
							else
								local textInput = SearchBox.Text
								if is20xActive then
									textInput = string.rep(textInput, 3)
								end
								sendRemoteArgs({ textInput }, isPublicMode)
								task.wait(speedDelay)
							end
						end
					end)
				end
			else
				ToggleStateBtn.Text = "تشغيل"
				ToggleStateBtn.BackgroundColor3 = COLOR_PANEL_DARK
			end
		end)
	end

	setupPageContent(pages[1], true, false)
	setupPageContent(pages[2], true, true)

	local p3 = pages[3]
	local P3_Scroll = Instance.new("ScrollingFrame", p3)
	P3_Scroll.Name = "P3_Scroll"
	P3_Scroll.Size = UDim2.new(1, 0, 1, 0)
	P3_Scroll.BackgroundTransparency = 1
	P3_Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	P3_Scroll.ScrollBarThickness = 3
	P3_Scroll.ScrollBarImageColor3 = COLOR_ACTIVE
	P3_Scroll.ZIndex = 4

	local P3_Padding = Instance.new("UIPadding", P3_Scroll)
	P3_Padding.PaddingTop = UDim.new(0, 8)
	P3_Padding.PaddingBottom = UDim.new(0, 8)

	local P3_Layout = Instance.new("UIListLayout", P3_Scroll)
	P3_Layout.SortOrder = Enum.SortOrder.LayoutOrder
	P3_Layout.Padding = UDim.new(0, 6)
	P3_Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	P3_Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		P3_Scroll.CanvasSize = UDim2.new(0, 0, 0, P3_Layout.AbsoluteContentSize.Y + 16)
	end)

	local ClickSound = Instance.new("Sound")
	ClickSound.SoundId = "rbxassetid://129273414525214"
	ClickSound.Volume = 0
	ClickSound.Parent = SoundService

	local function ActivateProtection()
		pcall(function()
			local h = ReplicatedStorage:FindFirstChild("HDAdminHDClient")
				or game:GetService("JointsService"):FindFirstChild("HDAdminHDClient")
			if h and h:FindFirstChild("Assets") and h.Assets:FindFirstChild("NightVision") then
				h.Assets.NightVision:Destroy()
			end
			local g = LocalPlayer.PlayerGui:FindFirstChild("HDAdminInterface")
				or LocalPlayer.PlayerGui:FindFirstChild("HDAdminGui")
			if g then
				g:Destroy()
			end
		end)
	end

	local ProtectCopyBtn = Instance.new("TextButton", P3_Scroll)
	ProtectCopyBtn.Name = "ProtectCopyBtn"
	ProtectCopyBtn.Size = UDim2.new(0.96, 0, 0, 34)
	ProtectCopyBtn.BackgroundColor3 = COLOR_PANEL_DARK
	ProtectCopyBtn.Font = Enum.Font.GothamBold
	ProtectCopyBtn.Text = "حماية نسخ (معطل)"
	ProtectCopyBtn.TextColor3 = COLOR_TEXT
	ProtectCopyBtn.TextSize = 15
	ProtectCopyBtn.TextStrokeTransparency = 1
	ProtectCopyBtn.LayoutOrder = 1
	ProtectCopyBtn.ZIndex = 4
	Instance.new("UICorner", ProtectCopyBtn).CornerRadius = UDim.new(0, 8)
	addStroke(ProtectCopyBtn, COLOR_STROKE, 1, 0.35)

	local isBlocking = false
	local hookedFunctions = {}

	local function hookWarpFunctions()
		if not getgc then
			return
		end
		for _, v in pairs(getgc(true)) do
			if typeof(v) == "table" then
				for key, fn in pairs(v) do
					if typeof(key) == "string" and (key:lower() == "warp" or key:lower() == "warpspeed") then
						if (typeof(fn) == "function" or typeof(fn) == "table") and not hookedFunctions[fn] then
							local oldFn = fn
							hookedFunctions[oldFn] = true
							local newFn = function(...)
								if isBlocking then
									return
								end
								if typeof(oldFn) == "function" then
									return oldFn(...)
								end
							end
							hookedFunctions[newFn] = true
							v[key] = newFn
						end
					end
				end
			end
		end
	end

	task.spawn(function()
		task.wait(1)
		hookWarpFunctions()
	end)

	Workspace.DescendantAdded:Connect(function(obj)
		if isBlocking and obj:IsA("Explosion") then
			obj.Visible = false
		end
	end)

	ProtectCopyBtn.MouseButton1Click:Connect(function()
		ClickSound:Play()
		isBlocking = not isBlocking
		if isBlocking then
			ActivateProtection()
			ProtectCopyBtn.Text = "حماية نسخ (شغال)"
			ProtectCopyBtn.BackgroundColor3 = COLOR_ACTIVE
		else
			ProtectCopyBtn.Text = "حماية نسخ (معطل)"
			ProtectCopyBtn.BackgroundColor3 = COLOR_PANEL_DARK
		end
	end)

	local AntiDanceBtn = Instance.new("TextButton", P3_Scroll)
	AntiDanceBtn.Name = "AntiDanceBtn"
	AntiDanceBtn.Size = UDim2.new(0.96, 0, 0, 34)
	AntiDanceBtn.BackgroundColor3 = COLOR_PANEL_DARK
	AntiDanceBtn.Font = Enum.Font.GothamBold
	AntiDanceBtn.Text = "مضاد رقص (معطل)"
	AntiDanceBtn.TextColor3 = COLOR_TEXT
	AntiDanceBtn.TextSize = 15
	AntiDanceBtn.TextStrokeTransparency = 1
	AntiDanceBtn.LayoutOrder = 2
	AntiDanceBtn.ZIndex = 4
	Instance.new("UICorner", AntiDanceBtn).CornerRadius = UDim.new(0, 8)
	addStroke(AntiDanceBtn, COLOR_STROKE, 1, 0.35)

	local isAntiDanceActive = false
	local animConnection = nil

	local function isBasicMovement(track)
		local name = track.Name:lower()
		return name:find("idle")
			or name:find("walk")
			or name:find("run")
			or name:find("jump")
			or name:find("fall")
			or name:find("climb")
			or name:find("swim")
			or name:find("pose")
			or name:find("tool")
			or false
	end

	local function stopEmotes(animator)
		if not animator then
			return
		end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			if not isBasicMovement(track) then
				track:Stop(0)
			end
		end
	end

	local function hookDanceCharacter(char)
		if not char then
			return
		end
		local humanoid = char:WaitForChild("Humanoid", 5)
		if not humanoid then
			return
		end
		local animator = humanoid:WaitForChild("Animator", 5) or humanoid
		if animConnection then
			animConnection:Disconnect()
			animConnection = nil
		end
		animConnection = animator.AnimationPlayed:Connect(function(track)
			if isAntiDanceActive and not isBasicMovement(track) then
				track:Stop(0)
			end
		end)
		if isAntiDanceActive then
			stopEmotes(animator)
		end
	end

	if LocalPlayer.Character then
		hookDanceCharacter(LocalPlayer.Character)
	end
	LocalPlayer.CharacterAdded:Connect(function(char)
		hookDanceCharacter(char)
	end)

	AntiDanceBtn.MouseButton1Click:Connect(function()
		isAntiDanceActive = not isAntiDanceActive
		if isAntiDanceActive then
			AntiDanceBtn.Text = "مضاد رقص (شغال)"
			AntiDanceBtn.BackgroundColor3 = COLOR_ACTIVE
			if LocalPlayer.Character then
				hookDanceCharacter(LocalPlayer.Character)
			end
		else
			AntiDanceBtn.Text = "مضاد رقص (معطل)"
			AntiDanceBtn.BackgroundColor3 = COLOR_PANEL_DARK
		end
	end)

	local ProtectInfoLabel = Instance.new("TextLabel", P3_Scroll)
	ProtectInfoLabel.Name = "ProtectInfoLabel"
	ProtectInfoLabel.Size = UDim2.new(0.96, 0, 0, 38)
	ProtectInfoLabel.BackgroundTransparency = 1
	ProtectInfoLabel.Font = Enum.Font.GothamBold
	ProtectInfoLabel.Text = "حمايه نسخ 2 : حماية نسخ من ice jc kill title\nبيخترب اذا نسخت و فعلته"
	ProtectInfoLabel.TextColor3 = COLOR_TEXT
	ProtectInfoLabel.TextSize = 12
	ProtectInfoLabel.LayoutOrder = 3
	ProtectInfoLabel.ZIndex = 4

	local ProtectCopy2Btn = Instance.new("TextButton", P3_Scroll)
	ProtectCopy2Btn.Name = "ProtectCopy2Btn"
	ProtectCopy2Btn.Size = UDim2.new(0.96, 0, 0, 34)
	ProtectCopy2Btn.BackgroundColor3 = COLOR_PANEL_DARK
	ProtectCopy2Btn.Font = Enum.Font.GothamBold
	ProtectCopy2Btn.Text = "حماية نسخ 2 (معطل)"
	ProtectCopy2Btn.TextColor3 = COLOR_TEXT
	ProtectCopy2Btn.TextSize = 15
	ProtectCopy2Btn.TextStrokeTransparency = 1
	ProtectCopy2Btn.LayoutOrder = 4
	ProtectCopy2Btn.ZIndex = 4
	Instance.new("UICorner", ProtectCopy2Btn).CornerRadius = UDim.new(0, 8)
	addStroke(ProtectCopy2Btn, COLOR_STROKE, 1, 0.35)

	local P3_SearchBox = Instance.new("TextBox", P3_Scroll)
	P3_SearchBox.Name = "P3_SearchBox"
	P3_SearchBox.Size = UDim2.new(0.96, 0, 0, 32)
	P3_SearchBox.BackgroundColor3 = COLOR_ITEM_DARK
	P3_SearchBox.Font = Enum.Font.GothamBold
	P3_SearchBox.PlaceholderText = "اسم اللاعب..."
	P3_SearchBox.PlaceholderColor3 = Color3.fromRGB(165, 155, 185)
	P3_SearchBox.Text = ""
	P3_SearchBox.TextColor3 = COLOR_TEXT
	P3_SearchBox.TextSize = 13
	P3_SearchBox.ClearTextOnFocus = false
	P3_SearchBox.TextXAlignment = Enum.TextXAlignment.Center
	P3_SearchBox.LayoutOrder = 5
	P3_SearchBox.ZIndex = 4
	Instance.new("UICorner", P3_SearchBox).CornerRadius = UDim.new(0, 6)
	addStroke(P3_SearchBox, COLOR_STROKE, 1, 0.35)

	local requestRemote
	pcall(function()
		requestRemote = ReplicatedStorage:WaitForChild("HDAdminHDClient", 5)
			:WaitForChild("Signals", 5)
			:WaitForChild("RequestCommandModification", 5)
	end)

	local function fireCmd(cmd)
		if requestRemote then
			pcall(function()
				requestRemote:InvokeServer(cmd)
			end)
		end
	end

	local isAutoEnabled = false
	local autoConnections = {}
	local autoTargetPlayerName = ""

	local function getTargetPlayer(inputText)
		if not inputText or #inputText < 2 then
			return nil
		end
		local lowerInput = inputText:lower()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr.Name:lower():sub(1, #lowerInput) == lowerInput
				or plr.DisplayName:lower():sub(1, #lowerInput) == lowerInput then
				return plr
			end
		end
		return nil
	end

	local function getActiveTargetName()
		if autoTargetPlayerName ~= "" then
			return autoTargetPlayerName
		end
		return LocalPlayer.Name
	end

	local lastCmdTimes = {}
	local function fireCmdThrottled(key, cmd, cooldown)
		local now = tick()
		if not lastCmdTimes[key] or (now - lastCmdTimes[key]) >= (cooldown or 0.3) then
			lastCmdTimes[key] = now
			fireCmd(cmd)
		end
	end

	local function stopAuto()
		for _, conn in ipairs(autoConnections) do
			conn:Disconnect()
		end
		autoConnections = {}
	end

	local function startAuto()
		stopAuto()
		lastCmdTimes = {}
		local activeName = getActiveTargetName()
		local targetPlr = Players:FindFirstChild(activeName) or LocalPlayer

		if targetPlr then
			local function connectChar(char)
				if not char then
					return
				end
				local hum = char:WaitForChild("Humanoid", 5) or char:FindFirstChildOfClass("Humanoid")
				if hum then
					table.insert(autoConnections, hum.Died:Connect(function()
						if not isAutoEnabled then
							return
						end
						fireCmd("!re " .. getActiveTargetName())
					end))
				end
			end

			if targetPlr.Character then
				connectChar(targetPlr.Character)
			end
			table.insert(autoConnections, targetPlr.CharacterAdded:Connect(connectChar))
		end

		table.insert(autoConnections, RunService.Heartbeat:Connect(function()
			if not isAutoEnabled then
				return
			end
			local currentActive = getActiveTargetName()
			local lowerActive = currentActive:lower()

			for _, child in ipairs(Workspace:GetChildren()) do
				local cName = child.Name
				local cLower = cName:lower()
				if cName == (currentActive .. "'s JailCell") or (cLower:find(lowerActive) and cLower:find("jail")) then
					fireCmdThrottled("jail_" .. currentActive, "!unjc " .. currentActive, 0.4)
				elseif cName == (currentActive .. "'s FreezeBlock") or (cLower:find(lowerActive) and cLower:find("freeze")) then
					fireCmdThrottled("freeze_" .. currentActive, "!unice " .. currentActive, 0.4)
				end
			end

			local currPlr = Players:FindFirstChild(currentActive)
			if currPlr and currPlr.Character then
				local head = currPlr.Character:FindFirstChild("Head")
				if head and head:FindFirstChild("HDAdminTitle") then
					fireCmdThrottled("title_" .. currentActive, "!untitle " .. currentActive, 0.4)
				end
			end
		end))
	end

	P3_SearchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			local txt = P3_SearchBox.Text
			if #txt >= 2 then
				local matchedPlr = getTargetPlayer(txt)
				if matchedPlr then
					P3_SearchBox.Text = matchedPlr.Name
					autoTargetPlayerName = matchedPlr.Name
					if isAutoEnabled then
						startAuto()
					end
				end
			end
		end
		if P3_SearchBox.Text == "" then
			autoTargetPlayerName = ""
			if isAutoEnabled then
				startAuto()
			end
		end
	end)

	ProtectCopy2Btn.MouseButton1Click:Connect(function()
		isAutoEnabled = not isAutoEnabled
		if isAutoEnabled then
			ProtectCopy2Btn.Text = "حماية نسخ 2 (شغال)"
			ProtectCopy2Btn.BackgroundColor3 = COLOR_ACTIVE
			startAuto()
		else
			ProtectCopy2Btn.Text = "حماية نسخ 2 (معطل)"
			ProtectCopy2Btn.BackgroundColor3 = COLOR_PANEL_DARK
			stopAuto()
		end
	end)

	local p4 = pages[4]
	local saveFileName = "WalkerCopyTemplates.json"
	local copyTemplates = {
		[1] = { ";logs", ";clogs", ";res" },
		[2] = { ";logs", ";clogs", ";res" },
		[3] = { ";logs", ";clogs", ";res" }
	}

	local function saveData()
		if writefile then
			pcall(function()
				writefile(saveFileName, HttpService:JSONEncode(copyTemplates))
			end)
		end
	end

	local function loadData()
		if isfile and readfile then
			pcall(function()
				if isfile(saveFileName) then
					local data = HttpService:JSONDecode(readfile(saveFileName))
					if typeof(data) == "table" then
						copyTemplates[1] = data[1] or data["1"] or copyTemplates[1]
						copyTemplates[2] = data[2] or data["2"] or copyTemplates[2]
						copyTemplates[3] = data[3] or data["3"] or copyTemplates[3]
					end
				end
			end)
		end
	end
	loadData()

	local selectedSlot = 1
	local P4_SearchBox = Instance.new("TextBox", p4)
	P4_SearchBox.Name = "P4_SearchBox"
	P4_SearchBox.Size = UDim2.new(0.68, 0, 0, 32)
	P4_SearchBox.Position = UDim2.new(0.02, 0, 0.05, 0)
	P4_SearchBox.BackgroundColor3 = COLOR_PANEL_DARK
	P4_SearchBox.Font = Enum.Font.GothamBold
	P4_SearchBox.PlaceholderText = "اكتب اسم الشخص"
	P4_SearchBox.PlaceholderColor3 = Color3.fromRGB(185, 175, 205)
	P4_SearchBox.Text = ""
	P4_SearchBox.TextColor3 = COLOR_TEXT
	P4_SearchBox.TextSize = 15
	P4_SearchBox.ClearTextOnFocus = false
	P4_SearchBox.TextXAlignment = Enum.TextXAlignment.Center
	P4_SearchBox.ZIndex = 4
	P4_SearchBox.ClipsDescendants = true
	P4_SearchBox.TextTruncate = Enum.TextTruncate.AtEnd
	Instance.new("UICorner", P4_SearchBox).CornerRadius = UDim.new(0, 8)
	addStroke(P4_SearchBox, COLOR_STROKE, 1, 0.35)

	local P4_SideBtn = Instance.new("TextButton", p4)
	P4_SideBtn.Name = "P4_SideBtn"
	P4_SideBtn.Size = UDim2.new(0.26, 0, 0, 32)
	P4_SideBtn.Position = UDim2.new(0.72, 0, 0.05, 0)
	P4_SideBtn.BackgroundColor3 = COLOR_ACTIVE
	P4_SideBtn.Font = Enum.Font.GothamBold
	P4_SideBtn.Text = "نسخ"
	P4_SideBtn.TextColor3 = COLOR_TEXT
	P4_SideBtn.TextSize = 15
	P4_SideBtn.TextStrokeTransparency = 1
	P4_SideBtn.ZIndex = 4
	Instance.new("UICorner", P4_SideBtn).CornerRadius = UDim.new(0, 8)
	addStroke(P4_SideBtn, COLOR_STROKE, 1, 0.25)

	local slotBtns = {}
	for c = 1, 3 do
		local copyBtn = Instance.new("TextButton", p4)
		copyBtn.Name = "P4_CopyBtn_" .. c
		copyBtn.Size = UDim2.new(0.3, 0, 0, 32)
		copyBtn.Position = UDim2.new(0.02 + ((c - 1) * 0.33), 0, 0.25, 0)
		copyBtn.BackgroundColor3 = (c == 1) and COLOR_ACTIVE or COLOR_PANEL_DARK
		copyBtn.Font = Enum.Font.GothamBold
		copyBtn.Text = "نسخ " .. c
		copyBtn.TextColor3 = COLOR_TEXT
		copyBtn.TextSize = 14
		copyBtn.TextStrokeTransparency = 1
		copyBtn.ZIndex = 4
		Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 8)
		addStroke(copyBtn, COLOR_STROKE, 1, (c == 1) and 0.25 or 0.35)
		slotBtns[c] = copyBtn

		copyBtn.MouseButton1Click:Connect(function()
			selectedSlot = c
			for idx = 1, 3 do
				slotBtns[idx].BackgroundColor3 = (idx == c) and COLOR_ACTIVE or COLOR_PANEL_DARK
			end
		end)
	end

	P4_SideBtn.MouseButton1Click:Connect(function()
		local searchText = P4_SearchBox.Text
		local currentList = copyTemplates[selectedSlot]
		if #currentList == 0 then
			return
		end
		local results = {}
		for _, tmpl in ipairs(currentList) do
			local formatted
			if string.find(tmpl, "@", 1, true) then
				formatted = string.gsub(tmpl, "@", searchText)
			else
				formatted = (searchText ~= "") and (tmpl .. " " .. searchText) or tmpl
			end
			table.insert(results, formatted)
		end
		local finalResult = table.concat(results, " ") .. " "
		local setClip = setclipboard or toclipboard or (syn and syn.write_clipboard)
		if setClip then
			setClip(finalResult)
		end
	end)

	local P4_OpenSubBtn = Instance.new("TextButton", p4)
	P4_OpenSubBtn.Name = "P4_OpenSubBtn"
	P4_OpenSubBtn.Size = UDim2.new(0.96, 0, 0, 34)
	P4_OpenSubBtn.Position = UDim2.new(0.02, 0, 0.45, 0)
	P4_OpenSubBtn.BackgroundColor3 = COLOR_PANEL_DARK
	P4_OpenSubBtn.Font = Enum.Font.GothamBold
	P4_OpenSubBtn.Text = "تعديل النسخ"
	P4_OpenSubBtn.TextColor3 = COLOR_TEXT
	P4_OpenSubBtn.TextSize = 16
	P4_OpenSubBtn.TextStrokeTransparency = 1
	P4_OpenSubBtn.ZIndex = 4
	Instance.new("UICorner", P4_OpenSubBtn).CornerRadius = UDim.new(0, 8)
	addStroke(P4_OpenSubBtn, COLOR_STROKE, 1, 0.35)

	local P4_InfoLabel = Instance.new("TextLabel", p4)
	P4_InfoLabel.Name = "P4_InfoLabel"
	P4_InfoLabel.Size = UDim2.new(0.96, 0, 0, 48)
	P4_InfoLabel.Position = UDim2.new(0.02, 0, 0.6, 0)
	P4_InfoLabel.BackgroundTransparency = 1
	P4_InfoLabel.Font = Enum.Font.GothamBold
	P4_InfoLabel.Text = "اذا تبي تستخدم title ف اكتب title @ و الكلام"
	P4_InfoLabel.TextColor3 = COLOR_TEXT
	P4_InfoLabel.TextSize = 12
	P4_InfoLabel.TextWrapped = true
	P4_InfoLabel.ZIndex = 4

	local P4_SubFrame = Instance.new("Frame", p4)
	P4_SubFrame.Name = "P4_SubFrame"
	P4_SubFrame.Size = UDim2.new(1, 0, 1, 0)
	P4_SubFrame.Position = UDim2.new(0, 0, 0, 0)
	P4_SubFrame.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
	P4_SubFrame.BackgroundTransparency = 0
	P4_SubFrame.Visible = false
	P4_SubFrame.ClipsDescendants = true
	P4_SubFrame.ZIndex = 20
	Instance.new("UICorner", P4_SubFrame).CornerRadius = UDim.new(0, 14)
	addStroke(P4_SubFrame, COLOR_STROKE, 1.2, 0.25)

	local subBtns = {}
	local subViews = {}

	for k = 1, 3 do
		local sBtn = Instance.new("TextButton", P4_SubFrame)
		sBtn.Name = "SubBtn" .. k
		sBtn.Size = UDim2.new(0.3, 0, 0, 26)
		sBtn.Position = UDim2.new(0.02 + ((k - 1) * 0.33), 0, 0.04, 0)
		sBtn.BackgroundColor3 = (k == 1) and COLOR_ACTIVE or COLOR_ITEM_DARK
		sBtn.Font = Enum.Font.GothamBold
		sBtn.Text = "نسخ " .. k
		sBtn.TextColor3 = COLOR_TEXT
		sBtn.TextSize = 14
		sBtn.ZIndex = 21
		Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 6)
		addStroke(sBtn, COLOR_STROKE, 1, 0.35)
		subBtns[k] = sBtn

		local view = Instance.new("Frame", P4_SubFrame)
		view.Name = "SubView" .. k
		view.Size = UDim2.new(0.96, 0, 0.65, 0)
		view.Position = UDim2.new(0.02, 0, 0.18, 0)
		view.BackgroundColor3 = COLOR_PANEL_DARK
		view.Visible = (k == 1)
		view.ClipsDescendants = true
		view.ZIndex = 21
		Instance.new("UICorner", view).CornerRadius = UDim.new(0, 8)
		addStroke(view, COLOR_STROKE, 1, 0.35)
		subViews[k] = view

		local SubInput = Instance.new("TextBox", view)
		SubInput.Name = "SubInput"
		SubInput.Size = UDim2.new(0.68, 0, 0, 28)
		SubInput.Position = UDim2.new(0.02, 0, 0, 8)
		SubInput.BackgroundColor3 = COLOR_ITEM_DARK
		SubInput.Font = Enum.Font.GothamBold
		SubInput.PlaceholderText = "اكتب نسخك منفرد ;logs"
		SubInput.PlaceholderColor3 = Color3.fromRGB(165, 155, 185)
		SubInput.Text = ""
		SubInput.TextColor3 = COLOR_TEXT
		SubInput.TextSize = 14
		SubInput.ClearTextOnFocus = false
		SubInput.TextXAlignment = Enum.TextXAlignment.Center
		SubInput.ZIndex = 22
		SubInput.ClipsDescendants = true
		SubInput.TextTruncate = Enum.TextTruncate.AtEnd
		Instance.new("UICorner", SubInput).CornerRadius = UDim.new(0, 6)
		addStroke(SubInput, COLOR_STROKE, 1, 0.35)

		local AddBtn = Instance.new("TextButton", view)
		AddBtn.Name = "AddBtn"
		AddBtn.Size = UDim2.new(0.26, 0, 0, 28)
		AddBtn.Position = UDim2.new(0.72, 0, 0, 8)
		AddBtn.BackgroundColor3 = COLOR_ACTIVE
		AddBtn.Font = Enum.Font.GothamBold
		AddBtn.Text = "إضافة"
		AddBtn.TextColor3 = COLOR_TEXT
		AddBtn.TextSize = 14
		AddBtn.ZIndex = 22
		Instance.new("UICorner", AddBtn).CornerRadius = UDim.new(0, 6)

		local ItemScroll = Instance.new("ScrollingFrame", view)
		ItemScroll.Name = "ItemScroll"
		ItemScroll.Size = UDim2.new(0.96, 0, 1, -48)
		ItemScroll.Position = UDim2.new(0.02, 0, 0, 44)
		ItemScroll.BackgroundTransparency = 1
		ItemScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		ItemScroll.ScrollBarThickness = 3
		ItemScroll.ScrollBarImageColor3 = COLOR_ACTIVE
		ItemScroll.ZIndex = 22

		local ScrollPadding = Instance.new("UIPadding", ItemScroll)
		ScrollPadding.PaddingTop = UDim.new(0, 4)

		local ItemLayout = Instance.new("UIListLayout", ItemScroll)
		ItemLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ItemLayout.Padding = UDim.new(0, 4)
		ItemLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			ItemScroll.CanvasSize = UDim2.new(0, 0, 0, ItemLayout.AbsoluteContentSize.Y + 8)
		end)

		local function createItemUI(text)
			local itemFrame = Instance.new("Frame", ItemScroll)
			itemFrame.Size = UDim2.new(1, -6, 0, 32)
			itemFrame.BackgroundColor3 = COLOR_ITEM_DARK
			itemFrame.ZIndex = 23
			Instance.new("UICorner", itemFrame).CornerRadius = UDim.new(0, 6)
			addStroke(itemFrame, COLOR_STROKE, 1, 0.4)

			local itemText = Instance.new("TextLabel", itemFrame)
			itemText.Size = UDim2.new(0.82, 0, 1, 0)
			itemText.Position = UDim2.new(0.03, 0, 0, 0)
			itemText.BackgroundTransparency = 1
			itemText.Font = Enum.Font.GothamBold
			itemText.Text = text
			itemText.TextColor3 = COLOR_TEXT
			itemText.TextSize = 15
			itemText.TextXAlignment = Enum.TextXAlignment.Center
			itemText.ZIndex = 24
			itemText.ClipsDescendants = true
			itemText.TextTruncate = Enum.TextTruncate.AtEnd

			local delBtn = Instance.new("TextButton", itemFrame)
			delBtn.Size = UDim2.new(0.13, 0, 0.8, 0)
			delBtn.Position = UDim2.new(0.85, 0, 0.1, 0)
			delBtn.BackgroundColor3 = COLOR_ACTIVE_DARK
			delBtn.Font = Enum.Font.GothamBold
			delBtn.Text = "X"
			delBtn.TextColor3 = COLOR_TEXT
			delBtn.TextSize = 15
			delBtn.ZIndex = 24
			Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)

			delBtn.MouseButton1Click:Connect(function()
				for idx, val in ipairs(copyTemplates[k]) do
					if val == text then
						table.remove(copyTemplates[k], idx)
						break
					end
				end
				itemFrame:Destroy()
				saveData()
			end)
		end

		for _, defaultText in ipairs(copyTemplates[k]) do
			createItemUI(defaultText)
		end

		AddBtn.MouseButton1Click:Connect(function()
			local text = SubInput.Text
			if text ~= "" and text:find("%S") then
				table.insert(copyTemplates[k], text)
				createItemUI(text)
				SubInput.Text = ""
				saveData()
			end
		end)

		sBtn.MouseButton1Click:Connect(function()
			for idx = 1, 3 do
				subViews[idx].Visible = (idx == k)
				subBtns[idx].BackgroundColor3 = (idx == k) and COLOR_ACTIVE or COLOR_ITEM_DARK
			end
		end)
	end

	local P4_CloseSubBtn = Instance.new("TextButton", P4_SubFrame)
	P4_CloseSubBtn.Name = "P4_CloseSubBtn"
	P4_CloseSubBtn.Size = UDim2.new(0.96, 0, 0, 26)
	P4_CloseSubBtn.Position = UDim2.new(0.02, 0, 0.86, 0)
	P4_CloseSubBtn.BackgroundColor3 = COLOR_ACTIVE
	P4_CloseSubBtn.Font = Enum.Font.GothamBold
	P4_CloseSubBtn.Text = "رجوع"
	P4_CloseSubBtn.TextColor3 = COLOR_TEXT
	P4_CloseSubBtn.TextSize = 14
	P4_CloseSubBtn.ZIndex = 21
	Instance.new("UICorner", P4_CloseSubBtn).CornerRadius = UDim.new(0, 6)

	P4_OpenSubBtn.MouseButton1Click:Connect(function()
		P4_SubFrame.Visible = true
	end)
	P4_CloseSubBtn.MouseButton1Click:Connect(function()
		P4_SubFrame.Visible = false
	end)

	local p5 = pages[5]
	local P5_Scroll = Instance.new("ScrollingFrame", p5)
	P5_Scroll.Name = "P5_Scroll"
	P5_Scroll.Size = UDim2.new(1, 0, 1, 0)
	P5_Scroll.BackgroundTransparency = 1
	P5_Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	P5_Scroll.ScrollBarThickness = 3
	P5_Scroll.ScrollBarImageColor3 = COLOR_ACTIVE
	P5_Scroll.ZIndex = 4

	local P5_Padding = Instance.new("UIPadding", P5_Scroll)
	P5_Padding.PaddingTop = UDim.new(0, 8)
	P5_Padding.PaddingBottom = UDim.new(0, 8)

	local P5_Layout = Instance.new("UIListLayout", P5_Scroll)
	P5_Layout.SortOrder = Enum.SortOrder.LayoutOrder
	P5_Layout.Padding = UDim.new(0, 6)
	P5_Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	P5_Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		P5_Scroll.CanvasSize = UDim2.new(0, 0, 0, P5_Layout.AbsoluteContentSize.Y + 16)
	end)

	local function addScriptButton(text, order, callback)
		local btn = Instance.new("TextButton", P5_Scroll)
		btn.Size = UDim2.new(0.96, 0, 0, 34)
		btn.BackgroundColor3 = COLOR_PANEL_DARK
		btn.Font = Enum.Font.GothamBold
		btn.Text = text
		btn.TextColor3 = COLOR_TEXT
		btn.TextSize = 15
		btn.TextStrokeTransparency = 1
		btn.LayoutOrder = order
		btn.ZIndex = 4
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		addStroke(btn, COLOR_STROKE, 1, 0.35)
		btn.MouseButton1Click:Connect(callback)
		return btn
	end

	addScriptButton(" تكلم بدال شخص afk", 1, function()
		local existingUI = ScreenGui:FindFirstChild("TeleportMenuUI")
		if existingUI then
			existingUI.Position = UDim2.new(0.5, -90, 0.5, -60)
			existingUI.Visible = true
			return
		end

		local subGui = Instance.new("Frame", ScreenGui)
		subGui.Name = "TeleportMenuUI"
		subGui.Size = UDim2.new(0, 180, 0, 120)
		subGui.Position = UDim2.new(0.5, -90, 0.5, -60)
		subGui.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
		subGui.Active = true
		subGui.ZIndex = 100
		makeDraggable(subGui)
		Instance.new("UICorner", subGui).CornerRadius = UDim.new(0, 10)
		addStroke(subGui, COLOR_STROKE, 1.2, 0.25)

		local subGlow = Instance.new("Frame", subGui)
		subGlow.Size = UDim2.new(1, 0, 1, 0)
		subGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		subGlow.ZIndex = 101
		Instance.new("UICorner", subGlow).CornerRadius = UDim.new(0, 10)

		local subGrad = Instance.new("UIGradient", subGlow)
		subGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 14, 24)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(55, 16, 92))
		})
		subGrad.Rotation = 45

		local isTracking = false
		local trackingConnection = nil
		local targetPlayer = nil

		local closeSubBtn = Instance.new("TextButton", subGui)
		closeSubBtn.Size = UDim2.new(0, 20, 0, 20)
		closeSubBtn.Position = UDim2.new(1, -25, 0, 5)
		closeSubBtn.Text = "X"
		closeSubBtn.TextColor3 = COLOR_TEXT
		closeSubBtn.TextSize = 13
		closeSubBtn.Font = Enum.Font.GothamBold
		closeSubBtn.BackgroundColor3 = COLOR_ACTIVE
		closeSubBtn.ZIndex = 110
		Instance.new("UICorner", closeSubBtn).CornerRadius = UDim.new(0, 5)

		closeSubBtn.MouseButton1Click:Connect(function()
			if trackingConnection then
				trackingConnection:Disconnect()
			end
			subGui:Destroy()
		end)

		local searchBox = Instance.new("TextBox", subGui)
		searchBox.Size = UDim2.new(0, 160, 0, 26)
		searchBox.Position = UDim2.new(0, 10, 0, 28)
		searchBox.PlaceholderText = "اكتب أول حرفين..."
		searchBox.Text = ""
		searchBox.TextColor3 = COLOR_TEXT
		searchBox.BackgroundColor3 = COLOR_ITEM_DARK
		searchBox.TextSize = 12
		searchBox.Font = Enum.Font.GothamBold
		searchBox.ZIndex = 105
		Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
		addStroke(searchBox, COLOR_STROKE, 1, 0.35)

		local statusLabel = Instance.new("TextLabel", subGui)
		statusLabel.Size = UDim2.new(0, 160, 0, 16)
		statusLabel.Position = UDim2.new(0, 10, 0, 56)
		statusLabel.Text = "اللاعب: غير محدد"
		statusLabel.TextColor3 = Color3.fromRGB(190, 180, 210)
		statusLabel.BackgroundTransparency = 1
		statusLabel.TextSize = 11
		statusLabel.Font = Enum.Font.Gotham
		statusLabel.ZIndex = 105

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local text = string.lower(searchBox.Text)
			if #text >= 2 then
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= LocalPlayer then
						local name = string.lower(player.Name)
						local displayName = string.lower(player.DisplayName)
						if string.sub(name, 1, #text) == text or string.sub(displayName, 1, #text) == text then
							targetPlayer = player
							statusLabel.Text = "تم التعرف: " .. player.DisplayName
							statusLabel.TextColor3 = COLOR_OWNER
							return
						end
					end
				end
			end
			targetPlayer = nil
			statusLabel.Text = (#text < 2) and "اكتب حرفين على الأقل" or "لم يتم العثور على لاعب"
			statusLabel.TextColor3 = Color3.fromRGB(220, 140, 255)
		end)

		local startBtn = Instance.new("TextButton", subGui)
		startBtn.Size = UDim2.new(0, 76, 0, 26)
		startBtn.Position = UDim2.new(0, 10, 0, 78)
		startBtn.Text = "تشغيل"
		startBtn.TextColor3 = COLOR_TEXT
		startBtn.BackgroundColor3 = COLOR_ACTIVE
		startBtn.TextSize = 12
		startBtn.Font = Enum.Font.GothamBold
		startBtn.ZIndex = 105
		Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

		local function stopTracking()
			isTracking = false
			startBtn.Text = "تشغيل"
			startBtn.BackgroundColor3 = COLOR_ACTIVE
			if trackingConnection then
				trackingConnection:Disconnect()
				trackingConnection = nil
			end
		end

		startBtn.MouseButton1Click:Connect(function()
			if isTracking then
				stopTracking()
			elseif targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
				isTracking = true
				startBtn.Text = "إيقاف"
				startBtn.BackgroundColor3 = COLOR_ITEM_DARK
				trackingConnection = RunService.Heartbeat:Connect(function()
					if isTracking and targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
						local myChar = LocalPlayer.Character
						if myChar and myChar:FindFirstChild("HumanoidRootPart") then
							myChar.HumanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame
						end
					else
						stopTracking()
					end
				end)
			end
		end)

		local hideBtn = Instance.new("TextButton", subGui)
		hideBtn.Size = UDim2.new(0, 76, 0, 26)
		hideBtn.Position = UDim2.new(0, 94, 0, 78)
		hideBtn.Text = "اختفاء"
		hideBtn.TextColor3 = COLOR_TEXT
		hideBtn.BackgroundColor3 = COLOR_PANEL_DARK
		hideBtn.TextSize = 12
		hideBtn.Font = Enum.Font.GothamBold
		hideBtn.ZIndex = 105
		Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)
		addStroke(hideBtn, COLOR_STROKE, 1, 0.35)

		hideBtn.MouseButton1Click:Connect(function()
			pcall(function()
				local remote = ReplicatedStorage:WaitForChild("HDAdminHDClient")
					:WaitForChild("Signals")
					:WaitForChild("RequestCommandModification")
				remote:InvokeServer("/trans me 1")
			end)
		end)
	end)

	addScriptButton("CmdBar2", 2, function()
		local existingCmd = parent:FindFirstChild("CmdBar2UI")
		if existingCmd then
			existingCmd.Enabled = true
			local targetFrame = existingCmd:FindFirstChild("MainFrame")
			if targetFrame then
				targetFrame.Visible = true
				targetFrame.Position = UDim2.new(0.5, -135, 0.5, -35)
			end
			return
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "CmdBar2UI"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 999
		screenGui.Parent = parent

		local mainFrame = Instance.new("Frame")
		mainFrame.Name = "MainFrame"
		mainFrame.Size = UDim2.new(0, 270, 0, 70)
		mainFrame.Position = UDim2.new(0.5, -135, 0.5, -35)
		mainFrame.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
		mainFrame.Active = true
		mainFrame.Visible = true
		mainFrame.ClipsDescendants = true
		mainFrame.Parent = screenGui
		Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
		addStroke(mainFrame, COLOR_STROKE, 1.2, 0.25)
		makeDraggable(mainFrame)

		local MainGlow = Instance.new("Frame", mainFrame)
		MainGlow.Size = UDim2.new(1, 0, 1, 0)
		MainGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MainGlow.ZIndex = 1
		Instance.new("UICorner", MainGlow).CornerRadius = UDim.new(0, 12)

		local MainGradient = Instance.new("UIGradient", MainGlow)
		MainGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 10, 18)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(62, 18, 105)),
			ColorSequenceKeypoint.new(0.7, Color3.fromRGB(32, 10, 58)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 9, 14))
		})
		MainGradient.Rotation = 45

		local closeBtn = Instance.new("TextButton")
		closeBtn.Size = UDim2.new(0, 20, 0, 20)
		closeBtn.Position = UDim2.new(1, -25, 0, 5)
		closeBtn.Text = "X"
		closeBtn.TextColor3 = COLOR_TEXT
		closeBtn.TextSize = 13
		closeBtn.Font = Enum.Font.GothamBold
		closeBtn.BackgroundColor3 = COLOR_ACTIVE
		closeBtn.ZIndex = 2
		closeBtn.Parent = mainFrame
		Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
		closeBtn.MouseButton1Click:Connect(function()
			screenGui:Destroy()
		end)

		local titleLabel = Instance.new("TextLabel")
		titleLabel.Size = UDim2.new(1, -40, 0, 22)
		titleLabel.Position = UDim2.new(0, 10, 0, 4)
		titleLabel.Text = SCRIPT_NAME .. " | cmdbar2"
		titleLabel.TextColor3 = COLOR_TEXT
		titleLabel.TextSize = 15
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.BackgroundTransparency = 1
		titleLabel.ZIndex = 2
		titleLabel.Parent = mainFrame

		local searchBox = Instance.new("TextBox")
		searchBox.Size = UDim2.new(0, 180, 0, 28)
		searchBox.Position = UDim2.new(0, 10, 0, 32)
		searchBox.PlaceholderText = "اكتب الأمر هنا..."
		searchBox.Text = ""
		searchBox.TextColor3 = COLOR_TEXT
		searchBox.BackgroundColor3 = COLOR_ITEM_DARK
		searchBox.TextSize = 13
		searchBox.Font = Enum.Font.Gotham
		searchBox.ZIndex = 2
		searchBox.Parent = mainFrame
		Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
		addStroke(searchBox, COLOR_STROKE, 1, 0.35)

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.new(0, 65, 0, 28)
		actionBtn.Position = UDim2.new(0, 195, 0, 32)
		actionBtn.Text = "تنفيذ"
		actionBtn.TextColor3 = COLOR_TEXT
		actionBtn.BackgroundColor3 = COLOR_ACTIVE
		actionBtn.TextSize = 13
		actionBtn.Font = Enum.Font.GothamBold
		actionBtn.ZIndex = 2
		actionBtn.Parent = mainFrame
		Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 6)

		local function executeCommand()
			local textEntered = searchBox.Text
			if textEntered ~= "" then
				pcall(function()
					local remote = ReplicatedStorage:WaitForChild("HDAdminHDClient")
						:WaitForChild("Signals")
						:WaitForChild("RequestCommandModification")
					remote:InvokeServer(textEntered)
				end)
			end
		end

		actionBtn.MouseButton1Click:Connect(executeCommand)
		searchBox.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				executeCommand()
			end
		end)
	end)

	addScriptButton("شات", 3, function()
		task.spawn(function()
			pcall(function()
				loadstring(game:HttpGet("https://pastebin.com/raw/1Bs4nkXM"))()
			end)
		end)
	end)

	local ChatWarningLabel = Instance.new("TextLabel", P5_Scroll)
	ChatWarningLabel.Name = "ChatWarningLabel"
	ChatWarningLabel.Size = UDim2.new(0.96, 0, 0, 22)
	ChatWarningLabel.BackgroundTransparency = 1
	ChatWarningLabel.Font = Enum.Font.GothamBold
	ChatWarningLabel.Text = "نسخ شات مايرسل غير ست اوامر فقط"
	ChatWarningLabel.TextColor3 = COLOR_TEXT
	ChatWarningLabel.TextSize = 13
	ChatWarningLabel.LayoutOrder = 4
	ChatWarningLabel.ZIndex = 4

	addScriptButton("نسخ شات", 5, function()
		task.spawn(function()
			pcall(function()
				loadstring(game:HttpGet("https://pastebin.com/raw/0gBh9cyq"))()
			end)
		end)
	end)

	addScriptButton("FLING BALL", 6, function()
		task.spawn(function()
			pcall(function()
				loadstring(game:HttpGet("https://pastebin.com/raw/bnHDyELv"))()
			end)
		end)
	end)

	addScriptButton("LOG", 7, function()
		task.spawn(function()
			pcall(function()
				loadstring(game:HttpGet("https://pastebin.com/raw/n7pYbzNa"))()
			end)
		end)
	end)

	local isAnimating = false
	local function ToggleGUI()
		if isAnimating then
			return
		end
		isAnimating = true
		if MainFrame.Visible then
			local closeTween = TweenService:Create(
				UiScale,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Scale = 0 }
			)
			closeTween:Play()
			closeTween.Completed:Wait()
			MainFrame.Visible = false
		else
			MainFrame.Visible = true
			UiScale.Scale = 0
			local openTween = TweenService:Create(
				UiScale,
				TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
			openTween:Play()
			openTween.Completed:Wait()
		end
		isAnimating = false
	end

	ToggleButton.MouseButton1Click:Connect(ToggleGUI)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.F2 then
			ToggleGUI()
		end
	end)
end
