"""Lädt freie 3D-Daten von Poly Haven (CC0: kostenlos, auch kommerziell, ohne Namensnennung).
Aufruf: python polyhaven.py
Was geladen wird, steht unten in ASSETS. Ziel: assets/3d/<art>/<id>/"""
import json, os, sys, urllib.request

S = os.path.dirname(os.path.abspath(__file__))
DST = os.path.normpath(os.path.join(S, "..", "..", "assets", "3d"))
UA = {"User-Agent": "godot-game-asset-fetch/1.0"}

# (Art, ID, Auflösung)
ASSETS = [
    ("hdri", "meadow_2", "4k"),
    ("textures", "sparse_grass", "2k"),
    ("textures", "brown_mud_leaves_01", "2k"),
    ("textures", "wood_planks_grey", "1k"),
    ("models", "wooden_picnic_table", "1k"),
    ("models", "metal_trash_can", "1k"),
    ("models", "WetFloorSign_01", "1k"),
    ("models", "plastic_crate_01", "1k"),
    ("models", "wooden_barrels_01", "1k"),
    ("models", "grass_medium_01", "1k"),
    ("models", "dandelion_01", "1k"),
    ("models", "wooden_broom", "1k"),
    ("models", "plastic_broom", "1k"),
    ("models", "multi_cleaner_5_litre", "1k"),
    ("models", "cigarette_pack", "1k"),
    ("models", "trashbag", "1k"),
    ("models", "portable_generator", "1k"),
    ("models", "flood_lights", "1k"),
    ("models", "plastic_monobloc_chair_01", "1k"),
    ("models", "wooden_crate_01", "1k"),
    ("models", "standing_chalkboard_01", "1k"),
    ("models", "street_lamp_01", "1k"),
    ("models", "cardboard_box_01", "1k"),
    ("models", "plastic_jerrycan", "1k"),
    ("models", "bleach_bottle", "1k"),
    ("textures", "plywood", "1k"),
    ("textures", "rubber_tiles", "1k"),
    # Offene Welt
    ("hdri", "kloofendal_48d_partly_cloudy_puresky", "4k"),
    ("textures", "leafy_grass", "2k"),
    ("textures", "forest_leaves_04", "1k"),
    ("textures", "farm_soil", "1k"),
    ("textures", "gravel_road", "1k"),
    ("textures", "rocky_terrain", "1k"),
    ("textures", "asphalt_02", "1k"),
    ("textures", "cobblestone_floor_01", "1k"),
    ("textures", "plastered_wall_02", "1k"),
    ("textures", "red_brick", "1k"),
    ("textures", "clay_roof_tiles_02", "1k"),
    ("textures", "grey_roof_tiles", "1k"),
    ("textures", "container_side", "1k"),
    ("textures", "corrugated_iron", "1k"),
    ("textures", "rough_concrete", "1k"),
    ("textures", "bark_brown_01", "1k"),
    ("textures", "pine_bark", "1k"),
    ("textures", "coast_sand_01", "1k"),
    ("models", "garden_gnome", "1k"),
    ("models", "rubber_duck_toy", "1k"),
    ("models", "concrete_road_barrier_02", "1k"),
    ("models", "covered_car", "1k"),
    ("models", "lifebuoy", "1k"),
    ("models", "ocean_buoy", "1k"),
    ("models", "old_tyre", "1k"),
    ("models", "painted_wooden_bench", "1k"),
    ("models", "outdoor_table_chair_set_01", "1k"),
    ("models", "hand_truck", "1k"),
    ("models", "concrete_cat_statue", "1k"),
    ("models", "Megaphone_01", "1k"),
    ("models", "street_lamp_02", "1k"),
    ("models", "wooden_ladder", "1k"),
    ("models", "shrub_02", "1k"),
    ("models", "shrub_04", "1k"),
    ("models", "fern_02", "1k"),
    ("models", "tree_stump_01", "1k"),
    ("models", "rock_moss_set_01", "1k"),
    ("models", "stone_01", "1k"),
]
# Welche Karten einer Textur gebraucht werden
MAPS = {"Diffuse": "diff", "nor_gl": "nor_gl", "Rough": "rough"}


def get(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120) as r:
        return r.read()


def save(url, path):
    if os.path.exists(path):
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = get(url)
    with open(path, "wb") as f:
        f.write(data)
    print(f"  {os.path.relpath(path, DST)}  {len(data) // 1024} KB", flush=True)


def fetch(kind, aid, res):
    files = json.loads(get(f"https://api.polyhaven.com/files/{aid}"))
    out = os.path.join(DST, kind, aid)
    if kind == "hdri":
        save(files["hdri"][res]["hdr"]["url"], os.path.join(out, f"{aid}_{res}.hdr"))
    elif kind == "textures":
        for key, short in MAPS.items():
            if key in files and res in files[key]:
                save(files[key][res]["jpg"]["url"], os.path.join(out, f"{aid}_{short}_{res}.jpg"))
    else:
        g = files["gltf"][res]["gltf"]
        save(g["url"], os.path.join(out, f"{aid}_{res}.gltf"))
        for rel, info in g.get("include", {}).items():
            save(info["url"], os.path.join(out, rel))


def main():
    only = set(sys.argv[1:])
    for kind, aid, res in ASSETS:
        if only and aid not in only:
            continue
        print(kind, aid, flush=True)
        fetch(kind, aid, res)


if __name__ == "__main__":
    main()
