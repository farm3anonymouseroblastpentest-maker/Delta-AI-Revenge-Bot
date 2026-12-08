-- Delta AI Revenge Bot — Maximum Insanity Edition
-- Manual-review client. It does not scrape protected chat or auto-send messages.

local BACKEND_URL = "https://YOUR-HOST.example/analyze" -- Replace after backend deployment
local RESPONSE_DELAY = 2.4
local COOLDOWN = 8

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer
local requestFn = (syn and syn.request) or http_request or request

local gui = Instance.new("ScreenGui")
gui.Name = "DeltaAIRevengeBot"
gui.ResetOnSpawn = false

local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not ok or not gui.Parent then
    gui.Parent = localPlayer:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 310, 0, 250)
frame.Position = UDim2.new(0.5, -155, 0.5, -125)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.new(0, 8, 0, 6)
title.BackgroundTransparency = 1
title.Text = "DELTA AI REVENGE BOT"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = frame

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -20, 0, 72)
input.Position = UDim2.new(0, 10, 0, 42)
input.BackgroundColor3 = Color3.fromRGB(39, 39, 50)
input.TextColor3 = Color3.new(1, 1, 1)
input.PlaceholderText = "Paste the message to review..."
input.Text = ""
input.TextWrapped = true
input.TextYAlignment = Enum.TextYAlignment.Top
input.ClearTextOnFocus = false
input.Font = Enum.Font.Gotham
input.TextSize = 13
input.Parent = frame
Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)

local analyze = Instance.new("TextButton")
analyze.Size = UDim2.new(0.48, -5, 0, 32)
analyze.Position = UDim2.new(0, 10, 0, 122)
analyze.BackgroundColor3 = Color3.fromRGB(100, 65, 190)
analyze.TextColor3 = Color3.new(1, 1, 1)
analyze.Text = "ANALYZE"
analyze.Font = Enum.Font.GothamBold
analyze.TextSize = 13
analyze.Parent = frame
Instance.new("UICorner", analyze).CornerRadius = UDim.new(0, 7)

local copy = Instance.new("TextButton")
copy.Size = UDim2.new(0.48, -5, 0, 32)
copy.Position = UDim2.new(0.52, 0, 0, 122)
copy.BackgroundColor3 = Color3.fromRGB(55, 115, 85)
copy.TextColor3 = Color3.new(1, 1, 1)
copy.Text = "COPY"
copy.Font = Enum.Font.GothamBold
copy.TextSize = 13
copy.Parent = frame
Instance.new("UICorner", copy).CornerRadius = UDim.new(0, 7)

local output = Instance.new("TextLabel")
output.Size = UDim2.new(1, -20, 0, 78)
output.Position = UDim2.new(0, 10, 0, 164)
output.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
output.TextColor3 = Color3.fromRGB(235, 235, 245)
output.Text = "Ready. Paste a message for manual review."
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Gotham
output.TextSize = 12
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 7)

local lastRequest = 0
local latestComeback = ""

analyze.MouseButton1Click:Connect(function()
    if os.clock() - lastRequest < COOLDOWN then
        output.Text = "Please wait before analyzing another message."
        return
    end
    local message = input.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if message == "" then output.Text = "Paste a message first." return end
    if type(requestFn) ~= "function" then
        output.Text = "No supported HTTP request function is available in this Delta environment."
        return
    end
    if BACKEND_URL:find("YOUR%-HOST") then
        output.Text = "Set BACKEND_URL after deploying your backend."
        return
    end

    lastRequest = os.clock()
    analyze.Text = "WAIT"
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
            output.Text = "Request failed. Check the backend URL and Delta HTTP support."
            analyze.Text = "ANALYZE"
            return
        end

        local status = tonumber(response.StatusCode or response.Status or 0)
        if status < 200 or status >= 300 then
            output.Text = "Backend returned HTTP " .. tostring(status) .. ". Check deployment settings."
            analyze.Text = "ANALYZE"
            return
        end

        local decoded, data = pcall(function()
            return HttpService:JSONDecode(response.Body or "")
        end)
        if not decoded or type(data) ~= "table" then
            output.Text = "Could not read the backend response."
            analyze.Text = "ANALYZE"
            return
        end

        task.wait(RESPONSE_DELAY)
        if data.targeted == true and type(data.comeback) == "string" and data.comeback ~= "" then
            latestComeback = data.comeback
            output.Text = "COMEBACK:\n" .. latestComeback
        else
            latestComeback = ""
            output.Text = "No clear personal attack detected. Ignoring generic trash talk."
        end
        analyze.Text = "ANALYZE"
    end)
end)

copy.MouseButton1Click:Connect(function()
    if latestComeback == "" then output.Text = "Nothing to copy yet." return end
    if type(setclipboard) == "function" then
        local copied = pcall(setclipboard, latestComeback)
        output.Text = copied and "Copied. Review before sending." or "Clipboard copy failed."
    else
        output.Text = "Clipboard unavailable. Copy the displayed text manually."
    end
end)

print("[Delta AI] Review panel loaded.")
