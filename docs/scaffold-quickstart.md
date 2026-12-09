# Godot scaffold quickstart

Install standard Godot **4.7.2-stable** (see `.godot-version`) and use its matching Windows export templates. Open `project.godot` or run `godot --path .`. The menu leads to a Market stub, with a spinner preview and a dungeon that shows seeded room draws and demonstrates extraction. This is not the playable demo: combat content, authored levels, full negotiation/proof and save rules, final UI styling, and Sofia's world viewport remain follow-up work.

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

The git-tracked `steam_appid.txt` is for local Spacewar testing only (480), excluded from exports. No GodotSteam binaries or Steam credentials are required for the scaffold. See [architecture and cost approvals](tech-stack-and-architecture.md) before adding SDKs, taking on expenses, or enabling uploads.
