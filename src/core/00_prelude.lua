-- ============================================================================
-- MODULE: core/00_prelude.lua
-- Сервисы Roblox, LocalPlayer и PlayerGui.
-- ============================================================================
local Players, RunService, TweenService, UserInputService, CollectionService, Lighting, LocalPlayer, PlayerGui = (function()
--[[
    RWEESNE v2.0  —  clean rewrite for ROB RUSH
    Features: Player ESP, Cash ESP (cropped banknote icon + level-3 respawn timer), Resource ESP,
              Aimlock, Silent Aim, Auto Fire, Trigger Bot, Rapid Fire,
              No Spread, No Recoil, Spin, Anti-Aim, Speed, Auto Arrest, Auto Loot,
              Car Fly, Freecam, 4:3 aspect ratio, Alerts, Configs,
              local bank-cash respawn timer, explicit RRWeaponVisuals Chams, Custom Sky/Fog,
              press-reactive controls, spring-drag glass menu + island.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")


return Players, RunService, TweenService, UserInputService, CollectionService, Lighting, LocalPlayer, PlayerGui
end)();
