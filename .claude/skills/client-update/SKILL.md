---
name: client-update
description: Handle a new WoW Forever client build for GuildSpy. A build with the same Interface is a diff, checked centrally - verify only the names it removed or changed. An Interface bump is the full re-check - re-measure the guild shapes and prepare the bump PR. Use when the owner says there is a new build/API bump, "apidump done", "new api build", an Interface bump, or an upstream issue names an API the diff changed.
version: 2.0.0
allowed-tools: [Bash, Read, Edit, Write, Grep, Glob]
---

# A new Forever client build

## First: which case is it? (#117)

The shared rule is the root `C:\Projects\WoW\CLAUDE.md`, "Forever API reference and new client
builds": **a new build is a diff; only an Interface bump is a full re-check.** Blizzard ships a
build twice a week or more (22 from 69977 to 71139, all Interface 16001).

- **Same Interface** (the fourth value of `GetBuildInfo()` didn't change): the root session dumps,
  converts and diffs it with the shared `forever-api-dump` skill
  (`C:\Projects\WoW\.claude\skills\forever-api-dump\SKILL.md`). This repo is touched only when it
  uses a name the diff removed or changed, and that arrives as an upstream issue. Verify **that
  name** (the check below), fix what it breaks, and record the finding with its build in
  `docs/FOREVER-PROBE.md`. Nothing else is re-measured and there is no bump PR. `tests/kit.pin`
  moves only when verifying that name needs the build's kit data.
- **Interface bump** (a new `## Interface:` for the TOC): the full routine below, even when the
  diff is empty.

Nothing in the addon records or announces the build it was checked on: there is no build
constant and no login warning. `/gspy version` shows the running client's build for bug reports.

## Checking a name the diff changed (either case)

GuildSpy's surface is the guild API (`GetGuildRosterInfo`, `GetGuildRosterLastOnline`,
`GetNumGuildMembers`, `GuildControlGetRankName`, `GetGuildEventInfo`, `C_GuildInfo.*`,
`C_Club.*`), the `GUILD_*` and `CHAT_MSG_SYSTEM` events, the `ERR_GUILD_*` strings, and
frames/fonts. Grep `*.lua` and `tests/` for the name. A removed or re-signatured function we call
is a bug to fix, not a note. The stubs in `tests/wow_stubs.lua` copy the dump's signatures: change
them with the code, or a broken call passes.

## The full routine (Interface bump)

| Step | Who | What |
|---|---|---|
| 1-2. Dump, convert, diff | owner + you | the shared `forever-api-dump` skill |
| 3. Check | you | every changed name, as above |
| 4. Re-measure | **owner** runs the probe; you read it | the guild shapes |
| 5. Bump PR | you | the edits, tests, branch, PR (commit/push only when asked) |

### 4. Re-measure the guild shapes

The legacy guild globals are in the dump by name only, so a changed tuple order shows up nowhere
else. `pwsh Tools\deploy.ps1 -Probe`, then ask the owner to run `/fp steps gs guild` on the new
client (it ends with a `/reload`). Read `GuildSpyProbeDB.dump` in `SavedVariables\GuildSpyProbe.lua`
yourself and compare it with `docs/FOREVER-PROBE.md`. Record what changed, with its build.

### 5. The bump PR

Branch `interface-<interface>` from `main`:

1. `GuildSpy.toc` (and any other TOC the package ships): `## Interface:`.
2. `tests/wow_stubs.lua`: `WoW.build` (what `GetBuildInfo` answers), the new Interface in its
   fourth value.
3. `tests/kit.pin`: `build=` to the new build. The kit needs that build's `data/forever-<build>/`
   (the forever-api-dump skill's step 4); bump `sha=` to a kit commit that has it if the pinned one
   doesn't, and copy the kit's `bootstrap/` files into `tests/` with it (WowTestKit's
   `docs/MIGRATING.md`). `pwsh tests/kit.ps1 -Compare HEAD` shows what the bump changed.

Then `pwsh tests\run.ps1` green, `pwsh Tools\deploy.ps1`, a `/reload` in game. Commit, push and
open the PR (`Closes #N`) **only when the owner asks**: the owner runs every review.

Addon-agnostic findings about the new build go in
`C:\Projects\WoW\References\Docs\PORTING-TBC-TO-FOREVER.md`, not here.
