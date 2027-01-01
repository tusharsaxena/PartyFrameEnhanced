# 01 - Current state: Ka0s Party Frame Enhanced (TOC 2.2.0, HEAD `295b6a3`)

Audited on 2026-12-30 against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**, on branch
`feat/2026-12-30-pre-release`, clean tree. Read-only on the addon.

**Standard source.** Sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`.
`git status --porcelain` printed nothing, `rev-parse HEAD` equals `ls-remote origin refs/heads/master`, and no
fetched copy existed to diff.

**Kind.** Addon (`dev-copilot-profile`, confirmed by the roster row `standards/ADDONS.md:32`): Clients
`Retail · Forever`; launcher menu `Enabled · Locked`; skin picker preview `unlock`; Sim mode `none`. Prefix **`PFE`**.

**Prior bundle.** `docs/audits/2026-12-08/` (v2.127.0). It no longer held: the standard moved to v2.153.1.

## Layout, TOC, packaging

- 44 authored `.lua` files load from the TOC in the order `locales, core, defaults, modules, settings`. No
  authored file (vendored trees excluded) reaches 1000 lines; the largest is `tests/test_skin_flip.lua` at 909. The
  "Files over the 1500-line cap" census says nothing is over the cap, which is true.
- `## Interface: 120107, 16001`, no load-gating line, `## Version: 2.2.0`, `## X-Curse-Project-ID: 1698335`,
  `## IconTexture` names the 128 x 128 uncompressed 32-bit logo.
- `.pkgmeta` accounts for every tracked dotfile and ignores the development files.
- `.gitattributes` is the canonical CRLF body, byte for byte; 0 tracked files disagree with it.

## Libraries

- LibKa0s v1.150.0 (`CLAUDE.md:43`), 14 icons (`:44`), Forever data `no` (`:45`). The payload matches the tag: no file
  differs, and the files that are missing are exactly the undeclared icons, the undeclared sounds and the Forever data set. `tests/_kit`
  is byte-identical to the tag's `testkit`.
- Fourteen majors are wired through one setup file each; Sim is read for sample names only. The console, options
  toolkit, dispatcher, harness and test framework are the library's, which is the compliant state.
- Every setup file has a library-absent arm. `MakeCloseButton` has one wrapper (`core/CoreSetup.lua:141`).

## Settings, slash, launcher

- Schema-driven through `LibKa0s-Schema-1.0`, one write seam (`NS.SetByPath`). Six pages counting the landing page;
  General carries *Master controls*, *All elements*, *Window* and *Skin*.
- 19 commands. Reserved verbs and the schema CLI answer while disabled; `skin`, `resetposition`, `lock` and `unlock`
  are refused on one line. `debug` goes through the library's `DebugVerb` (`settings/Slash.lua`, `runDebug`).
- The launcher menu drives `NS.SetEnabled` and `NS.ToggleLock`, the verbs' own handlers.

## The disabled state (slash-commands-§7), measured as a census

- **Teardown.** One latch, two holds (`core/LifecycleSetup.lua`). `NS.StandDown` (`core/PartyFrameEnhanced.lua`)
  unregisters the lifecycle events, takes down the picker, calls every module's `Suspend`, and stands the bus down.
- **Registrations.** Read from the kit's registry after a disable through the write seam: 0 survive. The only
  arm that can remain is the one-shot `PLAYER_REGEN_ENABLED` for a combat-deferred stand-down, which releases itself.
  The secure wrap is the ratified register row.
- **Timers.** Resolve, burst and notice timers are now on handles canceled at stand-down (PFE-32 closed).
- **Writes.** Probed in a scratch copy: all 28 client events in the baseline set were fired straight at their handlers
  while disabled. Every one reached one handler, with 0 SavedVariables writes, 0 chat lines and 0 frame shows.
- **Surfaces and suite.** `tests/test_disabled.lua` covers steps 1 to 5 and 7 to 10. Step 6 asserts less than the
  standard asks (PFE-40). The behavior is right; the proof is short.

## Docs

- Tier 1 is complete, and each Tier 2 trigger is answered by a doc or a *Not applicable* row. The Documentation map has its four
  tables, with no orphan and no dangling row. Its frozen-store list is short by one directory (PFE-42).
- Both quirks blocks are stamped v2.153.1 and match the catalogs exactly.
- The hub is 474 lines (PFE-27). `docs/settings-panel.md` has no `## Fixed by design` section (PFE-41).

## Verification seen today

| Check | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 101 files |
| `lua tests/run.lua` | 812 passed, 0 failed, 1 skipped, 813 total |
| the same as WoW Forever, and both with `--jobs auto` | the same counts, all three |
| `lua tests/perf.lua` | exit 0, 55 budget checks, 0 over |
| Complexity suite | pass, 0 warnings, 2824 functions, max CCN 15 |

Every check above was run.
