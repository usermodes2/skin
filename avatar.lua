local Config = _G.Config
if not Config then
    warn("[CopyAvatar] Config missing.")
    return
end

local targetUserId = Config["Roblox ID"] and Config["Roblox ID"][1]
if not targetUserId or targetUserId == "" then
    warn("[CopyAvatar] Roblox ID is empty or missing.")
    return
end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local localPlayer = Players.LocalPlayer
if not localPlayer then
    warn("[CopyAvatar] LocalPlayer not found.")
    return
end

local character = localPlayer.Character
if not character then
    warn("[CopyAvatar] Character not available.")
    return
end

local function httpGet(url)
    local ok, result = pcall(function()
        return game:HttpGet(url)
    end)
    if ok then return result end
    warn("[CopyAvatar] HttpGet failed: " .. tostring(result))
    return nil
end

local raw = httpGet("https://avatar.roblox.com/v1/users/" .. targetUserId .. "/avatar")
if not raw then return end

local avatarInfo
local ok2, err2 = pcall(function()
    avatarInfo = HttpService:JSONDecode(raw)
end)
if not ok2 then
    warn("[CopyAvatar] JSONDecode failed: " .. tostring(err2))
    return
end
if not avatarInfo then return end

local label = Drawing.new("Text")
label.Text = "[CopyAvatar] Skin loaded -> ID: " .. targetUserId
label.Position = Vector2.new(10, 10)
label.Size = 16
label.Color = Color3.fromRGB(100, 255, 180)
label.Outline = true
label.Visible = true
label.Font = Drawing.Fonts.UI

if avatarInfo.assets then
    print("[CopyAvatar] Assets found: " .. tostring(#avatarInfo.assets))
    for _, asset in ipairs(avatarInfo.assets) do
        if asset.id then
            print("  -> Asset ID: " .. tostring(asset.id) .. " | Type: " .. tostring(asset.assetType and asset.assetType.name or "?"))
        end
    end
else
    warn("[CopyAvatar] No assets found.")
end

if avatarInfo.bodyColors then
    local bc = avatarInfo.bodyColors
    print("[CopyAvatar] Body Colors:")
    for k, v in pairs(bc) do
        print("  " .. tostring(k) .. " = " .. tostring(v))
    end
end

notify("[CopyAvatar]", "Avatar ID " .. targetUserId .. " loaded!", 5)
print("[CopyAvatar] Done.")
