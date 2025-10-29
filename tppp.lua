local Players = game:GetService("Players")
local player = Players.LocalPlayer

local ghostPos = workspace:FindFirstChild("GhostPos")
if not ghostPos then
    warn("GhostPos not found in workspace; script exiting")
    return
end

-- Top-level and section names (escaped strings exactly as provided)
local rootA = "\230\151\160\231\186\191\229\136\151\232\189\166"
local rootB = "\232\141\146\233\135\142"
local rootC = "\228\184\187\229\133\172\229\174\133\233\130\184"

-- sections under rootA
local a_0_6 = "\229\140\186\229\159\1590_6\228\186\186\229\176\143\233\152\159"
local a_1_6 = "\229\140\186\229\159\1591_6\228\186\186\229\176\143\233\152\159"
local a_2_6 = "\229\140\186\229\159\1592_6\228\186\186\229\176\143\233\152\159"
local a_3_6 = "\229\140\186\229\159\1593_6\228\186\186\229\176\143\233\152\159"
local a_4_4 = "\229\140\186\229\159\1594_4\228\186\186\229\176\143\233\152\159"
local a_inner = "\231\129\171\232\189\166\233\161\182\233\131\168"

-- sections under rootB
local b_0_6 = "\229\140\186\229\159\1590_6\228\186\186\229\176\143\233\152\159"
local b_1_6 = "\229\140\186\229\159\1591_6\228\186\186\229\176\143\233\152\159"
local b_2_6 = "\229\140\186\229\159\1592_6\228\186\186\229\176\143\233\152\159"
local b_3_7 = "\229\140\186\229\159\1593_7\228\186\186\229\176\143\233\152\159"
local b_4_boss = "\229\140\186\229\159\1594_Boss"

-- sections under rootC
local c_0_6 = "\229\140\186\229\159\1590_6\228\186\186\229\176\143\233\152\159"
local c_1_6 = "\229\140\186\229\159\1591_6\228\186\186\229\176\143\233\152\159"
local c_2_4 = "\229\140\186\229\159\1592_4\228\186\186\229\176\143\233\152\159"
local c_3_6 = "\229\140\186\229\159\1593_6\228\186\186\229\176\143\233\152\159"
local c_4_6 = "\229\140\186\229\159\1594_6\228\186\186\229\176\143\233\152\159"
local c_5_6 = "\229\140\186\229\159\1595_6\228\186\186\229\176\143\233\152\159"
local c_6_6 = "\229\140\186\229\159\1596_6\228\186\186\229\176\143\233\152\159"
local c_7_6 = "\229\140\186\229\159\1597_6\228\186\186\229\176\143\233\152\159"
local c_8_6 = "\229\140\186\229\159\1598_6\228\186\186\229\176\143\233\152\159"
local c_inner = "\228\184\187\229\133\172\229\174\133\229\134\133\231\154\132\230\151\160\230\131\168"
local c_boss = "Boss"

local teleportDelay = 0.7 -- seconds between teleports (requested)
local loopDelayBetweenCycles = 1 -- run again 1 second after a full cycle completes

-- Helper to traverse workspace.GhostPos with a list of path parts
local function getSection(pathParts)
    local node = ghostPos
    for _, partName in ipairs(pathParts) do
        if not node then return nil end
        node = node:FindFirstChild(partName)
    end
    return node
end

-- Resolve a BasePart to use for CFrame teleport (prefer HumanoidRootPart, PrimaryPart, any BasePart)
local function resolveTargetPart(target)
    if not target then return nil end
    if target:IsA("BasePart") then
        return target
    end
    local hrp = target:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    if target.PrimaryPart and target.PrimaryPart:IsA("BasePart") then
        return target.PrimaryPart
    end
    return target:FindFirstChildWhichIsA("BasePart", true)
end

-- Teleport using the exact pattern that worked for you
local function teleportToPartCFrame(rootPart, targetPart, charRef)
    if not (rootPart and targetPart) then return end
    local safeCFrame = targetPart.CFrame * CFrame.new(0, 5, -4)
    rootPart.CFrame = safeCFrame
    rootPart.Velocity = Vector3.new(0, 0, 0)
    rootPart.RotVelocity = Vector3.new(0, 0, 0)

    local cam = workspace.CurrentCamera
    if cam and charRef then
        cam.CameraSubject = charRef:FindFirstChildOfClass("Humanoid")
        cam.CameraType = Enum.CameraType.Custom
    end
end

-- Each entry is either a numeric range or a list of explicit keys
-- Build entries exactly as you provided them (order preserved)
local entries = {
    -- rootA
    { path = {rootA, a_0_6}, start = 200, ["end"] = 206 },
    { path = {rootA, a_1_6}, start = 210, ["end"] = 216 },
    { path = {rootA, a_2_6}, start = 220, ["end"] = 228 },
    { path = {rootA, a_3_6}, start = 230, ["end"] = 236 },
    { path = {rootA, a_4_4}, start = 250, ["end"] = 253 },

    -- rootA inner/boss/1_3
    { path = {rootA, a_inner, "\229\140\186\229\159\1592_Boss"}, keys = { "\230\162\166\233\173\135" } },
    { path = {rootA, a_inner, "\229\140\186\229\159\1591_3\228\186\186\229\176\143\233\152\159"}, start = 241, ["end"] = 242 },

    -- rootB
    { path = {rootB, b_2_6}, start = 320, ["end"] = 324 },
    { path = {rootB, b_2_6}, start = 325, ["end"] = 325 }, -- single 325
    { path = {rootB, b_3_7}, start = 330, ["end"] = 336 }, -- 330-336

    { path = {rootB, b_0_6}, start = 300, ["end"] = 301 },
    { path = {rootB, b_0_6}, start = 302, ["end"] = 302 }, -- single 302
    { path = {rootB, b_0_6}, start = 304, ["end"] = 305 },

    -- rootB bosses and 1_6
    { path = {rootB, b_4_boss}, keys = {
        "\229\160\149\229\167\172",
        "\229\166\147\229\164\171\229\164\170\233\131\142"
    }},
    { path = {rootB, b_1_6}, start = 310, ["end"] = 311 },
    { path = {rootB, b_1_6}, start = 312, ["end"] = 315 },

    -- rootC (new zone)
    { path = {rootC, c_2_4}, start = 430, ["end"] = 433 }, -- 430-433
    { path = {rootC, c_0_6}, start = 400, ["end"] = 405 }, -- 400-405
    { path = {rootC, c_1_6}, start = 410, ["end"] = 415 }, -- 410-415
    { path = {rootC, c_3_6}, start = 420, ["end"] = 425 }, -- 420-425

    -- rootC Boss node
    { path = {rootC, c_boss}, keys = { "\231\171\165\233\173\148" } },

    { path = {rootC, c_4_6}, start = 440, ["end"] = 445 }, -- 440-445

    -- nested static keys under rootC -> inner name -> specific names (three keys)
    { path = {rootC, c_inner}, keys = {
        "\230\151\160\230\131\168\229\165\179",
        "\230\151\160\230\131\168\229\176\145\229\185\180",
        "\230\151\160\230\131\168\231\148\183"
    }},

    { path = {rootC, c_6_6}, start = 460, ["end"] = 465 }, -- 460-465
    { path = {rootC, c_5_6}, start = 450, ["end"] = 455 }, -- 450-455

    -- newly added ranges
    { path = {rootC, c_7_6}, start = 470, ["end"] = 475 }, -- 470-475
    { path = {rootC, c_8_6}, start = 480, ["end"] = 485 }, -- 480-485
}

-- Function that executes one full traversal cycle
local function runCycle()
    -- re-resolve character and root each cycle to handle respawns
    local char = player.Character or player.CharacterAdded:Wait()
    local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart")

    for _, entry in ipairs(entries) do
        if entry.keys then
            local section = getSection(entry.path)
            if not section then
                warn("Section not found for path: " .. table.concat(entry.path, " -> "))
            else
                for _, key in ipairs(entry.keys) do
                    local target = section:FindFirstChild(key)
                    if target then
                        local part = resolveTargetPart(target)
                        if part then
                            teleportToPartCFrame(root, part, char)
                        else
                            warn("No BasePart found in target for key:", key)
                        end
                    else
                        warn("Target key not found:", key, "in path:", table.concat(entry.path, " -> "))
                    end
                    task.wait(teleportDelay)
                end
            end
        elseif entry.start and entry["end"] then
            local section = getSection(entry.path)
            if not section then
                warn("Section not found for path: " .. table.concat(entry.path, " -> "))
            else
                for i = entry.start, entry["end"] do
                    local key = tostring(i)
                    local target = section:FindFirstChild(key)
                    if target then
                        local part = resolveTargetPart(target)
                        if part then
                            teleportToPartCFrame(root, part, char)
                        else
                            warn("No BasePart found in target for index:", key)
                        end
                    else
                        warn("Target index not found:", key, "in path:", table.concat(entry.path, " -> "))
                    end
                    task.wait(teleportDelay)
                end
            end
        else
            warn("Invalid entry configuration:", entry)
        end
    end

    -- After finishing a cycle, fire the AreaTeleport as requested previously
    local args = { "Wisteria Village" }
    local remoteFolder = game:GetService("ReplicatedStorage"):FindFirstChild("RemoteEvents")
    if remoteFolder then
        local areaTeleport = remoteFolder:FindFirstChild("AreaTeleport")
        if areaTeleport and areaTeleport.FireServer then
            pcall(function()
                areaTeleport:FireServer(unpack(args))
            end)
        else
            warn("AreaTeleport remote not found in ReplicatedStorage.RemoteEvents")
        end
    else
        warn("ReplicatedStorage.RemoteEvents not found")
    end
end

-- Main loop: run cycles indefinitely, restarting 1 second after each completed run
while true do
    runCycle()
    task.wait(loopDelayBetweenCycles)
end