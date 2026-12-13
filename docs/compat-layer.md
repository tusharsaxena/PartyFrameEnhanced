# Compat layer

`core/Compat.lua` owns every version-variant or optional client API this addon calls, and the
secret-value guards around them (compat, spec §7). Feature modules call `NS.Compat.X` for those. Stable unit queries that
never changed shape are called directly from the feature modules rather than wrapped here, for example
`UnitHealth` / `UnitHealthMax` (`modules/UnitButtons.lua`), `UnitName` for the unresolved-target test
alone (`modules/TargetFrames.lua`), `UnitClass` / `UnitPowerType` (`modules/StandIn.lua`), `UnitCastingInfo` /
`UnitChannelInfo` (the cast-bar ticker's missed-stop check), and `UnitInRange`, `UnitIsDeadOrGhost` and
`UnitExists` on a party token (`modules/RangeFade.lua`'s Own range check).
A query about another unit may answer a secret, so its result is only tested for presence, handed
straight to a C setter or the debug formatter, or passed through `Compat.IsSecret` before any
comparison; the stand-in's `"player"` queries read the player's own class and power type. Every global is read at **call time**: 12.0 and 12.1 differ in which members exist, and a
headless run has none of them. Shims LibKa0s supplies (metadata, media, the stringifier) are the
library's and are not documented here.

`Compat.IsSecret` is one of them: it is routed from `LibKa0s-Compat-1.0` (see that library's own
documentation), so it is neither counted nor documented as a shim here. So is
`Compat.UnitCharacterName` (Compat minor 4, forever-quirks-§4): every real name this addon draws or logs
reads it (the preview stand-in draws the library's sample name instead, LibKa0s#138), because on WoW Forever `UnitName` answers the first name and then the surname, and this
answers "First Surname" there and UnitName's own name elsewhere. Without the library a two-value stub
answers UnitName's first return and joins nothing. So is `Compat.ClientKey` (Compat minor 2,
clients-§3): `"retail"`, `"forever"` or nil, read only to pick a row of a per-client table (the cast
bars' preview draws its empowered placeholder on Retail alone). Without the library it answers nil, and
the table's both-clients row is drawn.

| Shim | Wraps | Answers | Why it exists |
|---|---|---|---|
| `IsAddOnLoaded(name)` | `C_AddOns.IsAddOnLoaded`, then `IsAddOnLoaded` | boolean | the presence guard for optional integrations (library-stack-§6) |
| `FrameVisible(frame)` | `frame:IsVisible()` | `true` for a secret answer (fail open), `false` for nil or a raise | other addons' secure frames can answer secrets |
| `FrameUnit(frame)` | `displayedUnit` → `unit` → `unitToken` → `GetAttribute("unit")` | the unit token, or nil for none or a secret | three frame systems store the unit three ways; the secret check runs before any comparison |
| `UseRaidStyleParty()` | `EditModeManagerFrame:UseRaidStylePartyFrames()`, then CVar `useCompactPartyFrames` | boolean | 12.x stores the layout choice per Edit Mode layout |
| `CastInfo(unit, hint)` | `UnitCastingInfo`, then `UnitChannelInfo` | kind, name, texture, notInterruptible (the last three possibly secret), or nil | one place that knows the two returns' positions; empower decided by `isEmpowered` only when plain |
| `SpellTarget(unit)` | `UnitSpellTargetName`, then `UnitSpellTargetClass` | the target's name (possibly secret) and its class token when plain, or nil, nil for no target, no API or a raise | PFE#6's cast target; the name only ever reaches `SetText` / `SetFormattedText`, a secret class never indexes `RAID_CLASS_COLORS`; whether it answers for a party member is unmeasured (CAST-13) |
| `AurasSecret()` | `C_Secrets.ShouldAurasBeSecret` | boolean; a secret or raising answer is true, no secrets system false | PFE#7's target auras: asked before any aura read, because while auras are secret the readers raise (client-quirks-§2, forever-quirks-§3) |
| `AuraAt(token, index, filter)` | `C_UnitAuras.GetAuraDataByIndex`, then `UnitAura` | ok, icon, count: ok false on a raise or a secret struct, a nil icon for no aura there; the count plain or nil | PFE#7; the icon only reaches `SetTexture`; pcall'd, since the read raises rather than answering a secret |
| `CastDuration(unit, kind)` | `UnitCastingDuration` / `UnitChannelDuration` / `UnitEmpoweredChannelDuration` | the duration object, or nil | 12.0 API; opaque, passed only to C methods |
| `ApplyTimer(bar, duration, kind)` | `StatusBar:SetTimerDuration` + `Enum.StatusBarTimerDirection` | true when the engine animates the bar | casts fill, channels drain; false sends the caller to the manual fill |
| `BoolValue(flag, a, b)` | `C_CurveUtil.EvaluateColorValueFromBoolean` | `a` or `b` (possibly secret) | picks a value by a secret boolean without an `if` |
| `KnownSpell(id)` | `C_Spell.GetSpellInfo` (by id, then by name), `C_SpellBook.IsSpellKnown` | the highest known rank's spell id, the id itself, or nil when not known | PFE#13's Own range check: WoW Forever gives every rank its own id (forever-quirks), so a seed id is resolved through the spellbook by name; every read pcall'd; no spellbook API counts every id known |
| `SpellInRange(spell, unit)` | `C_Spell.IsSpellInRange` | true, false, a **secret** boolean untouched, or nil (no API, a raise, the client cannot say) | PFE#13's Own range check; the caller tests `IsSecret` before nil and hands a secret only to `AlphaFromBool` |
| `AlphaFromBool(region, flag, a, b)` | `Region:SetAlphaFromBoolean` | — | the one alpha setter that takes a secret boolean |
| `HealthPercent(token)` | `UnitHealthPercent(token, true, CurveConstants.ScaleTo100)` | 0–100, possibly secret, or nil | the client scales it, so no Lua arithmetic; rendered only through `SetFormattedText` |
| `ClassToken(token)` | `UnitClass`'s second return | the class token, or nil when secret or absent | a secret token must never index `RAID_CLASS_COLORS`; the localized name is never used (localization-§4) |
| `IsPlayer(token)` | `UnitIsPlayer` | `true` / `false` / **nil = unknown** | compound tokens' player-ness can be secret |
| `Reaction(token)` | `UnitReaction(token, "player")` | 1–8, or nil when secret | the reaction palette is indexed only by a plain number |
| `RaidMarker(texture, token)` | `GetRaidTargetIndex` + `SetRaidTargetIconTexture` | shows or hides the texture | the index may be secret; only its presence is tested |

Why each secret rule exists: [midnight-quirks.md](midnight-quirks.md).

Tests: `tests/test_compat.lua` drives each shim through a mock `issecretvalue` that marks one sentinel
secret.
