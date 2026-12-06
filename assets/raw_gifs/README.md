# Drop Meme GIFs Here

1. Put any `.gif` files you want to turn into final boss monsters into this folder (`assets/raw_gifs/`).
   - Tip: Name each file what you want the boss to be called (e.g., `babu_rao.gif` -> `BABU RAO`).
2. Run the pixel-art converter from the project root:

```bash
python3 scripts/gif_to_pixel_boss.py
```

Optional flags:
- `--pixel-size 48` (pixel grid resolution, default `48`)
- `--colors 24` (retro color palette size, default `24`)
- `--max-frames 12` (max animation frames per boss, default `12`)
- `--fps 8` (animation speed, default `8`)
- `--remove-bg` (auto-remove solid corner background color)

3. Run `flutter run` — Space Arcade will automatically load your converted pixel-art bosses on Boss Waves (Wave 3, 6, 9, ...)!
