# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working
with code in this repository. It is a **router**, not a knowledge base:
detailed system documentation lives under `docs/` and is loaded on demand
via the task-routing table below, not kept permanently in context.

## What this is

**WeintCodex — Forever Edition** is a World of Warcraft **Forever** addon:
a raid guide & guild intelligence system (raids and dungeons with
per-role information, raid roster/calendar, character management, group
check, materials tracking, Companion bridge).

Comments and in-game UI text are in German; Lua identifiers are in
English/mixed. There is no build step, package manager, or runtime test
suite — pure WoW addon Lua, loaded directly by the game client per
`WeintCodex.toc`. Two offline Lua 5.1 checks live under `.github/tests/`.

It grew out of the Mists of Pandaria addon (`daddler/WeintCodex`) **by
removal, not by rewrite** — the same way `Companion-Forever` grew out of
`WeintCompanion`. The old addon keeps its own repository and its own
release channel.

## Role in the ecosystem

WeintCodex is one of three sibling repos that together form the Weint
ecosystem:

```
Codex-Forever (this repo, in-game Lua)
    ↕ SavedVariables file (no network)     ↔  Companion-Forever (desktop app)
                                                    ↕ HTTP :8765
    ← clipboard (WCIMPORT string)           ←  WeintCodex Bot (Discord bot)
```

- **Codex-Forever** (this repo) — the in-game addon.
- **Companion-Forever** — installs/updates this addon, bridges it to
  Discord, and is the **authoritative host for every cross-repo data
  contract** (see routing table — most "how does X sync" answers live in
  `../Companion-Forever/docs/*.md`, a sibling checkout).
- **WeintCodex Bot** — Discord bot backend; talks to this addon only
  indirectly, via a `WCIMPORT:` string a player pastes in, or via the
  Companion relaying it.

**This addon never talks to the bot or the network directly.** Everything
arrives either through `WeintCodex_SavedData`/`WeintCompanionDB`/
`WeintCompanionInboxDB` (the SavedVariables files the Companion also
reads/writes), through `data/companion_live.lua` (which the Companion
rewrites), or through a copy-pasted `WCIMPORT:` string.
**One exception inside the game, since 6.18.0.0 and only on request:**
auction prices (`ui/auctionshare.lua`, two switches – off by default until
6.26.11.1, on by default with `ahPrices` since 6.26.12.0 at the owner's request).
With „Mit der Gilde teilen“ WeintCodex sends and receives prices as addon
messages to the guild (prefix `WCAH`); with „Preise aus ForeverGuide
übernehmen“ it joins ForeverGuide's hidden channel and **only listens** –
it never sends there. **Second exception since 6.32.0.0, also on request:**
departure times of boats/zeppelins/tram (`ui/route.lua`, prefix `WCRT`,
switch `questarrow.shareTimes`, on by default) go to guild and group as
addon messages – only the measured timetable phase, never position or name.
**Third exception – removed in 1.0.8.5** (owner: „Layer Swap ist nicht mehr
möglich, nimm das raus“): „Layer wechseln“ (`ui/layer.lua`, 6.62.0.0–1.0.8.4,
channel `layer`, prefix `LayerSwap`) is gone; nothing is sent there any more.
**Fourth exception since 6.82.0.0, on request („stilles Teilen mit der
Gilde“, `ui/gatheratlas.lua`):** Sammel-Atlas nodes, prefix `WCGA`, guild
only, only map id, object id, coordinates (and the node kind), switch
`gatherShare`, active only with the atlas on.
**Fifth exception since 6.89.0.0, on request (Bestenlisten der Flugspiele,
`ui/flightgames.lua`):** prefix `WCFG`, guild only, only game, score, flight
node IDs and duration; switch `flightGamesShare`.
**Sixth exception since 6.129.0.0, on request („sowas wie Profession Master“,
`modules/proftools.lua`):** prefix `WCPR`, guild only, only profession key,
skill rank/max and the spell IDs of learned recipes (plus a bare `Q` to ask
for them); since 6.143.0.0 also vendors seen for profession reagents
(`V|item|map|x|y|price|qty|name|title`); switch `SavedData.profShare`, on by
default, toggled on the page.
**Seventh exception since 1.10.13.0, on request („Daten müssen still mit
allen anderen Usern geteilt werden, nur die Messdaten“, `ui/bossshare.lua`):**
prefix `WCBM`, to guild, group and the hidden own channel `WCBossmod` (joined
after login, removed from every chat frame; since 1.1.5.0, like `FGLayers`,
moved behind all other channels, `ui/hiddenchannels.lua`), only bosses of the compendium
(`Dungeon/Boss`) with spell ID, own first cast, shortest gap (tenths of a
second) and times seen, since 1.10.18.0 also the own fight sequence (`Q`:
spell ID + tenths since pull, in parts) – never the player's own settings (`rec.edit`),
health/power, or names; never in combat or during a boss fight; switch
`bossShare`, on by default. Received data is validated and kept per sender
(`SavedData.bossShared`), the median counts, own measurement and own
settings always win.
**Not an exception (1.10.0.0, „sowas wie BigWigs“, `ui/bossmod.lua`):**
it registers the prefixes `BigWigs` and `D5` only to *listen* to pull and
break timers of those addons; `/pull` uses the game's own countdown
(`C_PartyInfo.DoCountdown`), `/break` stays local.
**Eighth exception since 1.0.5.28, on request („Button zum Bug senden“,
`ui/errors.lua`):** only on the player's click on „Melden & neu laden“ in
the error window, the error is marked (`errors[i].report = "pending"`, plus
client version, class, level, zone) and the UI reloads; the Companion reads
it from the file and posts it to the bot (`POST /companion/bug-report`,
forum `BUG_CHANNEL_ID`). The addon itself still sends nothing.
**Ninth exception since 1.0.14.0, on request („Bau beides“ – which weekly
quest is offered this week, `modules/weeklyshare.lua`):** prefix `WCWK`,
guild only, only giver NPC, quest ID and the end of the week (plus a bare `Q`
to ask); read from the giver's gossip/quest window, validated against
`data/weeklies.lua`, own sighting wins; switch `SavedData.weeklyShare`, on by
default, toggled on the Endgame page.
**Tenth exception since 1.2.0.0, on request („Abklingzeiten der Gruppe“,
`ui/groupcds.lua`):** prefix `WCCD`, **only to the own group or raid**
(never guild, never a channel), only the spell IDs of the own learned
interrupts, taunts, defensives and group helps (`GC.SPELLS`) with seconds
left and length (plus a bare `Q` to ask); validated against the sender's
class; nothing is tried while the game locks addon messages (boss fights),
a foreign „bereit“ is shown as „bereit?“ then; switch `gcdShare`, on by
default, the window itself (`gcdShow`) off by default.
Nothing else leaves the client, nothing goes to the
internet; any further outward message needs the same explicit request.

## Critical invariants (always relevant, keep in mind for any change)

- **`unknown` ≠ `0` ≠ `false` ≠ provisional.** This is the single most
  important rule in this repository, and for this edition it is not
  theoretical: most boss lists are empty on purpose, the material
  watchlist is empty on purpose, and Forever's client API is
  unverified. A missing item level, an unanswered client call, an empty
  boss list, a material without a target — none of these may be
  rendered as a measured zero, a red dot, or a progress bar at 0 %.
  Since 5.1.0.0 there is a fourth state, **provisional**: data that is
  in the game but was never announced. Since 5.2.0.0 there are two
  more, and they are not decoration: **counted but unnamed**
  (`bossCount` set, `bosses` empty — City of Dalaran until 6.9.0.6, when
  all nine names arrived; no current case, `load_test.lua` borrows a
  table to keep the page honest) and **contested** (Blackmaw Hold until 1.0.6.1,
  Excavation Site until 6.9.0.6 — sources contradict each other:
  `conflict` set, everything else empty; no current case, same borrowed
  table). Neither may be rendered as an
  empty list or as silence.
  Details: `docs/invariants/data-integrity.md`.
- **Kein Bestand ohne Herkunft.** Nothing may appear in a data table
  whose source cannot be named — that, not emptiness, was always the
  rule. `data/raids.lua` therefore **must never be backfilled from
  Mists of Pandaria** (that would accuse players of shortfalls their
  game does not have), but since the beta client shipped (17.09.2026)
  it *does* carry the encounter lists for Barrow Deeps and Hyjal
  Summit – since 1.1.2.0 (raids live 09.12.2026) for all three raids,
  Onyxias Hort included, as `community` (`S.LIVE_RAIDS`, with `npc`,
  `encounter`, `abilities`, `was` = beta name; since 1.1.35.0 `name` is the live client's German name, `en` the English one, order the client's `OrderIndex` – compare via `RaidData.IsNamed`/`Find`/`FindBoss`, never `==`). Since 5.2.0.0 `data/sources.lua` is the **one** place that
  defines what a source is, for raids and dungeons alike, with five
  kinds in decreasing firmness: `release`, `announced`, `beta`,
  `community`, `classic`. **Only `release` counts as confirmed**;
  every other kind carries a visible prefix *and* a `Why()` sentence
  on every surface. A filled boss list without a valid source fails
  `data_test.lua`; so does an empty one *with* one. Onyxias Hort
  and the material watchlist stay empty — no source, no entry (since
  1.0.6.1 every dungeon carries a `community` list: Krol'dok Stronghold,
  Alcaz Island Prison and Blackmaw Hold only what two independent
  collections agree on, none complete). **Since 6.21.0.0 the source is named
  only for maintainers:** no text a player sees names a third-party
  addon (ForeverGuide, Questie, Leatrix Maps, …) as its source – it says
  „von Spielern gesammelt“ / „aus Classic“, the *kind* stays
  (`community`, never `beta`); since 1.0.7.22 (Forever live since early
  November 2026, owner's decision) the prefixes read „Von Spielern
  gesammelt“ / „Aus der Beta“ / „Aus Classic“ without warning words
  („unbestätigt“ is gone from player text); scripts, generated
  files and docs keep the real origin. `load_test.lua` scans every string
  literal (`docs/systems/ui.md`, *Herkunft im Spiel ohne fremde Namen*).
  Same reasoning as
  `../Companion-Forever/docs/systems/forever-data.md`; details in
  `docs/systems/raids-and-progress.md`, section *Herkunft ist Pflicht*,
  and `docs/systems/dungeons.md`, section *Fünf Arten von Herkunft*.
- **Nobody here has read the Forever client.** Dungeon boss names come
  from *reports about* the client, not from the client — they are
  `community`, never `beta`. Claiming `beta` claims a check that never
  happened. The same applies to level ranges, encounter counts and
  summon instructions.
- **`order` only where the order is known.** `orderKnown = false` means
  **no** boss in that list may carry `order`, and the page prints no
  pull number. "3 von 7" over an unordered list is a number nobody
  knows. `data_test.lua` enforces both directions.
- **A wing may not lose a boss.** The sub-nav shows one wing at a time;
  a boss without a `wing` in an instance that has wings would be
  visible **nowhere**, silently. `data_test.lua` checks that the wings
  together cover every boss.
- **Rollen: drei Bestände, nie zusammengezogen.** Which talent tree
  carries which role is known (`data/specs.lua`); how many slots a role
  has is known for 5-player groups and **`nil` for 10/20/40**; what a
  role does at a given boss is known for **no** fight in Forever and
  comes only from the Discord bot (`WCIMPORT:BOSS`). Never write
  generic tactics — they fit every game and no fight in Forever.
  **Loosened in 1.0.17.0 (owner: „Boss Tipps direkt im Addon, so wie
  Naowh … die Regel soll gelockert werden, sodass alles übernommen werden
  kann“):** collected tips per boss are allowed – one tip per boss
  (`J.BOSS_TIPS`/`J.Tip`, generated by `import_naowh.py` from Naowh's
  `Tips.lua`, MIT, kind `community`, translated by hand in
  `.github/scripts/boss_tips_de.py` – English only where Naowh changed a
  tip since, the import says which – shown as „Von Spielern gesammelt“;
  also in a small window when a boss is targeted, `ui/bosstarget.lua`,
  switch `SavedData.bossTargetPopup` on the boss page). Still never invented by us, never a generic
  line, never mixed with the bot's role instructions.
  Details: `docs/systems/dungeons.md`.
- **Nichts muss scrollen — und das ist nachgerechnet, nicht
  geschätzt.** The nav column and the sub-nav list can both overflow
  the window silently: an entry below the account row looks like a
  feature that does not exist, not like a bug. `NavColumnHeight()`,
  `SubNavHeight()` and `MeasureSidebar()` compute what each occupies,
  `load_test.lua` holds them against the smallest allowed window
  (780 px) and additionally demands headroom for one more entry — except
  the nav column, which was **full in 6.59.0.0** (owner's decision,
  „Bücher“) and got one slot back in 6.61.1.0 (Anmeldung + Kalender merged
  into „Raidplanung“, `Navigation.ShowPlanning`, gated per group via
  `PLAN_FEATURES`) and is **full again** since „Beute“ took that slot
  (14 entries, 678 of 684 px); in 1.0.10.0 the owner added „Endgame“ and
  the rows moved closer (`NAV_ITEM_H` 33, `NAV_ITEM_GAP` 1: 15 entries, 670
  of 684 px – still no scrolling); since 1.0.18.0 (design 12/2026) four groups Heute/Fortschritt/Instanzen/Gruppe & Gilde, Companion and Einstellungen pinned at the bottom (`pinned`), search field on top, the account row gone into the Companion entry (734 of 740 px): a new entry there must replace or merge an old one, or
  become a tab under an existing one (`Navigation.SUBTABS`). Page
  content that grows from bot-supplied data is capped (raids, see
  `RolePanel.BossCards`) or goes into the one surface built to scroll
  (the detail column; on the dungeon page its detail card). Text
  heights are **estimated** with `WeintCodex.Paragraph`, never read
  from the stubbed client, so test and game build the same page.
  Details:
  `docs/architecture/overview.md`, section *Nichts muss scrollen*.
- **Eine Liste steht an einer Stelle, und die beantwortet „wo bin
  ich".** Raids: instances on level one in the sub-nav, the bosses of
  the **selected** raid indented below (`indent = true`), never the
  boss list back in the content area — that is what made it scroll.
  Dungeons (since the redesign after 5.2.0.0, re-laid out in
  5.2.0.5): the sub-nav carries **only dungeons**; the page carries
  the bosses as a **grid of cards** whose column count is computed
  from the real width and the longest name (`GridLayout`), never
  fixed — a boss list the page shows never appears left as well, and
  nothing on the page grows unbounded except the one context card
  that is built to scroll. The right detail column is shown only
  when it has content *and* does not cost the grid its shape
  (`DrawDungeon` draws, measures, and redraws full-width).
  Details: `docs/systems/dungeons.md`, section *Die Seite: drei
  Ebenen, zwei Zustände*.
  `status` on a sub-nav item takes a string **or** `{ text, color }`;
  it silently rendered an empty line for years when given the wrong
  one.
- **What the client can answer is never derived or guessed.** Equipment
  slots come from `GetInventorySlotInfo`, not a hard-coded list; the
  specialization comes from the client or stays `nil`. Five releases of
  bugs in the MoP addon came from breaking this rule.
- **UTF-8 vs. Lua byte-wise string functions.** Never use `string.upper`,
  `#`, or `:sub` on German display text — use `Spaced`/`WeintCodex.Upper`/
  `WeintCodex.Truncate`/`Utf8Len`/`Utf8Sub` from `core/ui.lua`.
- **One accent, and it carries meaning only.** `accent`, `purple`,
  `violet` and `brandA` are the same colour on purpose, and
  `.github/tests/load_test.lua` holds them to it. A second meaning-bearing
  colour is how the previous edition ended up with "amber carries meaning,
  purple carries light". Since 6.6.3.1 the accent **is the player's class
  colour**, everywhere: `WeintCodex.SetAccent` (core/ui.lua) rewrites every
  token derived from the violet in place (base/bright/dim/deep/card, alpha
  kept), in `Colors` and `GameColors`, at load; `general.highlight =
  "accent"` restores the exact violet. Still one accent – the load test
  holds accent = purple = violet = brandA. Never hard-code `|cff7C6CFF` in
  a text: use `WeintCodex.AC` (the changelog data keeps it and is recoloured
  on display). Status colours (green/red/gold/blue) never follow the class.
  **One exception since 6.7.0.0**, for restyled Blizzard windows only:
  `GameColors.frameAccent` (muted gold) is the accent of windows that do
  not belong to the class (style `S.CALM`; since 6.7.5.0 the professions
  window `ProfessionsFrame`, since 6.7.8.0 guild & communities
  `CommunitiesFrame`, since 6.7.9.0 the game menu, the game's dialogs and
  the world map with the quest log, since 6.8.0.0 the group finder
  `LFGParentFrame`, since 6.8.0.2 the collections `CollectionsJournal`, since 6.8.0.4 the
  conversation windows `GossipFrame`, `QuestFrame`, `ItemTextFrame`, since
  6.8.0.6 the merchant `MerchantFrame`, since 6.9.0.0 loot `LootFrame`
  and the game options `SettingsPanel` and macros `MacroFrame`, since
  6.9.0.2 trade `TradeFrame`, since 6.9.0.4 the auction house
  `AuctionHouseFrame`, since 6.9.1.1 the bank `BankFrame` and the guild
  bank `GuildBankFrame`, since 6.9.1.2 the mail `MailFrame` and
  `OpenMailFrame`, since 6.10.1.0 the contacts `FriendsFrame` and the trainer `ClassTrainerFrame`, since 6.10.3.1 the loot roll `GroupLootFrame1..4` –
  the tabs of the character frame, the spellbook and the talents
  carry the class colour via `S.CHARACTER_INFO`). A region carries exactly
  one of the two accents – its style (`ui/style.lua`, `S.SCOPES`) says
  which, down to the selected side tab and tab of the window, and a gold window
  never carries the class glow at the top (`W.HoldGlow`); `SetAccent`
  never touches the gold. Never use it in the addon's
  own pages, never next to the class colour in the same region.
- **The UI (`ui/`) is opt-in again since 6.9.0.0, and switching it on
  never overwrites the player's own setup – and since 6.26.8.0 it is chosen per character** (`ui.chars[Name-Realm]` via `K.CharState`, also the remembered layout and CVars). `K.OPT_IN = true` in
  `ui/kit.lua` (6.0.0.3–6.8.1.0 it was `false`: the beta client did not
  persist SavedVariables); flipping it back to `false` makes the UI on for
  everyone again, and `load_test.lua` tests both states. The first login
  shows a welcome wizard once per account (`ui/welcome.lua`; since 6.105.0.0 four steps – Willkommen, Aussehen (cards: without UI / `WeintCodex.LOOKS` Schwarz, Transparent, Klassisch, stored as `general.look`), Helfer („Empfohlen“ or „Selbst auswählen“, the latter through the theme steps of 6.26.7.0), Bereit; before that eight steps – every comfort function, grouped by theme like the comfort pages, all preselected with the UI:
  UI yes/no with own illustrations, then comfort choices either way;
  nothing changes before "Übernehmen"). **Profile rule
  (`ui/profile.lua`):** the UI gets its own Edit Mode layout "WeintCodex"
  and never writes into the player's; the active layout is remembered
  **before** switching (`ui.before`, once), every CVar change goes through
  `PF.SetCVar(name, value, owner)` (first value remembered in `ui.cvars`),
  and switching off restores both – the layout only if "WeintCodex" is
  still active, a CVar only if *our* value still stands. Chat tabs are
  never reset any more (they exist once per character; resetting meant
  deleting). **Two groups:** `group = "ui"` modules replace or dress a
  game frame and run only with the master switch (reload to change);
  `group = "qol"` adds what the game lacks and runs without it –
  quest arrow, damage meter, reminders, comfort (with Automark, click
  casting + dispel, macro helper as pages; `store =` keeps their saved
  settings at their old module). `defaultEnabled = "ui"`: on by default
  only with the UI (the full package), off otherwise. Layout and defaults
  follow EllesmereUI, but **no code or media from it** — its licence is
  "all rights reserved". The same holds for MoveAny (window moving since
  6.10.4.0 copies its behaviour, not its code). Game-world colours live in `core/ui.lua` as
  `WeintCodex.GameColors`. Values from the 12.x client may be *secret*:
  `type(x) == "nil"` instead of `x == nil`, no `a or b` on client values;
  every text line in `ui/` comes from `UIKit.NewText` (font set at
  creation – "Font not set" broke two releases; `load_test.lua` bans
  `CreateFontString` outside `ui/kit.lua`); every bar from
  `UIKit.NewBar`, every default position from `ui/layout.lua`
  (`UIKit.Layout`) – one style, one grid (UI 2.0);
  auras go through `ui/auras.lua` (engine AuraContainer where available),
  damage numbers through `C_DamageMeter` (no combat log for addons),
  chat messages are never rewritten (since 6.19.1.0 the messenger *hides* whispers it has itself captured, on request – hiding, never rewriting). Anything that runs repeatedly
  (tickers, OnUpdate) allocates no table or closure per frame or region –
  the window pass leaked ~12 MB per 20 runs until 6.6.2.6; walk with
  `W.Regions`/`W.Children`. Details: `docs/systems/ui.md`.
- **Reloading is protected on Forever.** `ReloadUI()`/`C_UI.Reload()`
  from addon code is blocked (`ADDON_ACTION_BLOCKED`, measured on the
  beta client). Every reload button goes through
  `WeintCodex.AttachReload` (a `/reload` macro on an
  `InsecureActionButton`, triggered by the click itself);
  `load_test.lua` fails on any direct call. **Raid markers likewise**
  (`SetRaidTarget` → `ADDON_ACTION_FORBIDDEN`, measured 6.9.0.1; `pcall`
  does *not* catch it – the call is blocked and `pcall` reports success):
  Automark asks on entering an instance and marks through a secure macro
  button (`/tm [@unit] n`) since 6.9.0.2 – the same restriction holds in
  Retail since 12.0.0,
  and `load_test.lua` fails on any reference to `SetRaidTarget`.
- **Every colour value lives in `core/ui.lua`.** It is the translation of
  the Companion's `gui/theme/tokens.py`. A hex value anywhere else is a
  surface that gets missed when the palette changes.
- **Never write to a freshly created fallback table instead of
  `WeintCodex_SavedData`.** WoW only persists variables declared in the
  `.toc`; a silent fallback loses data with no error.
- **`WeintCodex.toc` load order is the only dependency mechanism.** A
  module can only reference `WeintCodex.Other` if `other.lua` loads
  earlier; a new file must be added to the `.toc` (libraries → core →
  data → modules → ui) or it silently won't load. `load_test.lua` catches
  both mistakes.
- **The addon folder must be named `WeintCodex` and the TOC
  `WeintCodex.toc`.** The Companion's installer looks for exactly that
  (`core/installer.py` over there), and the media paths in `core/ui.lua`
  are absolute.
- **Bump the version in three places together** — `## Version` in
  `.toc`, `WeintCodex.Version` in `core/main.lua`, and the top entry in
  `data/changelog.lua` — plus a `CHANGELOG.md` section, and the release
  tag must be exactly `v` + that version. See
  `docs/development/releases.md`.

## Development workflow

No build step. Before pushing:

```bash
luac5.1 -p $(find core data modules ui -name '*.lua')   # Syntax
lua5.1 .github/tests/load_test.lua .                 # lädt das Addon?
lua5.1 .github/tests/data_test.lua .                 # Daten + Fassungen
```

**There is no game to verify against** — Forever has not been released.
The load test against a stubbed client is therefore not a nicety but the
main safety net; it catches missing/misordered `.toc` entries and calls
into modules that no longer exist. A green run means "it loads", never
"it works".

## Task routing — read only what the task needs

| Task touches… | Read |
|---|---|
| UI-Struktur, Theme, `core/ui.lua`, Navigationsspalte (seit 6.13.0.0 als Informationsarchitektur: Leveln/Gruppe/Gilde/System, Import als Reiter unter Companion über `Navigation.SUBTABS`; seit 6.14.0.0 „Berufe“ unter Leveln, seit 6.25.0.0 „Taschen“ dahinter, `modules/bags.lua`), PageHead, Detailbereich, Startseite (`modules/home.lua`, seit 6.11.0.2 nach dem Entwurf des Spielers: „Als Nächstes“ mit Erfahrung, „Außerdem“, „Dein Weg“ über acht Stufen; seit 6.11.0.3 die lernbaren Zauber mit Namen und Tooltips im Weg) | `docs/architecture/overview.md` |
| Leere Tabellen, `unknown ≠ 0`, Leerzustände | `docs/invariants/data-integrity.md` |
| Schlachtzüge, Bosslisten, Lockouts, Fortschritt, Herkunft einer Liste, Ruf und Zugang je Schlachtzug (`data/raidrep.lua`, `modules/raidrep.lua`, 1.1.45.0) | `docs/systems/raids-and-progress.md` |
| Dungeons (Forever **und** Classic), Stufenbereiche, Bosslisten, Flügel, beschwörbare Zusatzbosse, Rollen, Beute und Quests (`data/dungeon_journal.lua`, Queststatus aus dem Client seit 6.9.0.7), Questgeber auf der Weltkarte (`modules/questmap.lua`), Abgleich mit dem Client (`/wc abgleich`, `modules/clientcheck.lua`, 6.10.3.0: liest Gruppensuche und Kompendium, schreibt nichts), Abgleich mit dem Addon ForeverGuide (6.14.0.0: `data/dungeon_journal_fg.lua` **erzeugt** von `.github/scripts/import_foreverguide.py` – Quests mit Ketten ohne Texte, Eingänge, Beute der alten Dungeons als `classic`; `J.MergeForeverGuide` ersetzt nie Handgepflegtes; seit 1.4.0.0 Abgleich mit Naowh Forever: `data/dungeon_journal_nf.lua` **erzeugt** von `.github/scripts/import_naowh.py` – Beute mit Dropchancen ersetzt Classic-Beute, Bossstufen, „noch nicht im Spiel“, `J.MergeNaowh`) | `docs/systems/dungeons.md` |
| Artwork, `data/artwork.lua`, `WeintCodex.Artwork`, `media/dungeons/` | `docs/systems/dungeons.md`, Abschnitt *Bilder: kein Spielmaterial, eigenes schon* |
| Herkunft eines Eintrags, `data/sources.lua`, `release`/`announced`/`beta`/`community`/`classic` | `docs/systems/dungeons.md`, Abschnitt *Fünf Arten von Herkunft* |
| Charakterseite, Twinks, Ausrüstungsstand, Lehrer (`modules/trainer.lua`, `data/trainer.lua`; seit 6.15.0.0 Reiter „Klassenquests“, `modules/classquests.lua`, `data/classquests.lua` **erzeugt**, Stand vom Client, Belohnungen `classic`; für Jäger Reiter „Wildtierkunde“, `modules/beasts.lua`, `data/beasts.lua` **erzeugt** von `.github/scripts/import_beasts.py`, `classic`/`community`, Gesehenes in `SavedData.beasts`, `/wc wildtiere`), Berufe (6.14.0.0: `modules/professions.lua`, `data/professions.lua` **erzeugt** von `.github/scripts/import_foreverguide.py`; Gelerntes aus dem Berufsfenster je Charakter; seit 1.0.5.50 Herkunft aus der Questie-Datenbank `data/recipe_sources.lua` (`import_recipesources.py`), seit 1.0.5.54 Abgleich mit Naowh Forever: Professions `data/professions_nf.lua` (`import_naowh_prof.py`, nur Fakten: Händler mit Preis/Lage, Beute mit Dropchance, Quests mit Geber, Kosten, Ränge, fehlende Lehrer, Händler für Reagenzien; Client vor Naowh vor Classic; seit 1.1.2.0 Lücken aus `data/professions_wt.lua`, `import_wt_recipesources.py`, MIT)) | `docs/systems/character.md` |
| Beute (`modules/lootbook.lua`, Navigation „Beute“ unter Dungeons in Leveln): `data/loot.lua` **erzeugt** von `.github/scripts/import_loot.py` aus den Datendateien von AtlasLootClassic (GPL-2.0, nur Daten), `classic`/`community`; Namen/Symbole/Qualität nur vom Client („lädt …“); Wunschliste `SavedData.loot.wish`; `/wc beute`; keine Wertung, keine BiS | `docs/systems/character.md`, Abschnitt *Beute* |
| Alle Gegenstände suchen (`modules/itemindex.lua`, `data/itemindex.lua` **erzeugt** von `.github/scripts/import_itemindex.py`, Rubrik „Alle Gegenstände“ der Beute, 1.2.0.0) | `docs/systems/character.md`, Abschnitt *Beute* |
| Kampfbericht und Todesanalyse der Schadensanzeige (`ui/damagereport.lua`, 1.2.0.0: `SavedData.dmFights`, `C_DeathRecap`, `/wcui kampfbericht`) | `docs/systems/ui.md`, Zeile *Kampfbericht* der Modultabelle |
| Wo man was am besten farmt (Berufe · Farmen, `modules/farming.lua`, 1.1.46.0): `data/farmspots.lua` **erzeugt** von `.github/scripts/import_farmspots.py`; mögliche Stellen, nie Stück/Gold je Stunde; Wert nur aus eigenen Auktionspreisen | `docs/systems/character.md`, Abschnitt *Werkzeuge der Berufe* |
| Rezeptbücher der Gilde von Blizzard (`modules/guildbooks.lua`, `data/companion_guild.lua`, geschrieben von der Companion) und Berufslinks (`PT.OnTradeLink`) | `docs/systems/character.md`, Abschnitt *Werkzeuge der Berufe*; Vertrag `../Companion-Forever/docs/guild-recipes-bridge.md` |
| Bücher der Bibliothek (`modules/books.lua`, `modules/library.lua`, `data/books.lua`) und seit 1.4.0.0 der Gemütliche Schlafsack als Eintrag „Schlafsack“ derselben Seite (`data/sleepingbag.lua`, `modules/sleepingbag.lua`: Schritte je Fraktion, Stand vom Client, Questpfeil); seit 1.0.8.10 Ruf-Belohnungen beim Rüstmeister als Eintrag derselben Seite (`modules/reppage.lua`, `data/reprewards.lua`) | `docs/systems/character.md`, Abschnitt *Bücher und Gemütlicher Schlafsack* |
| Volle Taschen beim Looten (`ui/bagtriage.lua`, seit 6.94.0.0 ohne eigene Seite): Wert je Taschenplatz (Händler/eigene Auktionspreise, unbekannt ≠ 0), Schutz (Berufswerkzeuge `BT.TOOLS`, Handwerksmaterial, Questgegenstände – seit 1.0.26.0 auch Schlüssel und Questgegenstände aus `data/questitems.lua`, **erzeugt** von `.github/scripts/import_questitems.py`, ATT über QuestItemCleanerForever, MIT, nur Daten), Fenster „Löschen & looten“ nur auf Klick; Schalter Komfort → Sammeln (Verhalten von LootTriage, kein Code) | `docs/systems/character.md`, Abschnitt *Ausmisten* |
| Gruppencheck | `docs/systems/groupcheck.md` |
| Companion-Sync allgemein (Inbox/Outbound, `ProcessInbox`) | `docs/systems/companion-bridge.md` |
| Onboarding-Tour, Update-Changelog-Popup | `docs/systems/onboarding-changelog.md` |
| Release schneiden, Changelog, Patchnote-Stil, Builder | `docs/development/releases.md`, vor jedem Release die Prüfliste im Spiel `docs/development/release-checklist.md` |
| Kopflose Prüfläufe, Client-Attrappe | `.github/tests/README.md` |
| Zugriffsprofile / `core/access.lua` | `../Companion-Forever/docs/access-profile-bridge.md` |
| Ausrüstungsstand an die Companion (`character_sheet`) | `../Companion-Forever/docs/character-sheet-bridge.md` |
| Eigene Töne für „Raus da!“ (Begleitordner `WeintCodex_Sounds`, `FA.MergeCustom`) | `../Companion-Forever/docs/custom-sounds-bridge.md` |
| Live-Brücke (`data/companion_live.lua`) | `../Companion-Forever/docs/live-bridge.md` |
| Sim-Anfrage für die Companion (`modules/simexport.lua`, `SavedData.sim`, `/wc sim`), Rückweg `data/companion_sim.lua`, Sim-Ergebnis im Tooltip und „neuer Sim“ (`modules/simresults.lua`), bebilderte Sim-Anleitung (`modules/simguide.lua`, `/wc sim hilfe`, einmal von selbst auf Stufe 60, Bilder aus `.github/scripts/make_simguide.py`), Foto des Charakters für die Companion (`modules/charphoto.lua`, `/wc foto`, `SavedData.sim[…].photo`) | `../Companion-Forever/docs/sim-bridge.md` |
| Raid-Termin, Countdown, Zusagen | `../Companion-Forever/docs/raid-schedule-bridge.md` |
| WCIMPORT-Import (`/wc import`, Bot-Slash-Commands) | `../Companion-Forever/docs/wcimport-protocol.md` |
| Raid-Anmeldeliste, `source`/`status`/`lineup` | `../Companion-Forever/docs/wcimport-protocol.md` |
| Charakterzuordnung, WeintAdmin-Backup | `../Companion-Forever/docs/character-links-and-admin-bridge.md` |
| Companion-Authentifizierung/Token | `../Companion-Forever/docs/companion-auth.md` |
| Welche Spieldaten fehlen und warum | `../Companion-Forever/docs/systems/forever-data.md` |
| Neugestaltung der Oberfläche (UI 2.0): Cockpit, Raster, Kachel, Ruhe/Kampf, Gestaltungsmodus, Phasen | `docs/design/ui-2.0.md` |
| Oberfläche (`ui/`): Plaketten (auch Farben je NPC, `ui/npccolors.lua`), Einheiten-/Gruppenrahmen (eigene und die des Spiels, `ui/gamegroup.lua`), Einrichtung beim ersten Mal (`ui/setup.lua`, Layout im Bearbeitungsmodus), Aktionsleisten, Erfahrungsbalken, Charakterfenster (`ui/character.lua`, Klassen-Themen `data/classthemes.lua`), Designsprache der Fenster des Spiels (`ui/style.lua`: Akzente, Stile je Bereich, Bausteine), Register – Liste des Spiels mit Detailkarte (`ui/register.lua`) – mit Ruf (`ui/reputation.lua`), Fertigkeiten (`ui/skills.lua`), Abzeichen/Währungen (`ui/currency.lua`) Statistiken (`ui/statistics.lua`, ohne Detailansicht) und Berufe (`ui/professions.lua`, Rezeptseite, Gold; Register außerhalb des Charakterfensters über `W.HOSTED`; Übersicht mit Karten je Beruf `ui/profbook.lua`), Zauberbuch (`ui/spellbook.lua`, Klassenfarbe; Schein der Klasse `W.HoldGlow`; Linie hinter Überschriften auf ganzen Bildpunkten, `S.PixelY`, 6.10.4.3 – gemessen: Kanten auf halben Bildpunkten werden nicht gezeichnet), Talente (`ui/talents.lua`, Klassenfarbe, Animation bleibt; Namen der Bäume notfalls aus `data/specs.lua`), Namensplaketten-Bewegung (6.8.1.0: Schadensspur, weiche Balken, Ziel atmet), Automark (`ui/automark.lua`, Seite im Komfort), Makro-Helfer (`ui/macros.lua`, seit 6.9.0.0 Seite im Komfort), Entfluchen auf Klick (`ui/dispel.lua`, an den Klickzaubern, die seit 6.9.0.0 im Komfort stehen), Hauptschalter und Profil (`ui/profile.lua`: eigenes Layout, Layout und Spieleinstellungen von vorher zurück; Komfort ohne Oberfläche), Profile je Charakter (`ui/profiles.lua`, seit 6.12.0.0: `ui.profiles`/`ui.profileOf`, Zugriff nur über `UIKit.Profile()`, fest bis zum Neuladen, „Standard“ immer da; seit 6.12.0.1 einmal je Charakter die Frage beim Einloggen), Willkommens-Assistent (`ui/welcome.lua`: seit 6.26.7.0 acht Schritte – je Thema alle Komfortfunktionen, `WL.GROUPS`/`WL.HELPERS`; Komfortseiten nach Thema `QoL.PAGE_ORDER`/`O.SortPages`; Bilder aus `media/welcome/`, gebaut mit `.github/scripts/make_welcome.py`), Gespräche in Gold (`ui/gossip.lua`: Gespräch, Questtext, Bücher), Händler in Gold (`ui/merchant.lua`: Waren auf Fläche, Reiter unten über `W.SkinTab`), Beute in Gold (`ui/loot.lua`, 6.9.0.0), Optionen des Spiels in Gold (`SettingsPanel`, `ui/calm.lua`, Kategorien als Abschnitte), Makrofenster in Gold (`ui/macroframe.lua`), Handel in Gold (`ui/trade.lua`, 6.9.0.2), Auktionshaus in Gold (`ui/auction.lua`, 6.9.0.4), Bank in Gold (`ui/bank.lua`, 6.9.1.1; Gildenbank seit 6.10.4.2 aus Bausteinen: Reiter, Geld, seit 6.10.4.3 ohne Wappen; Innenflächen nie über das Fenster, `CP.Clamp`), Post in Gold (`ui/mail.lua`, 6.9.1.2; geöffneter Brief nur Hülle), Kontakte in Gold (`ui/friends.lua`, 6.10.1.0, erstes Fenster nur aus Bausteinen; seit 6.20.0.0 auch das neue `SocialUIFrame`), Lehrer in Gold (`ui/classtrainer.lua`, 6.10.1.0: ein Bild in vier Rollen, sortiert nach Rolle; Leiste der Fertigkeit beim Berufslehrer flach ohne Rahmen, seit 6.10.4.8 wieder im Blau des Spiels – Gold und Dunkel waren schlecht zu erkennen), Fenster verschieben (`ui/movewindows.lua`, 6.10.4.0: wie MoveAny, eigener Code – MoveAny ist „All Rights Reserved“; immer an, ohne Schalter, auch ohne Hauptschalter; seit 6.10.4.1 gilt der Platz nur, solange das Fenster offen ist – beim Schließen zurück an den Platz des Spiels; geschützte Fenster nicht im Kampf; MoveAny/BlizzMove haben Vorrang), Markieren per Mouseover (`ui/hovermark.lua`, 6.10.4.1, Seite Automark: Maus über den Gegner **und eine Taste** – nur Drüberfahren verbietet das Spiel; Vorrang-Belegung nur in Instanzen, nächste freie Markierung, nicht doppelt, nie im Kampf), Würfeln um Beute in Gold (`ui/lootroll.lua`, 6.10.3.1: kein Fenster aus `W.WINDOWS`, aus `W.Apply`; Zeit über die Kachel gehoben), Bausteine für Fenster in Gold (`ui/calmparts.lua`, 6.10.0.0: ein Fenster beschreibt nur seine gemessenen Bilder), Einstellungen zweistufig und Suche (`Builder:Advanced`, `O.Search`, 6.10.0.0; seit 6.10.1.0 höchstens 15 sichtbare Einstellungen je Seite); seit 1.0.19.0 **ein** Einstellungsfenster für Codex und Oberfläche (`/wc einstellungen` = `/wcui`): Schnellstart + zwölf Rubriken `O.CATEGORIES`, Zuordnung nur als Anzeige in `O.PLACE` (Schlüssel/`store` unverändert), Codex-Ansichten über `Settings.RenderInto`, Symbol der Oberfläche an der Minikarte (`ui/launcher.lua`, nur mit Oberfläche; WCUI-Logo seit 6.9.0.3, `media/ui/logo_*.tga` aus `.github/scripts/make_logo.py`), Messen im Spiel (6.10.2.0: Bericht zum Kopieren `ui/report.lua`, `/wcui fenster` je Fundort, Selbstprüfung `/wcui prüfen` in `ui/selfcheck.lua`), Brücke zum Bearbeitungsmodus des Spiels (`ui/editmode.lua`, 6.9.0.5: Knopf hinüber aus Gestaltungsmodus und Einstellungsseiten, `Builder:GameEditMode`, und zurück; `/editmode` als Makro auf sicherem Knopf), Gilde & Communitys (`ui/community.lua`, Gold, drei Spalten; Mitgliederliste seit 6.10.4.3 ohne Rand und Bänder, nicht verdunkelt; seit 6.10.4.4 auch die Spaltenköpfe der großen Ansicht; Reiter „Info“ seit 6.10.4.5 ohne Pergament, `CO.SkinDetails`), Spielmenü (`ui/gamemenu.lua`, Gold) und Dialoge (`W.SkinPopup`), Questlog an der Karte (`ui/questlog.lua`, Gold; weicher Rand der Karte bleibt), Fenster in Gold mit Innenflächen – Suche nach Gruppe, Sammlung (`ui/calm.lua`, Innenflächen über `W.Insets`), PvP-Profil (`ui/pvp.lua`), Weltkarte & Questlog, Gesprächsfenster (Questgeber, Gastwirte, Händler), Seltene Gegner melden (`ui/rares.lua`, 6.16.0.0, Seite im Komfort, `data/rares.lua` **erzeugt**; selten ist, was der Client sagt oder der Bestand kennt; `/wcui selten`), Auktionspreise (`ui/auctionprices.lua`, 6.17.0.0, Seite im Komfort: Vollscan, sonst Suche, nebenbei die eigene Suche; günstigstes Angebot je Stück im Tooltip, eine Zahl je Gegenstand je Realm und Seite; `/wcui auktion`; seit 6.18.0.0 Preise von anderen Spielern, `ui/auctionshare.lua`: Gilde senden/empfangen, ForeverGuide nur zuhören, „von Spielern“ im Tooltip), Flüstern als Messenger (`ui/messenger.lua`, 6.19.0.0, Seite im Komfort, nach WIM ohne Code: Verlauf seit 6.30.43.0 auf Wunsch 7 Tage, seit 6.30.44.0 kontoweit in `WeintCodex_WhispersAccount` (vom Spieler entschieden, obwohl die Companion den Konto-Ordner liest; nie in `WeintCodex_SavedData`), Antwort über die Chatzeile, direkt senden schaltet sich bei Sperre ab; `/wcui flüstern`; seit 6.19.1.0 nur im Fenster – Chatfilter verbirgt nur, was das Fenster lesen kann, nie umgeschrieben; im Kampf eingeklappt; „/w Name“ öffnet, Chatzeile nur gelesen; Symbol; ziehbar; seit 6.19.1.2 öffnet die Taste R das Fenster beim zuletzt Flüsternden, Chatzeile notfalls neu mit „/w Name“), Instanzeingänge auf der Weltkarte (`ui/mapentrances.lua`, 6.20.0.0, Seite „Karte“ im Komfort: eigene Symbole aus `J.ENTRANCES`, seit 1.1.4.0 auch Schlachtzüge in Grün aus `entrances` in `data/raids.lua`, auch auf dem Kontinent, nie in die Karte des Spiels geschrieben; Karte aufdecken `ui/mapreveal.lua` mit `data/mapreveal.lua` **erzeugt** von `.github/scripts/import_mapreveal.py` aus Leatrix Maps – nur Daten, im Spiel gegen das Erkundete geprüft, nur Unerkundetes abgedunkelt gezeichnet; seit 6.21.0.0 Geistheiler und Übergänge `ui/mapmarks.lua`, `data/mapmarks.lua` **erzeugt** von `.github/scripts/import_mapmarks.py`, Name des Ziels vom Client), Sammel-Atlas (`ui/gatheratlas.lua`, 6.82.0.0, Seite „Sammeln“: eigene Fundstellen auf Welt-/Minikarte, Farmroute `FarmRoute.Order`, stilles Teilen `WCGA`; `/wcui sammeln`), Kräuter- und Mineraliensuche im Wechsel (`ui/gathertrack.lua`, 6.22.0.0, Seite „Sammeln“: nie unter 1,5 s, gemessen erlaubt 6.22.0.1 – schaltet sich bei Sperre ab; seit 6.22.0.2 liegen die eigenen Kartensymbole über den erkundeten Gebieten, `ME.BaseLevel`), Bestand aller Charaktere (`ui/inventory.lua`, 6.24.0.0: Taschen/Ausrüstung/Bank je Charakter in `SavedData.inventory`, Tooltip, `/wcui bestand`; Bank nur bei offener Bank gelesen; seit 6.25.0.0 kein Komfort mehr, gezeigt auf der Codex-Seite „Taschen“ `modules/bags.lua`, Fenster `ui/bagswin.lua` entfernt), eigene Alarmtöne für „Raus da“ (6.25.0.0, `media/sounds/` aus `.github/scripts/make_sounds.py`), Haken im Aufspürmenü (6.25.0.0, `GT.HookMenu`), Gespräche im Codex-Stil (`ui/dialogue.lua`, 6.23.0.0, Seite „Gespräche“: nach dem Verhalten von DialogueUI ohne Code – keine Lizenz; nimmt `GossipFrame`/`QuestFrame` die Ereignisse, gibt genau diese zurück beim Ausschalten oder Scheitern; Gold), Erläuterungen unter Schaltern (6.21.0.0: nur oben links verankert, nie „…“), Buffzeiten aus Zaubern (`ui/bufftimes.lua`: eigene Buffs aus `UNIT_SPELLCAST_SUCCEEDED` mit Classic-Dauer, IDs nur aus dem Lehrerbestand, Abgleich mit Auren nur außerhalb des Kampfes), Erinnerungen (seit 6.13.1.0 auch die Laune des Jägerbegleiters, `UIKit.PetHappiness`, mit Punkt am Begleiterrahmen – `GetPetHappiness` gibt es auf Forever nicht, seit 6.13.3.0 `C_PetInfo.GetPetHappiness` mit Gegenprobe über den Schaden – gemessen offen „3, 125, 20“ wie in Classic, Messung in `/wcui prüfen`; seit 6.13.2.0 Regelliste nur des Charakters, `R.ListedRules`), Klickzauber (`ui/clickcast.lua`), In den Chat melden (Schadensanzeige: selbst nur in die Gruppe – Gilde gemessen gesperrt, `ADDON_ACTION_BLOCKED`; Gilde/Sagen/Flüstern seit 6.10.4.6 als Zeile in die Eingabezeile, Enter sendet), Bedrohung (Messart der Schadensanzeige und Leiste/„Aggro: Name“ an den Plaketten, 6.9.0.8; seit 6.10.3.2 zeigt die Leiste dem Tank den Nächsten und fehlt allein ohne Begleiter; seit 6.10.3.3 eine Farbe der Lage für Leiste und Lebensbalken, `NP.ThreatTint`, Bedrohungsfarben ab Werk an; seit 6.10.3.4 einstellbar: Warnen ab, auch allein, Tank: den Nächsten, Farbe „weit weg“), Abklingzeitmanager, Minikarte, Chat, Tooltip, Taschen, Schadensanzeige, Questliste, Auren, Questpfeil, Komfort, `/wcui`, `OPT_IN`, `WeintCodex.GameColors`, geheime Werte (12.x), `UIKit.NewText`, `UIKit.NewBar`/`Glow`/`Kachel`, Layout-Tabelle, Ruhe/Kampf, Testmodus | `docs/systems/ui.md` |
| Abklingzeiten der Gruppe (`ui/groupcds.lua`), Filter neben der Gruppensuche (`ui/groupfinder.lua`), Zwischenzeiten und Verlauf der Läufe (`ui/splits.lua`, hört auf `ui/dungeonrun.lua`, `SavedData.dungeonRuns`), DoT-Restschaden auf dem Lebensbalken (`TD.ShowRest`), nächste Talente im Talentfenster (`ui/talentbuilds.lua`) – alle 1.2.0.0 | `docs/systems/ui.md`, Abschnitt *Gruppe, Läufe, DoTs, Talente (1.2.0.0)* |
| Angeln mit einer Taste (`ui/fishing.lua`, Seite „Sammeln“ im Komfort, 1.3.0.0): Vorrang-Belegung auf einer frei gewählten Taste – auswerfen, einholen (`INTERACTTARGET`), Beute; nur mit Angel, nie im Kampf geändert; Spieleinstellungen je Wurf über `PF.SetCVar(…, "fishing")`/`PF.ReleaseOwner`; Verhalten von SKTools, eigener Code | `docs/systems/ui.md`, Abschnitt *Angeln mit einer Taste* |
| Symbole auf den Gruppenrahmen anordnen (1.1.43.0: Lage/Größe nur in `ui/groupplace.lua`, Editor mit Drag & Drop `ui/groupdesigner.lua`, Seite „Symbole“ der Gruppenrahmen, Knopf bei den Klickzaubern, `/wcui symbole`; acht Felder, je Klasse) | `docs/systems/ui.md`, Abschnitt *Gruppenrahmen 2.0* |
| Procs deiner Klasse am Charakter (`ui/procalert.lua`, 1.1.28.0, Komfort „Hinweise“): Auren-Container des Spiels am Spieler mit Zauberliste – auch im Kampf; Bestand je Klasse `PA.CLASS_PROCS`, Nummern von Forever aus wowsims/forever (MIT) | `docs/systems/ui.md`, Abschnitt *Procs deiner Klasse am Charakter* |
| Spieler im Tooltip (`ui/playertip.lua`, 1.1.31.0, Seite „Tooltip & Fenster“): Gegenstandsstufe, Talente, fehlende Verzauberungen über das Betrachten des Spiels, nie im Kampf, fremde Fragen gehen vor; kein GearScore | `docs/systems/ui.md`, Abschnitt *Spieler im Tooltip* |
| 1.1.39.0: Weniger Klicks, Aufräumen, Chatfilter, automatische Makros, Leistenbelegung, wenig Leben, Taschen-Helfer, Notizen zu Spielern, Rezepthändler, Schlachtfeldzeiten, Nummern im Tooltip; Inventar-Ansichten Vergleich/Goldbuch/Schnäppchen (`ui/charlog.lua`, `ui/deals.lua`, `BG.View`) | `docs/systems/ui.md`, Abschnitt *Weniger Klicks, Aufräumen, Helfer* |
| Würfe in der Gruppe (`ui/rollwatch.lua`, 1.6.0.0) und PvP (`ui/pvpframes.lua`, Komfortseite „PvP“: Arena-Gegnerrahmen, Gegnerliste im Schlachtfeld, Heiler-Kreuz, Feind in der Nähe; Verhalten nach Gladius Reloaded/Healers Have To Die, eigener Code) | `docs/systems/ui.md`, Abschnitte *Würfe in der Gruppe* und *PvP* |
| 1.0.8.0: Codex-Knöpfe an Fenstern des Spiels (`ui/codexlinks.lua`), geführter Designwechsel (`ui/lookswitch.lua`), Seite „Bequem“ (`ui/everyday.lua`: Quests automatisch, Tooltip am Zeiger, Fenstergröße, Einladen, Duelle, Chat, Entzaubern, Flugkarte, Quests teilen), Kampfhilfen (`ui/combataids.lua`: Zauberverlauf, Heiler unter Kontrolle, Gegner-Abklingzeiten, Talentbaum an Plaketten), Stall in Gold (`ui/petstable.lua`), Flugspiele Paare/Runenfolge; Abgleich mit OneForAll (`.github/scripts/import_oneforall.lua` → `data/*_ofa.lua`, `data/zonegather.lua`, `data/dungeonkeys.lua`, `data/maps_ofa.lua`: nur Daten, GPL-3.0) | `docs/systems/ui.md`, Abschnitte *Bequem und Kampfhilfen*, *Verweise zu Codex*, *Design wechseln mit Führung* |
| Dungeonkarte (`ui/dungeonmap.lua`): Bossliste und Bosskarte `ui/dungeonmappanel.lua` (auch die kleine Karte `DM.Preview`), Lageplan `ui/dungeonmm.lua`, besiegt in diesem Lauf `ui/dungeonrun.lua`, auf welcher Ebene du stehst `ui/dungeonfloor.lua` mit `data/dungeonfloors.lua` (**erzeugt** von `.github/scripts/import_dungeonfloors.py`), Eingänge/Treppen `data/dungeonways.lua` (**erzeugt** von `.github/scripts/import_dungeonways.py`), gemessene Bosspunkte `data/bosspositions.lua` (**erzeugt** von `.github/scripts/import_bosspositions.py`, 1.1.49.0); „Dein Stand“ auf Dungeon- und Raidseite | `docs/systems/dungeons.md`, Abschnitt *Dungeonkarte: Liste, Bosskarte, Lauf* |
| Eine Seite ohne Spiel als Bild ansehen (`.github/preview/`) | `.github/tests/README.md`, Abschnitt *Vorschau* |
| Bosskämpfe (`ui/bossmod.lua`, Komfortseite „Bosskämpfe“, 1.10.0.0, Verhalten nach BigWigs, eigener Code – „All Rights Reserved“): `/pull`/`/break` (sonst `/wcpull`/`/wcbreak`), Countdown des Spiels, Timer von BigWigs/DBM nur gehört, Kampftimer mit Bestzeit `SavedData.bossTimes`, Leisten aus `ENCOUNTER_TIMELINE_EVENT_ADDED` nur mit offener Dauer, Warnungen aus `ENCOUNTER_WARNING`; seit 1.10.3.0 Ton je Anlass (Pull, Pause, Vorwarnung, Warnung, Sieg, Wipe) aus der Liste von „Raus da!“ über `FA.PlayKey`, Probekampf `BM.Demo`; seit 1.10.4.0 Leisten einstellen wie BigWigs/DBM (`BM.Setup`: Testleisten, ziehbare Anker, Fenster mit Größe/Schrift/Richtung, zweiter Anker „gleich dran“ `bossemph`); seit 1.10.6.0 wie DBM: Zeitleiste mit Pause/Abbruch/Nachholen, ohne Zeitleiste Zauber der Bosse (`UnitCastingInfo`), Emotes, Kampf über Bossrahmen; seit 1.10.7.0 je Bild flüssig, gleitende Zeilen, Zeitleiste von oben nach unten `bosstrack`; seit 1.10.8.0 Zeiten aus eigenen Kämpfen (`SavedData.bossLearn`, Leisten „~“); seit 1.10.9.0 eigene Rubrik `komfort_boss` (vier Reiter; Seitenleiste des Einstellungsfensters damit voll) und je Boss/Fähigkeit Auslöser Zeit/Leben/Energie mit Vorschlag aus der Messung; seit 1.10.10.0 Abgleich mit dem Kompendium (`data/boss_npcs.lua` **erzeugt** von `.github/scripts/make_boss_npcs.py`: NPC-Nummer + deutscher Name über gleiche Beute, Schlüssel `c:<Dungeon>/<Boss>`); seit 1.10.13.0 Vorhersage erst nach der Zauberleiste, zählt weiter herunter, Siege/Wipes je Charakter (`SavedData.bossKills`), Ton/Warnung je Fähigkeit, Messdaten still geteilt (`ui/bossshare.lua`, siebte Ausnahme); seit 1.1.1.0 Bosse erkennen an einer Stelle (`modules/bossid.lua`: Encounter-Nummer → NPC-Nummer → Name nur in der Instanz; `data/boss_ids_nf.lua` **erzeugt** von `.github/scripts/import_naowh_bossids.py`; gelernt `SavedData.bossEnc`; `/wcui bosse`; Vorhersage aus den Kampfskripten von Classic `ui/bosstimers.lua`, `data/boss_timers_classic.lua` **erzeugt** von `.github/scripts/import_classic_timers.py`, ACID, nur Daten; seit 1.1.2.0 Raidbosse in `modules/bossid.lua` aus `data/raids.lua` und gemessene Raidzeiten `data/boss_timers_live.lua` – von Hand aus DBM, **nur Zahlen**, auf Wunsch „IDs und Zeiten übernehmen“); seit 1.1.3.0 gemessene Zeiten aus Kampfaufzeichnungen für Raids **und** Dungeons, `data/boss_timers_logs.lua` **erzeugt** von `.github/scripts/import_wcl_timers.py` aus öffentlichen Berichten von Warcraft Logs Forever – nur Zahlen, `community`, Handgepflegtes geht vor; dazu gelernte Encounter-Nummern `data/boss_ids_logs.lua` (erzeugt, gelesen nach `boss_ids_nf`) und „gemessen, keine feste Zeit“ (`{ n = Kämpfe }`, `BTM.NoClock`); seit 1.1.8.0 Seite „Bosse“ wie DBM/BigWigs: alle Bosse des Kompendiums (Bereich → Instanz → Boss), Fähigkeiten auch ungesehen aus `data/boss_abilities.lua` (**erzeugt** von `.github/scripts/import_naowh_abilities.py`, nur Zaubernummern), je Fähigkeit Ton/Warnung/Herunterzählen, die Vorhersage folgt dem (`BT.Prefs`); Töne des Spiels über Dateinummer (`fid`), keine Tondateien von DBM (Lizenz); keine eigenen Taktiken je Boss (gesammelte Tipps seit 1.0.17.0 auf der Dungeonseite, `J.Tip`) | `docs/systems/ui.md`, Abschnitt *Bosskämpfe* |
| Segen verteilen (Paladin, `ui/paladinbuffs.lua`, Seite „Segen“ im Komfort): Segen je Klasse/Rolle, sicherer Knopf „Buffen“ (`PreClick` setzt Ziel außerhalb des Kampfes), große Segen nur wenn die ganze Klasse denselben will (seit 6.102.0.0), nichts gesendet | `docs/systems/ui.md`, Abschnitt *Segen verteilen* |

Cross-repo tasks (something touches Codex **and** Companion **and/or**
Bot): read this table's Companion-doc pointers first — they are the
authoritative contract for the wire format, and the Codex-local docs
above only add what's specific to this repo's implementation.

## What this edition deliberately does not have

Do not add these back without a stated reason that survives the question
"what number is this built on, and where does that number come from?":

| Nicht vorhanden | Warum |
|---|---|
| Simmen, Statgewichte, Zielausrüstung **im Addon** | Das Addon rechnet keinen Sim und schreibt keine Gewichte fest hinein. **Ausnahme seit 1.1.18.0, auf Wunsch („geschlossener Kreislauf“):** den Sim rechnet die Companion lokal mit wowsims/forever (MIT, fest Stufe 60); das Addon legt nur die Anfrage bereit (`modules/simexport.lua`, `SavedData.sim[Name-Realm]`, je Charakter, ab Werk aus, Frage beim zweiten Einloggen auf 60 – nur wenn der Rückweg `data/companion_sim.lua` existiert) und zeigt, was zurückkommt (`modules/simresults.lua`, Phase 3: Tooltip-Vergleich mit dem Angelegten, Werte der Gegenstände aus der Tabelle der Companion – `items`/`suffixes` aus der wowsims-Datenbank, **nie** aus dem Client –, Unterschied unter zwei Standardfehlern = „kein messbarer Unterschied“, Effekte/Setboni „nicht bewertet“, Tanks Bedrohung/Überleben getrennt, Hinweis „neuer Sim“ ab 3 Teilen sofort, sonst nach 30 Minuten Tragezeit (1.1.29.0), oder bei neuen Talenten; Phase 4: Kandidaten aus Taschen und Auktionshaus in der Anfrage, Bulk-Sim der Companion nur für Schaden, „Im Sim gemessen“ im Tooltip, Reiter „Ausrüstung“ unten am Auktionshaus in `ui/simauction.lua` – Charakter, Angebote je Platz, Höchstpreis je Platz in `SavedData.sim[…].ah`; Tooltip nennt, wogegen verglichen wird, „Dafür“/„Dagegen“/„Zählt nicht für deinen Schaden“ und „Wert +x = so viel Schaden wie x Bezugswert mehr“, Verzauberung des Angelegten ausdrücklich nicht mitgerechnet). Keine Gewichte für Wiederherstellung (Druide/Schamane, wowsims hat dort keinen Sim), keine unter Stufe 60. Vertrag: `../Companion-Forever/docs/sim-bridge.md`. |
| Sockelsteine, Verzauberungen, Umschmieden, Tempo-Schwellen | Hingen an `data/spec_profiles.lua`, `gems.lua`, `enchants.lua`, `breakpoints.lua` aus MoP. Keine davon sagt über Forever etwas aus. **Ausnahme seit 6.63.0.0, auf Wunsch:** ob ein Platz *überhaupt* verzaubert ist (`ui/enchants.lua`, Punkt im Charakterfenster) – welche Plätze zählen, lesen die Rezepte der Verzauberkunst in `data/professions.lua` (erzeugt, `community`), ob eine drauf ist, sagt der Link. Seit 6.64.0.0 nennt der Tooltip des Platzes bis zu drei Rezepte als **Filter, nicht als Wertung**: Wirkung passt zu Hauptwerten der Klasse (`EN.CLASS_WORDS`, Faustregel aus Classic) und zur Stufe (Fertigkeit ≤ Stufe × 6) Seit 6.65.0.0 bewertet der Tooltip auch eine **vorhandene** Verzauberung: erkannt über die Zeile „Verzaubert: …“ der Tooltipdaten gegen die Beschreibung des Rezeptzaubers (eindeutig oder unbekannt = kein Wort); beim Leveln „passt zu Klasse“, auf der Höchststufe „stärkste passende“ = kein passendes Rezept des Platzes verlangt mehr Fertigkeit. *Zwischen* Werten (Beweglichkeit oder Ausdauer) wählt WeintCodex nie. |
| BiS-Listen | Setzen Bosslisten und Beute voraus — beides unveröffentlicht. |
| WeakAuras (das Addon, Import von Strings) | Für Forever nicht unterstützt – WeakAuras selbst ist für 12.x eingestellt. Was davon noch geht, bauen die **Erinnerungen** nach (`ui/reminders.lua`, seit 6.4.0.0): fehlende Buffs, Waffe, Begleiter und seine Laune, Munition und Vorrat außerhalb des Kampfes, eigene Procs und Abklingzeiten als Symbole. Seit 6.26.13.0 schlägt jede Klasse ihre Dauerbuffs vor (`R.CLASS_BUFFS`, IDs aus dem Lehrerbestand `data/trainer.lua`, Art `classic`, nur wenn gelernt); alles Weitere nennt der Spieler selbst; im Kampf nur Anzeige, keine Bedingungen auf geheimen Werten. |
| Karten- und Bossbilder **aus dem Spiel** | Blizzard hat für Forever keine Dungeonkarten veröffentlicht (im Beta-Client liegt für vier der neun Instanzen überhaupt Material), und das Material gehört Blizzard. Ein geratener Texturpfad zeichnet im Spiel ein grünes Rechteck. **Eigenes** Artwork fällt unter keinen der beiden Gründe: seit 5.2.0.7 trägt die Hall of Thanes fünf eigene Bilder; Ragefire Chasm ist der zweite, Ruins of Lordaeron der dritte, Wailing Caverns der vierte und The Deadmines der fünfte und Shadowfang Keep der sechste, Excavation Site der siebte bebilderte Dungeon, seit 6.29.4.0 auch Blackfathom Deeps, The Stockade, City of Dalaran, Scarlet Monastery (Friedhof) und Gnomeregan, seit 6.29.5.0 Razorfen Kraul, seit 6.49.0.0 Uldaman, Zul'Farrak, Maraudon und der Tempel von Atal'Hakkar, seit 6.49.1.0 die Blackrocktiefen, seit 6.50.1.0 der Düsterbruch, seit 6.50.2.0 die Untere Schwarzfelsspitze, seit 6.58.0.0 die Scholomance, seit 6.60.0.0 Stratholme, seit 6.61.0.0 die Obere Schwarzfelsspitze, seit 1.0.6.1 alle 29 Dungeons mit allen 252 Bossen, seit 1.0.27.0 mit allen 265 (`media/dungeons/`, `data/artwork.lua`) — sie behaupten nichts über das Spiel, und ein bebilderter Dungeon ist kein besser belegter. `boss.position` sagt weiter in Worten, wo einer steht. **Ausnahme seit 6.72.0.0, auf Wunsch:** die Karten der *klassischen* Instanzen, die **im Forever-Client liegen** (das Spiel zeigt sie nur nicht), über ihre Bildnummern (`ui/dungeonmap.lua`, Bestand `data/dungeonmaps.lua` **erzeugt** von `.github/scripts/import_dungeonmaps.py` aus OpenMap, MIT, `community`) – WeintCodex liefert kein Bild aus, und eine Kachel, die der Client nicht setzt, zeigt nichts. Die neuen Forever-Dungeons haben im Client keine Karte (UiMap-Tabellen des Builds 1.60.1.70862 geprüft); **seit 1.0.5.38** zeigen Dalaran, Ruinen von Lordaeron, Hall of Thanes und Ausgrabungsstätte **Zeichnungen von Santiago Reyes** („Atlas de Azeroth: Forever“, `data/dungeonmaps_forever.lua`, `media/dungeonmaps/`, gepackt mit `.github/scripts/make_dungeonmaps.py`) – seine Erlaubnis für Addons gilt nur mit unveränderten Wasserzeichen, Nennung unter der Karte und ohne Verkauf; Unveröffentlichtes von ihm nicht aufnehmen. Seit 1.0.6.9 auch Drowned City, Krol'dok, Alcaz, Blackmaw Hold und Shaper's Terrace (auf sreyesmaps.com veröffentlicht). Seit 1.0.10.8 zusätzlich vier seiner Zeichnungen des Tempels von Atal'Hakkar (für Season of Discovery, veröffentlicht 12.02.2025) als Ebenen 2–5 hinter der Karte des Spiels – ohne eigene Lage darauf. Seit 1.1.10.0 auch die Raids Hyjal Summit und Barrow Deeps über Bildnummern des Clients aus MapUtils (`data/raidmaps.lua` **erzeugt** von `.github/scripts/import_raidmaps.py`, GPL-3.0, nur Daten); seit 1.1.13.0 Hyjal Summit zusätzlich mit den vier veröffentlichten Zeichnungen von Santiago Reyes als Ebenen 1–4, Bilder unverändert aus MapUtils' `media/`, wie Atal'Hakkar; seit 1.1.16.0 ebenso Barrow Deeps mit seinen drei Zeichnungen als Ebenen 1–3). |
| Aurenleisten (Restzeit als Leiste über Spieler- oder Zielrahmen, „wie ElvUI“) | Im Kampf gibt der Client Addons weder die Auren des Ziels noch die eigenen heraus („Auras cannot be accessed when secret while tainted“), und der Aurenbehälter des Spiels füllt eigene Leisten nicht einmal außerhalb des Kampfes – gemessen in 6.6.0.1 bis 6.6.0.3, ausgebaut in 6.6.0.4. Im Kampf: verfolgte Leisten des Abklingzeitmanagers. Details: `docs/systems/ui.md`. |
| Academy, WeintTV, Rotationshelfer | Brauchen ein auswertbares Kampflog. Ob Forever eines hergibt, ist nicht bestätigt — siehe `../Companion-Forever/docs/systems/forever-data.md`, letzter Abschnitt. |
| Ausrüstungs-Alarm, Einkaufsliste, Sockelfenster-Hilfe | Hätten ohne Verzauberungen und Sockel nichts zu melden. |
