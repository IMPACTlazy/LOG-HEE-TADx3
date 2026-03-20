repeat task.wait(.1) until game:IsLoaded()

local WebhookURL = "" -- ใส่ Discord Webhook URL ของคุณที่นี่
local SendDelay = 600

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local plr = Players.LocalPlayer

local request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local LastWebhookTime = 0

pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/HorstSpaceX/last_update/main/on_loaded.lua"))()
end)

local function FormatNumber(n)
    local num = tonumber(n)
    if not num then return "0" end
    if num >= 1000000000 then
        return string.format("%.1fB", num / 1000000000)
    elseif num >= 1000000 then
        return string.format("%.1fM", num / 1000000)
    elseif num >= 1000 then
        return string.format("%.1fK", num / 1000)
    else
        return tostring(math.floor(num))
    end
end

local function SendToDiscord(stats)
    if WebhookURL == "" or not request then return end

    local embed = {
        ["title"] = "📊 รายงานสถานะตัวละคร",
        ["description"] = "อัปเดตข้อมูลล่าสุด",
        ["color"] = 3447003,
        ["fields"] = {
            { ["name"] = "⭐ Level",     ["value"] = stats.level, ["inline"] = true },
            { ["name"] = "💎 Gems",      ["value"] = stats.gems,  ["inline"] = true },
            { ["name"] = "💵 Money",     ["value"] = stats.money, ["inline"] = true },
            { ["name"] = "⚔️ Sword",     ["value"] = stats.sword, ["inline"] = true },
            { ["name"] = "👊 Melee",     ["value"] = stats.melee, ["inline"] = true },
            { ["name"] = "🛡️ Buso Haki", ["value"] = stats.buso,  ["inline"] = true },
            { ["name"] = "🧬 Trait",     ["value"] = stats.trait, ["inline"] = true },
            { ["name"] = "🎭 Race",      ["value"] = stats.race,  ["inline"] = true },
            { ["name"] = "🏴 Clan",      ["value"] = stats.clan,  ["inline"] = true },
        },
        ["footer"] = {
            ["text"] = "Server Time: " .. os.date("%H:%M:%S")
        }
    }

    local payload = HttpService:JSONEncode({
        ["username"] = plr.DisplayName .. " (" .. plr.Name .. ")",
        ["avatar_url"] = "https://www.roblox.com/headshot-thumbnail/image?userId="..plr.UserId.."&width=420&height=420&format=png",
        ["embeds"] = { embed }
    })

    request({
        Url = WebhookURL,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = payload
    })
end

task.spawn(function()
    while true do
        local currentStats = {
            level = "0",
            gems  = "0",
            money = "0",
            sword = "None",
            melee = "None",
            trait = "None",
            race  = "None",
            clan  = "None",
            buso  = "ยังไม่มี ❌"
        }

        -- Level / Gems / Money
        pcall(function()
            local folder = plr:FindFirstChild("Data") or plr:FindFirstChild("leaderstats")
            if folder then
                local lvl   = folder:FindFirstChild("Level")
                local gems  = folder:FindFirstChild("Gems") or folder:FindFirstChild("Gem")
                local money = folder:FindFirstChild("Money") or folder:FindFirstChild("Beli") or folder:FindFirstChild("Cash")
                if lvl   then currentStats.level = FormatNumber(lvl.Value)   end
                if gems  then currentStats.gems  = FormatNumber(gems.Value)  end
                if money then currentStats.money = FormatNumber(money.Value) end
            end
        end)

        -- Sword / Melee / Trait / Race / Clan
        pcall(function()
            local userStats = plr.PlayerGui:WaitForChild("StatsPanelUI", 10)
                .MainFrame.Frame.Content.SideFrame.UserStats

            pcall(function() currentStats.sword = userStats.SwordWeapon.WeaponName.Text  end)
            pcall(function() currentStats.melee = userStats.MeleeWeapon.WeaponName.Text  end)
            pcall(function() currentStats.trait = userStats.TraitEquipped.StatName.Text  end)
            pcall(function() currentStats.race  = userStats.RaceEquipped.StatName.Text   end)
            pcall(function() currentStats.clan  = userStats.ClanEquipped.StatName.Text   end)
        end)

        -- Buso Haki
        pcall(function()
            local statsUI = plr.PlayerGui:WaitForChild("StatsPanelUI", 10)
            local statsHolder = statsUI.MainFrame.Frame.Content.Page2.StatsHolder
            local busoExp = statsHolder.HakiProgressionFrame.Txts:FindFirstChild("HakiExperience")
            if busoExp then
                local max = tonumber(string.match(busoExp.Text, "/ (%d+)")) or 0
                currentStats.buso = max > 0 and "มีแล้ว ✅" or "ยังไม่มี ❌"
            end
        end)

        -- Set Description
        pcall(function()
            if _G.Horst_SetDescription then
                local status = string.format(
                    "⭐ Lvl: %s  💎 Gems: %s  💵 Money: %s  ⚔️ Sword: %s  👊 Melee: %s  🛡️ Buso: %s  🧬 Trait: %s  🎭 Race: %s  🏴 Clan: %s",
                    currentStats.level, currentStats.gems, currentStats.money,
                    currentStats.sword, currentStats.melee,
                    currentStats.buso, currentStats.trait, currentStats.race, currentStats.clan
                )
                _G.Horst_SetDescription(status)
            end
        end)

        -- Webhook
        if tick() - LastWebhookTime >= SendDelay then
            SendToDiscord(currentStats)
            LastWebhookTime = tick()
        end

        task.wait(1)
    end
end)