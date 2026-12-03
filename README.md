# GuildSpy

**Know what's going on in your guild.** Who joined, who left, who got promoted, who levelled and who
came back: live while you play, and in one short summary when you log in. And who in the guild has
which profession, in the guild window.

For **World of Warcraft: Forever**.

[Download on CurseForge](https://www.curseforge.com/wow/addons/guildspy) ·
[Wago](https://addons.wago.io/addons/ANz7YQ64) ·
[GitHub releases](https://github.com/Spotnick2/GuildSpy/releases) ·
[Report a bug](https://github.com/Spotnick2/GuildSpy/issues/new/choose) ·
[What's new](https://github.com/Spotnick2/GuildSpy/blob/main/CHANGELOG.md)

A guild changes while you're away. People join, quit or get kicked, officers move members between
ranks, notes get rewritten, and that rogue who vanished a month ago is suddenly back online. The
game tells you some of this in chat if you happen to be online when it happens, and the rest
nowhere at all. GuildSpy watches the roster and tells you.

![The log window, in the guild window's GuildSpy tab](https://raw.githubusercontent.com/Spotnick2/GuildSpy/main/docs/screenshots/log-window.png)

It is the informational half of Guild Roster Manager and nothing else. **GuildSpy only reads.** It
never changes a rank, a note or a member. It shares two ways, and both can be turned off: your
log goes to your other accounts (with the guildmates' reports it holds), and only what this
character saw itself goes to guildmates who use GuildSpy.

## What it tells you

- **Joins, rejoins and departures.** Whether someone left on their own or was kicked, and by whom.
  A rejoin says when they left and at what rank.
- **Promotions and demotions**, with the officer who did them when the game says so.
- **Changes to the guild's ranks**: a rank renamed, added or removed.
- **Note edits.** Public notes, and officer notes if your character can read them.
- **Level-ups.** From level 10 by default, plus every tenth level. Reaching the level cap gets its
  own gold line and a fanfare (the sound can be turned off).
- **Name changes.**
- **Members back after a long absence**: two weeks away by default.
- **A new message of the day.**
- **What you missed while offline**, from your other accounts and from guildmates with GuildSpy who
  were online at the time.
- **Who has which profession**, in a Professions tab in the guild window.

## Live, and while you were away

While you're online, each change shows as one line in chat as it happens.

When you log in, you get one short summary of what changed since anyone on your account last
looked: the counts, then the most important changes first (membership, then ranks, then notes,
then levels). Click **[open log]** for the rest. Switching characters or `/reload` doesn't repeat it.

## The log window

Open it from the **GuildSpy tab in the guild window** (J), with `/gspy log`, the minimap button, or
a key binding. In the guild window it's styled like the guild roster, and with **Glass UI**
installed and its guild skin on, GuildSpy's tabs and panel take Glass UI's look. On its own, the
window is made of **Pearl glass**, the Glass addons' look, with a darker pane under the list for
reading. With Glass UI installed, it takes the look Glass UI sets for the suite, and you can turn
that off on Glass UI's settings page (a `/reload` applies it).

![The log window on its own, from /gspy log or the minimap button](https://raw.githubusercontent.com/Spotnick2/GuildSpy/main/docs/screenshots/log-standalone.png)

- **What's new at a glance:** a line counting what changed since you last looked, with New and
  Earlier sections. **Mark all as read** when you're done.
- **Filter by type:** Members, Ranks, Notes, Levels, MOTD, and **Reports** (what guildmates told you).
- **Filter by time:** today, the last 7 or 30 days, or all history.
- **Filter by rank:** handy when your guild uses ranks as raid teams. A rank shows who is in it
  now, who left from it, and who moved in or out of it.
- **Search** by name, officer, rank or note text.
- **Class icons and colours**, and how long ago each change happened. Hover a row for the exact
  time, where GuildSpy learned it, and the member's notes (the officer note only if you can read it).

## The minimap button

Hover it for your guild at a glance: how many members are online, what's new since you last looked
at the log, and the **latest changes**, newest first, with how long ago each happened. Level-ups
stay out of that list unless you ask for them (reaching the level cap always shows), so in a big
guild the joins, departures and promotions aren't buried under level-ups. The same tooltip shows in
the minimap's addon list and in bar addons such as Titan Panel or ChocolateBar.

Left-click opens or closes the log, right-click opens the settings, and you can drag it around the
minimap.

## Guild professions

A **Professions** tab in the guild window (J), under the GuildSpy tab, lists who in the guild has
which profession, like retail's guild profession view: a heading per profession with how many have
it and how many are online, opening onto its members (level, class, name, zone or last online,
rank, note), with "Show offline members" and a name search. There are no skill levels and no
recipe browser: Forever's server doesn't share them.

![The Professions tab in the guild window](https://raw.githubusercontent.com/Spotnick2/GuildSpy/main/docs/screenshots/professions.png)

## Settings

In the game's **Options > AddOns > GuildSpy**, or with `/gspy options`:

- **Login summary**, on or off.
- **Level-ups:** every level, from level 10, 20 or 40, or only every tenth level.
- **Back after a long absence:** away 7, 14, 30 or 60 days or more.
- **Sound at the level cap**, on or off.
- **Guild professions tab**, shown or hidden (shown by default).
- **Minimap button**, shown or hidden. It's also in the minimap's addon list.
- **Recent changes in the minimap button's tooltip:** none, or the last 3, 5 (the default) or 10.
- **Level-ups in the tooltip's list**, off by default. Reaching the level cap shows either way.
- **Chat lines:** on or off for each type of change. The login summary and the log window always
  keep everything.

Under **Options > AddOns > GuildSpy > Sharing**:

- **Sync with my other accounts**, on or off. While another of your WoW accounts is online in the
  same guild, the two share their logs over Battle.net, so what one saw while the other was offline
  shows up on both. Only ever within your current guild. The page shows which of your accounts last
  synced, and when.
- **Share with guildmates**, on or off (on by default, as GRM). What you saw yourself goes to
  guildmates with GuildSpy, and what they saw while you were offline comes to you, marked with who
  reported it. Best effort: only from guildmates online at the time. Never officer notes, the
  message of the day or the rank list.
- **Guildmates' reports**: in chat and in the log, only in the log, or never. Chat shows only
  changes you didn't already have, with when they happened, at most five lines at a time. In the
  log they also have their own **Reports** tab.
- **Accept reports from**: every rank, or a rank and up.

The key binding is under **Key Bindings > GuildSpy**, with no key set by default.

## Commands

| Command | What it does |
|---|---|
| `/gspy` or `/guildspy` | The list of commands |
| `/gspy log` | Open the log window |
| `/gspy log 20` | Print the last 20 changes in chat |
| `/gspy options` | The settings |
| `/gspy minimap` | Show or hide the minimap button |
| `/gspy status` | What GuildSpy knows about your guild |
| `/gspy scan` | Look at the roster now |
| `/gspy rebaseline` | Start over from the current roster (the log is kept) |
| `/gspy version` | The addon's version and the game's build |

## Good to know

- **It starts from today.** The first time GuildSpy sees your guild, it takes a snapshot and reports
  nothing. Changes are reported from then on.
- **It compares what it has seen.** If someone joins and leaves while nobody on your account is
  online, GuildSpy never sees them. A note edited twice in that time shows as one change.
- **Who did it** comes from the game's own messages and the guild's event log. When neither says,
  GuildSpy doesn't guess. A departure it can't explain reads "is no longer in the guild", never
  "left" or "kicked".
- **Officer notes stay private.** They show only on a character that can read them: in the window,
  and in chat as they change, if you keep that chat line on (it's a setting). If you lose the
  right, they disappear from the window at once.
- **One log for your account.** Every character on your account shares it. It keeps up to 180 days
  and 1,500 changes per guild, for up to 5 guilds.
- **Light on the game.** It asks the server for the roster once a minute, the same request the
  guild window makes.
- **Some fights hide guild details.** In some fights in an instance, the game can hide guild
  details from addons. GuildSpy skips a look at the roster it can't read and tries again a minute
  later. A note it can't read keeps its last known text, and is never reported as edited. The
  Professions tab keeps the list it last showed, or says it can't read the guild's members until
  the fight is over.
- **Your accounts sync completely, but only together.** Two of your accounts share their logs only
  while both are online, in the same guild.
- **Professions come from the game's member list**, for every member, offline ones too, with no
  extra request to the server. The server shares no skill levels and no recipes, so neither does
  the tab.
- **Guildmates' reports are best effort.** They come only from guildmates online with GuildSpy, each
  marked with who reported it, and only what that guildmate saw themselves. Never officer notes,
  the message of the day or the rank list. Turn sharing off, or choose whose reports you take, under
  Sharing.

## Found a bug? Have an idea?

GuildSpy is made and tested by one person in one guild, so **your reports are how problems in other
guilds get found**: [open an issue](https://github.com/Spotnick2/GuildSpy/issues/new/choose). A Lua
error (turn them on with `/console scriptErrors 1`, or use BugSack) and the output of
`/gspy status` help the most. Ideas are welcome too.

Especially worth a report: what arrives from guildmates (or doesn't) and anything odd in
"reported by" lines; a profession without its icon, or a member missing or under the wrong
profession in the **Professions tab**; with Glass UI's guild skin on, a GuildSpy tab or panel
that doesn't match it; and, with a skin such as ElvUI or EllesmereUI, GuildSpy's tabs spaced
differently from the guild window's.

## Credits

- **The idea** is the informational side of
  [Guild Roster Manager](https://www.curseforge.com/wow/addons/guild-roster-manager): what it
  watches and how. No code is copied.
- **Libraries**, embedded under their own licences: LibStub, CallbackHandler-1.0,
  LibDataBroker-1.1, LibDBIcon-1.0 and ChatThrottleLib. Their authors and licences are listed in
  [LICENSE](https://github.com/Spotnick2/GuildSpy/blob/main/LICENSE).
- **The glass** is LibGlass, the material shared by the Glass addons. With Glass UI installed, the
  guild tabs follow its guild skin and the log window its suite look (optional, never required).
- **Account sync** is LibAccountSync, shared with AltStable.

## Development

Lua 5.1 on Forever's Retail API, with no build step. `pwsh tests\run.ps1` runs the tests, and CI
runs them on every pull request, with a packaging check. The design is
[docs/PLAN.md](https://github.com/Spotnick2/GuildSpy/blob/main/docs/PLAN.md). The working notes for
contributors (and AI agents) are in
[AGENTS.md](https://github.com/Spotnick2/GuildSpy/blob/main/AGENTS.md).

## Licence

MIT: see [LICENSE](https://github.com/Spotnick2/GuildSpy/blob/main/LICENSE). Embedded libraries keep
their own licences.
