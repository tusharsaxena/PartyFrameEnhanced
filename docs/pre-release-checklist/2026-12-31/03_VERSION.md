# PartyFrameEnhanced: version proposal, 2026-12-31

Base 2.2.0 (2.2.0-release, 2026-12-26). Level: minor. Proposed: **2.3.0**. The owner confirms it.

| Commit | Level | Why |
|---|---|---|
| 75a94ff765 README: say what Own range check measures with; two questions for the owner | patch | player files changed, nothing new named |
| 89cd63353a Sync docs with the code: LibKa0s v1.150.0 versions, settingsDrag figure, frozen folders | none | touches only paths .pkgmeta ignores |
| 24d5108174 Test and sim re-look 2026-12-30: long names on party3's preview | patch | player files changed, nothing new named |
| 921bcec988 Debug coverage check: bundle for 2026-12-30, 17 rows for the owner | none | touches only paths .pkgmeta ignores |
| f80e9ba368 docs: settings review 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 4612b22648 Audit against standard v2.153.1: five Low deviations, none blocking | none | touches only paths .pkgmeta ignores |
| 295b6a3a7d Re-vendor LibKa0s v1.150.0: test kit 84, no change in game | none | touches only paths .pkgmeta ignores |
| 32d7e75393 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 51e0ef9d54 R2-PF (fix): the fade's docs and comments name the windows this addon opens | patch | reads as a fix, re-vendor or wording change |
| b916950fe0 R2-PF: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| f7135d62e8 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| f38383b9d5 RV-PF: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) toolScale |
| 2e90bcb347 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| eea8e50ee9 Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 449cd35fab Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| fb8d6e36f9 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| caf95650ee Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| b0cc38f556 Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

- f38383b sets the level: Tool window scale (`general.toolScale`, defaults/Profile.lua) is a new player setting.
- No flag was raised. No stored setting, slash command or option was removed or renamed, so it is not major.
- No level was raised or lowered from the commit words.
- If the owner accepts the new settings asked about (cast end timing, raid marker size), the level stays minor.

## Release notes (this run's draft, not the owner's words)

- Added a **Tool window scale** setting to the **General** page's **Window** tab. It resizes the debug console, copy, performance and skin picker windows, and leaves your bars and frames alone.<br>
- Many more settings now give their default value in the tooltip, including the scale, font and fade rows.<br>
- Unlocked, party member 3's sample cast bar and target frame now have a long name, so you can see where a name gets cut off.

They come from f38383b, b916950 and 24d5108, and the version step put them through the de-AI pass. If the answers add changes players can see, the
notes have to be drafted again.

Perf sentence: none. The trial ran the perf suite; the recorded battery is still to come.
