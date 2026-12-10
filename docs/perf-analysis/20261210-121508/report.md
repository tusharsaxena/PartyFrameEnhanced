# Capture — 20261210-121508

What the client printed, copied out of the debug console after `/pfe perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

The bucket table is empty: the client printed the header row and nothing under it, and no
`(buckets nest: …)` footer, because the record holds no bucket at all (`"buckets":{}`). The lead's
note on the paste, taken from diagnostics run after the run, is quoted in
[`ANALYSIS.md`](ANALYSIS.md), not here, because the client did not print it as part of the capture.

## The report

```
12:15:08 | [Perf] capture: 2026-12-10 12:13  (PartyFrameEnhanced, schema 2, v1.2.0)
12:15:08 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:15:08 | [Perf] where:     Desolace
12:15:08 | [Perf] group:     solo
12:15:08 | [Perf] active:       39.7s    7463 frames   188.0 fps    5.32 ms/frame
12:15:08 | [Perf] suspended:    32.8s    5652 frames   172.1 fps    5.81 ms/frame
12:15:08 | [Perf] delta:                                                   -0.49 ms/frame
12:15:08 | [Perf]
12:15:08 | [Perf] bucket            calls   total ms       ms/s    max ms
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes. Every line of the run
is `[Perf]`; debug logging was off.

```
12:13:26 | [Perf] run started — 2026-12-10 12:13
12:13:26 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:13:26 | [Perf] where:     Desolace
12:13:26 | [Perf] group:     solo
12:13:26 | [Perf] perf run STARTED — 2026-12-10 12:13
12:13:27 | [Perf] experiment A armed (addon active) — waiting for combat
12:13:35 | [Perf] Experiment A RECORDING — combat started
12:14:15 | [Perf] Experiment A ENDED — 39.7s, 7463 frames, 188.0 fps
12:14:20 | [Perf] addon SUSPENDED — inert
12:14:20 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:14:31 | [Perf] Experiment B RECORDING — combat started
12:15:04 | [Perf] Experiment B ENDED — 32.8s, 5652 frames, 172.1 fps
12:15:07 | [Perf] run finished — A 39.7s / 7463 frames, B 32.8s / 5652 frames
12:15:07 | [Perf] addon RESUMED — events and frames restored
12:15:07 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:15:08 | [Perf] {"addon":"PartyFrameEnhanced","buckets":{},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":187.9801,"frames":7463,"msPerFrame":5.3197,"seconds":39.7010},"deltaMsPerFrame":-0.4892,"suspended":{"avgFps":172.1491,"frames":5652,"msPerFrame":5.8089,"seconds":32.8320}},"interface":16001,"label":"2026-12-10 12:13","schema":2,"source":"ingame","timestamp":1796885108,"version":"1.2.0"}
```
