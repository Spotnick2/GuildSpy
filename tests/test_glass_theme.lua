-- The log window's material (#75): Glass UI's suite theme when GuildSpy
-- follows it, else GuildSpy's own look, Pearl. The fake below is the contract
-- (GlassUI docs/SUITE.md, "The contract"): Suite.API 1, Theme(addon) returns
-- { name, preset } or nil and a reason, Report(addon, state) returns nothing.
-- The material is the real embedded LibGlass's.
dofile("tests/wow_stubs.lua")
dofile("tests/harness.lua")

-- A Glass UI that records Theme and Report; `over` replaces Suite fields
-- (false for "not a function").
local function fakeGlassUI(over)
    local calls = { theme = {}, report = {} }
    local S = { API = 1 }
    function S.Theme(addon)
        calls.theme[#calls.theme + 1] = addon
        return { name = "pearl", preset = "pearl" }
    end
    function S.Report(addon, state) calls.report[#calls.report + 1] = { addon = addon, state = state } end
    for k, v in pairs(over or {}) do S[k] = v end
    return { Suite = S }, calls
end

local function load(glassUI)
    rawset(_G, "GlassUI", glassUI)
    loadAddon()
    return GuildSpy.Glass
end

do  -- Without Glass UI: the own look, Pearl.
    local g = load(nil)
    check(type(g) == "table" and type(g.Apply) == "function", "no Glass UI: an instance is built")
    eq(g.preset, "pearl", "...of the own look, Pearl")
    eq(GuildSpy.GlassLook, "pearl", "...and says so")
    eq(GuildSpy.GlassFollowing, false, "...not following")
    check(GuildSpy.GlassStart() == g, "a second start keeps the same instance")
end

do  -- Following: the suite's preset, reported.
    local glassUI, calls = fakeGlassUI()
    local g = load(glassUI)
    eq(#calls.theme, 1, "following: Theme asked once")
    eq(calls.theme[1], "GuildSpy", "...for GuildSpy")
    eq(g.preset, "pearl", "...the suite's Pearl built")
    eq(GuildSpy.GlassFollowing, true, "...following")
    eq(#calls.report, 1, "...one report")
    local r = calls.report[1]
    eq(r.addon, "GuildSpy", "...for GuildSpy")
    eq(r.state.api, 1, "...api 1")
    eq(r.state.built, "pearl", "...built = the preset")
    eq(r.state.reason, nil, "...no reason")
    check(type(r.state.minor) == "number" and r.state.minor >= 11, "...LibGlass's MINOR, 11 or later")
    check(type(r.state.options) == "function", "...a function opening the options")
    check(pcall(r.state.options), "...which runs")
    GuildSpy.GlassStart()
    eq(#calls.theme + #calls.report, 2, "a second start asks and reports nothing again")
end

do  -- A suite preset other than the own look: built as told.
    local glassUI, calls = fakeGlassUI({ Theme = function() return { name = "clean", preset = "clean" } end })
    local g = load(glassUI)
    eq(g.preset, "clean", "the suite's Clean: built")
    eq(calls.report[1].state.built, "clean", "...and reported")
end

do  -- Not following: the own look, reported as such.
    local glassUI, calls = fakeGlassUI({ Theme = function() return nil, "not-following" end })
    local g = load(glassUI)
    eq(g.preset, "pearl", "not following: the own look")
    eq(GuildSpy.GlassFollowing, false, "...not following")
    eq(#calls.report, 1, "...still reported")
    eq(calls.report[1].state.built, nil, "...built = nil (the own look)")
    eq(calls.report[1].state.reason, nil, "...no failure")
end

do  -- A preset this LibGlass can't build: the own look, and why.
    local glassUI, calls = fakeGlassUI({ Theme = function() return { name = "frost", preset = "frost" } end })
    local g = load(glassUI)
    eq(g.preset, "pearl", "an unknown preset: the own look")
    eq(calls.report[1].state.built, nil, "...built = nil")
    eq(calls.report[1].state.reason, "build-failed", "...reason build-failed")
end

-- Anything else is no Glass UI: nothing asked, nothing reported, the own look.
local absent = {
    { "Suite API 2", function() return fakeGlassUI({ API = 2 }) end },
    { "Suite API \"1\"", function() return fakeGlassUI({ API = "1" }) end },
    { "no Report", function() return fakeGlassUI({ Report = false }) end },
    { "no Theme", function() return fakeGlassUI({ Theme = false }) end },
    { "Suite not a table", function() return { Suite = "x" }, { theme = {}, report = {} } end },
    { "GlassUI not a table", function() return 5, { theme = {}, report = {} } end },
}
for _, case in ipairs(absent) do
    local glassUI, calls = case[2]()
    local g = load(glassUI)
    eq(#calls.theme + #calls.report, 0, case[1] .. ": nothing asked or reported")
    eq(g.preset, "pearl", case[1] .. ": the own look")
end

do  -- Only raw reads of Glass UI.
    local glassUI = setmetatable({}, { __index = function() error("read through GlassUI's metatable") end })
    check(pcall(load, glassUI), "a GlassUI whose reads throw: loads")
    eq(GuildSpy.Glass.preset, "pearl", "...with the own look")
end

-- A failing Theme or Report never stops the build.
local failing = {
    { "Theme throws", { Theme = function() error("boom") end } },
    { "Theme returns a string", { Theme = function() return "pearl" end } },
    { "Theme returns a numeric preset", { Theme = function() return { preset = 5 } end } },
}
for _, case in ipairs(failing) do
    local glassUI, calls = fakeGlassUI(case[2])
    local g = load(glassUI)
    eq(g.preset, "pearl", case[1] .. ": the own look")
    eq(#calls.report, 1, case[1] .. ": reported")
    eq(calls.report[1].state.built, nil, case[1] .. ": built = nil")
    eq(calls.report[1].state.reason, nil, case[1] .. ": no build was tried, so no failure")
end
do
    local glassUI = fakeGlassUI({ Report = function() error("boom") end })
    local ok = pcall(load, glassUI)
    check(ok and GuildSpy.Glass.preset == "pearl", "Report throws: loads, Pearl built")
end

do  -- A winning LibGlass older than r11 (no Pearl): Clean, "library-too-old".
    local glassUI, calls = fakeGlassUI()
    load(glassUI)
    -- A stand-in r10 as the winning copy: the real one checks its MINOR
    -- against the copy that loaded, so its own New can't play an older one.
    local M = "LibGlass-1.0"
    local realLib, realMinor = LibStub.libs[M], LibStub.minors[M]
    local old = {}
    function old:New(opts)
        if opts and opts.preset == "pearl" then error("unknown preset pearl") end
        return { preset = opts and opts.preset or "classic" }
    end
    LibStub.libs[M], LibStub.minors[M] = old, 10
    GuildSpy.Glass = nil
    calls.report = {}
    local g = GuildSpy.GlassStart()
    LibStub.libs[M], LibStub.minors[M] = realLib, realMinor
    eq(g.preset, "clean", "an old LibGlass: the own look falls back to Clean")
    eq(GuildSpy.GlassLook, "clean", "...and says so")
    eq(calls.report[1].state.reason, "library-too-old", "...reported library-too-old")
    eq(calls.report[1].state.minor, 10, "...with its MINOR")
end

do  -- The log window: the chosen instance, the reading pane, no marble.
    local glassUI = fakeGlassUI()
    local g = load(glassUI)
    local applied
    local realApply = g.Apply
    g.Apply = function(...) applied = true; return realApply(...) end
    WoW.fire("PLAYER_LOGIN")
    WoW.slash("/gspy log")
    local T = GuildSpy._test.UI
    local win, panel = T.window(), T.panel()
    check(applied and win.glass ~= nil, "the window is made of the instance built at load")
    check(win.pane ~= nil and win.pane:IsShown(), "...with its reading pane")
    eq(table.concat(win.pane._color, ","), table.concat(GuildSpy.UI.PANE, ","), "...in the reading colour")
    check(#(win.pane._masks or {}) == 1, "...masked to the glass's rounded shape")
    local p, rel, rp, x, y = win.pane:GetPoint(1)
    check(p == "TOPLEFT" and rel == win.content and x == 0
          and y == -(GuildSpy.UI.LIST_Y - GuildSpy.UI.PANE_ABOVE), "...from just above the list")
    check(panel:GetParent() == win.content and not panel.bg:IsShown(), "...and no marble over it")
end

rawset(_G, "GlassUI", nil)
done("test_glass_theme")
