# PixelViewport handoff

Sofia owns `scenes/render/PixelViewport.tscn` (TODO). The scaffold has no world SubViewport, pixel camera, or post-processing. Keep the HUD and spinner on a CanvasLayer outside the world viewport. Use `PixelGridCanvas.grid_transform()` for the world presentation too, so the 640×360 UI and world share an origin and integer scale.
