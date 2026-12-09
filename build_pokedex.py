import os
import urllib.request
import json
from concurrent.futures import ThreadPoolExecutor

os.makedirs("sprites", exist_ok=True)

API_BASE = "https://" + "pokeapi.co/api/v2"

GEN_RANGES = [
    (1, 151, 1), (152, 251, 2), (252, 386, 3),
    (387, 493, 4), (494, 649, 5), (650, 721, 6),
    (722, 809, 7), (810, 905, 8), (906, 1025, 9),
]

def get_gen(dex_id):
    for start, end, gen in GEN_RANGES:
        if start <= dex_id <= end:
            return gen
    return 1

def fetch_json(url):
    req = urllib.request.Request(url, headers={"User-Agent": "KindlePokedexBuilder/1.0"})
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))

evo_cache = {}

def parse_evo_chain(url):
    if url in evo_cache:
        return evo_cache[url]
    data = fetch_json(url)
    stages = []
    def walk(node):
        stages.append(node["species"]["name"].capitalize())
        for nxt in node.get("evolves_to", []):
            walk(nxt)
    walk(data["chain"])
    result = " -> ".join(stages) if len(stages) > 1 else "Does not evolve"
    evo_cache[url] = result
    return result

def flatten_to_white(png_path):
    try:
        from PIL import Image
        img = Image.open(png_path).convert("RGBA")
        bg = Image.new("RGBA", img.size, (255, 255, 255, 255))
        flattened = Image.alpha_composite(bg, img).convert("RGB")
        flattened.save(png_path, "PNG")
    except ImportError:
        pass

def fetch_pokemon(dex_id):
    p = fetch_json(f"{API_BASE}/pokemon/{dex_id}")
    s = fetch_json(f"{API_BASE}/pokemon-species/{dex_id}")

    name = p["name"].capitalize()
    types = " / ".join(t["type"]["name"].capitalize() for t in p["types"])
    stats = {st["stat"]["name"]: st["base_stat"] for st in p["stats"]}

    desc = "No description available."
    for entry in s.get("flavor_text_entries", []):
        if entry["language"]["name"] == "en":
            desc = entry["flavor_text"].replace("\n", " ").replace("\f", " ").strip()
            break

    evo = parse_evo_chain(s["evolution_chain"]["url"])

    sprite_url = p["sprites"]["front_default"]
    if sprite_url:
        sprite_path = f"sprites/{dex_id:04d}.png"
        urllib.request.urlretrieve(sprite_url, sprite_path)
        flatten_to_white(sprite_path)

    print(f"Fetched #{dex_id:04d} {name}")
    return {
        "id": dex_id,
        "gen": get_gen(dex_id),
        "name": name,
        "type": types,
        "hp": stats["hp"],
        "atk": stats["attack"],
        "def": stats["defense"],
        "spa": stats["special-attack"],
        "spd": stats["special-defense"],
        "spe": stats["speed"],
        "evo": evo,
        "desc": desc.replace('"', '\\"'),
    }

if __name__ == "__main__":
    with ThreadPoolExecutor(max_workers=12) as pool:
        results = list(pool.map(fetch_pokemon, range(1, 1026)))

    with open("data.lua", "w", encoding="utf-8") as f:
        f.write("return {\n")
        for r in results:
            f.write(
                f'    {{ id = {r["id"]}, gen = {r["gen"]}, name = "{r["name"]}", '
                f'type = "{r["type"]}", hp = {r["hp"]}, atk = {r["atk"]}, def = {r["def"]}, '
                f'spa = {r["spa"]}, spd = {r["spd"]}, spe = {r["spe"]}, '
                f'evo = "{r["evo"]}", desc = "{r["desc"]}" }},\n'
            )
        f.write("}\n")

    print("Done! Generated data.lua and sprites/.")
