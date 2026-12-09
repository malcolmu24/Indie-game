# Build, Test, and QA Fixture Instructions

## Prerequisites

- **Godot:** Standard Godot **4.7.2-stable** (pinned in `.godot-version`) with matching Windows Desktop export templates.
- **Python 3.12+:** For `gdlint` and `gdformat`.
- **gdUnit4:** Installed locally via `tools/fetch-test-addon.sh` (not committed to git).

```sh
python -m pip install -r tools/requirements.txt
bash tools/fetch-test-addon.sh
godot --headless --import
```

## Run Locally

Open `project.godot` in the Godot editor or run directly from the repo root:

```sh
godot --path .
```

## Repeatable Spawn Seeds and QA Test Fixtures

Mob spawns are independent uniform draws with replacement (spider, zombie, skeleton, rat, goblin, troll) keyed solely on `(run_seed, room_id, slot_index)` — active contracts, Slayer Rank, and reputation never influence spawns. Old seeds are deterministic against the old pool, not the expanded pool. Seed `199` shows all six species in one dungeon.

- **In the Market Hub:** Enter any non-negative integer in the **Random seed** field before pressing **Enter Dungeon**. Leave blank for a random seed. The active seed is displayed in the Dungeon panel.
- **Via CLI flags** (placed after `--` so Godot forwards them as user args):

```sh
# Launch with a specific progression fixture (skips loading local save.json)
godot --path . -- --fixture=low_reputation
godot --path . -- --fixture=leona_first_clear
godot --path . -- --fixture=high_reputation

# Launch all-spider (11632) or all-troll (24270) Clear runs using the legacy fixture names
godot --path . -- --fixture=all_skitter_run
godot --path . -- --fixture=all_brute_run

# Override only the run seed (can also be combined with --fixture)
godot --path . -- --seed=12345
godot --path . -- --fixture=high_reputation --seed=999
```

| Fixture ID | Rank / SXP | Gold | Leona Rep / Proof | Leona Spinner Odds | Run Seed |
| --- | --- | ---: | --- | --- | ---: |
| `low_reputation` | I (Unknown) / 0 | 0 | 0 / 0 (locked) | 15% (54°) | 12345 |
| `leona_first_clear` | II (Proven) / 95 | 105 | 20 / 1 | 20% (72°) | 12345 |
| `high_reputation` | IV (Headliner) / 315 | 425 | 100 / 1 | 68% (244.8°) | 12345 |
| `all_skitter_run` | II (Proven) / 40 | 25 | 0 / 0 (Clear active) | 15% (54°) | 11632 |
| `all_brute_run` | II (Proven) / 40 | 25 | 0 / 0 (Clear active) | 15% (54°) | 24270 |

## Lint, Format, Tests, and Data Validation

Run the same checks enforced by `.github/workflows/godot.yml`:

```sh
gdlint src tests tools
gdformat --check src tests tools
godot --headless --import
godot --headless -s addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
godot --headless -s tools/validate_data.gd
```

To auto-format GDScript files:

```sh
gdformat src tests tools
```

## Windows x64 Export

```sh
mkdir -p build
godot --headless --export-release "Windows Desktop" build/MonsterSlayer.exe
```

Verify both `build/MonsterSlayer.exe` and `build/MonsterSlayer.pck` are non-empty. Every push to `main` runs the checks above and uploads the `monster-slayer-windows-<sha>` artifact in GitHub Actions. `steam_appid.txt` stays on Spacewar (`480`) for local testing and is excluded from exports until the Steam demo App ID is assigned.
