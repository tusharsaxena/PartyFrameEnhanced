local _, NS = ...

-- core/State.lua — session-only runtime state. Nothing here is ever written to SavedVariables;
-- every field resets on /reload.
--   debug     the debug-logging flag (debug-logging-§5), default off
--   inCombat  the player's combat state, driven by the regen events (events-frames-taint-§2)
--   preview   placeholder content on every enabled element (preview-mode): on exactly while the
--             elements are UNLOCKED, which is the addon's only preview switch (modules/Preview.lua).
--             There is no separate test-mode flag: options-ui-§15 exempts an addon whose unlocked
--             view already is its preview from that row.
--   inParty   the last NS.Units.InParty answer, so a roster change republishes only on a flip
--   followRefused  member frames whose secure wrap the client refused (modules/SecureFollow.lua);
--             each keeps the in-combat fade
--   followRefusedWhy  the first of those refusals' error, as the client gave it (the report)
NS.State = NS.State or {}
local State = NS.State
State.debug    = State.debug or false
State.inCombat = State.inCombat or false
State.preview  = State.preview or false
State.inParty  = State.inParty or false
State.followRefused = State.followRefused or 0

-- The event names the client refused this session, in the order it refused them, each once. Host-
-- owned (LibKa0s-Core's SafeRegister* keep no state): every registration site passes this list, the
-- bus stand-up appends what its replay dropped, and `/pfe status` prints it (events-frames-taint-§1).
NS.RejectedEvents = NS.RejectedEvents or {}
