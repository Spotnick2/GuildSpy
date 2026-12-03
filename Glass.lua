-- Glass.lua: this addon's instance of the "liquid glass" material.
--
-- The material lives in the embedded library LibGlass-1.0
-- (Libs\LibGlass-1.0, from github.com/Spotnick2/LibGlass through .pkgmeta
-- externals; the TOC loads it first). Material changes are LibGlass PRs, not
-- edits here. An instance, not the library itself: STYLE, the live setters and
-- the font registry are GuildSpy's own. Glass.MEDIA is the library's folder,
-- never our own art. Used by the log window.
--
-- Which material (#75): Glass UI's suite theme when GuildSpy follows it
-- (GlassUI docs/SUITE.md, "The contract"), else GuildSpy's own look, Pearl
-- (owner, 2026-12-03: "yes for Pearl as default"). Chosen once a session, at
-- GuildSpy's ADDON_LOADED: the TOC's OptionalDeps: GlassUI loads Glass UI
-- first, so its Suite is ready by then. A change in Glass UI takes a /reload.
-- GuildSpy never reads GlassUIDB.

local ADDON = ...
GuildSpy = GuildSpy or {}

GuildSpy.GLASS_LOOK = "pearl"           -- the own look
GuildSpy.GLASS_FALLBACK = "clean"       -- if the own look can't be built

-- One of Glass UI's Suite functions, if this Glass UI has it (API 1 exactly).
-- Raw reads only, so nothing of Glass UI's runs here.
function GuildSpy.SuiteFn(name)
    local G = rawget(_G, "GlassUI")
    local S = type(G) == "table" and rawget(G, "Suite")
    if type(S) ~= "table" or rawget(S, "API") ~= 1 then return nil end
    local fn = rawget(S, name)
    return type(fn) == "function" and fn or nil
end

-- The winning LibGlass copy now, not the one at file load: another addon's
-- newer copy may have loaded in between.
local function build(preset)
    local lib, minor = LibStub("LibGlass-1.0", true)
    if type(lib) ~= "table" then return nil, nil end
    local ok, inst = pcall(lib.New, lib, { preset = preset })
    return ok and type(inst) == "table" and inst or nil, minor
end

-- Builds GuildSpy.Glass and tells Glass UI what it built. Once: a second call
-- returns the instance already built.
function GuildSpy.GlassStart()
    if GuildSpy.Glass then return GuildSpy.Glass end
    local theme, report = GuildSpy.SuiteFn("Theme"), GuildSpy.SuiteFn("Report")
    if not report then theme = nil end          -- the contract needs both
    local preset
    if theme then
        local ok, answer = pcall(theme, ADDON)
        if ok and type(answer) == "table" and type(answer.preset) == "string" then preset = answer.preset end
    end
    local state = { api = 1, options = function() GuildSpy.Options.Open() end }
    local inst, minor
    if preset then
        inst, minor = build(preset)
        if inst then
            state.built = preset
        else
            state.reason = (type(minor) == "number" and minor < 11) and "library-too-old" or "build-failed"
        end
    end
    if not inst then
        local look = GuildSpy.GLASS_LOOK
        inst, minor = build(look)
        if not inst then look = GuildSpy.GLASS_FALLBACK; inst, minor = build(look) end
        GuildSpy.GlassLook = look
    else
        GuildSpy.GlassLook = preset
    end
    state.minor = minor
    GuildSpy.Glass = inst
    GuildSpy.GlassFollowing = state.built ~= nil
    if theme then pcall(report, ADDON, state) end
    return inst
end
