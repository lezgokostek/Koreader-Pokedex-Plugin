# KOReader Pokédex Plugin (`pokedex.koplugin`)

An all-generation (Gen 1–9, 1,025 Pokémon) interactive e-ink Pokédex plugin for KOReader with Generation filtering, Type filtering, Name/ID search, evolution chains, pure-white flattened sprites, and one-tap gesture launch support.

> `data.lua` and `sprites/` are **not** included in this repo. Generate them once with `build_pokedex.py` (below).

## Quick Setup (New Kindle)
1. Unzip `pokedex.koplugin` onto your computer.
2. Install Pillow (`pip install Pillow`), then open a terminal inside `pokedex.koplugin/` and run `python3 build_pokedex.py` to generate `data.lua` and `sprites/` (or copy `data.lua` and `sprites/` directly from an already-built Kindle via `scp`).
3. Copy the entire `pokedex.koplugin/` folder into `/mnt/us/koreader/plugins/` on the Kindle.
4. Restart KOReader (**Top Menu > Power Icon > Restart KOReader**).
5. Launch from **Top Menu > Wrench (Tools) > Pokédex**, or bind **General > Open Pokédex** in **Settings > Taps and gestures > Gesture manager**.

If the data hasn't been generated, the plugin shows a message explaining how to build it instead of failing to load.

## Build script notes
- Needs internet access and takes a few minutes (about 2,000 PokeAPI requests). Use `--workers N` to change parallelism (default 8).
- Requests are retried automatically. If any Pokémon still fail, nothing is written; just re-run and finished sprites are skipped.
- `--no-flatten` skips Pillow and keeps transparent sprites (they may show dark backgrounds on e-ink).
- Branching evolutions are shown as `Eevee -> [Vaporeon | Jolteon | ...]`.

## Search
Type a name (partial matches work) or a Dex number. `25` and `#25` both find Pikachu.

## Credits
Data and sprites are fetched from [PokeAPI](https://pokeapi.co/). Pokémon is a trademark of Nintendo / Game Freak / The Pokémon Company.