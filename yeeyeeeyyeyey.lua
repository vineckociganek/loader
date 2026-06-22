-- VaporWare Loader (game-locked to 4991214437)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local plr = Players.LocalPlayer

local ALLOWED_GAME_ID = 4991214437
local KEY_API = "https://idiotsplayground.onrender.com/key"
local SCRIPT_URL = "https://raw.githubusercontent.com/vineckociganek/a4sxd5165qr/refs/heads/main/55a4xs4.lua"

-- GAME CHECK FIRST
if game.PlaceId ~= ALLOWED_GAME_ID and game.GameId ~= ALLOWED_GAME_ID then
    local warnGui = Instance.new("ScreenGui")
    warnGui.ResetOnSpawn = false
    warnGui.Parent = plr:WaitForChild("PlayerGui")

    local warnFrame = Instance.new("Frame", warnGui)
    warnFrame.Size = UDim2.new(0, 260, 0, 80)
    warnFrame.Position = UDim2.new(0.5, -130, 0.5, -40)
    warnFrame.BackgroundColor3 = Color3.fromRGB(30, 15, 15)
    warnFrame.BorderSizePixel = 0

    local warnText = Instance.new("TextLabel", warnFrame)
    warnText.Size = UDim2.new(1, 0, 1, 0)
    warnText.BackgroundTransparency = 1
    warnText.Text = "Wrong Experience"
    warnText.TextColor3 = Color3.fromRGB(255, 80, 80)
    warnText.Font = Enum.Font.GothamBold
    warnText.TextSize = 18

    task.wait(3)
    warnGui:Destroy()
    return
end

-- Deep JSON key extractor
local extractKey = function(raw)
    if not raw then return "" end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok or not data then return "" end

    if type(data.key) == "string" and data.key ~= "" then
        return data.key
    end

    if type(data.content) == "string" then
        local ok2, inner = pcall(HttpService.JSONDecode, HttpService, data.content)
        if ok2 and inner and type(inner.key) == "string" then
            return inner.key
        end
    end

    local m = string.match(raw, '["\']key["\']%s*:%s*["\']([^"\']+)["\']')
    return m or ""
end

-- Create empty loader GUI (no placeholder text)
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = plr:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 240, 0, 130)
frame.Position = UDim2.new(0.5, -120, 0.5, -65)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "VAPORWARE"
title.TextColor3 = Color3.fromRGB(0, 243, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15

local keyBox = Instance.new("TextBox", frame)
keyBox.Size = UDim2.new(0.88, 0, 0, 32)
keyBox.Position = UDim2.new(0.06, 0, 0, 40)
keyBox.Text = ""
keyBox.PlaceholderText = ""
keyBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.Font = Enum.Font.Code
keyBox.TextSize = 13
keyBox.ClearTextOnFocus = false

local loadBtn = Instance.new("TextButton", frame)
loadBtn.Size = UDim2.new(0.88, 0, 0, 32)
loadBtn.Position = UDim2.new(0.06, 0, 0, 82)
loadBtn.Text = "LOAD SCRIPT"
loadBtn.BackgroundColor3 = Color3.fromRGB(0, 243, 255)
loadBtn.TextColor3 = Color3.new(0, 0, 0)
loadBtn.Font = Enum.Font.GothamBold
loadBtn.TextSize = 13

loadBtn.MouseButton1Click:Connect(function()
    local userKey = keyBox.Text
    if userKey == "" then return end

    loadBtn.Text = "VERIFYING..."

    local ok, raw = pcall(function()
        return game:HttpGet(KEY_API, true)
    end)

    local correctKey = ok and extractKey(raw) or ""

    if correctKey == "" then
        loadBtn.Text = "LOAD SCRIPT"
        keyBox.Text = ""
        return
    end

    if userKey ~= correctKey then
        loadBtn.Text = "LOAD SCRIPT"
        keyBox.Text = ""
        return
    end

    -- Load the real script
    loadBtn.Text = "LOADING..."
    local ok2, src = pcall(function()
        return game:HttpGet(SCRIPT_URL, true)
    end)

    if not ok2 or not src or #src < 10 then
        loadBtn.Text = "LOAD SCRIPT"
        return
    end

    local fn = loadstring(src)
    if fn then
        pcall(fn)
    end
    gui:Destroy()
end)
