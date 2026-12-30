# Taint Notes — Ka0s Party Frame Enhanced

How this addon stays out of the secure frames it attaches to, and what each rule rests on. The summary
is in [ARCHITECTURE.md](ARCHITECTURE.md#taint-notes); "the spec" is the
[v0.1.0 design](superpowers/specs/2026-09-15-party-frame-enhanced-design.md).

- **Never touch the frames we attach to**, with the one exception the next bullet names. No `Hide`,
  `SetParent`, `SetPoint` or call into a Blizzard or EllesmereUI frame; change detection is
  `hooksecurefunc` and `HookScript` only. The preview
  stand-in (`modules/StandIn.lua`) reads another frame's size and position through getters only and
  is never anchored, parented or hooked to one. Imitating EllesmereUI, it takes EllesmereUI's
  configured party frame size, which `modules/Providers.lua` reads from EllesmereUI's saved settings
  (read-only, nil-guarded at every step): EllesmereUI's hidden party buttons carry its raid size
  until it lays out a party, so measuring one copies the wrong frame.
- **The in-combat follow wraps another addon's or Blizzard's frame** (#3, `modules/SecureFollow.lua`).
  On the providers that re-sort in combat (EllesmereUI, Blizzard raid-style), each protected member
  frame gets `SecureHandlerWrapScript(frame, "OnAttributeChanged", header, snippet)` from our one
  `SecureHandlerBaseTemplate` header: lazily, out of combat only, once per frame, never on Blizzard
  classic or an unprotected frame. The snippet is a pre-body that never answers false, so the frame's
  own handler always runs; it reads only our header's attributes and frame refs and moves only our
  own target and pet buttons. The header's attributes and frame refs are written out of combat only
  (`NS.RunSecure("follow:sync")`), so a frame followed in combat uses the placement as it stood when
  combat began, and the regen pass corrects it. A refused wrap is caught, counted in
  `NS.State.followRefused` and that frame keeps the fade. `modules/Providers.lua` stays read-only:
  it only hands the frames out. Whether the client accepts the wrap from a third-party header, and
  whether it taints EllesmereUI's `SecureGroupHeader_Update` or Blizzard's sort, is unprovable offline;
  the owner's smoke checks COMBAT-6, COMBAT-9 and COMBAT-10 passed in the client on 2026-10-02.
- **Secure buttons are created at `OnEnable`**, out of combat, never later: the ten
  `SecureUnitButtonTemplate` target and pet buttons (`modules/UnitButtons.lua`). Their parent is
  their unit's feature fade frame, a child of the unit's fade frame (`modules/RangeFade.lua`), set at
  creation and never changed. The fade frames are plain and never moved; their alpha changes freely,
  and alpha is not protected. They are hidden
  on stand-down and shown on stand-up, before `NS.PublishVisibility`, through
  `NS.RunSecure("fade:shown")`, so a stand-down in combat waits for `PLAYER_REGEN_ENABLED`. The
  free-placement holders (`modules/Anchor.lua`), which secure buttons anchor to, do the same under
  `holder:shown`. Their strata and level (General → *Frame strata*: by default the party frame's
  strata, a level above its highest child), and the holders' (their stack's lowest fade frame's),
  are written the same way, under `fade:strata`.
- **The out-of-range fade copies, it never calls in.** On Copy party frame `modules/RangeFade.lua`
  post-hooks each member frame's `SetAlpha` and `SetAlphaFromBoolean` with `hooksecurefunc` and
  replays the call on the unit's fade frame. A secret flag goes to `SetAlphaFromBoolean` untouched; a
  secret number is tried on `SetAlpha` under `pcall`, falling back to a raid-style frame's own
  `outOfRange` flag. On Own range check (PFE#13) the hooks copy nothing and the module asks
  `C_Spell.IsSpellInRange` and `UnitInRange` itself, writing each feature's fade frame; a secret
  answer goes to `SetAlphaFromBoolean` the same way and is never compared.
- **Their visibility is a state driver**, not Lua: `[@party1target,exists] show; hide`, with General
  visibility folded in as `[combat]`/`[nocombat]`. Lua re-issues a driver only when a setting, preview
  or frame presence changes, through `NS.RunSecure`.
- **A secure button's restyle (size, anchors) is one secure write** (`target:reskin`, `pet:reskin`);
  painting its regions is not protected and happens in combat.
- **Every secure write goes through `NS.RunSecure(key, fn)`**: run now out of combat, queued under its
  key in combat (the latest write per key wins), flushed on `PLAYER_REGEN_ENABLED`
  (events-frames-taint-§2). The flush takes the whole queue and empties it **before** running
  anything, then runs each write through `xpcall` with the client's `geterrorhandler()`: a write
  that raises still reaches BugSack, the writes after it still land, the queue ends empty, its key
  can queue again, and `OnLeaveCombat` still publishes `VISIBILITY`. `tests/test_lifecycle.lua`
  pins the queue.
- **Settings refuse to open in combat** (the library's gate, options-ui-§2) — never deferred. A page
  already on screen when combat starts, or reached through the AddOns sidebar in combat, goes under
  the library's gray cover and refuses every write, Defaults and tab click until combat ends (LibKa0s
  v1.46); nothing touches Blizzard's settings window, and the addon keeps no combat guard of its own.
- **Secret values** are never compared, formatted or used in arithmetic; they are handed to C methods
  that accept them. The binding rules are the spec's §7.
