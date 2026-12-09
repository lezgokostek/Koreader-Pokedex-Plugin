# Koreader-Pokedex-Plugin
A small Koreader plugin designed to provide a simplistic yet functional Pokédex to allow searching for Pokémon by types, generation and name.
# KOReader Pokédex (`pokedex.koplugin`)

An interactive, all-generation Pokédex plugin (Generations 1–9, 1,025 Pokémon) built in Lua for **KOReader** on jailbroken e-ink devices.

## Features
* **All 1,025 Pokémon (Gens 1–9):** Browse by National Dex number, name, typing, base stats, evolution chain, and Pokédex entry.
* **Instant Filtering & Search:** Filter the scrolling list by **Generation (1–9)**, **Type**, or search by **Name / Dex #**.
* **E-Ink Optimized Sprites:** Builder script automatically flattens transparent PokéAPI PNGs onto pure white backgrounds so sprites blend cleanly onto e-ink displays.
* **One-Tap Gesture Support:** Registers an `Open Pokédex` action in KOReader's Gesture Manager so you can launch it from anywhere with a single tap or swipe.

## Installation

### 1. Generate the Database & Sprites (Run Once on PC/Mac/Linux)
Because this repository does not host copyrighted Pokémon sprites or data files, run the included Python 3 builder script on your computer first to pull the data and sprites from PokéAPI:

```bash
cd pokedex.koplugin
python3 build_pokedex.py
```
*(Optional: Install Pillow via `pip install pillow` beforehand so the script automatically converts transparent sprite backgrounds to pure white.)*

### 2. Copy to Your Kindle / E-Reader
Copy the entire `pokedex.koplugin` folder (including the newly generated `data.lua` and `sprites/` folder) into your KOReader plugins directory over USB or SSH/SFTP:

```text
/mnt/us/koreader/plugins/pokedex.koplugin/
```

### 3. Restart & Launch
1. In KOReader, open the **Top Menu > Power Icon > Restart KOReader**.
2. Launch from **Top Menu > Tools (Wrench Icon) > Pokédex**.
3. *(Optional)* Bind a shortcut in **Top Menu > Settings (Gear Icon) > Taps and gestures > Gesture manager > General > Open Pokédex**.

## License
Plugin code (`_meta.lua`, `main.lua`, `build_pokedex.py`) is open-source under the MIT License. Pokémon names, entries, and sprites are trademarks/copyrights of Nintendo / Creatures Inc. / GAME FREAK inc., fetched locally via [PokéAPI](https://pokeapi.co).
