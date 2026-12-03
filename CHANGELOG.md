# Changelog

## v1.2.0

The log window in Pearl glass, and GuildSpy steady through fights in instances.

- **Pearl glass.** The log window on its own (`/gspy log`, the minimap button) is now made of
  Pearl, the Glass addons' look, with a darker pane under the list for reading, in place of the
  guild roster's marble. With **Glass UI** installed, it takes the look Glass UI sets for the
  suite and is listed on Glass UI's settings page, where you can turn that off (a `/reload`
  applies it). In the guild window, GuildSpy's tab looks as before.
- **Guild details the game hides.** In some fights in an instance, the game can hide guild details
  from addons.
  - The **Professions tab** no longer runs into an error then. It keeps the list it last showed,
    or says it can't read the guild's members until the fight is over.
  - The **roster check** skips a look at the roster it can't read and tries again a minute later.
    A note it can't read keeps its last known text, and is never reported as edited.
- **Tabs under ElvUI or EllesmereUI.** GuildSpy's tabs beside the guild window now keep the same
  spacing as the skin's own tabs, instead of a fixed gap.
- **No build warning at login.** GuildSpy no longer warns when the game updates to a build it
  wasn't checked on: the game already flags out-of-date addons. `/gspy version` still shows the
  addon's version and the game's build.

## v1.1.2

A smaller saved file: the measuring tools are gone from the addon.

- **A lighter saved file.** GuildSpy no longer records a timeline of the guild roster at every
  login, which it kept for measuring the game and never showed. The `/gspy probe` commands, for
  the same measurements, are gone from the addon too. What GuildSpy saved that way is cleared at
  your next login; your guilds' history and settings are untouched.

## v1.1.1

A fix for the server hotfix of November 20.

- **GuildSpy works again in a guild on your own realm.** Since the server hotfix, the game no
  longer tells addons the realm's name, and GuildSpy stopped watching such a guild: no scans, no
  chat lines, no digest and no guild in the minimap tooltip. It now knows a guild by its name
  alone.
- **Your saved history carries over.** The first time you log in to the guild, what GuildSpy saved
  for it moves over, the guild's history and your "Accept reports from" setting included. It picks
  up where it left off, with no new baseline: changes made while it wasn't watching are found at
  the first scans, as after any time away. If your characters on two connected realms had saved
  the guild twice, under each realm's name, the more recently updated copy is the one that carries
  over, and the other is no longer shown.

## v1.1.0

The latest changes in the minimap button's tooltip, and a new icon.

- **Recent changes in the tooltip.** Hovering the minimap button now lists the guild's latest
  changes under the "New" line, newest first, with how long ago each happened: the last 5 by
  default, or 3, 10 or none (Options > AddOns > GuildSpy). It's the same tooltip in the minimap's
  addon list and in bar addons such as Titan Panel or ChocolateBar. Thanks to GregoryWW for asking.
- **Level-ups stay out of that list** unless you tick "Level-ups in the tooltip's list", so in a big
  guild they don't push out the joins, departures and promotions. Reaching the level cap always
  shows, and the "New" line still counts every level-up.
- **A new icon**: GuildSpy's own eye-and-shield logo replaces the spyglass on the minimap button,
  in the addon list and on the guild window's GuildSpy tab.
- **Account sync is a little sturdier.** When a lot arrives at once, what your other accounts send
  gets through first. And your other account's character is no longer ignored when it has the same
  name as yours on another realm.
- **Russian, Korean and Chinese clients:** the standalone log window's title (with the guild's
  name) now uses a font that has their letters.

## v1.0.3

A fix for high memory use.

- **Much less memory churn.** The game's addon memory list could show GuildSpy at 100 MB or more,
  still climbing, in a guild with a long log. It wasn't a leak: GuildSpy kept rereading its whole
  log and threw away the copies faster than the game cleaned them up. Most often when a guildmate's
  GuildSpy sent its reports, when your other account synced, and while the log window was open.
  Those passes now make far less waste: a guildmate's report costs a few KB instead of half a MB.
  Nothing else changes, and your saved log is untouched.

## v1.0.2

Quieter reports from guildmates.

- **No more old news in chat.** When a guildmate with GuildSpy logged in, chat could fill with
  their reports of joins, note changes and promotions from hours or days before, even ones you
  had seen yourself. Chat now shows a guildmate's report only when it's news to you, once per
  change, with when it happened ("Yesterday, reported by ..."). A report chat leaves out is still
  in the log, under Reports, one row per change as before.

## v1.0.1

A fix for a Lua error.

- **No more error on some guild messages.** The game sometimes hides a system message's text from
  addons. GuildSpy used to throw a Lua error when that happened (`Patterns.lua:79 ... a secret
  string value`). It now leaves that message out. The change itself is still logged, and the
  guild's event log can still say who made it. A hidden message of the day, or a hidden message
  from a guildmate's GuildSpy, is skipped the same way.

## v1.0.0

GuildSpy's guild tabs now match Glass UI's guild skin.

- **Glass UI's guild skin.** When Glass UI is installed and its guild skin is on, GuildSpy's tabs
  and its panel in the guild window take Glass UI's look. Without Glass UI, or with an older
  version, nothing changes. The standalone log window keeps its own glass.
- **LibGlass r11.** The glass looks the same; the library is current.
- **Client build 1.60.1.70532.** Checked against the current Forever client.

## v0.4.0

Fewer duplicates now that guildmates share what they see, and two more places to get GuildSpy.

- **One row per change.** When several guildmates (or several of your accounts) saw the same
  join, rank change or level-up, the log shows it once, and its tooltip says who else saw it. A
  late report of something you've already seen isn't marked new again. "Leveled from 6 to 10" and
  "reached level 10" are one row. Nothing is deleted.
- **LibGlass r10.** The glass looks the same; the library is current.
- **Also on Wago Addons and GitHub.** Each version is published on
  [Wago Addons](https://addons.wago.io/addons/ANz7YQ64) (the Wago app installs and updates it) and
  as a GitHub release that addon managers such as WowUp can read, as well as on CurseForge.

## v0.3.0

Who has which profession, in the guild window, and a cleaner glass. The Professions tab is new:
a profession without its icon, or a member under the wrong one, is worth a report.

- **Guild professions.** A Professions tab in the guild window lists who has which profession, as
  in retail: a heading per profession with its count and who's online, its members under it, show
  offline members, and a search. No skill levels or recipes: the server doesn't share them. Turn
  the tab off in the settings.
- **A cleaner glass** for the log window (LibGlass r6): thin rims, no grain, softer shine.

## v0.2.0

Sharing: between your own accounts, and with guildmates who use GuildSpy. Sharing gets its real
test on the Forever beta, between players: reports of what arrives, or doesn't, are welcome.

- **Sync between your accounts.** While another of your WoW accounts is online in the same guild,
  the two share their logs over Battle.net: what one saw while the other was offline shows up on
  both, marked with the character that saw it, and one chat line says how many arrived. Only ever
  within your current guild. Turn it off, and see which of your accounts last synced, in Options >
  AddOns > GuildSpy > Sharing.
- **Sharing with guildmates.** Guildmates with GuildSpy share what they saw over guild addon
  messages: what happened while you were offline arrives from whoever was online, marked "reported
  by" them, with its own Reports tab in the log. Your own observations only, never officer notes,
  the message of the day or the rank list. Choose in Options > AddOns > GuildSpy > Sharing whether
  their reports show in chat and the log, only the log, or not at all, and from which rank up.
  A guildmate's level-up you already saw yourself isn't kept twice.
- **No duplicate level-ups between your accounts.** When both saw the same level-up, only the most
  precise record is kept: "reached level 22" and "reached level 23", seen live on one, replace
  "leveled from 21 to 23" noticed later by the other. Duplicates already saved are cleaned up at
  login.
- **Reaching the level cap stands out**: "Ann Lee reached level 60, the level cap!" in gold, in chat,
  the login summary (listed before the other level-ups) and the log window, with a fanfare. Turn
  the sound off in the settings ("Sound at the level cap").
- **Notes in the log's tooltips.** Hover a row to see the member's note, and their officer note if
  your character can read officer notes.

## v0.1.0

The first release: know what's going on in your guild, live and while you were away.
`/gspy` for the commands. Found a bug? Report it on GitHub (the link is on the About page).

- **Know what's going on in your guild.** Joins, rejoins and leaves (kicked, and by whom),
  promotions and demotions with the officer who did them, rank changes, public note edits, officer
  note edits (only if you can read officer notes), level-ups, name changes, members back after two
  weeks or more, and a new message of the day.
- **Live, and while you were away.** Changes show in chat as they happen. At login, one short
  summary covers what changed since you last looked, on any character of your account.
- **A log window**, in the guild window (J) as a GuildSpy tab and on its own with `/gspy log` or
  the summary's [open log] link, styled like the guild roster: a line counting what's new, New and
  Earlier sections, class icons and colours, how long ago ("about" when the time is a guess; the
  tooltip says where it came from), filter by type, by time (today, 7 or 30 days) and by rank
  (for guilds that use ranks as raid teams: members in it now, who left it, and who moved in or
  out), search by name, and Mark all as read. `/gspy log 20` prints the last 20 in chat; `/gspy status` shows what
  GuildSpy knows.
- **Settings** in the game's Options > AddOns > GuildSpy (or `/gspy options`): the login summary
  on or off, from which level a level-up is reported, how long away counts as "back", and a chat
  line on or off for each type of change. An About page lists the commands.
- **A minimap button**, also in the minimap's addon list: left-click opens or closes the log,
  right-click opens the settings, and its tooltip shows your guild, who's online and what's new.
  Hide it in the settings or with `/gspy minimap`. **A key binding** to open the log, under the
  game's Key Bindings > GuildSpy (no key by default).
