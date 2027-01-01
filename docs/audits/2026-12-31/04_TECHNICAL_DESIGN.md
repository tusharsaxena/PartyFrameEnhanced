# 04 - Technical design

Documentation only. No code, stored data or player-visible behavior changes.

## PFE-43: the file count in the hub

- **Before.** "Forty-four files load, in the fixed folder order `libs → locales → core → defaults → modules → settings`."
- **After.** "Every file `PartyFrameEnhanced.toc` lists loads in the fixed folder order `libs → locales → core → defaults →
  modules → settings`." The load-bearing positions that follow stay as they are.
- `docs/module-map.md` already names every file, so nothing is lost.
