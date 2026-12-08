-- Delta AI Revenge Bot — mobile-friendly automatic chat review
-- Captures only chat messages exposed to this client. Suggestions are not auto-sent.

local BACKEND_URL = "https://delta-ai-revenge-bot-us.onrender.com/analyze"
local RESPONSE_DELAY = 2.4
local COOLDOWN = 8

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local localPlayer = Players.LocalPlayer
local requestFn = (syn and syn.request) or http_request or request

if not localPlayer then
    warn("[Delta AI] LocalPlayer unavailable.")
    return
end

local oldGui = nil
pcall(function()
    oldGui = (game:GetService("CoreGui")):FindFirstChild("DeltaAIRevengeBot")
end)
if not oldGui then
    pcall(function()
        oldGui = localPlayer:WaitForChild("PlayerGui"):FindFirstChild("DeltaAIRevengeBot")
    end)
end
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DeltaAIRevengeBot"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = pcall(function()
    gui.Parent = game:GetService("CoreGui")
end)
if not parented or not gui.Parent then
    gui.Parent = localPlayer:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 285, 0, 218)
frame.Position = UDim2.new(0.5, -142, 0.55, -109)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(42, 36, 62)
top.BorderSizePixel = 0
top.Active = true
top.Parent = frame
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -92, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "DELTA AI  •  CHAT REVIEW"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local function makeTopButton(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 27, 0, 25)
    b.Position = UDim2.new(1, x, 0, 4)
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Parent = top
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local minimizeButton = makeTopButton("—", -62, Color3.fromRGB(82, 75, 105))
local closeButton = makeTopButton("×", -31, Color3.fromRGB(150, 65, 72))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -18, 0, 20)
status.Position = UDim2.new(0, 9, 0, 39)
status.BackgroundTransparency = 1
status.Text = "Listening for client-visible chat..."
status.TextColor3 = Color3.fromRGB(160, 220, 180)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local messageBox = Instance.new("TextLabel")
messageBox.Size = UDim2.new(1, -18, 0, 66)
messageBox.Position = UDim2.new(0, 9, 0, 61)
messageBox.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
messageBox.TextColor3 = Color3.fromRGB(235, 235, 245)
messageBox.Text = "Waiting for a chat message..."
messageBox.TextWrapped = true
messageBox.TextXAlignment = Enum.TextXAlignment.Left
messageBox.TextYAlignment = Enum.TextYAlignment.Top
messageBox.Font = Enum.Font.Gotham
messageBox.TextSize = 11
messageBox.Parent = frame
Instance.new("UICorner", messageBox).CornerRadius = UDim.new(0, 7)

local output = Instance.new("TextLabel")
output.Size = UDim2.new(1, -18, 0, 58)
output.Position = UDim2.new(0, 9, 0, 134)
output.BackgroundColor3 = Color3.fromRGB(32, 32, 43)
output.TextColor3 = Color3.fromRGB(245, 220, 170)
output.Text = "Suggested replies will appear here. Nothing is sent automatically."
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Gotham
output.TextSize = 11
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 7)

local mini = Instance.new("TextButton")
mini.Name = "RestoreButton"
mini.Size = UDim2.new(0, 48, 0, 48)
mini.Position = UDim2.new(1, -62, 0.65, 0)
mini.BackgroundColor3 = Color3.fromRGB(91, 62, 160)
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Text = "AI"
mini.Font = Enum.Font.GothamBold
mini.TextSize = 15
mini.Visible = false
mini.Active = true
mini.Parent = gui
Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)

-- Drag the title bar (or minimized bubble) with touch or mouse.
local function makeDraggable(handle, target)
    local dragging = false
    local dragInput, dragStart, startPosition
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)
end
makeDraggable(top, frame)
makeDraggable(mini, mini)

minimizeButton.MouseButton1Click:Connect(function()
    frame.Visible = false
    mini.Visible = true
end)
mini.MouseButton1Click:Connect(function()
    mini.Visible = false
    frame.Visible = true
end)
closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local lastRequest = 0
local latestComeback = ""
local lastMessageKey = ""
local busy = false

local function analyzeMessage(sender, message)
    if type(message) ~= "string" then return end
    message = message:gsub("^%s+", ""):gsub("%s+$", "")
    if message == "" or #message > 1200 then return end
    if sender == localPlayer.Name or sender == localPlayer.DisplayName then return end

    local key = tostring(sender) .. ":" .. message
    if key == lastMessageKey then return end
    lastMessageKey = key

    messageBox.Text = tostring(sender) .. ": " .. message
    if busy then
        status.Text = "New chat seen; waiting for current review..."
        return
    end
    local remaining = COOLDOWN - (os.clock() - lastRequest)
    if remaining > 0 then
        status.Text = "Listening. Cooldown " .. tostring(math.ceil(remaining)) .. "s."
        return
    end
    if type(requestFn) ~= "function" then
        status.Text = "Delta HTTP request function unavailable."
        return
    end

    busy = true
    lastRequest = os.clock()
    status.Text = "Reviewing message from " .. tostring(sender) .. "..."
    output.Text = "Analyzing..."
    task.spawn(function()
        local sent, response = pcall(function()
            return requestFn({
                Url = BACKEND_URL,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({ message = message })
            })
        end)

        if not sent or type(response) ~= "table" then
            status.Text = "Request failed; check Delta HTTP support/backend."
            output.Text = "Could not contact the AI service."
            busy = false
            return
        end
        local httpStatus = tonumber(response.StatusCode or response.Status or 0)
        if httpStatus < 200 or httpStatus >= 300 then
            status.Text = "Backend HTTP " .. tostring(httpStatus)
            output.Text = "The AI service returned an error."
            busy = false
            return
        end
        local decoded, data = pcall(function()
            return HttpService:JSONDecode(response.Body or "")
        end)
        if not decoded or type(data) ~= "table" then
            status.Text = "Invalid backend response."
            busy = false
            return
        end

        task.wait(RESPONSE_DELAY)
        if data.targeted == true and type(data.comeback) == "string" and data.comeback ~= "" then
            latestComeback = data.comeback
            output.Text = "SUGGESTION (review before sending):\n" .. latestComeback
            status.Text = "Targeted message reviewed."
        else
            latestComeback = ""
            output.Text = "No clear personal attack detected. Ignoring generic trash talk."
            status.Text = "Listening for chat..."
        end
        busy = false
    end)
end

-- Legacy chat event, where available.
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= localPlayer then
        player.Chatted:Connect(function(message)
            analyzeMessage(player.Name, message)
        end)
    end
end
Players.PlayerAdded:Connect(function(player)
    if player ~= localPlayer then
        player.Chatted:Connect(function(message)
            analyzeMessage(player.Name, message)
        end)
    end
end)

-- New TextChatService event, when Roblox exposes it to this client.
pcall(function()
    TextChatService.MessageReceived:Connect(function(textMessage)
        if not textMessage or not textMessage.TextSource then return end
        local userId = textMessage.TextSource.UserId
        if userId == localPlayer.UserId then return end
        local sender = "Player"
        local player = Players:GetPlayerByUserId(userId)
        if player then sender = player.Name end
        analyzeMessage(sender, textMessage.Text)
    end)
end)

-- Watch only the local character's death. Attribute a killer only when the game
-- supplies a standard creator ObjectValue; many games do not expose one.
local watchedCharacter
local function watchLocalCharacter(character)
    if watchedCharacter == character then return end
    watchedCharacter = character
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end
    humanoid.Died:Connect(function()
        local creatorTag
        for _, container in ipairs({humanoid, character}) do
            local tag = container:FindFirstChild("creator") or container:FindFirstChild("Creator")
            if tag and tag:IsA("ObjectValue") then
                creatorTag = tag
                break
            end
        end
        local killer = creatorTag and creatorTag.Value
        if killer and killer:IsA("Player") and killer ~= localPlayer then
            analyzeMessage(killer.Name, "[GAME_EVENT:YOU_WERE_KILLED] " .. killer.Name .. " eliminated you in-game.")
        else
            status.Text = "You were eliminated, but this game did not expose reliable killer attribution."
            messageBox.Text = "Your character was eliminated. Killer unknown."
        end
    end)
end

if localPlayer.Character then
    task.spawn(watchLocalCharacter, localPlayer.Character)
end
localPlayer.CharacterAdded:Connect(watchLocalCharacter)

print("[Delta AI] Mobile chat-review client loaded. Drag the title bar; — minimizes; × closes.")
