-- Script Quét Cấu Trúc Game (Dump Remotes & Paths)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local lines = {}

local function add(line)
    table.insert(lines, line)
end

add("=== THONG TIN GAME ===")
add("PlaceId: " .. tostring(game.PlaceId) .. " | JobId: " .. tostring(game.JobId))
add("Player: " .. tostring(LocalPlayer.Name))

-- 1. Quét ReplicatedStorage (ưu tiên thư mục Events hoặc các Remote)
add("\n=== REPLICATED STORAGE (REMOTES) ===")
local function scanRemotes(parent, prefix, depth)
    if depth > 4 then return end
    for _, child in ipairs(parent:GetChildren()) do
        local path = prefix .. "." .. child.Name
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") or child:IsA("BindableEvent") then
            add("[" .. child.ClassName .. "] " .. path)
        end
        if #child:GetChildren() > 0 then
            scanRemotes(child, path, depth + 1)
        end
    end
end

local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
if eventsFolder then
    scanRemotes(eventsFolder, "ReplicatedStorage.Events", 1)
else
    scanRemotes(ReplicatedStorage, "ReplicatedStorage", 1)
end

-- 2. Quét thuộc tính / thư mục liên quan tới túi & chỉ số của LocalPlayer
add("\n=== PLAYER STATS & CAPACITIES ===")
local function dumpChildren(obj, prefix, depth)
    if not obj or depth > 3 then return end
    for _, child in ipairs(obj:GetChildren()) do
        local path = prefix .. "." .. child.Name
        local valInfo = ""
        if child:IsA("ValueBase") then
            valInfo = " = " .. tostring(child.Value)
        elseif child:IsA("IntValue") or child:IsA("NumberValue") or child:IsA("StringValue") or child:IsA("BoolValue") then
            valInfo = " = " .. tostring(child.Value)
        end
        add("[" .. child.ClassName .. "] " .. path .. valInfo)
        dumpChildren(child, path, depth + 1)
    end
end

dumpChildren(LocalPlayer, "LocalPlayer", 1)

-- 3. Quét cấu trúc Honeycombs trong Workspace (chỉ lấy 1-2 ô mẫu để gọn)
add("\n=== WORKSPACE HONEYCOMBS SAMPLE ===")
local honeycombs = workspace:FindFirstChild("Honeycombs")
if honeycombs then
    add("Found workspace.Honeycombs (count: " .. tostring(#honeycombs:GetChildren()) .. ")")
    local sample = honeycombs:FindFirstChildOfClass("Model") or honeycombs:GetChildren()[1]
    if sample then
        dumpChildren(sample, "workspace.Honeycombs[" .. sample.Name .. "]", 1)
    end
else
    add("Khong thay workspace.Honeycombs")
end

-- 4. Quét Tool đang có trong Backpack hoặc Character
add("\n=== TOOLS ===")
local backpack = LocalPlayer:FindFirstChild("Backpack")
if backpack then
    for _, t in ipairs(backpack:GetChildren()) do
        if t:IsA("Tool") then
            add("[Backpack Tool] " .. t.Name)
            for _, sub in ipairs(t:GetDescendants()) do
                if sub:IsA("RemoteEvent") or sub:IsA("RemoteFunction") then
                    add("   -> (" .. sub.ClassName .. ") " .. sub:GetFullName())
                end
            end
        end
    end
end

local char = LocalPlayer.Character
if char then
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") then
            add("[Equipped Tool] " .. c.Name)
            for _, sub in ipairs(c:GetDescendants()) do
                if sub:IsA("RemoteEvent") or sub:IsA("RemoteFunction") then
                    add("   -> (" .. sub.ClassName .. ") " .. sub:GetFullName())
                end
            end
        end
    end
end

local fullOutput = table.concat(lines, "\n")

-- Tự động copy vào clipboard nếu executor hỗ trợ
local copied = false
if type(setclipboard) == "function" then
    pcall(function()
        setclipboard(fullOutput)
        copied = true
    end)
elseif type(toclipboard) == "function" then
    pcall(function()
        toclipboard(fullOutput)
        copied = true
    end)
end

print(fullOutput)
if copied then
    warn("[SCANNER] Da copy toan bo ket qua vao Clipboard! Chi can dan (Paste) vao khung chat gui cho minh.")
else
    warn("[SCANNER] Executor khong ho tro setclipboard. Hay mo Console (F9 / /console) de copy ket qua in ra.")
end
