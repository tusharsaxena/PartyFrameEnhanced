# 01 - Current state: Ka0s Party Frame Enhanced (TOC 2.2.0, HEAD `54d2407`)

Audited on 2026-12-31 against **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)**, on branch
`feat/2026-12-30-pre-release`, clean tree. Read-only on the addon.

**Standard source.** Network fetch from raw GitHub `master`. The sibling checkout is clean at
`e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`, which is what `ls-remote` reports, and all 33 section files, `AUDIT.md` and
`STANDARDS.md` are identical in both.

**Kind.** Addon (`dev-copilot-profile`, confirmed by the roster row `standards/ADDONS.md:32`): Clients
`Retail · Forever`; launcher menu `Enabled · Locked`; skin picker preview `unlock`; Sim mode `none`. Prefix **`PFE`**.

**Prior bundle.** `docs/audits/2026-12-30/` (v2.153.1, `295b6a3`). It no longer held: the standard moved to v2.154.0.

**How it was read.** This run read `AUDIT.md` in full, the v2.153.1 to v2.154.0 change to the library and options
sections, the sections behind the open findings, and the whole code diff `295b6a3..HEAD` of `core`, `defaults`,
`modules` and `settings`. It did not read all 33 sections from end to end again: for code that has not changed since
`295b6a3`, the section-by-section reading is the previous bundle's, backed by the mechanical checks below, run again today.

## Layout, TOC, packaging

- 44 authored `.lua` files load from the TOC in the order `locales, core, defaults, modules, settings`. No
  authored file reaches 1000 lines; the largest is `tests/test_skin_flip.lua` at 909.
- `## Interface: 120107, 16001`, `## Version: 2.2.0`, and a 128 x 128 uncompressed 32-bit TGA logo.
- Every present dot-entry is ignored by `.pkgmeta`. `.gitattributes` is the canonical CRLF body; 0 tracked files disagree.

## Libraries

- LibKa0s v1.152.0 (`CLAUDE.md:43`), 14 icons (`:44`), Forever data `no` (`:45`). Against the tag no file differs and none
  is addon-only; the files that are missing are the undeclared icons, the undeclared sounds and the Forever data set.
  `tests/_kit` is identical to the tag's `testkit` (kit revision 84).
- The console, options toolkit, dispatcher, perf harness and test framework are the library's, wired through one setup
  file each with a library-absent arm. That is the compliant state, not a missing feature.
- `media/` holds logos and screenshots only: no private copy of art the library ships. No control was found drawing a word, a
  glyph or a Blizzard atlas where the icon catalog has a mark.

## Settings, slash, launcher

- Schema-driven, one write seam (`NS.SetByPath`), 19 commands. `docs/settings-panel.md` ends in `## Fixed by design` (`:320`).
- **The save box rule new in v2.154.0 does not bind.** The addon builds no text box. Its only `EditBox` hit is a name in a stub
  list (`core/SkinSetup.lua:469`).

## The disabled state (slash-commands-§7), measured again and not inherited

- **Teardown.** One latch, two holds. `NS.StandDown` (`core/PartyFrameEnhanced.lua:193`) unregisters the lifecycle events,
  takes down the picker, calls every module's `Suspend`, publishes visibility, then stands the bus down.
- **Registrations.** 0 left in the kit's registry after a disable through the write seam. The sanctioned survivor is
  the one-shot `PLAYER_REGEN_ENABLED` of a combat-deferred stand-down. The secure wrap is the ratified register row.
- **Timers.** Every timer sits on a handle its owner cancels. None is armed after the disable.
- **Writes, lines, frames.** 28 client events sent straight at their handlers: each reached at least one, with 0
  SavedVariables writes, 0 chat lines and 0 frame shows.
- **The suite can fail.** Five mutations were made in a scratch copy. All five went red, one of them only when the
  value written was a new one (`03_EVIDENCE.md`, E2; observation O-1).

## Docs

- Tier 1 is complete. All 22 live docs, the hub included, have exactly one Documentation map row. Each Tier 2 trigger is
  answered. Both quirks blocks are stamped v2.154.0 and match the catalogs.
- The hub is 437 lines and its largest section is 58, so each spill the rule asks for has been made.

## Verification seen today

| Check | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 102 files |
| `lua tests/run.lua`, Retail and WoW Forever | 852 passed, 0 failed, 1 skipped, 853 total, both |
| the same two with `--jobs 4` | the same counts, both |
| `lua tests/perf.lua` | exit 0, 55 budget checks, 0 over |
| Complexity suite | pass, 0 warnings, 3013 functions, max CCN 15 |

**Not run:** a check of the hooks and API calls against a `wow-ui-source` checkout, and anything in the game client.
