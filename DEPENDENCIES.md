# Dependencies — Ka0s Party Frame Enhanced

What you need installed to build, run, test or release this addon. Commands are for
**WSL2 / Ubuntu** (the collection's development environment). How to *verify* the addon once
you are set up is [`docs/testing.md`](docs/testing.md); this file only covers *what to install*.

Every entry says what needs it and how that is known. Anything only plausibly required is
marked as such rather than listed as a requirement.

## Runtime (in-game) — what a player needs

- **World of Warcraft, Retail or WoW Forever,** at the interface the TOC declares for that client:
  `## Interface: 120107, 16001`, Retail's number first and Forever's second (`PartyFrameEnhanced.toc`,
  its `## Interface:` line; toc-file-§3). One codebase serves both clients.
- **Nothing else.** Every library is vendored under `libs/` and committed (library-stack), so the
  player installs no separate library addon. `## OptionalDeps:` names the vendored libs for load
  ordering, not as things to download.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- **A broker display — optional.** LibDataBroker-1.1 and LibDBIcon-1.0 are vendored under `libs/`,
  so the minimap button needs nothing installed. A broker display (Titan Panel, ElvUI data texts,
  Bazooka) draws the same object where one is present, and where none is the button is all there is.
- **EllesmereUI — optional.** `## OptionalDeps:` lists `EllesmereUI, EllesmereUIRaidFrames` so they
  load first when present. With them absent the addon attaches to Blizzard's party frames or uses
  free placement; nothing is lost but the EllesmereUI attachment (library-stack-§6). The
  presence guard is `Compat.IsAddOnLoaded("EllesmereUIRaidFrames")` in the EllesmereUI provider's
  `IsAvailable` (`modules/Providers.lua`).

- **Large data: none** (performance-§14). No LoadOnDemand dependency, no ForeverDB or QuestieDB
  use and no embedded data file: the addon draws from the live party frames and its own small
  profile. The kit's `test_foreverdb_loads` suite (`tests/run.lua`) holds that no addon code loads
  ForeverDB itself.

## Development — the contributor toolchain

| Tool | Version | Needed for | Evidence |
|---|---|---|---|
| `lua5.1` (+ `luac5.1`) | **5.1 exactly** | the headless suite, `lua tests/run.lua`, and `lua tests/perf.lua` | `tests/_kit/loader.lua` sandboxes each file with `setfenv` |
| `luacheck` | any recent | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, the other half of the green gate | `.luacheckrc` at the repo root |
| `~/.claude/dev-copilot/bin/ka0s-bounded` (the dev-copilot plugin) | any recent | the bound on `luacheck`, which loads no test kit (testing-§15), and on long runs of `lua tests/perf.lua` | the green gate in `CLAUDE.md` |
| `lizard` | any recent | the `complexity` suite of `tests/_kit/run-automated-tests.sh` (automated-tests) | the runner measures a sanitized shadow (`tests/_kit/lizard_sighted.lua`, from the vendored kit) with `lizard -l lua -L 1500 -x "./libs/*" -x "./tests/_kit/*" .`, and fails the suite on a function-count parity mismatch; `tests/_kit/test_lizard_sighted.lua` also runs it on a small fixture, and skips that case when it is absent |
| `git` | any recent | the vendored-payload gate (`tests/test_vendor_sync.lua` reads the LibKa0s tag with `git`), the EOL gate (`tests/_kit/test_eol.lua` runs `git ls-files` / `git check-attr`), the prose gate (`tests/_kit/test_prose.lua` runs `git ls-files`), the cap census gate (`tests/_kit/test_layout_cap.lua` runs `git ls-files`), the TOC-comment path gate (`tests/_kit/test_toc_paths.lua`, through `tests/_kit/toc_paths.lua`, runs `git ls-files`), the sample-names gate (`tests/test_sample_names.lua` runs `git ls-files`), the missing-globals gate (`tests/_kit/test_client_globals.lua`, through `tests/_kit/client_globals.lua`, runs `git ls-files`), the ForeverDB-load gate (`tests/_kit/test_foreverdb_loads.lua`, through `tests/_kit/foreverdb_loads.lua`, runs `git ls-files`), the typed-value skin gate (`tests/_kit/test_skin_values.lua`, through `tests/_kit/skin_values.lua`, runs `git ls-files`), the glyph guard `tests/test_skin_fonts.lua` calls (`Kit.assertDisplayGlyphs`, `tests/_kit/glyphs.lua`, runs `git ls-files`) | those ten suites |
| POSIX shell (`bash`) | any | `tests/_kit/run-automated-tests.sh` | its `#!/usr/bin/env bash` line |
| A sibling `../LibKa0s` checkout | — | the vendored-payload gate compares against it; without it those cases **skip** with the reason | `tests/_kit/vendor_sync.lua` |
| `timeout` (coreutils) | any | *optional* — the wall-clock bound the test kit puts on every run (since kit revision 23); absent, the run is unbounded in time | `tests/_kit/framework.lua`'s `guardedCommand` checks `command -v timeout` first |
| `nproc` (coreutils) | any | *optional* — how `--jobs auto` picks its shard count; absent (and no `sysctl -n hw.ncpu`), `auto` runs one shard | `tests/_kit/framework.lua`'s `cpuCount` |
| `systemd-run --user` | any | *optional* — the process-tree memory cap on the outermost run; absent (no systemd user instance), that one bound is skipped and `ulimit -v` still applies | `tests/_kit/framework.lua`'s `guardedCommand` probes it before use |

**Lua 5.1 is a requirement, not a preference.** The harness sandboxes each source file with
`setfenv`, which was removed in 5.2 — "5.2 will probably work" is false and costs an hour to
disprove.

```sh
# Lua 5.1 and luacheck
sudo apt-get update
sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck

# lizard — via pipx, NOT pip. Ubuntu 24.04 marks its Python EXTERNALLY-MANAGED (PEP 668),
# so `pip install lizard` fails; pipx installs it into its own venv and puts it on PATH.
sudo apt-get install -y pipx
pipx ensurepath          # then open a new shell, or: source ~/.bashrc
pipx install lizard

# the LibKa0s sibling checkout the vendored-payload gate compares against
git clone https://github.com/tusharsaxena/LibKa0s.git ../LibKa0s

# verify — each of these must print a version
lua5.1 -v                # Lua 5.1.5 …   (if `lua` is not 5.1, use lua5.1 explicitly)
luacheck --version
lizard --version
git --version
```

Versions are pinned only where a version matters: `lua5.1` is hard, `luacheck` and `lizard` are
"any recent" and pinning them would be false precision.

## Release / assets

**None required to build, run or test the addon.** It is packaged from the committed tree and
nothing is generated at build time.

The in-game logo (`media/logos/partyframeenhanced.logo.tga`, 512×512 RGBA, uncompressed) is converted
from the 2000×2000 `.png` beside it with Python 3 + Pillow (Lanczos downscale). The client loads only
the `.tga` and needs power-of-two sides; the `.png` (the source art) and the `.jpg` are dev-only
and ignored by `.pkgmeta`. Regenerate it only when the art changes:

```sh
python3 -c "from PIL import Image; Image.open('media/logos/partyframeenhanced.logo.png').convert('RGBA').resize((512, 512), Image.LANCZOS).save('media/logos/partyframeenhanced.logo.tga', rle=False)"
```

The 128×128 icon (`media/logos/partyframeenhanced.logo.128.tga`) is the TOC's `## IconTexture` and
the launcher's minimap and broker icon. It comes from the same `.png` by the same recipe at 128×128,
uncompressed 32-bit, 65,580 bytes:

```sh
python3 -c "from PIL import Image; Image.open('media/logos/partyframeenhanced.logo.png').convert('RGBA').resize((128, 128), Image.LANCZOS).save('media/logos/partyframeenhanced.logo.128.tga', rle=False)"
```

Both recipes above need Python 3 and Pillow. Ubuntu 24.04 ships Pillow as an apt package, which
sidesteps the EXTERNALLY-MANAGED `pip` refusal (PEP 668):

```sh
sudo apt install -y python3 python3-pil

# verify — must print a version
python3 -c "import PIL; print(PIL.__version__)"
```

## Am I set up correctly?

```sh
lua tests/run.lua                                     # the suite — must be green
KA0S_KIT_CLIENT=forever lua tests/run.lua             # the same suite as WoW Forever — must be green
lua tests/run.lua --jobs auto                         # sharded, Retail then Forever — same counts as the serial runs
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # must be 0 warnings / 0 errors
lua tests/perf.lua                                    # offline perf scenarios (outside the gate)
bash tests/_kit/run-automated-tests.sh --suite complexity   # the sighted complexity report (release-time)
```

See [`docs/testing.md`](docs/testing.md) for what those commands mean and when each is run.
