# 04 Execution Plan

No class B or C candidate was adopted, so Step 7 has nothing to implement. The only commit in this run is the re-vendor (Step 4, PF-RV-PFE): both payloads after the prune, the provenance roll on `CLAUDE.md:42`, the kit-revision pin in `docs/testing.md:65`, INSTALL-4's tag in `docs/smoke-tests.md:64`, a v1.131.0 paragraph at the end of `docs/smoke-tests.md`, the new `tests/test_skin_picker.lua` case for PF-LK-04 with `docs/test-cases.md` and the README badge (721) in step, and this bundle.

The new case asserts, on a new profile under the active kit client: the picker shows, its close control closes it, `NS.SkinChoice()` answers the client's default (`forever` on the Forever kit, `ka0s` on Retail), `Skin:GetChoice` wears it, and `skin.pickerSeen` is true.
