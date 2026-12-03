-- Compat.lua: GuildSpy.API, the only route to client APIs that moved or may be
-- absent on Forever (Vanilla content on the Retail codebase). Nothing here is
-- put in _G. Helpers lifted from ..\Gnomesweeper\Compat.lua and
-- ..\AltStable\Compat.lua; lift more from there rather than rewriting them.
--
-- Guild API shapes are measured (docs/FOREVER-PROBE.md, 1.60.1.70338), and
-- this file is the only one that knows their positions: everything else gets
-- named structs from API.ReadRoster and API.ReadEventLog.

local ADDON = ...
GuildSpy = GuildSpy or {}
local API = {}
GuildSpy.API = API

-- The client build the notes and stubs describe: the API dump the tests check
-- against (C:\Projects\WoW\References\Forever\api\forever-api-1.60.1.71037.md).
GuildSpy.MEASURED_ON_BUILD = "1.60.1.71037"

-- The running client's "version.build", e.g. "1.60.1.71037".
function API.ClientBuild()
    local version, build = GetBuildInfo()
    if type(version) ~= "string" then return nil end
    return version .. "." .. tostring(build)
end

-- A frame from a client template, and whether the template made it: a missing
-- template returns a bare frame, so `proof` names a field the template sets.
-- Lifted from Gnomesweeper's API.SafeFrame.
function API.SafeFrame(ftype, parent, template, proof)
    local ok, f = pcall(CreateFrame, ftype, nil, parent, template)
    if ok and f then return f, (proof == nil) or f[proof] ~= nil end
    return CreateFrame(ftype, nil, parent), false
end

-- The level cap (#34): the expansion's max level, else the player's. Both are
-- in the 1.60.1.70338 dump; nil when neither answers a positive number. Asked
-- once per session: it only moves with a client update (a new session), and
-- every chat line and row asks for it.
local levelCap
function API.LevelCap()
    if levelCap then return levelCap end
    for _, name in ipairs({ "GetMaxLevelForPlayerExpansion", "GetMaxPlayerLevel" }) do
        local fn = rawget(_G, name)
        if type(fn) == "function" then
            local ok, v = pcall(fn)
            if ok and type(v) == "number" and v > 0 then levelCap = v; return v end
        end
    end
    return nil
end

-- The addon's version from its TOC, or "dev" for an unpackaged copy (the
-- packager replaces the "@" .. "project-version@" token in every file it ships,
-- so the check is for an "@", never for the whole token).
function API.AddOnVersion(addon)
    local ns = rawget(_G, "C_AddOns")
    local get = (type(ns) == "table" and ns.GetAddOnMetadata) or rawget(_G, "GetAddOnMetadata")
    if type(get) ~= "function" then return "dev" end
    local ok, v = pcall(get, addon, "Version")
    if not ok or type(v) ~= "string" or v == "" or v:find("@", 1, true) then return "dev" end
    return v
end

-- The player's full name, with the surname every Forever character has.
-- Lifted from AltStable's API.PlayerFullName (measured on 69977 and 70009): on
-- 70009+ the surname is UnitName's SECOND return, the slot documented as the
-- realm. A first return that already has a space is a whole name.
function API.PlayerFullName()
    local name, second = UnitName("player")
    if type(name) ~= "string" or name == "" then return nil end
    if name:find(" ") then return name end
    if type(second) == "string" and second ~= "" then
        return name .. " " .. second
    end
    return name
end

-- Every return of fn(...), packed with its count: tuples with nils in them
-- must never be measured with #.
function API.Pack(fn, ...)
    if type(fn) ~= "function" then return { n = 0, missing = true } end
    local function pack(ok, ...)
        return { n = select("#", ...), ok = ok, ... }
    end
    return pack(pcall(fn, ...))
end

-- Asks the server for a fresh roster. The global GuildRoster is gone on
-- Forever; C_GuildInfo.GuildRoster is the replacement (API dump line 1784).
function API.RequestRoster()
    local ns = rawget(_G, "C_GuildInfo")
    if type(ns) == "table" and type(ns.GuildRoster) == "function" then
        pcall(ns.GuildRoster)
        return true
    end
    return false
end

-- Whether this character can read officer notes. The global is gone; the
-- C_GuildInfo one returns a bool (API dump line 1773). nil: unknown.
function API.CanViewOfficerNote()
    local ns = rawget(_G, "C_GuildInfo")
    if type(ns) ~= "table" or type(ns.CanViewOfficerNote) ~= "function" then return nil end
    local ok, v = pcall(ns.CanViewOfficerNote)
    if not ok then return nil end
    return v == true
end

-- The guild's members as C_Club sees them (measured on 70338, docs/FOREVER-PROBE.md
-- section 9: guid, name, level, zone, memberNote, profession1ID/Name/Rank and
-- the same for 2), offline ones included. Every call guarded; {} when the
-- client has no guild club. Each is a copy of the fields GuildSpy reads, plus
-- gsOnline: its presence is Online, Away or Busy, as Blizzard's member list
-- counts online.
--
-- nil when the club can't be read now (#121): in combat in an instance the
-- member list, or a member's info, comes back a secret table (measured by
-- Parse Partout on 71139, its #46). A secret keeps its type, so it is tested
-- before any type(), ipairs, index or truth test, and a secret anywhere makes
-- the whole list unreadable: the caller keeps the last one, rather than an
-- empty or partial one.
local CLUB_FIELDS = { "guid", "name", "level", "zone", "memberNote", "presence",
                      "profession1ID", "profession1Name", "profession2ID", "profession2Name" }
function API.ClubMembers()
    local club = rawget(_G, "C_Club")
    if type(club) ~= "table" then return {} end
    local cid = API.Pack(club.GetGuildClubId)
    if API.IsSecret(cid[1]) then return nil end
    if not (cid.ok and cid[1]) then return {} end
    local ids = API.Pack(club.GetClubMembers, cid[1])
    if API.IsSecret(ids[1]) then return nil end
    local enum = rawget(_G, "Enum")
    local P = type(enum) == "table" and type(enum.ClubMemberPresence) == "table" and enum.ClubMemberPresence or {}
    local online = { [P.Online or 1] = true, [P.Away or 4] = true, [P.Busy or 5] = true }
    local out = {}
    for _, id in ipairs(ids.ok and type(ids[1]) == "table" and ids[1] or {}) do
        if API.IsSecret(id) then return nil end
        local info = API.Pack(club.GetMemberInfo, cid[1], id)
        local m = info[1]
        if API.IsSecret(m) then return nil end
        if info.ok and type(m) == "table" then
            local copy = {}
            for _, k in ipairs(CLUB_FIELDS) do
                local v = m[k]
                if API.IsSecret(v) then return nil end
                copy[k] = v
            end
            copy.gsOnline = online[copy.presence] == true
            out[#out + 1] = copy
        end
    end
    return out
end

-- Registers an event, reporting a refusal instead of throwing: an unknown name
-- throws on this client, and a false return is a refusal too (porting guide).
function API.RegisterEvent(frame, event)
    local ok, res = pcall(frame.RegisterEvent, frame, event)
    return ok and res ~= false
end

-- Whether an event payload is a secret value (#79). A secret string still
-- answers type() == "string", but indexing, comparing or truth-testing it
-- throws, so test this before any other touch.
function API.IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) == true
end

local function isGuid(v) return type(v) == "string" and v:find("^Player%-") ~= nil end

-- The guild's key: its name, and the name again as the second return. nil
-- while the client doesn't know yet, or out of a guild.
--
-- No realm (#104). Since the 2026-11-20 server hotfix GetRealmName() is "",
-- so the old "<name>-<realm>" key was nil for a guild on the player's own
-- realm and GuildSpy did nothing. GetGuildInfo's 4th return isn't read either:
-- a character on another connected realm may still get one while one on the
-- guild's own realm gets none, and two spellings would split one guild in two.
--
-- The name alone is enough: guild names are unique region-wide, like character
-- names (the owner, 2026-11-20), and a saved file and account sync never span
-- two regions. So no realm or ruleset (C_GameRules) is added: a reading that
-- failed once would split the guild.
function API.GuildKey()
    if not IsInGuild() then return nil end
    local name = GetGuildInfo("player")
    -- Unmeasured in combat in an instance, where C_Club goes secret (#121):
    -- a secret name passes type() and throws on the comparison.
    if API.IsSecret(name) or type(name) ~= "string" or name == "" then return nil end
    return name, name
end

-- Years, months, days, hours ago -> hours. A month is counted as 730 h; the
-- client may count calendar months, so totals can wobble by about a day at a
-- month boundary. Nothing may treat a small change in a large total as a login
-- (Roster's RETURN rule compares against the time since we last looked).
local function hours(y, m, d, h)
    return (y or 0) * 8760 + (m or 0) * 730 + (d or 0) * 24 + (h or 0)
end

-- Hours since the member was last online, nil when online; false: secret.
local function lastOnlineHours(i)
    local y, m, d, h = GetGuildRosterLastOnline(i)
    if API.IsSecret(y) or API.IsSecret(m) or API.IsSecret(d) or API.IsSecret(h) then return false end
    if y == nil and m == nil and d == nil and h == nil then return nil end   -- online: four nils
    return hours(y, m, d, h)
end

-- The whole roster, or nil and why it isn't complete. Measured (70338):
-- GetGuildRosterInfo returns 17 values in Retail's order, the GUID 17th, the
-- name "First Surname" with no realm, rankIndex 0-based (0 = Guild Master),
-- the officer note "" when this character can't view it (so it is reported
-- as nil here: unreadable is not empty). GuildControlGetRankName is 1-based.
--
-- Secrets (#119): the roster was measured not secret in town and in a party
-- instance, but not in a battleground or in raid combat. A secret keeps its
-- type, so each value is tested before any other touch. A secret note or
-- officer note is unreadable this scan (nil: Roster keeps the stored one); a
-- secret anywhere else refuses the scan with "secret", which the scanner
-- retries at the next poll without counting it as an incomplete roster.
function API.ReadRoster()
    -- Only "show offline members" ON was measured (70338): with it off the
    -- roster may list the online members only, and a diff would then take every
    -- offline member for a departure. Refuse; the shell tells the player. (The
    -- setting is Blizzard's guild window's, so GuildSpy doesn't flip it.)
    local showOffline = rawget(_G, "GetGuildRosterShowOffline")
    if type(showOffline) == "function" and showOffline() == false then return nil, "showOffline" end
    local total = GetNumGuildMembers()
    if API.IsSecret(total) then return nil, "secret" end
    if type(total) ~= "number" or total <= 0 then return nil, "no members yet" end
    local numRanks = GuildControlGetNumRanks()
    if API.IsSecret(numRanks) then return nil, "secret" end
    if type(numRanks) ~= "number" or numRanks <= 0 then return nil, "no ranks yet" end
    local ranks = {}
    for r = 1, numRanks do
        local rn = GuildControlGetRankName(r)
        if API.IsSecret(rn) then return nil, "secret" end
        if type(rn) ~= "string" then return nil, "rank " .. r .. " not loaded" end
        ranks[r] = rn
    end
    local canView = API.CanViewOfficerNote() == true
    local members, count = {}, 0
    for i = 1, total do
        local name, _, rankIndex, level, _, _, note, onote, online, _, class,
              _, _, _, _, _, guid = GetGuildRosterInfo(i)
        if API.IsSecret(name) or API.IsSecret(rankIndex) or API.IsSecret(level) or API.IsSecret(online)
            or API.IsSecret(class) or API.IsSecret(guid) then
            return nil, "secret"
        end
        if type(name) ~= "string" or name == "" or not isGuid(guid) or type(rankIndex) ~= "number" then
            return nil, "row " .. i .. " incomplete"
        end
        if members[guid] then return nil, "duplicate GUID at row " .. i end
        if rankIndex < 0 or rankIndex >= numRanks then return nil, "row " .. i .. " has a rank not loaded yet" end
        local away = nil
        if online ~= true then
            away = lastOnlineHours(i)
            if away == false then return nil, "secret" end
        end
        -- Unreadable this scan: nil, never "" (Roster keeps the stored note).
        if API.IsSecret(note) then note = nil else note = note or "" end
        if not canView or API.IsSecret(onote) then onote = nil else onote = onote or "" end
        members[guid] = {
            name = name, rank = rankIndex, level = level, class = class,
            note = note, onote = onote,
            online = online == true, lastOnlineHours = away,
        }
        count = count + 1
    end
    -- No MOTD here: C_GuildInfo.GetMOTD is protected in some state (#16), and
    -- pcall doesn't stop the block being blamed on us. The shell takes it from
    -- the GUILD_MOTD event instead.
    return { members = members, count = count, ranks = ranks, canViewOfficer = canView }
end

function API.QueryEventLog()
    if type(rawget(_G, "QueryGuildEventLog")) == "function" then pcall(QueryGuildEventLog) end
end

-- The server's guild event log, oldest first, capped at 100 (measured). Names
-- are nil until the burst of GUILD_EVENT_LOG_UPDATE has settled: read it only
-- after that. Ages are whole hours (years/months/days/hours ago).
function API.ReadEventLog()
    local n = GetNumGuildEvents()
    local out = {}
    for i = 1, (type(n) == "number" and n or 0) do
        local kind, p1, p2, rank, y, m, d, h = GetGuildEventInfo(i)
        if type(kind) == "string" then
            out[#out + 1] = { kind = kind, p1 = p1, p2 = p2, rank = rank, ageHours = hours(y, m, d, h) }
        end
    end
    return out
end
