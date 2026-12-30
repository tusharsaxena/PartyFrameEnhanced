# Party Frame Enhanced: debug coverage, plan (2026-12-30)

Status: awaiting rulings

Seventeen rows and one library report wait for the owner. They are saved for the pre-release check in
`docs/pre-release-checklist/attempt.json`, under the same ids. Nothing in the addon's code has changed.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/TargetFrames.lua:logTarget` | | | | |
| DC-2 | `DEBUG:unsafe:modules/SecureFollow.lua:onRefused` | | | | |
| DC-3 | `DEBUG:unsafe:core/Bus.lua:BusStandUp` | | | | |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | | | | |
| DC-5 | `DEBUG:missing:modules/CastBars.lua:start` | | | | |
| DC-6 | `DEBUG:missing:modules/UnitButtons.lua:Allowed` | | | | |
| DC-7 | `DEBUG:missing:modules/Providers.lua:logResolve` | | | | |
| DC-8 | `DEBUG:missing:settings/ElementRows.lua:RestoreDefaults` | | | | |
| DC-9 | `DEBUG:missing:settings/Slash.lua:PROFILE_VERBS` | | | | |
| DC-10 | `DEBUG:missing:modules/Anchor.lua:SavePosition` | | | | |
| DC-11 | `DEBUG:missing:modules/Providers.lua:editModeCallback` | | | | |
| DC-12 | `DEBUG:missing:modules/RangeFade.lua:logMode` | | | | |
| DC-13 | `DEBUG:missing:diagnostics:settings` | | | | |
| DC-14 | `DEBUG:missing:diagnostics:rangefade` | | | | |
| DC-15 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | | | | |
| DC-16 | `DEBUG:noise:modules/UnitButtons.lua:ApplyDriver` | | | | |
| DC-17 | `DEBUG:noise:modules/CastBars.lua:refreshShown` | | | | |
| L-1 | `DEBUG:missing:LibKa0s/Schema.lua:logWrite` | | | | |
