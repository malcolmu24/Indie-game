# Godot scaffold quickstart

Install standard Godot **4.7.2-stable** (see `.godot-version`) and use its matching Windows export templates. Open `project.godot` or run `godot --path .`. The menu leads to a Market stub with an animated spinner and a dungeon where each room button spawns the drawn capsule mobs. Use WASD or the left stick to move; press F, left-click away from the UI, or use the west face button to attack nearby mobs. This is not the playable demo: enemy behavior, authored levels, full negotiation/proof and save rules, final UI styling, and Sofia's world viewport remain follow-up work.

The scaffold’s Leona/Margin Office fixtures are placeholders, not the locked demo roster. The [demo scope](tech-stack-and-architecture.md#54-demo-scope-to-fit-4-weeks) has one playable boss at Glassworks and a cosmetic coat purchase; other bosses, cars, and driving are post-demo.

```sh
python -m pip install -r tools/requirements.txt
bash tools/fetch-test-addon.sh
godot --headless --import
gdlint src tests tools
gdformat --check src tests tools
godot --headless -s addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
godot --headless -s tools/validate_data.gd
mkdir -p build
godot --headless --export-release "Windows Desktop" build/MonsterSlayer.exe
```

Use a clean Windows x64 machine for the packaged smoke test. The GitHub workflow runs a Windows export on Linux and uploads the release artifact on pushes to `main`; it does not launch Windows or publish to Steam.

The $100 Steam fee is paid, but the real App ID is pending. The git-tracked `steam_appid.txt` stays on Spacewar (480) for local testing only and is excluded from exports. No GodotSteam binaries or Steam credentials are required for the scaffold. See [architecture and cost approvals](tech-stack-and-architecture.md) before adding SDKs, taking on expenses, or enabling uploads.
