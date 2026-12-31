# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_loadorder.lua (18)

- loadorder: tocFiles returns the addon's files, locale first and settings last
- loadorder: core/MediaSetup.lua loads before core/Constants.lua, and the TOC says why
- loadorder: LifecycleSetup loads before PerfSetup, and the TOC says why
- loadorder: CoreSetup loads after Namespace and before PerfSetup and DebugLogSetup
- loadorder: SkinSetup loads after CoreSetup and before every surface that draws, and the TOC says why
- loadorder: OptionsSetup loads before every settings page
- loadorder: Schema loads before every settings file, and the TOC says why
- loadorder: PerfSetup loads before every module
- loadorder: SecureFollow loads after Providers and the target and pet features, and the TOC says why
- loadorder: Preview loads after StandIn, and the TOC says why
- loadorder: modules/Diagnostics.lua loads after the console and before the settings
- loadorder: tocFiles skips libs, directives and comments, and uses forward slashes
- loadorder: every derived path exists on disk
- loadorder: the runner loaded exactly the TOC's files, in the TOC's order
- loadorder: the runner loaded exactly the vendored XML's library files, in its order
- loadorder: tests/perf.lua derives both halves of its list too
- loadorder: every TOC-listed authored file opens on the namespace bootstrap
- loadorder: the loaded library registered — NS.Perf is the lib, not the stub

### test_schema.lua (21)

- schema: validates with no shape errors and no unresolved paths
- schema: the minimap row's STORAGE default is pinned where the validator no longer looks
- schema: the General page opens on the Master controls tab, in the canonical order
- schema: General visibility is the four-value dropdown, not a boolean
- schema: a write through the seam stores the value and publishes CONFIG once, by section
- schema: a flat Master controls row publishes the master section
- schema: the session-only debug console row publishes nothing and stores nothing
- schema: GetSetting falls back to the shipped default when the profile lacks the key
- schema: ApplyDefault writes a COPY of a table default
- schema: ResolvePath and SetPath walk dotted paths and leave flat keys flat
- schema: a write stores, logs one [Set] line, reacts, then publishes CONFIG, once each
- schema: a refused write stores nothing, logs nothing, reacts to nothing and publishes nothing
- schema: a write to a path no row declares is refused and not stored
- schema: a table value is copied into the store, never aliased
- schema: a bulk act is ONE [Set] line counting only the rows it changed
- schema: a bracket that raises still closes, says so, and re-raises the same error
- schema: the counted profile reset counts rows off default, and never the global minimap row
- schema: before the db opens, GetSetting answers the shipped default
- schema: without the library, /pfe disable and /pfe enable still write the stored path
- schema: without the library, /pfe unlock and /pfe lock still write the stored path
- schema: without the library, a row-less path outside writeThrough is refused and not stored

### test_database.lua (9)

- database: InitDB stamps NS.SCHEMA_VERSION over a default of 0
- database: RunMigrations is idempotent
- database: a profile step runs over every stored profile, then stamps
- database: a raising step leaves the stamp and prints one line; a rerun is a no-op
- database: a counted profile reset restores defaults and publishes PROFILE once
- database: a profile switch publishes PROFILE and VISIBILITY
- database: v6 moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept
- database: v7 moves a stored Fade with party frames off to Out-of-range fade Off, in every profile
- database: v8 removes the target frames' aura keys from every stored profile and unit override

### test_coresetup.lua (7)

- coresetup: NS.Print is the library printer, reclaimed from AceConsole's embed
- coresetup: printed lines carry the cyan [PFE] tag
- coresetup: NS.MakeCloseButton hands the library this addon's folder name
- coresetup: without LibKa0s the printer still prints, and says the library is missing once
- coresetup: NS.CropIcon is the library's CropIcon, and crops Core's ICON_CROP (0.08) a side
- coresetup: without LibKa0s NS.CropIcon still crops 0.08 a side, and leaves a non-Texture alone
- coresetup: the cast bar's spell icon is cropped through NS.CropIcon, never a hand-written constant

### test_envsetup.lua (3)

- envsetup: NS.Version never answers nil — the fallback constant when no reader answers
- envsetup: without LibKa0s, Meta and Version read C_AddOns, then fall back to NS.version
- envsetup: Meta never reads the bare GetAddOnMetadata global

### test_mediasetup.lua (4)

- mediasetup: the console's monospace face is the library's, under this addon's folder
- mediasetup: NS.Icon builds catalog paths from this addon's folder
- mediasetup: without LibKa0s the face falls back to a real client font and icons answer nil
- mediasetup: LOGO_PATH is the shipped logo, derived from the folder name

### test_debuglog.lua (4)

- debuglog: NS.Debug is the instance's gated sink, bound bare
- debuglog: enabling logging flips NS.State.debug and writes nothing to the profile
- debuglog: without LibKa0s, `debug on` still sets the flag and acknowledges it
- debuglog: the degraded stub's ack and checkbox label are routed through NS.L

### test_perfsetup.lua (5)

- perfsetup: every bucket is declared, in report order
- perfsetup: suspend and resume reach every registered module and republish visibility
- perfsetup: `/pfe perf` answers lines to print
- perfsetup: live and stub both carry every Perf member the addon's source reads
- perfsetup: without LibKa0s the stub carries every member the addon calls

### test_lifecycle.lua (7)

- lifecycle: a secure write out of combat runs at once
- lifecycle: in combat a secure write queues, the same key replaces, and regen flushes in order
- lifecycle: the regen events drive NS.State.inCombat and republish visibility
- lifecycle: a blocked action blamed on this addon is logged, ungated
- lifecycle: PendingSecureKeys is a copy of the queued keys, in first-queued order
- lifecycle: one raising deferred write is reported, and the rest of the queue still runs
- lifecycle: the session blocked-action counter counts only this addon's blocks

### test_bus.lua (13)

- bus: two receivers of one message on their own targets both fire
- bus: every message is prefixed Ka0s_PartyFrameEnhanced_
- bus: no message has more than one sending file
- bus: every receiving module is named in its message's Consumers cell in docs/ARCHITECTURE.md
- bus: a stand-down takes a receiver's events AND messages down, and a stand-up puts both back
- bus: a stand-up replays the record as it is NOW, not a snapshot from the way down
- bus: a method-name handler survives the round trip and is called as a method
- bus: re-registering a key after forgetting it never grows the record
- bus: a registration made while the addon is stood down is recorded and NOT live until it stands up
- bus: NS.MSG is strict, so a mistyped key raises instead of sending nil
- bus: without the library, a receiver still gets a private target that hears the bus
- bus: without the library nothing is recorded, so a stand-down leaves the receivers live (a stated limitation)
- bus: without the library NS.MSG declares the same four names

### test_compat.lua (21)

- compat: IsSecret answers false without the client's issecretvalue
- compat: FrameUnit prefers displayedUnit, then unit, then unitToken, then the attribute
- compat: FrameUnit rejects a secret, an empty string and a non-string, and moves on
- compat: FrameVisible fails open on a secret and closed on nil or an error
- compat: UseRaidStyleParty reads Edit Mode first and the CVar second
- compat: IsAddOnLoaded goes through C_AddOns and answers false without it
- compat: IsSecret answers exactly one boolean, true only for what the client marks secret
- compat: UnitCharacterName is the library's member on the live load
- compat: without the library UnitCharacterName answers UnitName's name alone and joins nothing
- compat: ClientKey is the library's member on the live load, and nil without the library
- compat: IsSecret is the library's member on the live load
- compat: without the library the guard stub answers what the library answers, fixture for fixture
- compat: NS.Compat carries every LibKa0s-Compat-1.0 member it wires
- compat: CastInfo takes a sentinel cast name as a cast and a sentinel channel name as a channel
- compat: RaidMarker shows a sentinel index and hides on nil
- compat: no truth test on a possibly secret cast, name, health or marker value
- compat: FrameUnit's guard rejects a secret string the type test would let through
- compat: ClassToken's guard rejects a secret class token the type test would let through
- compat: Reaction's guard rejects a secret reaction the type test would let through
- compat: KnownSpell resolves the highest rank by name and skips a spell the player does not know
- compat: SpellInRange answers the client's flag, a secret untouched, nil when it cannot say

### test_providers.lua (23)

- providers: Blizzard classic maps party1..4 by unitToken, and no player without PlayerFrame
- providers: Blizzard classic pins the player's row to PlayerFrame (#8)
- providers: classic's PlayerFrame follows Include my own row, and a toggle re-sends LAYOUT
- providers: classic's PlayerFrame maps by name, in a vehicle too, and drops while hidden
- providers: PlayerFrame is classic-only: raid-style keeps its own player frame
- providers: Blizzard raid-style maps the player too, and follows a re-sort
- providers: EllesmereUI outranks Blizzard in Automatic, and reads the secure unit attribute
- providers: the General page can pin Blizzard even with EllesmereUI on screen
- providers: EllesmereUI's frames are ignored unless the addon is loaded
- providers: hidden member frames and raid tokens are skipped
- providers: a raid group puts the map to sleep
- providers: solo puts the map to sleep
- providers: a resolve that finds what it already had sends no LAYOUT
- providers: any number of requests before the next frame cost one resolve
- providers: a hooked member frame's unit change requests a resolve
- providers: enabled, exactly one EditMode.Exit callback is registered, owned by Providers
- providers: suspended, the Edit Mode burst arms nothing even when reached directly
- providers: suspended, requests do nothing and events come off
- providers: a refused event name costs only itself, and is recorded once across a disable/enable
- providers: /pfe status names the events the client refused
- providers: in a raid, a roster change arms no resolve and recolors no cast bar
- providers: the roster change that turns a party into a raid still empties the map
- providers: in a party, a roster change still bursts

### test_anchor.lua (14)

- anchor: attached pins each element to its unit's frame by the configured points
- anchor: a pass that changes nothing makes no SetPoint call
- anchor: match width pins both edges instead of one point
- anchor: free placement stacks included units down from the holder
- anchor: a secure feature in combat fades what would move and defers the pass to regen
- anchor: a drag saves the holder's position and ResetPositions clears it
- anchor: LAYOUT re-applies every registered feature
- anchor: a section stripped of its defaulted point still pins, from the shipped default
- anchor: unlocking gives the name plate a grabbable body and arms every element's drag
- anchor: a holder's settings mark and a right-click on its strip open the feature's page
- anchor: the settings mark drags its stack like the name it sits beside
- anchor: with no icon art a holder has no settings mark and registers no right-click
- anchor: a holder opts out of the client's layout cache; the addon owns its position
- anchor: a holder still builds on a client without SetDontSavePosition

### test_profile_switch.lua (11)

- profile switch: Anchor places by the NEW profile even when it hears PROFILE first
- profile switch: a real SetProfile each way follows the profile
- profile switch: a cast bar holds an interrupt for the new profile's time
- profile switch: Reset all settings on a free profile returns it to attached
- profile switch: copying a free profile in places by the copy
- profile switch: a switch, a copy and a reset each forget unsaved settings text once, before the redraw
- profile switch: copying an unlocked profile in combat keeps preview off and relocks it
- profile switch: copying a locked profile in combat changes nothing and says nothing
- profile switch: VISIBILITY heard before CastBars' PROFILE paints the preview cast from the new profile
- profile switch: leaving preview for a profile on another skin repaints the cast bars without an error
- profile switch: the skin step's reskin applies the NEW profile's click-to-target, never the old one's

### test_castbars.lua (36)

- castbars: each included unit's bar registers exactly the cast events, for its own unit
- castbars: nothing in the addon registers a UNIT_SPELLCAST event globally
- castbars: turning the feature off unregisters every unit; on registers them again
- castbars: a refused UNIT_SPELLCAST name leaves the bar's other cast events registered
- castbars: a cast start shows the bar with the name, icon and an engine-driven fill timer
- castbars: a channel drains, and without the engine timer the bar is driven from the same object
- castbars: the time text shows seconds left, refreshed at most ten times a second
- castbars: an interrupt holds the bar in the failed color with the client's word, then hides
- castbars: an untouched profile holds an interrupt 0.5 seconds and fades over 0.3
- castbars: Interrupt hold duration and Cast fade duration reach the next cast that ends
- castbars: the two times keep their bounds on /pfe set
- castbars: a stop that arrives after the next cast began keeps the bar on the new cast
- castbars: a stop the client never sent is caught by the tick
- castbars: a secret notInterruptible picks the fill and the shield on the C side
- castbars: the show decision hides a casting bar for master off, Never, and a missing frame
- castbars: preview shows every included bar with placeholder content, and clears on exit
- castbars: preview draws each cast state on its own unit
- castbars: an empowered cast draws a mark at the end of each stage, the hold's end excluded
- castbars: the marks follow the bar's width when it changes
- castbars: a five-share empower draws four marks, and shares past MAX_PIPS draw none
- castbars: a plain cast or channel draws no stage marks
- castbars: a secret stage share draws no marks and does no arithmetic on it (fail closed)
- castbars: a bar whose width reads secret draws no marks and does no arithmetic on it
- castbars: no stage API (WoW Forever) or no answer draws no marks
- castbars: Show empower stages off hides the marks, live, and on draws them again
- castbars: the marks paint from the owner token pf.stagePip on every restyle
- castbars: the preview's Retail player row draws sample stage marks; Forever draws none
- castbars: Show cast target is off by default, and off the target is never read
- castbars: on, the bar reads 'Spell » Target', the target in its class color
- castbars: a cast with no target, or no API, draws the spell's name alone
- castbars: with Show spell name off the target draws alone
- castbars: a secret target name goes straight to SetFormattedText; a secret class colors nothing
- castbars: the preview's casts show the sample target while Show cast target is on
- castbars: the preview's party3 cast has a long spell name, beside its time and off with Show spell name
- castbars: without LibKa0s-Sim-1.0 the preview's cast target reads Preview target, uncolored
- castbars: suspended, every bar unregisters and hides; resumed, they come back

### test_targetframes.lua (40)

- targetframes: every button is a secure unit button acting on its owner's target
- targetframes: the state driver folds General visibility in, and hides what is not allowed
- targetframes: attached with no party frame on screen, the driver is hide
- targetframes: in combat a driver change is queued, never written, and lands at regen
- targetframes: a driver changed and changed back in combat ends on the last request
- targetframes: click to target unticked and re-ticked in combat stays on after combat
- targetframes: click to target sets the attribute and the mouse, both ways
- targetframes: UNIT_TARGET paints the name, health, percent and marker
- targetframes: on WoW Forever a player target's label is its first name and surname
- targetframes: on Retail the label is the name alone, never the realm
- targetframes: the name label is one line held between the bar's left edge and the percent
- targetframes: NPCs color by reaction, players by class when asked, the swatch otherwise
- targetframes: a secret class and a secret reaction never reach a table lookup
- targetframes: the ticker runs only while someone has a target, and repaints health
- targetframes: a secret UnitExists never makes the tick repaint a hidden button
- targetframes: an unchanged plain health is not repainted by the tick
- targetframes: Update health off draws the bar full with no percent, and the ticker never runs
- targetframes: a new Health refresh pace restarts a running ticker at it
- targetframes: the marker sits on its configured point of the bar, nudged by its offsets
- targetframes: preview shows every allowed button with placeholder content
- targetframes: preview draws hostile, neutral, friendly and a player's class with reaction on
- targetframes: party4's placeholder is the library's sample hunter in the client's name shape
- targetframes: the preview's party3 target has a long name beside its percent, on both clients
- preview: the target placeholders carry the skull, and none with Show raid marker off
- targetframes: PLAYER_TARGET_CHANGED is registered ONCE, on the module, not per button
- targetframes: PLAYER_TARGET_CHANGED repaints the player's target button
- targetframes: suspended, no events, no ticker, every driver unregistered
- targetframes: a target that had not resolved at paint time is repainted by the ticker
- targetframes: with Update health off, the ticker runs only until a pending target resolves
- targetframes: the marker draws above the border
- targetframes: the module's own events are held only while the feature is on and in a party
- targetframes: the debug line's UnitName is not evaluated with debug off
- targetframes: no auras at all (PFE-7b): no setting, no icon, no aura read
- targetframes: the target of target is off by default
- targetframes: the ticker runs for the target of target on the compound token
- targetframes: the target of target is a line of its own, in its class color when plain
- targetframes: a secret target-of-target name goes straight to SetFormattedText
- targetframes: the target of target is laid out from the settings
- targetframes: preview draws a sample target of target
- targetframes: the preview's target of target is in the sample's class color, goes with the setting off, and reads Preview target of target without the library

### test_petframes.lua (14)

- petframes: each button acts on its owner's pet token
- petframes: click to target unticked and re-ticked in combat stays on after combat
- petframes: UNIT_PET listens on the owner, the health events on the pet token
- petframes: a new pet paints fully; a health event repaints health only
- petframes: Use class color takes the OWNER's class
- petframes: Update health off drops the health events and draws the bar full
- petframes: suspended, events come off and every driver is unregistered
- petframes: a new pet paints its raid marker; RAID_TARGET_UPDATE repaints it
- petframes: the marker sits on its configured point of the bar, nudged by its offsets
- petframes: the marker draws above the border
- petframes: RAID_TARGET_UPDATE is held only while the feature is on and in a party
- petframes: preview shows every allowed button with placeholder content
- preview: the pet placeholders carry the skull, and none with Show raid marker off
- petframes: a secret pet name and health go to the widgets untouched

### test_unitstyle.lua (11)

- unitstyle: a unit with no style of its own draws the section itself
- unitstyle: a unit's override wins, every other key reads through to the base
- unitstyle: the panel reads the edited unit's value, the CLI path reads the base
- unitstyle: only style rows are per-unit; the General and Size and position rows edit the base
- unitstyle: a page editing one unit draws its per-unit rows alone; a reset reaches every row
- unitstyle: Same as others drops the unit's style and repaints its bar
- unitstyle: a target frame and a pet frame paint each unit with its own style
- unitstyle: the raid marker is the bar's height at 0, its own size otherwise, one unit's size its own
- unitstyle: the page's Defaults drops every unit's own style with the base rows
- unitstyle: the banner lists All units and each unit, marking a unit with its own style
- unitstyle: a profile reset drops every unit's own style

### test_securefollow.lua (23)

- securefollow: setup — target and pet attached at their shipped placement
- securefollow: one restricted snippet per RE-SORTING provider, and none for classic
- securefollow: one SecureHandlerBaseTemplate header, hidden, holding a ref to every button
- securefollow: Sync publishes the provider and each feature's placement as attributes
- securefollow: a Sync that changes nothing writes no attribute
- securefollow: a placement change in combat is queued, and lands at regen
- securefollow: a re-sort in combat moves the member's target and pet frames to its new frame
- securefollow: match width follows with both edges
- securefollow: the snippet does nothing for another attribute, a raid unit, nil, or a stale provider
- securefollow: a feature that is not live is left alone by the snippet
- securefollow: frames that appear in combat are wrapped at regen, once each
- securefollow: Blizzard classic and unprotected frames are never wrapped
- securefollow: a refused wrap is recorded and leaves that frame on the fade
- securefollow: a re-sort onto a wrapped frame is followed, not faded, and re-pinned at regen
- securefollow: a re-sort onto an UNWRAPPED frame still fades (the COMBAT-6 fallback)
- securefollow: regen re-pins a followed element even when the map is back where the memo was
- securefollow: stand-down gates every follow off and unwraps where ours is outermost
- securefollow: stand-down restores another addon's outer wrap and leaves ours gated beneath it
- securefollow: a raising re-wrap of another addon's handler is reported and the unwrap pass goes on
- securefollow: a stand-down in combat queues the gate and the unwrap for regen
- securefollow: without SecureHandlerWrapScript the module is inert and the fade is unchanged
- securefollow: the degraded build (LibKa0s absent) loads the module
- securefollow: teardown — the placement the earlier suites left is put back

### test_rangefade.lua (23)

- rangefade: every cast bar, target frame and pet frame sits under its unit's feature fade frame
- rangefade: Blizzard raid-style — the member frame's SetAlpha is copied to its unit
- rangefade: EllesmereUI — a secret range flag is replayed through SetAlphaFromBoolean
- rangefade: a secret alpha the client refuses falls back to the frame's own outOfRange
- rangefade: Blizzard classic has no fade to copy — UnitInRange drives it instead
- rangefade: off, in preview, or with no party frame, every fade is full alpha
- rangefade: status names which way the fade is running
- rangefade: Own range check fades each feature to its own opacity, the party frame ignored
- rangefade: Own range check resolves the highest rank known, skips unknown spells, re-resolves on SPELLS_CHANGED
- rangefade: Own range check measures a dead member by the resurrect, and falls back to UnitInRange
- rangefade: Own range check hands a secret answer to SetAlphaFromBoolean, never compares it
- rangefade: under Own range check the preview draws party4 out of range at each feature's opacity
- rangefade: Own range check ticks only in a party with a spell to ask, and a suspend stops it
- rangefade: a perf run's suspend drops the range event and restores full alpha
- rangefade: UnitMap and HookedCount report the frame map and the hooks, read-only
- rangefade: Match party frames copies the party frame's strata, a level over its children
- rangefade: a forbidden child of the party frame is skipped, never read
- rangefade: a child that refuses its reads but is not flagged forbidden ends the walk there
- rangefade: a party frame that cannot be read falls back to LOW at a fixed level
- rangefade: a secret strata falls back to LOW and never indexes the rank table
- rangefade: a fixed strata overrides the party frame's, and nothing to copy lands on LOW
- rangefade: a free-placement holder stacks on its elements' strata, under every one of them
- rangefade: a strata change in combat waits for the secure queue

### test_layers.lua (5)

- layers: one table names every strata and level the addon writes
- layers: the element ladder is root < fill < border < overlay, all inherited
- layers: the overlay takes no mouse, so a click-to-target button keeps its click
- layers: Show border off clears the border's backdrop and keeps it shown
- layers: the Frame strata row's tooltip is the library's strata tooltip

### test_party.lua (6)

- party: InParty is a party of 2-5 — not solo, not a raid
- party: solo, nothing shows — free placement included — and no unit events are registered
- party: in a raid, nothing shows — free placement included — and no unit events are registered
- party: a roster change republishes VISIBILITY only when the party answer flips
- party: preview skips the rule — unlocked solo, the free-placement placeholders show
- party: /pfe status says so when you're not in a party

### test_preview.lua (8)

- preview: unlocking turns preview on and makes free-placement holders grabbable
- preview: unlocking in combat is refused, the stored lock stays, and the player is told why
- preview: the lock is the only switch, and there is no hold API left
- preview: one VISIBILITY each way, and a redundant write sends nothing
- preview: neither /pfe preview nor /pfe test exists — lock and unlock are the switch
- preview: a profile saved unlocked comes back in preview
- status: names the frame system, each unit, each feature, and anything switched off
- preview: PLAYER_REGEN_DISABLED is held only while unlocked, and combat still re-locks

### test_standin.lua (19)

- standin: Automatic imitates EllesmereUI when loaded, else raid-style or classic by Edit Mode
- standin: a pinned Frame system wins — EllesmereUI even unloaded, Blizzard by Edit Mode
- standin: the source is the imitated system's first member frame
- standin: copies the source's size and top-left through the effective-scale ratio
- standin: a zero size takes the system's fallback, and no position goes to the center
- standin: a secret size or position is never compared — fallback and center
- standin: draws beneath what attaches to it, on the strata of the frames it imitates
- standin: marks the sample you's name (test), with no corner tag for an element to cover, and drags
- standin: the (test) mark reads the skin's text.muted, and a skin switch repaints it
- standin: on WoW Forever the name is the sample you's first name and surname, held to the frame's width
- standin: the preview never draws the player's real name or realm (LibKa0s#138)
- standin: the class color is still the player's own; only the label is the sample's
- standin: imitating EllesmereUI, its configured party size beats what the hidden button measures
- standin: fills party1 only when no real frame holds it, and clearing it restores the real map
- standin: setting and clearing it resolve at once, each sending LAYOUT
- standin: cleared while suspended, it leaves the map at once and the resume re-sends LAYOUT
- standin: opts out of the client's layout cache; the addon places it every time
- standin: still builds on a client without SetDontSavePosition
- standin: is on a host strata from the moment it is built, before it is first placed

### test_preview_standin.lua (18)

- preview: solo, unlocking raises the stand-in in party1's place; locking ends it
- preview: solo on the classic look with Include my own row, your row's placeholders pin to PlayerFrame
- preview: in a party, unlocking is placeholders on the real frames and no stand-in
- preview: in a raid it is the stand-in too
- preview: it switches live — joining hides the stand-in, leaving brings it back, it stays on
- preview: unlocking is refused in combat, disabled or suspended — one line each
- preview: locking is never refused, so a refusal cannot strand the elements unlocked
- preview: combat re-locks at PLAYER_REGEN_DISABLED (stand-in)
- preview: combat re-locks at PLAYER_REGEN_DISABLED (party)
- preview: the master switch going off re-locks
- preview: a perf-run suspend re-locks, and the stand-in leaves the map at once
- preview: party1's target button pins to the stand-in, and after the lock its driver hides it
- preview: unlocking out of a party is what creates the stand-in
- preview: a Frame system change re-dresses the stand-in
- preview: with Match party frame width, party1's cast bar pins both edges to the stand-in
- preview: the placeholder cast is drawn full, so the whole bar shows
- preview: Lock frame is the switch, and no Test mode row survives beside it
- preview: status names what preview is showing, and neither verb survives in NS.COMMANDS

### test_fade.lua (17)

- fade: the three Window settings default to on, 0.2 s in and 0.2 s out, profile-scoped
- fade: the library reads this addon's settings for its owner name, at every show and hide
- fade: General has a Window tab with the library's three rows, after All elements and before Skin
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a composed row's tooltip says its default once
- fade: the stand-in fades in on show and ends at full alpha
- fade: the stand-in fades out before the real Hide, and counts as hidden from the start
- fade: a show during the stand-in's fade-out reverses it from where it is
- fade: with the fade off or at 0 s the stand-in shows and hides at once
- fade: /pfe lock then /pfe unlock inside the fade-out turns the stand-in round, and it stays party1's frame
- fade: a roster update while the stand-in fades in or rests does not restart its fade
- fade: joining a party while the stand-in fades in hands party1 to the real frame at once and fades the stand-in out
- fade: the placeholders on the stand-in show at full alpha while it fades in (C8)
- fade: combat re-locks an unlocked preview; the stand-in leaves the map at once and is gone at the fade's end (at rest)
- fade: combat re-locks an unlocked preview; the stand-in leaves the map at once and is gone at the fade's end (half way through its fade-in)

### test_class_color_preview.lua (9)

- class preview: out of a party the cast bar fill draws the player's class, skin companion false
- class preview: out of a party the cast bar text draws the player's class, skin companion false
- class preview: out of a party the cast bar fill draws the player's class, skin companion true
- class preview: out of a party the cast bar text draws the player's class, skin companion true
- class preview: out of preview, an absent unit has no stand-in
- class preview: a real party member wins over the stand-in
- class preview: a roster change repaints the cast bar text in the new member's class
- class preview: the target frames' preview draws the player's class with reaction off
- class preview: the pet frames' preview draws the player's class

### test_sample_names.lua (3)

- sample names: the matcher flags a person or realm literal and passes prose
- sample names: no Sample/Mock person literal lives outside tests/, libs/ and frozen docs
- sample names: the library publishes the surfaces a future sample would read

### test_debug_coverage.lua (13)

- coverage: a secure write queued in combat logs once per key held, then one flush line
- coverage: entering combat, entering the world, and the stand-down and stand-up each log once
- coverage: a stand-down in combat names the secure writes it leaves held
- coverage: a profile delete logs its one line, and the callback is registered
- coverage: a free-placement reset and a drag each log one line
- coverage: an unlock refused in combat names the guard on the console
- coverage: the [Init] summary says whether EllesmereUI's raid frames are loaded
- coverage: EllesmereUI loading after us logs one line
- coverage: a refused EditMode.Exit registration is logged once per distinct error
- coverage quiet: repeated UNIT_TARGET with the same target logs once, a new target once more
- coverage quiet: repeated UNIT_PET with the same pet logs once
- coverage quiet: previewing out of a party, a roster burst re-logs no unchanged stand-in
- coverage quiet: the range fade logs its mode on change, not on every LAYOUT

### test_debug_reasons.lua (21)

- reasons: the target line names a plain, a secret and a missing target, and tests no name bare
- reasons: a target or pet frame that is not allowed to show says why, once per feature
- reasons: the report's button lines give the same reason
- reasons: a pass over five buttons writes one driver line per feature, held or not
- reasons: a cast bar that shows says so once per unit, and again after it was hidden
- reasons: a cast event with no cast to read says so, once until one is read
- reasons: a hidden cast bar gives each reason once, however many casts it hides
- reasons: a refused follow builds no text with logging off, and the report keeps the first reason
- reasons: a refused event at the stand-up is joined into a line only with logging on
- reasons: a settings upgrade at login is held and written when logging goes on, once
- reasons: two login facts wait for logging to be turned on
- reasons: a resolve that finds no party frames names the cause, once
- reasons: a party frame on screen whose unit cannot be read is counted, once
- reasons: a page's Defaults says how many units lost a style of their own
- reasons: a refused profile command names its guard on the console
- reasons: a drop whose position the client does not give says that it was not saved
- reasons: a skin picker or notice held for combat says so, once per hold
- reasons: Own range check names the spells it uses, or that it has none
- reasons: a copied opacity the client refuses is said once
- reasons: the report lists the styles a unit has of its own
- reasons: the report gives each unit's fade now, a secret one as the sentinel

### test_library_lines.lua (13)

- library lines: an unknown verb writes one [Cmd] refusal to this addon's console
- library lines: the disabled gate writes one [Cmd] refusal, and the chat line stays one
- library lines: a `set` the parser refuses writes one [Cmd] line naming the path
- library lines: a refusal this addon decides stays its own line, with no [Cmd] copy
- library lines: each Lifecycle edge is one [Lifecycle] line in this addon's console
- library lines: a hold that changes nothing writes no [Lifecycle] line
- library lines: a second hold is named in the set, and releasing one fires no edge
- library lines: a Clear re-arms the target change gate, so an unchanged target says itself again
- library lines: turning logging on re-arms the gates, and nothing is remembered while it is off
- library lines: no hand-rolled change gate is left in the addon's own files
- library lines: the launcher's dependency line, written at OnEnable, lands when logging turns on
- library lines: with logging already on, the launcher's state line is written at once, once
- library lines: a page Defaults refused by the combat lock is one [Cfg] line, once per combat

### test_perf_buckets.lua (3)

- perf: every declared bucket is reached by a real bracket
- perf: each nested bucket is observed inside the parent it declares
- perf: capture off, no bracket calls the sink

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_slash.lua (39)

- slash: every NS.COMMANDS entry is a positional {name, desc, fn} triple
- slash: the reserved verbs are all present
- slash: a bare /pfe opens the settings panel through `config`, not the help
- slash: whitespace-only input is a bare /pfe
- slash: `help` prints the command list and opens nothing
- slash: /pfe and /partyframeenhanced are both registered through AceConsole
- slash: `version` prints the TOC version
- slash: `unlock` and `lock` write `locked` through the seam
- slash: `set` parses and stores a schema value, `reset` puts it back
- slash: `perf` prints what the harness returns
- slash: NS.COMMANDS holds the nineteen verbs in their documented order
- slash: bare `profile` lists the profiles, current marked, then the sub-verb help
- slash: an unknown verb says so and prints help
- slash: `enable` and `disable` are ALIASES for the Enable row -- no state of their own
- slash: `enable` echoes the stored value in the shared `path = value` shape
- slash: the dispatcher answers while the addon is DISABLED -- the pair is never one-way
- slash: a feature verb REFUSES while disabled -- one line, and it does NOT act
- slash: `unlock` refuses at the DISPATCHER, before the write seam
- slash: the gate is DENY BY DEFAULT -- every verb outside the live set refuses
- slash: the live set still ANSWERS and still ACTS while the addon is off
- slash: `profile new` on an existing name refuses and does NOT wipe it
- slash: `profile new` switches once: one PROFILE, no reset line
- slash: `profile use` on a missing name refuses and creates nothing
- slash: `profile copy` refuses a missing name and the current profile, with no Lua error
- slash: `profile delete` on a missing name refuses instead of claiming it deleted
- slash: `profile <name>` switches to an existing profile and the profile handler runs
- slash: `profile use <name>` switches through the same library path
- slash: `profile <unknown>` refuses, lists the profiles and creates nothing
- slash: `profile <name>` keeps case, so a wrong-case name is refused with a did-you-mean
- slash: `profile "<name with spaces>"` strips the quotes and keeps the spaces
- slash: a sub-verb matches in any case, and the current profile is already on
- slash: `profile <name>` refuses in combat and switches nothing
- slash: `status` writes its report to the console, ungated and revealed, with one chat pointer
- slash: the `status` pointer line is the locale's
- slash: without LibKa0s, `status` streams its report to chat with no pointer
- slash: `status` prints the frame system's label through NS.L
- slash: `status` names an unlock with preview on once
- slash: `status` still reports an unlock whose preview was refused
- slash: `/pfe debug` hands its word to DebugLog:DebugVerb and toggles the window only on a decline

### test_disabled.lua (25)

- disabled: the baseline — enabled, the addon registers and draws
- disabled: every registration the addon owns is UNREGISTERED, not gated
- disabled: nothing is left armed to wake up
- disabled: leaving Edit Mode while disabled arms nothing
- disabled: every frame that was on screen is hidden, and refused at the source
- disabled: the fade frames and the free-placement holders are hidden
- disabled: the secure-follow header gates every in-combat follow off, and draws nothing
- disabled: no game event produces a write, a line, or a frame
- disabled: the whole reserved surface still answers, and only feature verbs refuse
- disabled: both diagnostics forms write a report, and it says the addon is stood down
- disabled: `profile` is live -- it lists and it switches while the addon is off
- disabled: re-enabled, the addon rebuilds from CURRENT state
- disabled: re-enabled, the fade frames and the holders are shown again
- disabled: two holds, one latch — releasing one never resurrects the other's addon
- disabled: the launcher's LEFT click opens the panel and its menu grays every feature toggle
- disabled: out of combat, the target and pet state drivers are UNREGISTERED
- disabled: re-enabled, the released state drivers are re-installed
- disabled: in combat, the release is queued and PLAYER_REGEN_ENABLED completes it
- disabled: the pending-secure watcher is its own AceEvent target, armed once and released
- disabled: in combat, the fade frames and holders hide once combat ends
- disabled: unlocking through the seam prints only the collection line and writes nothing
- disabled: under the perf hold alone a feature verb prints the perf line and writes nothing
- disabled: one-shots armed before the disable are canceled by it, not drained
- disabled: the notice retry never writes the account record on a stood-down addon
- disabled: the suite leaves the world enabled for the suites after it

### test_diagnostics.lua (18)

- diagnostics: the console carries the brand and reads the sections at run time
- diagnostics: every DX-PF section is present, in order
- diagnostics: the always-print rows print at their defaults, other defaults do not
- diagnostics: per feature per unit, the element fields and the secure wants
- diagnostics: the free-placement position prints stored and applied
- diagnostics: the secure-write queue's keys, the flush listener and the blocked count
- diagnostics: the in-combat follow's header, wrapped frames and refusals
- diagnostics: stood down with a write queued in combat, the flush listener reads armed
- diagnostics: a unit pinned to the stand-in is marked as such
- diagnostics: the frame system, the unit map and the range fade
- diagnostics: stood down, runtime sections say so and stored settings still print
- diagnostics: a raising read costs exactly one line and the next section still runs
- diagnostics: a secret value reaches no comparison and prints as the sentinel
- diagnostics: over the cap, the report ends in the truncated line and then the end marker
- diagnostics: the report writes no setting, queues no secure write and registers nothing
- diagnostics: the sections file calls no API the report must never call
- diagnostics: the one report chat line is the locale's, with the line count
- diagnostics: without LibKa0s, both forms print the one library-absent line

### test_launcher.lua (31)

- launcher: one object, registered twice under the addon's FOLDER name
- launcher: Register is idempotent -- a second call builds no second button
- launcher: the icon is the addon's own 128 logo, and the TOC's IconTexture names that file
- launcher: the broker label is the BRAND NAME in plain text, never the Title or the folder
- launcher: LEFT click opens the settings panel and moves nothing
- launcher: LEFT click opens the settings panel while DISABLED too
- launcher: RIGHT click opens the options menu -- title, then Enabled and Locked only
- launcher: each menu entry shows the state read when the menu opens
- launcher: the menu's Locked entry routes to NS.ToggleLock, the `/pfe lock|unlock` seam
- launcher: the menu's Locked entry and `/pfe lock` write the one path through the one seam
- launcher: the menu's Enabled entry routes to NS.SetEnabled, the `/pfe enable|disable` handler
- launcher: while DISABLED the menu grays Locked and leaves Enabled live
- launcher: with no client menu API, RIGHT click falls back to the settings panel
- launcher: the descriptor passes the pairs this addon HAS, and none of the retired fields
- launcher: each accessor reads the store the Master-controls rows read, on every call
- launcher: tooltip while enabled and locked -- title, Enabled, Locked, the two fixed hints
- launcher: tooltip while unlocked -- Locked: No, and no Test mode line in any state
- launcher: tooltip while DISABLED -- still shown, Enabled: No, the same two hints
- launcher: the Minimap button row is composed, stored, and in its canonical position
- launcher: the row's get/set INVERT onto LibDBIcon's `hide`, and move the button
- launcher: the row's path is `global.minimap.shown`, and the old `hide` path is gone
- launcher: `/pfe get|set global.minimap.shown` invert onto the stored `hide`, never a `shown` key
- launcher: a legacy store with `hide = true` carries over -- no migration, no `shown` key
- launcher: LibDBIcon was handed the SAME table the row writes
- launcher: the minimap table is GLOBAL -- a profile switch leaves it alone
- launcher: *Reset all settings* leaves a hidden button hidden
- launcher: the page-scoped General *Defaults* button leaves a hidden button hidden
- launcher: neither reset re-HIDES a shown button either
- launcher: `/pfe reset global.minimap.shown` still works -- the exemption is for SWEEPS
- launcher: a host with NEITHER broker library loads, reports, and does not raise
- launcher: the main harness -- no broker libraries at all -- never raised

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_optionssetup.lua (17)

- optionssetup: the live and degraded builds veto the same rows from Reset All
- optionssetup: the degraded load registers every host-declared row; the gap is the composers'
- optionssetup: every feature page has a Size and position tab that opens with Size
- optionssetup: Size and position draws only the placement block the anchor mode uses (shownWhen)
- optionssetup: the hidden block stays in the schema and /pfe set still reaches it
- optionssetup: Match party frame width dims in free placement, and Width with Match width
- optionssetup: one Health updates subsection drives both features; health rows dim with it, marker rows with the marker
- optionssetup: a panel write and a row default pass on the schema's true or false
- optionssetup: the stub publishes every member a page file touches at load
- optionssetup: Reset All resets the active profile only — the list and the active profile stay
- optionssetup: NS.OpenOptionsPanel hands the page it was asked for to the library
- optionssetup: without the library, opening the panel prints one honest line
- optionssetup: the Options descriptor names the addon folder, and an IdList's help-mark art is declared when one is drawn
- optionssetup: the Reset all settings press asks the library's combat refusal before it confirms
- optionssetup: in combat, Reset all settings opens no confirmation
- optionssetup: in combat, the confirmation's Yes resets nothing and claims no reset
- optionssetup: out of combat, the confirmation's Yes resets

### test_settings_layout.lua (20)

- layout: every stored path, its page, default, range, values and wiring are unchanged
- layout: General has four tabs; All elements holds Party frames, Out-of-range fade, then Health updates
- layout: Lock frame says it is the preview switch, in the library's words and a combat note
- layout: every feature page's tabs, with Border merged into Bar
- layout: Text opens with Shown text, then the font block
- layout: Size and position keeps Size first, and its tooltips say why a row is dimmed
- layout: Size and position's headings read Size, Position, then the two switched blocks
- layout: every pixel row's label carries (px)
- layout: General's Defaults tooltip says what it resets, and what it leaves
- layout: each feature page's Defaults tooltip says it resets every tab and each unit's own style
- layout: the Cast Bars words, and Show spark rides the Fill block
- layout: the two empower settings exist on Retail alone, on the page, its Defaults and every verb
- layout: dependants say what they need, and the marker's point names the bar
- layout: the reviewed tooltips read as they were ruled, the default in its place
- layout: every drawn row of the feature pages and All elements says its default, once
- layout: the target update interval dims only when neither reader wants it
- layout: the three reaction colors dim with Color NPCs by reaction off, for the unit on screen
- layout: every opacity on the panel reads as a percentage
- layout: Cast Bars Icon side dims with Show spell icon off; Show shield stays live
- layout: every media row is a Ka0sMedia picker, font and border among them

### test_skinsetup.lua (13)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default skin before the profile store exists
- Skin seam: the owner's own token keeps Ka0s Default's pixels and follows its role elsewhere
- Skin seam: the skin keys default to the client's default skin, and the picker unseen on every profile
- Skin seam: every skin key is a skip-render row in General's Appearance group
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /pfe set refuses a skin that is not registered and applies one that is
- Skin seam: the write seam lands every half through NS.SetByPath
- Skin seam: another addon's copy to every Ka0s addon repaints this addon once
- Skin seam: /pfe set reaches an exception and an override, and only its own half
- Skin seam: applying the stored profile carries its exceptions and overrides
- Skin seam: a profile switch applies the new profile's skin before anything is published
- Skin seam: Skin is General's last tab, and one pick there is one repaint

### test_skin_holders.lua (6)

- skin holders: under Ka0s Default the plate and caption keep today's exact colors
- skin holders: the plate reads pf.mover and the caption the accent role, never a literal
- skin holders: the settings mark rests in icon.tint, lights text.link and follows a switch
- skin holders: back on Ka0s Default both return to today's pixels
- skin holders: under High Contrast the plate is a translucent yellow wash, never opaque black
- skin holders: a skin whose wash is none leaves the plate clear, never stale

### test_skin_hud.lua (11)

- skin hud: every HUD section's three companions default to true (X3)
- skin hud: each companion is a composed bool row defaulting to true, written through the seam
- skin hud: following the skin, an element draws Ka0s Default's bar, border and HUD face
- skin hud: a companion turned off draws the player's own pick again
- skin hud: a skin that leaves a token alone falls back to the player's pick
- skin hud: the structure memo holds the RESOLVED keys, so a skin switch restyles
- skin hud: Ignore fonts gives the HUD the player's own face back, live
- skin hud: a skin switch restyles the live cast bars, target and pet frames
- skin hud: v2 sets every stored profile's HUD companions to follow the skin
- skin hud: v2 keeps a drawn border the player's own (D2)
- skin hud: the reset runs once; a pick the player makes after it is kept

### test_skin_flip.lua (38)

- skin flip: every section's color and shadow companions are bool rows defaulting on, in both places
- skin flip: no swatch carries disabledIf, and no class or meaning color has a companion
- skin flip: the picks' defaults moved to the Ka0s picks, in both places
- skin flip: Show border ships off, and a bar row's thickness is the skin's through the composer
- skin flip: Ka0s Default keeps this addon's pixels: fill, background, text, no edge, no shadow
- skin flip: a skin's real style wins: its style, thickness and color, Show border off or not
- skin flip: a skin's None defers to Show border and the stored style and thickness
- skin flip: the memo signs the border that draws, so a switch onto a real style restyles
- skin flip: no step of the ladder moves a stored Show border
- skin flip: every other skin answers the HUD values from its own palette, Ka0s Default's unmoved
- skin flip: a skin switch changes what every element's fill, background and text draw
- skin flip: a companion off draws the stored color
- skin flip: a class color comes first, whatever the companion says
- skin flip: a class toggle with no class to show follows the skin, not the stored swatch
- skin flip: a party member's class still comes first through the unit resolver
- skin flip: the live target's plain fill follows the skin, for a player and an NPC
- skin flip: two skins with one set of media still recolor the target and pet frames
- skin flip: the text color lands after S.HudFont, on a switch and past combat
- skin flip: every meaning color stays under a skin
- skin flip: without the library the stored color draws, not a token's default
- skin flip: the degraded HudFont writes both shadow arms, so turning the row off clears it
- skin flip: a skin's shadow draws, and a skin that says none draws none over a stored shadow
- skin flip: two skins alike but for the shadow still redraw a string that has drawn
- skin flip: the companion off draws the stored shadow under every skin
- skin flip: Ignore fonts leaves the stored shadow standing
- skin flip: the shadow lands on a font object where the client has CreateFont
- skin flip: the step moves every listed key and leaves every pick and color byte-identical
- skin flip: the list names no size, class toggle, meaning color, Scope key, pick or swatch
- skin flip: a second run writes nothing, and a companion turned off afterwards stays off
- skin flip: the step creates the record's table on a raw profile with none
- skin flip: the step is the same write with the library absent
- skin flip: the record outlives every Defaults button, so a turned-off companion stays off
- skin flip: the ladder walks every stored profile, and a profile event runs the step
- skin flip: past the stamp the runner still moves an active profile with no record
- skin flip: a glossy skin glosses the fill; Ka0s Default and the player's own texture do not
- skin flip: the memo signs the texture's companion when the pick equals the skin's key
- skin flip: the cast bar's spell icon wears the skin's icon edge, recorded for a replay
- skin flip: the cast icon is a HUD icon, so its edge is icon.border, never the window icon.outline

### test_skin_fonts.lua (12)

- skin fonts: every HUD section's Font flags default to From skin
- skin fonts: every HUD Font block is the minimum set, class color included
- skin fonts: /pfe set takes From skin and every picked flag
- skin fonts: From skin draws through the Font outline
- skin fonts: a flag the player picked wins over the Font outline
- skin fonts: a Font outline change restyles the live elements
- skin fonts: on the skin's face the HUD size scales with the skin; its own face keeps it
- skin fonts: Ka0s Default keeps the stored size, and Master scale still multiplies
- skin fonts: a skin switch moves the drawn size on the live elements
- skin fonts: v3 moves a stored OUTLINE onto From skin, on every stored profile
- skin fonts: v3 runs once; an OUTLINE the player picks after it is kept
- glyphs: no displayed string carries a character a shipped skin face cannot draw

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (43)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the cast bar's fill changes
- skin switch: the cast bar's bar texture changes
- skin switch: the cast bar's background texture changes
- skin switch: the cast bar's background changes
- skin switch: the cast bar's border style changes
- skin switch: the cast bar's border color changes
- skin switch: the cast bar's text color changes
- skin switch: the cast bar's face changes
- skin switch: the cast bar's text shadow changes
- skin switch: the cast bar's second line's color changes
- skin switch: the cast bar's second line's face changes
- skin switch: the target frame's fill changes
- skin switch: the target frame's bar texture changes
- skin switch: the target frame's background texture changes
- skin switch: the target frame's background changes
- skin switch: the target frame's border style changes
- skin switch: the target frame's border color changes
- skin switch: the target frame's text color changes
- skin switch: the target frame's face changes
- skin switch: the target frame's text shadow changes
- skin switch: the target frame's second line's color changes
- skin switch: the target frame's second line's face changes
- skin switch: the pet frame's fill changes
- skin switch: the pet frame's bar texture changes
- skin switch: the pet frame's background texture changes
- skin switch: the pet frame's background changes
- skin switch: the pet frame's border style changes
- skin switch: the pet frame's border color changes
- skin switch: the pet frame's text color changes
- skin switch: the pet frame's face changes
- skin switch: the pet frame's text shadow changes
- skin switch: the pet frame's second line's color changes
- skin switch: the pet frame's second line's face changes
- skin switch: the cast bar's spell icon edge changes
- skin switch: the cast bar's spell icon edge changes with the Scope ignored
- skin switch: the stand-in's (test) mark changes
- skin switch: the stand-in's (test) mark changes with the Scope ignored
- skin switch: a holder's plate changes
- skin switch: a holder's plate changes with the Scope ignored
- skin switch: a holder's caption changes
- skin switch: a holder's caption changes with the Scope ignored

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_skin_picker.lua (29)

- Skin picker: the spec names this owner, its seams, the Skin tab and the eye
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: the login or reload entry lights a two-second fuse; a zone change does not
- Skin picker: the stand-down puts out a lit fuse
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: a held start is dropped by the stand-down's HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: a profile switch takes a shown picker down before the new skin
- Skin picker: shown with the elements locked, it unlocks them through the write seam
- Skin picker: the eye toggles the lock, both ways
- Skin picker: every close locks again what the picker unlocked
- Skin picker: elements already unlocked are left alone, and the close keeps them unlocked
- Skin picker: an eye pressed back to the opening state leaves nothing to undo
- Skin picker: a profile switch under the picker's unlock leaves the profile it left stored locked
- Skin picker: a profile switch leaves a profile the picker found unlocked as it was
- Skin picker: a restore parked through combat is the player's unlock, not one a profile switch undoes
- Skin picker: a close in combat that owes nothing leaves the next showing's unlock owed to its profile
- Skin picker: the preview's unlock in combat is the unlock's own refusal
- Skin picker: the preview's enter and exit write the lock through the seam and refresh the panel in place
- Skin picker: Apply with no pick saves nothing and marks the picker seen
- Skin picker: a new profile closed with no choice wears and stores the client's default skin
- Skin picker: the write seam a saved pick reaches stores both halves
- Skin notice: in combat it arms one retry, and the retry claims the notice once combat ends
- Skin notice: the stand-down puts out an armed retry
- Profiles page: the tree AceConfigDialog drew is painted for this owner, after the Open
- Profiles page: the seam binds the owner and degrades to nothing painted

### test_skin_outline.lua (8)

- outline: a fresh profile stores HUD text only, the library's default
- outline: the schema row is the Skin tab's, with the library's three modes in its order
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: /pfe set applies the mode live, and refuses one the library does not know
- outline: applying the stored profile carries its Font outline
- outline: a profile switch applies the incoming profile's mode, and back
- outline: without the skin engine the apply is a quiet no-op

### test_skin_verb.lua (6)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /pfe skin shows the picker on a profile that has closed it
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and no picker shows
- skin verb: without LibKa0s the verb prints the library-absent line

### test_frame_budgets.lua (14)

- timing: a page's first draw is an open, a later draw a transition
- timing: a tab click is a transition named for the tab
- timing: the Style for banner's switch is a transition of the page
- timing: unlock and lock are transitions, split into their three parts
- timing: the diagnostics report lists the timed work, after events
- preview: unlocking with General on screen re-reads values, it does not rebuild the page
- preview: a refused unlock puts the box back without rebuilding the page
- preview: /pfe unlock and /pfe lock with General on screen make no widget
- preview: the skin picker's eye unlocks and locks with General on screen and makes no widget
- kept tabs: a click back onto a visited tab makes no widget and re-reads its values
- kept tabs: General's Skin tab is kept too, and a unit's first switch draws that unit's page
- kept tabs: a profile change with the page on screen re-shows its tab, re-reading the new profile
- kept tabs: a unit switch on the banner and back re-shows the All units tab
- idle: the font preload and the skin picker's warm are queued for idle time, not a settings frame

### test_surface_parity.lua (19)

- parity: the Core stub publishes everything core/CoreSetup.lua publishes live
- parity: the Core stub's SafeRegister* pcall a raising target, answer false and append once
- parity: the DebugLog stub carries the whole live surface
- parity: the DebugLog stub's RunDiagnostics prints the library-absent line and writes nothing
- parity: the Bus stub carries the whole LibKa0s-Bus-1.0 surface
- parity: the Schema stub instance carries every member of the live instance
- parity: the Schema stub library carries the lib-level primitives
- parity: the Options stub carries every helper the degraded build can reach
- parity: the Slash stub carries every dispatcher member the addon calls
- parity: the Slash stub's refusal format is the library's DISABLED_LINE_FORMAT, byte for byte
- parity: the Slash stub prints plain rows and the one library-absent line
- parity: the Slash stub's CliProfile and ProfileSwitch print the library-absent line and switch nothing
- parity: a bare /pfe runs `config` in the library-absent build too
- parity: the Slash stub dispatches verbs, aliases, typos and the disabled gate as the library does
- parity: the degraded Skin facade answers every name the live facade carries
- parity: the Skin seam publishes the same NS members on both paths
- parity: each host-copy skin token is the live library's Ka0s Default value
- parity: the degraded Skin facade's Escape writes the library's bytes for each host-copy token
- parity: the degraded Skin facade's FontFlags and HudFontSize never answer nil

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_loadorder.lua | 18 |
| test_schema.lua | 21 |
| test_database.lua | 9 |
| test_coresetup.lua | 7 |
| test_envsetup.lua | 3 |
| test_mediasetup.lua | 4 |
| test_debuglog.lua | 4 |
| test_perfsetup.lua | 5 |
| test_lifecycle.lua | 7 |
| test_bus.lua | 13 |
| test_compat.lua | 21 |
| test_providers.lua | 23 |
| test_anchor.lua | 14 |
| test_profile_switch.lua | 11 |
| test_castbars.lua | 36 |
| test_targetframes.lua | 40 |
| test_petframes.lua | 14 |
| test_unitstyle.lua | 11 |
| test_securefollow.lua | 23 |
| test_rangefade.lua | 23 |
| test_layers.lua | 5 |
| test_party.lua | 6 |
| test_preview.lua | 8 |
| test_standin.lua | 19 |
| test_preview_standin.lua | 18 |
| test_fade.lua | 17 |
| test_class_color_preview.lua | 9 |
| test_sample_names.lua | 3 |
| test_debug_coverage.lua | 13 |
| test_debug_reasons.lua | 21 |
| test_library_lines.lua | 13 |
| test_perf_buckets.lua | 3 |
| test_prose.lua | 16 |
| test_slash.lua | 39 |
| test_disabled.lua | 25 |
| test_diagnostics.lua | 18 |
| test_launcher.lua | 31 |
| test_launcher_skin_entry.lua | 1 |
| test_optionssetup.lua | 17 |
| test_settings_layout.lua | 20 |
| test_skinsetup.lua | 13 |
| test_skin_holders.lua | 6 |
| test_skin_hud.lua | 11 |
| test_skin_flip.lua | 38 |
| test_skin_fonts.lua | 12 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 43 |
| test_client_globals.lua | 3 |
| test_skin_picker.lua | 29 |
| test_skin_outline.lua | 8 |
| test_skin_verb.lua | 6 |
| test_frame_budgets.lua | 14 |
| test_surface_parity.lua | 19 |
| test_diagnostics_contract.lua | 8 |
| test_vendor_sync.lua | 3 |
| test_eol.lua | 2 |
| test_toc_paths.lua | 2 |
| test_layout_cap.lua | 13 |
| test_lizard_sighted.lua | 9 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **854** |
