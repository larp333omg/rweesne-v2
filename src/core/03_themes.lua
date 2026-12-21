-- ============================================================================
-- MODULE: core/03_themes.lua
-- Палитры тем оформления (Violet, Dark, AMOLED, Glass, Midnight).
-- ============================================================================
local THEME_ORDER = (function()
-- ============================================================================
-- THEMES (classic design: Violet default, old palette + alpha/blur fields)
-- ============================================================================
local function makeTheme(bg, sidebar, element, stroke, text, sub, accent, off, bgA, sideA, elemA, blur)
    return {
        Background = Color3.fromRGB(table.unpack(bg)), Sidebar = Color3.fromRGB(table.unpack(sidebar)),
        Element = Color3.fromRGB(table.unpack(element)), Input = Color3.fromRGB(table.unpack(bg)),
        Stroke = Color3.fromRGB(table.unpack(stroke)), Text = Color3.fromRGB(table.unpack(text)),
        SubText = Color3.fromRGB(table.unpack(sub)), Accent = Color3.fromRGB(table.unpack(accent)),
        AccentText = Color3.fromRGB(250, 246, 255), Off = Color3.fromRGB(table.unpack(off)),
        Danger = Color3.fromRGB(255, 95, 105), Success = Color3.fromRGB(95, 230, 140),
        BgAlpha = bgA, SidebarAlpha = sideA, ElementAlpha = elemA, Blur = blur,
        WindowAlpha = bgA, InputAlpha = 0.35, StrokeAlpha = 0.5,
    }
end
Themes = {
    Dark = makeTheme({18, 18, 22}, {23, 23, 28}, {30, 30, 36}, {45, 45, 54}, {235, 235, 240}, {140, 140, 152}, {110, 170, 255}, {55, 55, 64}, 0, 0.3, 0, 16),
    AMOLED = makeTheme({0, 0, 0}, {6, 6, 8}, {15, 15, 18}, {36, 36, 42}, {240, 240, 245}, {130, 130, 142}, {110, 170, 255}, {42, 42, 48}, 0, 0.2, 0, 16),
    Glass = makeTheme({24, 32, 46}, {34, 44, 62}, {52, 66, 90}, {170, 195, 230}, {245, 248, 255}, {175, 190, 215}, {130, 205, 255}, {90, 106, 136}, 0.45, 0.62, 0.55, 30),
    Midnight = makeTheme({12, 15, 26}, {16, 20, 34}, {22, 27, 44}, {38, 46, 72}, {225, 232, 250}, {125, 138, 170}, {120, 140, 255}, {46, 54, 84}, 0, 0.3, 0, 16),
    Violet = makeTheme({18, 14, 26}, {23, 18, 34}, {31, 25, 45}, {52, 42, 76}, {240, 232, 250}, {150, 136, 172}, {176, 120, 255}, {58, 48, 84}, 0, 0.3, 0, 16),
}
local THEME_ORDER = {"Violet", "Dark", "AMOLED", "Glass", "Midnight"}



return THEME_ORDER
end)();
