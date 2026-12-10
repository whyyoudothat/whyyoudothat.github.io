# Free, commercially usable 3D assets for the Dixi Dynasty open world (Godot 4.5 Forward+), fetchable from Poly Haven / GitHub / Hugging Face only

Research date: 2026-12-10. Everything below was checked live from the build machine (curl/git through the session proxy) unless marked otherwise. Realism rating: A = photoreal scan/PBR, B = realistic PBR but game-level, C = mixed/needs review, D = stylized low-poly (placeholder / far LOD only).

## Q1: What can the build machine actually download from?

### Takeaway
Poly Haven API and file CDN work (need a custom User-Agent). GitHub works via `git clone` (including treeless/sparse clones), raw.githubusercontent.com and release assets. `github.com/.../archive/*.zip` does not work (403), and the REST API is blocked for repos not attached to the session. Hugging Face works for normal and Xet-backed large files (redirect to `us.aws.cdn.hf.co`). Its legacy `cdn-lfs.huggingface.co` host is blocked. The Poly Haven website itself, kenney.nl, quaternius.com, ambientcg, opengameart, freesound, poly.pizza, archive.org, zenodo, codeberg, jsdelivr and unpkg are blocked.

### Cited Findings
- `https://api.polyhaven.com/assets?t=models|textures|hdris` returned HTTP 200 (550 KB / 861 KB / 1.08 MB JSON). The category endpoint reports 522 models, 875 textures and 1002 HDRIs. — [Poly Haven API models](https://api.polyhaven.com/assets?t=models), [categories](https://api.polyhaven.com/categories/models)
- Python `urllib` with its default User-Agent got **HTTP 403** from `api.polyhaven.com/files/<id>`. The same request with `User-Agent: asset-research-script/1.0` returned 200. curl's default UA works. — [Poly Haven files endpoint](https://api.polyhaven.com/files/shrub_04)
- `dl.polyhaven.org` file downloads work: `.../Models/gltf/1k/shrub_04/shrub_04_1k.gltf` returned 200, and `.../HDRIs/hdr/2k/kloofendal_48d_partly_cloudy_puresky_2k.hdr` returned 200 (5,451,493 bytes). — [example HDRI file](https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/2k/kloofendal_48d_partly_cloudy_puresky_2k.hdr)
- The proxy refused `polyhaven.com` (the website), `kenney.nl`, `opengameart.org`, `freesound.org`, `quaternius.com`, `ambientcg.com`, `poly.pizza`, `static.poly.pizza`, `cgbookcase.com`, `3dtextures.me`, `sharetextures.com`, `archive.org`, `zenodo.org`, `codeberg.org`, `cdn.jsdelivr.net`, `unpkg.com` and `cdn-lfs.huggingface.co` with "connect_rejected, HTTP 403 (this session's network settings don't allow this host)". — proxy output from this session (no public URL)
- `registry.npmjs.org` and `pypi.org` answered 200 (useful for tooling such as glTF optimizers or the ez-tree npm build). — [npm registry](https://registry.npmjs.org)
- `git ls-remote https://github.com/KenneyNL/Starter-Kit-City-Builder.git HEAD` worked. Treeless clones (`git clone --depth 1 --filter=blob:none --no-checkout`) of all 17 candidate repos succeeded, and `git show HEAD:<file>` fetched individual blobs on demand. — [GitHub](https://github.com/KenneyNL/Starter-Kit-City-Builder)
- `raw.githubusercontent.com/<owner>/<repo>/<branch>/LICENSE*` returned 200 for KenneyNL, godot-demo-projects and ez-tree. — [raw example](https://raw.githubusercontent.com/dgreenheck/ez-tree/main/LICENSE)
- Release asset downloads work. `github.com/godotengine/godot/releases/download/4.5-stable/SHA512-SUMS.txt` redirected (302) to `release-assets.githubusercontent.com`, which returned 200. — [Godot release](https://github.com/godotengine/godot/releases/tag/4.5-stable)
- `github.com/KenneyNL/Starter-Kit-City-Builder/archive/refs/heads/main.zip` returned **403**. Use `git clone`, not archive zips. — [archive URL](https://github.com/KenneyNL/Starter-Kit-City-Builder/archive/refs/heads/main.zip)
- `api.github.com/repos/<owner>/<repo>` returned "GitHub access to this repository is not enabled for this session" for every repo tried. `api.github.com/search/repositories` worked. The `gh` CLI token is invalid. — [GitHub search API](https://api.github.com/search/repositories?q=quaternius)
- Hugging Face: `huggingface.co/datasets/.../resolve/main/README.md` returned 307 then 200. A large file (`allenai/objaverse/object-paths.json.gz`) redirected to `us.aws.cdn.hf.co/xet-bridge-us/...`, which returned 200. Test downloads of `codepawl/objaverse-clean-glb/.../french-delivery-van-a350a422.glb` (5,158,500 bytes, valid `glTF` magic) and `codepawl/simready-glb/engine/bucket_mop_a01/bucket_mop_a01.glb` (14,314,096 bytes, valid glTF) succeeded. — [HF objaverse-clean-glb](https://huggingface.co/datasets/codepawl/objaverse-clean-glb), [HF simready-glb](https://huggingface.co/datasets/codepawl/simready-glb)

### Inferences
- Poly Haven is the only true photoreal source that is reachable. GitHub mostly gives stylized CC0 packs and Godot tooling. Hugging Face is the only reachable route to realistic vehicles, stages and festival props, via CC-BY Objaverse/Sketchfab models and CC-BY NVIDIA SimReady props.
- Fetch recipe for Poly Haven (works with curl or Python with a UA header):
  1. `curl -A "DixiDynasty-build/1.0" https://api.polyhaven.com/files/<id>` returns JSON.
  2. For models, take `gltf["1k"]["gltf"]["url"]` and download every entry of `gltf["1k"]["gltf"]["include"]` (the `.bin` plus textures) into the relative path given by its key.
  3. For textures, take e.g. `["Diffuse"]["2k"]["jpg"]["url"]`, `["nor_gl"]...`, `["arm"]...` (AO/rough/metal packed) or the ready `gltf` package.
  4. For HDRIs, take `["hdri"]["2k"]["hdr"]["url"]`.
- If a Hugging Face file sits on legacy LFS storage it redirects to the blocked `cdn-lfs.huggingface.co` and will fail. Every file tested here went to the Xet CDN and worked.

### Gaps
- `objects.githubusercontent.com` (older release/LFS host) answered 404 on its root. Real LFS objects served from GitHub (`media.githubusercontent.com` answered 302) were not tested with an actual file.
- sketchfab.com was not tested individually; it is listed as blocked in the brief.

## Q2: Poly Haven models useful per zone (all CC0)

### Takeaway
Poly Haven (522 models, all CC0) is strong for photoreal props: street furniture, construction tools, barriers, chain-link fence, pier, buoys, crates, cleaning products, a plunger and festival seating. It has **no** modern cars, vans, trucks, yacht, stage, truss, speaker stacks, goals, stands, flags or people. The only vehicle is `covered_car`, and the only boats are historical sailing ships.

### Cited Findings
- Poly Haven asset entries state CC0. For example, the ArmChair_01 description reads "Free (CC0) vintage Victorian armchair 3D model". All entries carry a `polycount` field (triangles) and `dimensions` in millimetres. — [Poly Haven API models](https://api.polyhaven.com/assets?t=models)
- Model download URL pattern: `https://dl.polyhaven.org/file/ph-assets/Models/gltf/<1k|2k|4k>/<id>/<id>_<res>.gltf` plus the included `.bin` and texture files. — [files endpoint example](https://api.polyhaven.com/files/shrub_04)
- The models below were picked from the full list. Numbers are API `polycount` (triangles). Realism A throughout. — [Poly Haven API models](https://api.polyhaven.com/assets?t=models)
  - **Toilet-cleaning gameplay props:**
    - Cleaning tools: `plunger` (3,278), `plastic_broom` (18,736), `wooden_broom` (14,258), `dustpan` (4,332), `WetFloorSign_01` (228).
    - Cleaning products: `all_purpose_cleaner` (4,624), `bleach_bottle` (4,052), `multi_cleaner_5_litre` (4,332), `multi_cleaner_bottle` (6,792), `drain_cleaner` (4,338), `cleaner_tin_01` (3,560), `plastic_bottle_gallon` (13,728).
    - Protective gear and canisters: `garden_gloves_01` (6,822), `rubber_boots` (35,004), `old_gas_mask` (18,900), `plastic_jerrycan` (7,348), `metal_jerrycan` (20,022).
    - Waste, water and misc: `trashbag` (4,482), `garden_hose_wall_mounted_01` (11,684), `watering_can_metal_01` (11,837), `wooden_bucket_01/02` (5,116/7,252), `spray_paint_bottles` (5,040), `medical_box` (3,718).
  - **Village festival meadow (start):**
    - Tables and seating: `wooden_picnic_table` (10,210; works as a beer-tent table), `outdoor_table_chair_set_01` (9,828), `painted_wooden_bench` (630), `plastic_monobloc_chair_01` (3,356), `folding_wooden_stool` (6,324).
    - Barrels: `wooden_barrels_01` (33,142), `wine_barrel_01` (10,820), `Barrel_01/02` (~2,690), `barrel_03` (1,473).
    - Crates and baskets: `wooden_crate_01/02`, `plastic_crate_01/02/03`, `cardboard_box_01`, `wicker_basket_01/02`.
    - Lights and fire: `Lantern_01`, `wooden_lantern_01`, `pull_chain_light_socket` (string-light bulb), `stone_fire_pit`.
    - Power and sound: `portable_generator` (26,419), `propane_tank`, `small_lpg_tank`, `flood_lights` (76,868), `boombox`, `Megaphone_01`.
    - Waste and signage: `metal_trash_can` (13,960), `standing_chalkboard_01` (menu board).
    - Food stall: `CoffeeCart_01` (27,659), `hamburger_buns`, `croissant`, `carrot_cake`, `strawberry_chocolate_cake`, `food_apple_01`, `bananas`, `wine_bottles_01`, `lemon`.
    - Decoration: `garden_gnome`, `planter_box_01/02/03`.
    - Balls: `football`, `dirty_football`.
  - **German village streets / houses:**
    - Facades: `modular_urban_apartments_facade` (118,215), `modular_factory_facade` (175,014).
    - Facade parts: `rollershutter_door` and `rollershutter_window_01/02/03` (~1,100 each), `modular_metal_gutter`, `modular_fire_escape`, `modular_airduct_circular_01`, `modular_airduct_rectangular_01`, `exterior_aircon_unit`.
    - Street lights and street fixtures: `street_lamp_01` (30,610), `street_lamp_02` (20,338), `utility_box_01/02`, `water_manhole_cover`, `fire_hydrant` (86,316).
    - Power lines: `modular_electricity_poles` (200,610), `modular_electric_cables`.
    - Street furniture and security: `modular_street_seating` (25,156), `security_camera_01/02`, `security_light`.
    - Gates: `large_iron_gate`, `gate_latch_01`.
    - Plants and garden: `potted_plant_01/02/04`, `garden_sprinkler_01`.
    - Vehicle-ish: `covered_car` (12,592; the only car), `old_tyre`, `rusted_wheel_rim_01/02`.
  - **Construction site:**
    - Barriers and fencing: `concrete_road_barrier` (80,776), `concrete_road_barrier_02` (42,578), `modular_chainlink_fence` (89,232).
    - Materials: `cement_bag` (844), `compost_bags`.
    - Ladders: `wooden_ladder`, `wooden_ladder_02`, `ladder_sectioned_01`.
    - Hand tools: `sledgehammer_01`, `picke_dirty_01`, `rusted_spade_01`, `trowel_01`, `crowbar_01`, `wooden_hammer_01`, `Drill_01`.
    - Carts, storage and tool boxes: `hand_truck` (13,220), `tool_cart`, `metal_toolbox`, `metal_tool_chest`, `steel_frame_shelves_01/02`.
    - Power and welding: `portable_welding_cart`, `power_box_01`, `portable_generator`, `flood_lights`.
    - Containers: `industrial_pastic_container` [sic], `wooden_military_crate`, `barrel_stove`.
    - Pipes: `modular_pipes`, `modular_pipes_plastic_01`, `modular_industrial_pipes_01`.
    - Hoist: `overhead_crane` (89,964; an indoor gantry, not a tower crane).
  - **Music-festival ground:** `flood_lights`, `portable_searchlight`, `caged_hanging_light`, `portable_generator`, `power_box_01`, `modular_electric_cables`, `boombox`, `Megaphone_01`, `modular_chainlink_fence`, `concrete_road_barrier`, `plastic_monobloc_chair_01`, `trashbag`, `metal_trash_can`, `plastic_crate_*`, `cardboard_box_01`.
  - **Football stadium:** `football`, `dirty_football`, `american_football`, `flood_lights`, `modular_street_seating`, `plastic_monobloc_chair_01` (stand seats), `modular_chainlink_fence`.
  - **Autobahn rest stop:** `wooden_picnic_table`, `outdoor_table_chair_set_01`, `metal_trash_can`, `street_lamp_01/02`, `concrete_road_barrier(_02)`, `covered_car`, `utility_box_01/02`, `water_manhole_cover`, `korean_fire_extinguisher_01`, `exterior_aircon_unit`, `rollershutter_door` (kiosk), `CoffeeCart_01`.
  - **Harbor:**
    - Pier and marine gear: `modular_wooden_pier` (84,780), `lifebuoy` (10,728), `life_jacket`, `ocean_buoy` (12,240), `lateral_sea_marker` (13,014).
    - Boats: `ship_pinnace` (183,837; rigged historical boat), `dutch_ship_large_01/02` and `dutch_ship_medium` (historical sailing ships; wrong era for a luxury yacht).
    - Cargo and props: `wooden_barrels_01`, `wooden_crate_01/02`, `fishermans_hat`.
    - Shore: `coast_rocks_01/02/03/05`, `coast_land_rocks_02/03/04`, `coastal_cliff_01/02/04` (1–2.9M tris, heavy), `sand_rocks_small_01`.
  - **Rocks for terrain dressing:** `boulder_01` (123,976), `rock_07` (27,830), `rock_09` (23,280), `stone_01` (71,916), `rock_moss_set_01/02` (~60k), `namaqualand_boulder_02..06`, `namaqualand_stones_01`.

### Inferences
- Poly Haven covers most "small and medium props" for every zone at photoreal quality. The big landmark items (stage, truss, stadium stands, goals, yacht, vans, trucks, cars, Autobahn signs, Dixi-style portable toilets, crowd) must come from Hugging Face CC-BY datasets (Q7) or be modelled in-house.
- `fire_hydrant` and `korean_public_payphone_01` look non-German. German Unterflurhydrant (underground hydrant) covers would be more authentic; `water_manhole_cover` can stand in.

### Gaps
- No Poly Haven model exists for: portable toilet, delivery van, trucks, modern cars, yacht/motorboat, stage, truss, speakers, flags/banners, football goal, stadium stand, Bauzaun (mobile fence panel), traffic cone, Leitbake (warning beacon), Autobahn signage, people/crowd. Searched by category and name in the full model list.

## Q3: Poly Haven trees, bushes and grass with triangle counts and download sizes

### Takeaway
Poly Haven trees are extremely heavy: 0.3–17.4M triangles and 22–958 MB as 1k glTF. They are unsuitable for mass instancing without decimation or impostors. The shrubs, ferns and grass patches are light (3k–280k tris, 0.8–7 MB) and very good for scatter. No typical German deciduous street tree (oak, beech, linden, maple) exists. The conifers (fir, pine) and `tree_small_02` fit Central Europe best.

### Cited Findings
- Triangle counts and 1k glTF package sizes come from the API `polycount` field and the `/files` endpoint (sum of gltf + bin + textures). Dimensions are in mm; many tree files contain several variants side by side. — [assets API](https://api.polyhaven.com/assets?t=models), [files API e.g. fir_tree_01](https://api.polyhaven.com/files/fir_tree_01)
  - Trees:

    | id | tris | 1k pkg | bin |
    |---|---:|---:|---:|
    | `pine_sapling_small` | 398,144 | 21.9 MB | 17.8 MB |
    | `fir_sapling` | 433,021 | 25.4 MB | 21.7 MB |
    | `fir_sapling_medium` | 2,308,249 | 78.1 MB | |
    | `pine_sapling_medium` | 9,784,670 | 267.8 MB | |
    | `fir_tree_01` | 7,853,731 | 487.4 MB | 478.5 MB |
    | `pine_tree_01` | 17,427,094 | 958.1 MB | |
    | `tree_small_02` | 4,652,585 | 101 MB | |
    | `jacaranda_tree` | 312,356 | 214.6 MB | |
    | `island_tree_01` | 3,729,692 | 66 MB | |
    | `island_tree_02` | 1,762,064 | 46 MB | |
    | `island_tree_03` | 4,760,490 | 85 MB | |
    | `searsia_lucida` | 841,648 | 19.8 MB | |
    | `searsia_burchellii` | 1,427,042 | 34.6 MB | |

  - Dead wood:

    | id | tris | 1k pkg |
    |---|---:|---:|
    | `dead_tree_trunk` | 101,802 | 4.8 MB |
    | `dead_tree_trunk_02` | 155,864 | 4.9 MB |
    | `tree_stump_01` | 41,046 | 3.9 MB |
    | `tree_stump_02` | 62,345 | 4.5 MB |
    | `dry_branches_medium_01` | 16,803 | 3.3 MB |

  - Bushes and undergrowth:

    | id | tris | 1k pkg |
    |---|---:|---:|
    | `shrub_sorrel_01` | 3,319 | 1.2 MB |
    | `fern_02` | 6,232 | 1.1 MB |
    | `shrub_03` | 16,955 | 1.6 MB |
    | `weed_plant_02` | 17,062 | 2.0 MB |
    | `nettle_plant` | 46,195 | 2.5 MB |
    | `shrub_04` | 47,813 | 1.9 MB |
    | `shrub_02` | 52,317 | 2.0 MB |
    | `dandelion_01` | 64,099 | 3.1 MB |
    | `periwinkle_plant` | 67,388 | 2.9 MB |
    | `shrub_01` | 282,224 | 6.9 MB |

  - Grass and ground cover:

    | id | API tris | 1k pkg | bin |
    |---|---:|---:|---:|
    | `grass_medium_01` | 1,606,633 | 3.1 MB | 1.0 MB |
    | `grass_medium_02` | 1,043,926 | 0.8 MB | 0.3 MB |
    | `grass_bermuda_01` | 223,596 | 1.5 MB | |
    | `celandine_01` | 1,746,764 | 1.5 MB | |
    | `moss_01` | 246,170 | 0.9 MB | |

### Inferences
- The grass and ground-cover API polycounts (e.g. 1.6M tris against a 1.0 MB bin) cannot match the glTF geometry. They probably count the scattered instances in the source .blend scene. The shipped glTF patch is small and good for MultiMesh/particle scatter.
- For a large world, use `shrub_02/03/04`, `fern_02`, `nettle_plant`, `dandelion_01` and `grass_medium_02` directly with Godot's auto-LOD and MultiMeshInstance3D or ProtonScatter/Spatial Gardener (Q6).
- For trees, decimate `fir_sapling`/`pine_sapling_small` (Blender Decimate, or Godot's generated LODs) and bake billboard/octahedral impostors for distance. Alternatively, generate lighter deciduous trees with the MIT ez-tree generator (Q6) using CC0 bark textures.

### Gaps
- Exact per-LOD or per-variant triangle counts inside each tree file were not measured (that requires downloading and parsing the .bin).
- No Poly Haven broadleaf species matching German villages (Linde, Eiche, Buche, Ahorn, Kastanie) were found.

## Q4: Best Poly Haven HDRIs for a sunny / partly cloudy German summer day

### Takeaway
For an open world with its own terrain, use a **pure-sky** HDRI (no ground in the image). The top pick is `kloofendal_48d_partly_cloudy_puresky`: the most-downloaded HDRI on Poly Haven, midday, partly cloudy, 21 EV with the sun captured. German-located alternatives are `kloppenheim_05_puresky` (high contrast) and `kloppenheim_03_puresky` (medium contrast). `kloppenheim_06_puresky` and `kloppenheim_02_puresky` cover evening and night for a day cycle.

### Cited Findings
- `kloofendal_48d_partly_cloudy_puresky`: categories pure skies, midday, partly cloudy, high contrast; 21 EV; 906,195 downloads (highest in the filtered set); max 16384×8192. HDR sizes: 1k 1.4 MB, 2k 5.5 MB, 4k 20.7 MB, 8k 74.8 MB. — [API hdris](https://api.polyhaven.com/assets?t=hdris), [files](https://api.polyhaven.com/files/kloofendal_48d_partly_cloudy_puresky)
- Kloppenheim pure skies:
  - `kloppenheim_05_puresky`: midday, partly cloudy, high contrast, 22 EV.
  - `kloppenheim_03_puresky`: midday, partly cloudy, medium contrast, 22 EV.
  - `kloppenheim_06_puresky`: sunrise-sunset, partly cloudy, low contrast, 12 EV; HDR 2k 4.4 MB, 4k 17.4 MB.
  - `kloppenheim_02_puresky`: night, clear.
  - All by Greg Zaal (with Jarod Guest), max 24576×12288. — [API hdris](https://api.polyhaven.com/assets?t=hdris), [files](https://api.polyhaven.com/files/kloppenheim_06_puresky)
- Other pure skies:
  - `sunflowers_puresky`: midday, partly cloudy, high contrast, 23 EV.
  - `farm_field_puresky`: midday, partly cloudy, low contrast, 12 EV; a softer, hazier day.
  - `kloofendal_38d_partly_cloudy_puresky`.
  - `autumn_field_puresky`: clear, 27 EV.
  - — [API hdris](https://api.polyhaven.com/assets?t=hdris)
- HDRIs with ground, for zone-specific reflections, look-dev or matching. All partly cloudy or clear day:
  - `german_town_street` (Alexander Scholten; urban, partly cloudy, 27 EV).
  - `rural_asphalt_road` (partly cloudy, midday, 23 EV): Autobahn/rest-stop feel.
  - `small_rural_road` (Andreas Mischok; midday partly cloudy, low contrast).
  - `oberer_kuhberg`, `spaichingen_hill` and `immenstadter_horn` (Andreas Mischok; partly cloudy).
  - `ulmer_muenster` (clear, urban square).
  - `construction_yard` (urban, partly cloudy).
  - `mall_parking_lot` (partly cloudy).
  - `orlando_stadium` (stadium, clear, midday).
  - `park_music_stage` (stage/amphitheatre, partly cloudy).
  - `simons_town_harbour` (marina, partly cloudy).
  - `docklands_02` (river/harbour city, clear).
  - `meadow_2` (meadow, partly cloudy/clear, 27 EV, 512,874 downloads).
  - — [API hdris](https://api.polyhaven.com/assets?t=hdris)

### Inferences
- "Kloppenheim" is a district of Frankfurt am Main, and Ulm, Spaichingen and Immenstadt are German places. So these HDRIs very likely show German sky, light and vegetation. This is inferred from the names; the API does not give GPS here.
- Godot 4.5 setup: a 4k `.hdr` in `PanoramaSkyMaterial` (or 8k for the visible sky), plus a DirectionalLight3D aligned to the HDRI sun with sky contribution tuned. For a dynamic time of day, use Sky3D (MIT, Q6) and keep an HDRI for reflections only.

### Gaps
- Sun direction and elevation per HDRI was not extracted (the `/info` endpoint was not queried for coordinates).

## Q5: Best Poly Haven PBR textures per surface type (all CC0)

### Takeaway
Poly Haven has 875 CC0 PBR textures. Every surface asked for is covered, including German-specific items: interlocking concrete pavers, Rasengitter (grass-concrete) pavers, cobblestone, clay roof tiles, plaster and muddy tyre tracks. Typical package is a 2k glTF texture set of ~9–17 MB (diffuse, nor_gl, arm, displacement).

### Cited Findings
- Example package sizes (gltf package incl. maps), maps available: Diffuse, nor_dx, nor_gl, arm (AO/rough/metal), AO, Displacement, Rough; `sparse_grass` adds Mask. — [files API](https://api.polyhaven.com/files/asphalt_02)

  | id | 1k | 2k | 4k |
  |---|---:|---:|---:|
  | `asphalt_02` | 4.9 MB | 12.6 MB | 39.9 MB |
  | `cobblestone_floor_04` | 4.1 MB | 9.3 MB | 27.1 MB |
  | `gravel_floor_02` | 6.3 MB | 17.2 MB | 57.0 MB |
  | `clay_roof_tiles_02` | 4.8 MB | 11.4 MB | 33.6 MB |
  | `brown_mud_leaves_01` | 6.0 MB | 16.3 MB | 50.8 MB |
  | `sparse_grass` | 5.7 MB | 15.8 MB | 51.8 MB |

- Texture ids by type, from the textures API category and name lists (ordered roughly by popularity). — [API textures](https://api.polyhaven.com/assets?t=textures), [categories](https://api.polyhaven.com/categories/textures)
  - **Meadow / grass ground:**
    - Grass: `sparse_grass`, `leafy_grass`, `grass_ground`, `grass_path_2`, `grass_path_3`, `withered_grass`, `aerial_grass_rock`.
    - Forest floor: `forrest_ground_01`, `forest_leaves_02/03/04`, `forest_floor`.
  - **Mud:**
    - Festival mud: `muddy_tracks` (tyre-rutted), `brown_mud`, `brown_mud_02`, `brown_mud_03`, `brown_mud_leaves_01`, `brown_mud_rocks_01`, `mud_forest`.
    - Dry dirt and soil: `dirt`, `dirt_floor`, `park_dirt`, `raked_dirt`, `farm_soil`.
    - Construction pit: `excavated_soil_wall`.
  - **Gravel:** `gravel_floor_02`, `gravel_floor`, `gravel_floor_04`, `gravel_stones`, `rocky_gravel`, `gravelly_sand`, `sandy_gravel`, `sandy_gravel_02`, `gravel_road`, `tarred_gravel`, `bicolour_gravel`, `leaf_scattered_gravel`.
  - **Asphalt:**
    - General asphalt: `asphalt_02`, `asphalt_01`, `asphalt_03`, `asphalt_04`, `asphalt_05`, `asphalt_06`, `asphalt_07`, `clean_asphalt`, `worn_asphalt`, `asphalt_floor`, `aerial_asphalt_01`.
    - Damaged roads: `road_damaged`, `road_damaged_2`, `road_damaged_clean`.
    - Race/track surfaces (possible Autobahn base): `asphalt_track`, `asphalt_pit_lane`.
    - Transition to old town: `cobblestone_embedded_asphalt`.
  - **Cobblestone:**
    - Cobblestone: `cobblestone_floor_04`, `cobblestone_floor_08`, `cobblestone_floor_001`, `cobblestone_floor_07`, `cobblestone_large_01`, `cobblestone_square`, `square_cobblestone`, `patterned_cobblestone`, `cobblestone_pavement`, `mossy_cobblestone`, `grassy_cobblestone`, `cobblestone_color`.
    - Sidewalk pavers: `patterned_concrete_pavers` (interlocking), `square_concrete_pavers`, `concrete_pavement`, `herringbone_pavement`, `hexagonal_concrete_paving`, `brick_pavement`.
    - Grass-concrete parking pavers: `grass_concrete_pavement`.
  - **Sand:**
    - Coast and beach: `coast_sand_01..05`, `damp_sand`, `aerial_beach_01`.
    - Loose sand: `sand_01`, `sand_02`, `sand_03`, `dense_sand`.
    - Park and playground sand: `park_sand`, `playground_sand`.
  - **Plaster:**
    - White and grey: `white_plaster_rough_01/02`, `white_stucco`, `white_stucco_02`, `grey_plaster`, `grey_plaster_02/03`.
    - Plastered walls: `plastered_wall_02..05`.
    - Coloured: `beige_wall_001/002`, `yellow_plaster`, `yellow_plaster_02`, `painted_plaster_wall`.
    - Weathered: `worn_plaster_wall`, `red_plaster_weathered`, `blue_plaster_weathered`.
    - Plaster over brick: `rough_plaster_brick`, `plaster_brick_01`.
  - **Brick:** `red_brick`, `red_brick_03`, `red_bricks_04`, `brick_wall_001/005/006`, `large_red_bricks`, `factory_brick`, `medieval_red_brick`, `church_bricks_02`.
  - **Roof:**
    - Clay and ceramic tiles: `clay_roof_tiles`, `clay_roof_tiles_02`, `clay_roof_tiles_03`, `roof_tiles`, `roof_tiles_14`, `ceramic_roof_01`, `red_slate_roof_tiles_01`.
    - Grey tiles and slate: `grey_roof_tiles`, `grey_roof_tiles_02`, `roof_slates_02/03`.
    - Sheds and industrial: `corrugated_iron`, `box_profile_metal_sheet`, `bitumen`.
  - **Concrete:**
    - Floors and walls: `concrete_floor_worn_001`, `concrete_wall_003/007/008`, `rough_concrete`, `brushed_concrete`, `painted_concrete`, `garage_floor`.
    - Construction site: `rebar_reinforced_concrete`, `preconcrete_wall_001`, `concrete_debris`, `gravel_concrete`.
  - **Wood:**
    - Planks and siding: `wood_planks`, `weathered_planks`, `weathered_plank_siding`, `wood_plank_wall`, `raw_plank_wall`, `old_planks_02`.
    - Decks (stage, pier): `wood_floor_deck`.
    - Hoarding and stage panels: `plywood`.
    - Festival paths: `wood_chips`, `wood_chip_path`.
  - **Metal:** `container_side` (shipping container), `corrugated_iron`, `rusty_metal_sheet`, `metal_plate`, `painted_metal_shutter`, `metal_grate_rusty`.

### Inferences
- In Godot 4.5, use `nor_gl` (OpenGL normal convention). The `arm` map can drive AO/roughness/metallic via StandardMaterial3D channel selection or ORMMaterial3D.
- For terrain splatting, Terrain3D (Q6) expects packed albedo+height and normal+roughness. Pack Diffuse+Displacement and nor_gl+Rough from Poly Haven in an offline script.

### Gaps
- The exact per-map URL scheme for textures was not hand-verified. Take it from the `/files/<id>` JSON rather than constructing it.

## Q6: GitHub repos with CC0/MIT assets or tools (reachable via git clone)

### Takeaway
Verified reachable and licensed. The Kenney CC0 mirrors (shorepine/kenney, zuujis-cc0) give complete CC0 kits, including a delivery van, trucks, cones, barriers, fences, flags, boats and even toilet stalls, but at **low-poly stylized** quality (D). The real value of GitHub here is MIT tooling: Terrain3D, ProtonScatter, Spatial Gardener, Sky3D and the ez-tree generator, plus a few CC0 ambientCG textures bundled inside them.

### Cited Findings
- **shorepine/kenney**: 53,098 files, 4,812 `.glb`.
  - LICENSE.txt is Kenney's text: "License: (Creative Commons Zero, CC0) … You can use this content for personal, educational, and commercial purposes."
  - 3D kits include car (51), city-commercial (42), city-industrial (26), city-roads (73), city-suburban (41), retro-urban (146), road (294), nature (329), survival (81), watercraft (47), factory (144), furniture (140), holiday (100), castle (77), minigolf (127), coaster (184), train (104) and more.
  - — [repo](https://github.com/shorepine/kenney)
- Kenney car kit (`3d/car/`): `delivery.glb`, `delivery-flat.glb`, `van.glb`, `truck.glb`, `truck-flat.glb`, `garbage-truck.glb`, `firetruck.glb`, `ambulance.glb`, `police.glb`, `taxi.glb`, `sedan.glb`, `suv.glb`, `suv-luxury.glb`, `hatchback-sports.glb`, `tractor.glb`, `tractor-shovel.glb`, `cone.glb`, plus wheels and debris. — [repo](https://github.com/shorepine/kenney)
- Kenney props:
  - Roads and traffic: `city-roads/construction-barrier.glb`, `construction-cone.glb`, `sign-highway*.glb`.
  - Fences: `city-suburban/fence*.glb`, `nature/fence_*.glb`, `graveyard/iron-fence*.glb`.
  - Tents: `nature/tent_detailedOpen.glb`, `survival/tent*.glb`.
  - Flags: `castle/flag*.glb`, `minigolf/flag-*.glb`, `pirate/flag*.glb`.
  - Toilets: `coaster/stall-toilets.glb`, `furniture/toilet.glb`.
  - Furniture: `furniture/speaker.glb`, `bench.glb`.
  - Urban details: `retro-urban/detail-barrier-*`, `detail-dumpster-*`, `pallet`.
  - Houses: `city-suburban/building-type-a..u`.
  - Watercraft: `boat-speed-a..j`, `boat-sail-a/b`, `ship-ocean-liner`, `cargo-container-a..c`, `buoy`.
  - — [repo](https://github.com/shorepine/kenney)
- **zuujis-cc0/opengameart-kenney-3d-art**: 28,449 files, 13,687 model files; LICENSE is CC0 1.0 legal code. — [repo](https://github.com/zuujis-cc0/opengameart-kenney-3d-art)
- **Touhid-HZ/shooter-asset-library**: 3,309 GLB.
  - LICENSE says the models "originate from CC0 public-domain packs by Kenney … and Quaternius"; site code is MIT.
  - ATTRIBUTION.md lists Kenney car (50), city-roads (72), city-suburban (40), watercraft (46), and Quaternius downtowncitymegakit (153), lowpoly-modular-street (25), lowpoly-cars (7), textured-lowpoly-trees (45), stylized-nature-megakit (68).
  - — [repo](https://github.com/Touhid-HZ/shooter-asset-library)
- **kayquer/kit-cidade-lowpoly**: 207 model files; LICENSE CC0 1.0; described as "Low Poly City Kit … houses, shops, tra[ffic]". — [repo](https://github.com/kayquer/kit-cidade-lowpoly)
- **KenneyNL/Starter-Kit-Racing** (15 model files) and **KenneyNL/Starter-Kit-City-Builder** (15): official Kenney Godot 4 starter kits; LICENSE is MIT ("Copyright (c) 2023/2025 Kenney"). — [Racing](https://github.com/KenneyNL/Starter-Kit-Racing), [City Builder](https://github.com/KenneyNL/Starter-Kit-City-Builder)
- **godotengine/godot-demo-projects**: MIT (LICENSE.md).
  - `3d/truck_town` contains `vehicles/meshes/meshes.glb` (tow truck, trailer truck, van per its screenshots and icons) and `town/model/town_model.gltf`.
  - Its `town/tree` model is separately licensed "CC-BY-4.0 … tree low-poly by Ricardo Sanchez … Commercial use is allowed".
  - — [repo](https://github.com/godotengine/godot-demo-projects)
- **godotengine/tps-demo**: "All assets … Distributed under the terms of the Creative Commons Attribution License version 3.0 (CC-BY 3.0)"; code MIT. Sci-fi theme. — [repo](https://github.com/godotengine/tps-demo)
- **TokisanGames/Terrain3D**: MIT; Godot terrain system.
  - Demo textures in `project/demo/assets/textures/` are ambientCG Ground037 (grass), Rock030 and Rock023 under CC0 ("All ambientCG assets are provided under the Creative Commons CC0 1.0 Universal License").
  - Demo models: RockA/B/C.glb.
  - — [repo](https://github.com/TokisanGames/Terrain3D)
- **HungryProton/scatter** (ProtonScatter, MIT), **dreadpon/godot_spatial_gardener** (MIT, "Copyright (c) 2022 Greg Woods"), **TokisanGames/Sky3D** (MIT; dynamic sky / time of day). — [scatter](https://github.com/HungryProton/scatter), [gardener](https://github.com/dreadpon/godot_spatial_gardener), [Sky3D](https://github.com/TokisanGames/Sky3D)
- **dgreenheck/ez-tree**: MIT ("Copyright (c) 2024 Daniel Greenheck"); procedural tree generator (three.js) with GLB export.
  - Ships CC0 ambientCG bark textures Bark001–Bark004 (1K) and small GLBs (`grass.glb`, `flower_*.glb`, `rock1-3.glb`) in `src/app/public/`.
  - — [repo](https://github.com/dgreenheck/ez-tree)
- **KhronosGroup/glTF-Sample-Assets**: 343 model files with a `LICENSES` folder (per-model mixed CC0/CC-BY). — [repo](https://github.com/KhronosGroup/glTF-Sample-Assets)
- **ToxSam/open-source-3D-assets** (CC0 registry of 991+ GLB, but the repo holds only JSON pointing to external storage) and **mintdotgg/free-3d-models** (CC0 LICENSE, but only 45 files and no models in the repo) are not directly useful offline. — [ToxSam](https://github.com/ToxSam/open-source-3D-assets), [mintdotgg](https://github.com/mintdotgg/free-3d-models)
- GitHub search for open-world demos found `redhoot-dev/Godot-Open-World-Demo` (235 stars) with **no license** reported, so it is not usable. — [search API](https://api.github.com/search/repositories?q=godot+open+world+demo)

### Inferences
- Kenney and Quaternius quality is stylized low-poly (D). Use them for blockout, AI-traffic far LODs, or gameplay-readable placeholders. They clash with a "hyperrealistic" target if used close to the camera.
- Mirror repos by unknown individuals (Touhid-HZ, kayquer, zuujis-cc0, shorepine) re-host CC0 work. CC0 makes redistribution legal, but provenance should be spot-checked against the original pack contents. shorepine includes Kenney's own license text, which is the most trustworthy of these.
- For realistic German deciduous trees, run ez-tree headless via Node (npm registry reachable) or in a browser, then export GLB. This generates many low-tri oak/maple/birch-like variants with CC0 bark and own leaf textures. The output is your own work.

### Gaps
- The exact contents and licenses of individual glTF-Sample-Assets models were not enumerated.
- The license of truck_town `vehicles/meshes.glb` was not separately confirmed (the repo is MIT overall; the tree and lamp have their own license.txt).
- GitHub search found no realistic (non-low-poly) CC0 car/van/truck repo.

## Q7: Hugging Face datasets usable for assets (reachable)

### Takeaway
Hugging Face is reachable and is the best source for the missing realistic pieces:
- **codepawl/objaverse-clean-glb**: 6,015 curated Sketchfab/Objaverse models, CC-BY 4.0 or CC0, with LODs and collision. It includes a delivery van, buses, cars, construction fences, barriers, scaffolding, stages, stalls and street props.
- **codepawl/simready-glb**: 2,595 NVIDIA SimReady realistic PBR props, CC-BY 4.0: pallets, crates, mop buckets, cleaning trolleys, wheelie bins, ladders, drums.
- **codepawl/kenney-glb** and **codepawl/quaternius-glb**: CC0.

CC-BY items need per-model attribution in the game credits.

### Cited Findings
- `codepawl/objaverse-clean-glb`:
  - Card: "The usable part of Objaverse: CC0 and CC BY models only, broken files and fan art removed, ranked by quality … rebuilt as web, game and engine ready GLB with LODs, a phone tier and collision hulls."
  - Also: "Each model keeps its own licence (CC BY 4.0 or CC0 1.0). CC BY requires credit … LICENSES.md and metadata.jsonl carry all three for every model."
  - 6,015 models; 2.51 GB web tier; folders `engine/`, `lods/`, `collision/`, `mobile/`, `objects/`, `objects_ktx2/`, `thumbs/`.
  - Not gated. My count of metadata.jsonl: 5,976 CC-BY-4.0 and 39 CC0-1.0.
  - The card's filter table removes NC/SA licences (90,448), fan art/brands (35,528) and the like.
  - — [dataset](https://huggingface.co/datasets/codepawl/objaverse-clean-glb)
- Relevant objaverse-clean ids found in metadata (id | author | tris | engine GLB size; all CC-BY-4.0). — [metadata.jsonl](https://huggingface.co/datasets/codepawl/objaverse-clean-glb/blob/main/metadata.jsonl)
  - **Vans, trucks, cars:**

    | id | author | tris | engine GLB |
    |---|---|---:|---:|
    | `french-delivery-van-a350a422` | Daniel Zhabotinsky | 6,963 | 5.2 MB |
    | `generic-town-bus-14fe03d7` | own.guest | 55,527 | 3.7 MB |
    | `british-compact-car-low-poly-model-f1e9c43c` | Daniel Zhabotinsky | 10,690 | |
    | `70s-italian-concept-car-669ba289` | | | |
    | `french-car-7e2b3ed8` | | 32,689 | |
    | `classic-muscle-car-641efc88` | | | |
    | `low-poly-car-set-9b8a5147` | | | |
    | `4-low-poly-toon-city-cars-cdce7c9c` | | | |
    | `medical-truck-ebce7cc9` | | | |
    | `truck-wip-33e92520` | | | |
    | `ural-truck-diorama-low-poly-0f5af026` | | | |
    | `forklift-low-poly-8ab650b3` | | | |
    | `tractor-278fc1e0` | | 24,759 | |

    `generic-town-bus-14fe03d7` and `french-delivery-van-a350a422` were download-tested OK.
  - **Construction:**

    | id | author | tris |
    |---|---|---:|
    | `safety-temporary-fence-46bbfceb` (Bauzaun-style) | François Espagne | |
    | `modular-chain-link-fence-set-bd85a800` | FrodoUndead | |
    | `chainlink-fences-mid-poly-b79e24ca` | | |
    | `a-set-of-concrete-and-steel-fences-for-f-b399dd21` | | |
    | `roadworks-barrier-074f4faa` | | |
    | `road-barrier-f0dfd802` | | |
    | `lowpoly-concrete-barrier-e0fb4ba5` | | |
    | `construction-signs-set-96b3785b` | Caboose3d | |
    | `warning-signs-set-2e8ef8f8` | Caboose3d | |
    | `caution-signs-set-1-f6442574` | Caboose3d | |
    | `regulation-signs-set-d195a258` | Caboose3d | |
    | `scaffolding-56c63eb1` | | 13,208 |
    | `scaffold-stairs-steel-construction-d2230c56` | | 79,372 |
    | `simple-industry-crane-1-5d20917b` | | |
    | `warehouse-building-08a4f422` | | |

  - **Festival:**
    - Stage and sound: `neon-stage-6037d879` (42,834), `concerto-c8f9ff8f` (105,492), `stage-light-d3e138ec`, `loudspeaker-e1a17006`.
    - Stalls and carts: `street-stall-41e6a988` (74,454), `ice-cream-cart-4db2e349`, `hot-dog-stylized-435326b2`.
    - Umbrellas: `white-outdoor-umbrella-d6c9705a`, `umbrella-ae0abff9`.
    - Bins: `public-bin-free-f4440ba1`, `trash-can-aca52679` (98,713), `old-dumpster-low-poly-f77c43a4`, `trash-bag-v2-free-9ef36ddf`.
    - Toilet: `toilet-24d1b493`.
    - Vending: `retro-vending-machine-2390b669`.
  - **Village / street:**
    - Buildings: `european-buildings-asset-pack-1-b35bb99d` (EddyNL, 19,129), `european-buildings-asset-pack-2-43bcba64`, `nivelles-house-9-belgium-9a6bbcb6`, `tramain-house-1-france-ba987b3d`, `medieval-house-17b38f3c`.
    - Street furniture: `street-lamp-6881aa1e`, `fire-hydrant-7f9164e6`, `phone-booth-*`, `road-traffic-sign-13eeb2da`, `modern-bench-1-caa4515e`.
    - Fences: `wooden-fence-pack-d1a3b375`, `wood-fence-*`.
  - **Rest stop:** `gas-station-signs-16ad6085`, `kyoto-cityscene-bus-stop-5eb07fc3`.
  - **Harbor:** `sailboat-76d0b1e2`, `wooden-boat-55118b23`, `lighthouse-a3e27122`.
  - **Vegetation:** `maple-tree-4b27adcf` (12,533), `oak-trees-d841c3bc` (14,475; 11.8 MB), `little-chestnut-38a428cf`, `tree-1d26dcc1`, `grass-patches-6952780b`, `realtime-grass-07d38555`, `weeds-and-grass-7e2b98aa`.
- `codepawl/simready-glb`:
  - Card: "Web-ready glTF binary (.glb) copies of the 3D models in nvidia/simready-assets … Models by NVIDIA SimReady, licensed CC BY 4.0 … credit NVIDIA as the original author and link the source dataset."
  - 2,595 assets; 3.2 GB; largest texture 1024 px.
  - The upstream `nvidia/simready-assets` is tagged `license:cc-by-4.0` and is not gated.
  - — [dataset](https://huggingface.co/datasets/codepawl/simready-glb), [upstream](https://huggingface.co/datasets/nvidia/simready-assets)
- SimReady relevant assets. — [metadata.jsonl](https://huggingface.co/datasets/codepawl/simready-glb/blob/main/metadata.jsonl)
  - Cleaning:
    - Buckets and carts: `bucket_mop_a01`, `bucket_mop_yellow_b01`, `trolley_cleaning_a01/b01`, `cleaning_caddy_a01`.
    - Tools: `cleaning_brush_a01`, `cleaning_squeegee_a01`, `cleaning_sponge_*`.
    - Dispensers and soap: `cleaning_soapDispenser_a01..e01`, `cleaning_barSoap_*`.
    - Signs: `sign_wetFloor_a01/a02/b02`, `sign_warning_a04`.
  - Bins: `trashCan_wheeled_black_a01`, `trashCan_wheeled_green_a01`, `container_recycle_blue_wheeled_a01/a02`.
  - Logistics: pallets (64, e.g. `pallet_a01`), crates (29, incl. `crate_plywood_*`), drums (14, e.g. `drum_steel_a01`, `drum_plastic_blue_a01`), pails (10).
  - Ladders: 13, e.g. `ladder_step_aluminium_*`, `ladder_extention_fiberglass_a03`.
  - Lighting and equipment: `lighting_taskLight_tripodFlood_a01` (construction floodlight), `equipment_alarm_siren_a01`, `equipment_hoseReel_pressureWasher_c01/d01` (pressure-washer hose reel for cleaning).
  - Safety: `safety_firstAidKit_*`.
  - Sizes: per-asset `size_mb` is ~0.3–0.8 MB in `glb/`, and the `engine/` tier can be larger (the mop bucket engine GLB was 14.3 MB).
- `codepawl/kenney-glb`: CC0, "4451 3D models from Kenney 3D kits … 38.1 MB (web tier)"; `engine/` tier 122.2 MB "no meshopt, no quantization". `codepawl/quaternius-glb`: CC0, 797 models, `engine/` 94.5 MB. Both engine tiers use `KHR_materials_unlit`. — [kenney-glb](https://huggingface.co/datasets/codepawl/kenney-glb), [quaternius-glb](https://huggingface.co/datasets/codepawl/quaternius-glb)
- Other permissive HF datasets seen in search, not inspected in depth:

  | dataset | licence | contents |
  |---|---|---|
  | `codepawl/smithsonian-3d-glb` | cc0-1.0 | museum scans |
  | `codepawl/scanned-objects-glb` | cc-by-4.0 | Google Scanned Objects |
  | `codepawl/abo-glb` | cc-by-4.0 | 7,953 Amazon Berkeley Objects, realistic furniture |
  | `codepawl/google-poly-glb` | cc-by-3.0 | |
  | `codepawl/rocketbox-avatars-glb` | mit | Microsoft Rocketbox avatars; a possible crowd source |
  | `leodriesch/open-hdri-1k` | cc0-1.0 | HDRIs |
  | `allenai/objaverse` | odc-by overall | 800K+ objects, per-object licences incl. NC/SA |

  — [HF API search](https://huggingface.co/api/datasets?search=glb&limit=12&sort=downloads)

### Inferences
- The codepawl `engine/` tier (no meshopt) is the safest for the Godot 4.5 glTF importer; the web tier needs `EXT_meshopt_compression`. Replace `KHR_materials_unlit` materials with lit StandardMaterial3D on import (Kenney and Quaternius), or the props will look flat under the sun.
- The objaverse-clean models are mixed in realism (C): many are low-poly or stylized. Review each candidate with the dataset's `thumbs/<id>.webp` (or the HF viewer Space) before committing. The French delivery van and EddyNL European buildings are the most promising for the van and village.
- Microsoft Rocketbox avatars (MIT, rigged, realistic-ish humans) are a plausible crowd source. Licence and content were not verified beyond the search tag.
- Avoid brand-bearing items despite their CC-BY licence: `police-car-*` (LAPD), `pemex-gas-station-*`, `camp-nou-stadium-*`, `isuzu-erga-mio-bus-*`. They create trademark risk on Steam.

### Gaps
- Visual realism of the objaverse-clean picks was not inspected (no image viewing done).
- I did not check whether the "French delivery van" has a logo. It needs a manual look; retexture to neutral white if needed.
- No yacht or motor yacht was found in objaverse-clean (searched "yacht", "motorboat", "speedboat", "catamaran"). The full `allenai/objaverse` (800K, per-object licences) is reachable and likely has CC-BY yachts, but filtering its annotations was not done here.
- No football goal, stadium stand, stage truss or portable toilet (Dixi) was found in the curated sets. The Kenney `coaster/stall-toilets.glb` is stylized only.

## Q8: Coverage summary per zone, and what must be built in-house

### Takeaway
Realistic coverage is good for ground, sky, vegetation (bushes, grass, conifers) and small props from Poly Haven, and for cleaning/logistics props from SimReady. It is partial (CC-BY, mixed quality) for vans, cars, buses, fences, barriers, scaffolding, stalls and stage from objaverse-clean. It is missing at realistic quality for the portable toilet itself, yacht, football goals and stands, stage trusses, flags, Autobahn signage, the Rastplatz building and the crowd. Those need in-house modelling (simple geometry plus Poly Haven PBR textures) or Kenney placeholders.

### Cited Findings
- Poly Haven has no vehicle except `covered_car` and no yacht or stage (full model list). — [API models](https://api.polyhaven.com/assets?t=models)
- Kenney CC0 covers van, delivery, truck, cones, barriers, flags, toilet stalls and speedboats at low-poly level. — [shorepine/kenney](https://github.com/shorepine/kenney)
- objaverse-clean has no yacht or goal per my keyword search of metadata.jsonl. — [objaverse-clean-glb](https://huggingface.co/datasets/codepawl/objaverse-clean-glb)

### Inferences
- Simple hard-surface items can be modelled quickly in Blender and textured with Poly Haven CC0 PBR maps to look realistic: portable toilet (plastic box), stage trusses (aluminium tubes, `metal_plate`), goals, stand steps (`concrete_*`), Bauzaun panels (`modular_chainlink_fence` texture logic), flags (cloth shader), Autobahn signs (blue sign plus own font). This avoids licence risk and fits the core gameplay object.
- Suggested attribution workflow: keep a `CREDITS.md` generated from codepawl `metadata.jsonl` / `LICENSES.md` for every CC-BY model used (author, source_url, license_url, "modified").

### Gaps
- No reachable source was found for realistic CC0/CC-BY people or crowd models beyond the unverified Rocketbox (MIT) dataset.
- Realistic CC0 trucks or Sattelzug (articulated lorries) for the Rastplatz were not found. Only low-poly Kenney trucks and the low-poly `ural-truck`/`truck-wip` from objaverse-clean.
