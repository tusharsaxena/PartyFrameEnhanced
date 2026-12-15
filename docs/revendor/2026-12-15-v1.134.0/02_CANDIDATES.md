# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's CHANGELOG block `## v1.134.0 — 2026-12-15`, `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`, and the run's host brief.

## Class A: delivered on the copy

- **Library windows fade** (DebugLog 25, WidgetsCopyWindow 9, PerfPanel 15, SimPanelRender 8): `/pfe debug`'s console and its copy window, the perf step panel and the sim step panel fade in and out with the defaults, and with this addon's setting once FF-2 registers it.

## Class B: host change required

- **The fade on this addon's own frames (LK-FADE, LibKa0s#98):** the General > Window tab (`O.FadeRows`), `W.RegisterFade`, and its own displays routed through `W.FadeShow`/`W.FadeHide`. Adopted as FF-2.
- **The fold's mode marker (LK-FOLD, WidgetsHeader 6):** not applicable. This addon calls no `W.Fold` and hand-builds no folded mode word (`grep -rn 'modeBadge\|Fold' core modules settings` finds none): its frames are HUDs with no title band.

## Class C: whole-module adoption

None. No major was added.
