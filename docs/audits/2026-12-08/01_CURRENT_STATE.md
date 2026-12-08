# 01 — Current state: Ka0s Party Frame Enhanced (TOC 1.2.0, HEAD `e5d77c5`)

Audited on 2026-12-08 against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**.

**Standard source.** Sibling checkout `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`.
All three sibling checks passed: `git status --porcelain` printed nothing, `rev-parse HEAD` equals
`ls-remote origin refs/heads/master` (`969d90b…`), and no fetched copy existed to diff. The run read
`AUDIT.md`, `standards/STANDARDS.md`, every section file its Sections list links, and `standards/ADDONS.md`.

**Kind.** `dev-copilot-profile` reported `profile=wow kind=addon` (reason `toc:## Interface`). The roster
lists the addon in the addons table (`standards/ADDONS.md:32`). Measured against the whole addon rule set.

**Roster row** (`standards/ADDONS.md:32`): Clients `Retail · Forever`; launcher menu `Enabled · Locked`;
skin picker preview `unlock`; Sim mode `none`. Prefix **`PFE`**, unchanged since 2026-09-15.

**Prior bundles.** `docs/audits/2026-09-15/`, `2026-09-23/`, `2026-10-07/` (v2.76.1). This run has 190 commits
since 2026-10-07. Those commits cover the full-skinning run, the WoW Forever port (W2-PF-01), the LibKa0s
v1.105 adoption waves, and re-vendors up to v1.124.1.

## Layout and TOC

- Root: `PartyFrameEnhanced.toc`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`, plus `core/`,
  `defaults/`, `docs/`, `libs/`, `locales/`, `media/`, `modules/`, `settings/` and `tests/`. No `Bindings.xml`
  (the roster lists no *Show window*). No tracked `.py`. The only tracked `.sh` is the vendored
  `tests/_kit/run-automated-tests.sh`.
- TOC (`PartyFrameEnhanced.toc:1-14`): `## Interface: 120105, 16001` with no load-gating line, as clients-§2
  and toc-file-§3 require for `Retail · Forever`. It also carries `## IconTexture` pointing at
  `media\logos\partyframeenhanced.logo.128.tga` (TGA header: type 2, 128×128, 32 bpp),
  `## SavedVariables: PartyFrameEnhancedDB, PartyFrameEnhancedPerfDB`, `## OptionalDeps` with `EllesmereUI`,
  `## X-Standard` and `## X-Curse-Project-ID: 1698335`.
- The load list has 41 authored `.lua` files in the order `locales → core → defaults → modules → settings`.
  `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3. Load-bearing positions carry comments, and the kit's
  `test_toc_paths` (kit 68) is declared at `tests/run.lua:148` and green.
- Authored Lua census (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): 94 files. The largest is
  `tests/test_skin_flip.lua` at 909 lines, and the largest shipped file is `core/SkinSetup.lua` at 606. Nothing
  is in the 1000–1500 band or over the cap. The census heading `### Files over the 1500-line cap` sits under
  `## Documented deviations` and says "Nothing is over the cap today". `test_layout_cap` is declared at
  `tests/run.lua:149`.

## Libraries

- Ace3, LibStub, CallbackHandler, LibSharedMedia, LibDataBroker and LibDBIcon are vendored. `libs/LibKa0s/`
  holds the whole ship folder of **v1.124.1**. The provenance line is at `CLAUDE.md:42`. The icon declaration
  is at `CLAUDE.md:43` (12 Open Iconic names). There is no sounds line, which means `none`.
- `diff -r` against LibKa0s v1.124.1 (archived from `../LibKa0s`): the payload has 216 lines. 215 are
  `Only in <tag>/media/icons` lines for undeclared icons, and one is `Only in <tag>/media/sounds: callout`
  (no pack declared). The testkit diff is empty, 43 files against 43. No drift and no partial vendoring.
- Kit revision 68 (`tests/_kit/framework.lua:20`).

## Patterns: the shared subsystems (descriptor and stub)

- `core/CoreSetup.lua`: Core lookup, the `SafeRegister*` family (`:78-84` stub arm, `:113-115` library arm),
  and the one `MakeCloseButton` wrapper (`:125`).
- `core/LifecycleSetup.lua`: one latch with two holds (`disabled` and `perf`). The library arm is at `:19-30`,
  and the stub arm (`:31-81`) models the hold set. `NS.IsStoodDown` and `NS.ApplyEnabled` sit on it.
- `core/DebugLogSetup.lua`: descriptor `name` and `addonName` (`:113`, `:116`), plus the diagnostics sections
  hook. The stub answers `RunDiagnostics`, `DebugVerb`, `DebugOnce` and the rest.
- `settings/OptionsSetup.lua` (Options, `debug =` at `:48`), `settings/Slash.lua` (Slash: `liveVerbs`,
  `brandName`, `debug`), `core/LauncherSetup.lua` (one object with `isEnabled`, `setEnabled`, `isLocked`,
  `toggleLock`, `openSkinPicker`, `debug` and `debugAtEnable`, label `Ka0s Party Frame Enhanced`),
  `core/PerfSetup.lua`, `core/SkinSetup.lua` (`Skin:RegisterOwner(addonName, …)` at `:543`),
  `core/MediaSetup.lua`, `core/EnvSetup.lua`, `core/Bus.lua` and `settings/Schema.lua` (Schema).
- Stub coverage is pinned by `tests/test_surface_parity.lua`. No host console, widget maker, dispatcher or
  harness exists (no #47).

## Settings

- Five pages: General, Cast Bars, Target Frames, Pet Frames and Profiles, under the landing page.
  `docs/settings-panel.md:12-18` carries the `Page | Covers` table.
- General → Master controls is composed by `H.MasterControls` (`settings/General.lua:99-123`) with
  `lockIsPreview = true`. Unlocking is the preview (the preview-mode exception), so the addon has no Test mode
  row and draws no test strip. The Skin tab is the library's.
- The single write seam lives in `settings/Schema.lua` on `LibKa0s-Schema-1.0`. Schema v6 has a migration
  ladder (`docs/schema.md:213`).

## Slash

- `/pfe` (alias `/partyframeenhanced`) has 19 `COMMANDS` rows (`settings/Slash.lua:23-66`): help, config,
  skin (directly after config), enable, disable, list, get, set, reset, resetall, resetposition, lock, unlock,
  status, debug, diagnostics, perf, version and profile.
- `LIVE_WHILE_DISABLED` (`settings/Slash.lua:100-104`) holds every reserved verb plus `status` and `profile`.
  Four feature verbs are refused while disabled: `resetposition`, `lock`, `unlock` and `skin`.
- The addon has no `probe` verb and no client probe.

## Debug and diagnostics

- `/pfe diagnostics` and `/pfe debug diagnostics` both reach `NS.DebugLog:RunDiagnostics`
  (`settings/Slash.lua:61`, `:262`). The sections live in `modules/Diagnostics.lua`. `/pfe status` reports
  through `D:Report` (AD-79, `0ef421f`). The addon makes no `DevTools_Dump` call.

## Disabled state

- One latch (`core/LifecycleSetup.lua`). Modules `Suspend`/`Resume` and the bus stand-down drop every
  registration. The `EditMode.Exit` callback is undone (`modules/Providers.lua:378-384`). The addon has one
  ratified survivor, the SecureFollow wrap (register row 1).
- `tests/test_disabled.lua` (593 lines) is listed at `tests/run.lua:126`. It walks steps 1–10, with
  `-- red under:` comments on steps 3, 6 and 10.
- **New at v2.127.0:** uncancelable `C_Timer.After` one-shots survive the stand-down (PFE-32).

## Tests and lint

- `ka0s-bounded lua tests/run.lua`: **687 passed, 0 failed, 1 skipped, 688 total**, exit 0. The suite gives
  the same counts under `KA0S_KIT_CLIENT=forever`.
- `ka0s-bounded luacheck .`: **0 warnings / 0 errors in 94 files**. `exclude_files` narrows to `tests/_kit/`
  plus non-Lua stores. The config has no top-level `ignore`, and every `212/self` sits in its own per-file
  stanza.
- `docs/test-cases.md` is byte-identical to `--list` output. The README badge reads `687/687`.

## Performance and complexity

- The harness is wired (`core/PerfSetup.lua`), and `PartyFrameEnhancedPerfDB` is in the TOC. The repo has
  three in-game capture bundles under `docs/perf-analysis/`.
- Complexity (`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`): pass,
  0 warnings, max CCN 14, 2278 functions and 16157 NLOC. The newest bundle `20261104-042115` (`a9b2e43`,
  68 commits behind) recorded max 14, 2188 functions and 15614 NLOC. Nothing crossed a threshold. The watch
  list is empty. The newest release bundle is 1.2.0 (`20261009-191745`), and no release has been cut since.

## Packaging and line endings

- `.pkgmeta` ignore list: all three packaging checks print nothing.
- `.gitattributes`: `* text=auto eol=crlf` (`:26`), `*.sh text eol=lf` (`:36`), `*.py text eol=lf` (`:37`), and
  20 `binary` lines. Its 84-line body is byte-identical to the canonical client-bound body. The working tree
  has **0** strays. `test_eol` is wired (`tests/run.lua:146`).

## Root doc set

- `README.md`: H1 `# Party Frame Enhanced` (the brand dropped, which documentation-§1 allows), the five badges
  (the dual-client `[wow]` badge, the bare standard badge, `687/687`), "Supports Retail and WoW Forever." at
  the start of the description, Usage naming `/pfe skin`, How it works, FAQ, Troubleshooting with the
  report row, `## Reporting a bug` verbatim, Issues, Version History with `- ` highlights, and `## Credits`
  for Open Iconic (author, license, link). No logo, no numbered list, no library inventory and no font text.
- `CLAUDE.md` stub: H1, adherence line, `## Standards compliance (read first)`, the docs pointers, the green
  gate under both kit profiles, provenance and the icons line.
- `DEPENDENCIES.md`: the toolchain contract (lizard via the sighted runner, not a raw `lizard -l` gate line).

## docs/

- The trio is present. Tier 1 has all six docs under their canonical names. Tier 2 present: `slash-dispatch.md`,
  `midnight-quirks.md` and `forever-quirks.md` (both vendored blocks byte-identical to v2.127.0's
  client-quirks and forever-quirks, own sections after `END VENDORED`), `compat-layer.md` (14 shims),
  `profiles.md`, `debug.md` and `perf-analysis/README.md`. The repo has no non-canonical names and no retired
  docs, `TODO.md` or `agent-context.md`.
- `## Documentation map` has the four tables. The Conditional table has **no row** for `known-limitations.md`,
  `taint.md` or `forever-probes.md` (PFE-35).
- The hub is **675 lines** (PFE-27). No mandated content section passes about 60 lines (Taint Notes 56,
  Known Limitations 41, Event Subscriptions 36).
- The per-client statement sits under `## Overview` (`### Per-client features`, `docs/ARCHITECTURE.md:59`), not
  under Module Map (PFE-36).
- `docs/superpowers/` has no file newer than the 2026-10-07 audit, so the store owes no shape check.

## Recorded-deviation register (read first)

`docs/ARCHITECTURE.md:663-668` has two rows. Row 1 (`slash-commands-§7`, the SecureFollow wrap, 2026-10-01) and
row 2 (`library-stack-§6`, the `EllesmereUIDB` size read, 2026-09-24) are both **accepted**. Their ids resolve:
#3 is closed `state:done`, `abfd7e9` and `79cd225` are commits, and PFE-15 is in `docs/audits/2026-09-23/`.
Row 1's cited rule changed at v2.127.0 (PFE-28).

**Issue store** (`gh issue list --state all`): 17 issues. Labels carry state and severity. No `[status]`
prefix survives, and `docs/pending/` is absent. #1 is `state:will-not-do` (raid frames, a feature decline
rather than a standard deviation, so it owes no register row). #13, #16 and #17 are `state:untriaged`. #15 is
open `state:triaged`, but its cause is gone (PFE-38).

## Run notes

The session scratchpad is shared with concurrent agents. A first test, lint and complexity pass wrote to
shared file names that another agent overwrote. Every figure in this bundle comes from the re-run into the
private directory `pfeaudit-k9q2/`.
