# Free, commercially usable realistic 3D props and textures for a German village festival with portable toilets

Research date: 2026-12-09. Method: Poly Haven's public API was queried directly from the cloud container (it works without login). Sketchfab, ambientCG, Fab, Free3D and CGTrader could only be researched by web search, because this container cannot reach those hosts (details under Key Question 1 and 3). Search-snippet facts about Sketchfab models were not checked against the model pages. Verify the license field on each page before shipping.

## 1. Sketchfab: downloadable portable toilet models (porta potty / Dixi / Toi Toi / chemical toilet), their realism and license, and whether a script can download them

### Takeaway
A few free Sketchfab portable toilet models exist. None of them is confirmed to be both CC0 and realistic. The most realistic candidate is "Portable Toilet Cabin" by Seven.Four (CC-BY, about 33.5k triangles). A script cannot download from Sketchfab without an authenticated OAuth user. This cloud container blocks api.sketchfab.com and sketchfab.com outright, so Sketchfab assets have to be fetched by hand (or the hosts have to be allowed) and committed to the repo.

### Cited Findings
- **Portable Toilet Cabin** by Seven.Four. License: CC Attribution. About 33.5k triangles. Published Apr 10, 2025. It is the highest-detail free candidate found. URL: https://sketchfab.com/3d-models/portable-toilet-cabin-8305dc522ab8405286f3ec63ccec5dda (from the search-result summary; whether it has an interior or an opening door was not verified). Source: [Sketchfab](https://sketchfab.com/3d-models/portable-toilet-cabin-8305dc522ab8405286f3ec63ccec5dda)
- **Portable Toilet [LowPoly]** by Mareon (@mareoncz). License: CC Attribution. 323 triangles, described as "simple and optimized". Too simple for a realistic look. Source: [Sketchfab](https://sketchfab.com/3d-models/portable-toilet-lowpoly-8f385f6ed836496d96da7c506772be04)
- **Porta Potty (Low Poly Style)** by Tiko (@tikoavp). The licenses conflict: the author's note says CC0, but the page's license field reportedly says CC Attribution-ShareAlike. It is the most-downloaded result (about 1,350 downloads) and stylized, not realistic. CC-BY-SA would require derivatives to carry the same license, so it is risky for a commercial game. Source: [Sketchfab](https://sketchfab.com/3d-models/porta-potty-low-poly-style-d105f73bacae47d1b3b23a00fe8f4629)
- **Porta-potty** by save_screen. Textured, about 1.7k triangles, a student work for "DIG4780C - Summer 2021". The license was not shown in the results. Source: [Sketchfab](https://sketchfab.com/3d-models/porta-potty-eb7025cc094746c4a44fec4cdcb1f55b)
- **Porta Potty** by Hasibul Alam. Described as a "realistic model for 3d rendering scene and game", compatible with Unity and UE4. The page title is "3D model", not "Download Free 3D model", so it is probably not a free download. Source: [Sketchfab](https://sketchfab.com/3d-models/porta-potty-d0ab9b1dde914037beaf06847bbfe8aa)
- Tag pages with more candidates: [portable-toilet](https://sketchfab.com/tags/portable-toilet), [portapotty](https://sketchfab.com/tags/portapotty)
- CGTrader also lists a "Low Poly and PBR Porta Potty commonly seen at construction sites and large outdoor events". The price and license were not shown. Source: [CGTrader](https://www.cgtrader.com/3d-models/exterior/other/porta-potty)
- **Sketchfab download access:** the Download API requires users to be authenticated with a Sketchfab account (OAuth 2.0). Applications that want to download without end-user authentication must contact Sketchfab. Source: [Sketchfab Download API guidelines](https://sketchfab.com/developers/download-api/guidelines)
- The API download endpoint `https://api.sketchfab.com/v3/models/{UID}/download` takes a bearer token and returns temporary links to glTF (and USDZ when available). Source formats such as FBX and OBJ are not offered through the API. Source: [Sketchfab: Downloading models](https://sketchfab.com/developers/download-api/downloading-models)
- Apps that use the Download API must mention that models are provided by Sketchfab, and must display the CC license for CC-licensed models. Source: [Sketchfab API Agreement](https://sketchfab.com/developers/terms)
- Sketchfab's CC0 option is "CC0 - Public Domain: No Rights Reserved". All other CC licenses require credit to the creator. Source: [Sketchfab help: API overview](https://help.sketchfab.com/en/articles/16152031-api-overview)
- Some community tools use a personal API token instead of OAuth. Sources conflict on whether that is officially supported. Source: [laurirasanen/sketchfab_dl](https://www.github.com/laurirasanen/sketchfab_dl)
- **Observed in this session (first-hand):** from this cloud container, `api.sketchfab.com:443` was rejected by the agent proxy with HTTP 403 ("this session's network settings don't allow this host"). WebFetch could not resolve `sketchfab.com` either. The same happened for `ambientcg.com`. `api.polyhaven.com` and `dl.polyhaven.org` worked (HTTP 200).

### Inferences
- No free, realistic, CC0 Dixi/Toi Toi model with a confirmed interior and opening door turned up. Plan to build the hero asset in-house (in Blender: shell, door on a hinge, urinal, seat and tank, vent pipe, "frei/besetzt" lock indicator). Dress it with CC0 Poly Haven/ambientCG plastic and dirt materials plus the Poly Haven plunger and cleaner bottles. The Seven.Four CC-BY model is the best reference or fallback if attribution is acceptable.
- Sketchfab assets cannot be fetched at build time from this container. They have to be downloaded by hand with a logged-in account, checked, and committed with an attribution file.

### Gaps
- Not verified: the exact license field, triangle count, presence of an interior or separate door mesh, and texture resolution of each Sketchfab model, because sketchfab.com is unreachable from this session. The searches for "dixi", "toi toi" and "chemical toilet" returned no Sketchfab models beyond those listed above. That may reflect the search tool's limits, not Sketchfab's catalog.
- No free toilet paper roll model was found on any source.

## 2. Poly Haven: what exists for this scene (verified via API, CC0, scriptable)

### Takeaway
Poly Haven is the best scriptable CC0 source. The library held 522 models and 875 textures on 2026-12-09. Direct per-file URLs on dl.polyhaven.org need no login or token, in glTF, FBX, .blend and USD, at 1k–8k. It covers the wet floor sign, generator, trash can, cables, cleaning products, plunger, buckets, crates, jerrycans, picnic table, street lamps, trees, grass, and many mud, grass, cobblestone and asphalt ground scans. It has no portable toilet, beer tent, beer table set, keg, traffic cone, pallet, string lights, bunting, stage, wheelie bin, pressure washer or vehicles (other than a covered car).

### Cited Findings
- The Poly Haven API returned 522 models (`/assets?type=models`) and 875 textures (`/assets?type=textures`) on 2026-12-09. Source: [Poly Haven API](https://api.polyhaven.com/assets?type=models)
- Per-asset file listing: for `WetFloorSign_01`, `/files` returns `blend`, `gltf`, `fbx`, `usd` and texture maps (Diffuse, nor_gl, nor_dx, Rough, Metal, arm). An example direct URL is `https://dl.polyhaven.org/file/ph-assets/Models/gltf/1k/WetFloorSign_01/WetFloorSign_01_1k.gltf`, which returned HTTP 200 with no auth. Source: [Poly Haven API files](https://api.polyhaven.com/files/WetFloorSign_01)
- All Poly Haven assets are CC0 (public domain, commercial use, no attribution required). Source: [Poly Haven license](https://polyhaven.com/license) (license page not re-fetched this session; this is the site's long-standing stated policy)
- The asset page URL pattern is `https://polyhaven.com/a/<id>`.

**Relevant Poly Haven models (id: polycount, from API):**
- Wet floor sign: `WetFloorSign_01`, 228 polys. Source: [Poly Haven](https://polyhaven.com/a/WetFloorSign_01)
- Generator: `portable_generator`, 26,419 polys. The API describes it as a "rugged yellow portable generator … tubular steel frame, crisp gauges, outlets … worn grime", max resolution 8K, author James Ray Cock. Source: [Poly Haven API info](https://api.polyhaven.com/info/portable_generator)
- Cable: `modular_electric_cables`, 42,078. Also `modular_electricity_poles`, 200,610. Source: [Poly Haven](https://polyhaven.com/a/modular_electric_cables)
- Trash: `metal_trash_can`, 13,960. `trashbag`, 4,482. Source: [Poly Haven](https://polyhaven.com/a/metal_trash_can)
- Toilet interior and cleaning props:
  - `plunger`, 3,278
  - `drain_cleaner`, 4,338
  - `bleach_bottle`, 4,052
  - `all_purpose_cleaner`, 4,624
  - `multi_cleaner_5_litre`, 4,332
  - `multi_cleaner_bottle`, 6,792
  - `plastic_broom`, 18,736
  - `wooden_broom`, 14,258
  - `wooden_bucket_01`, 5,116 and `wooden_bucket_02`, 7,252 (wooden only, no plastic mop bucket)
  - `garden_hose_wall_mounted_01`, 11,684
  - `garden_sprinkler_01`, 8,192
  
  Source: [Poly Haven](https://polyhaven.com/a/plunger)
- Containers and logistics:
  - `plastic_crate_01`, 18,320; `plastic_crate_02`, 5,840; `plastic_crate_03`, 21,740 (stand-ins for drink crates)
  - `Barrel_01`, 2,682; `Barrel_02`, 2,688; `barrel_03`, 1,473
  - `plastic_jerrycan`, 7,348; `metal_jerrycan`, 20,022
  - `industrial_pastic_container`, 7,118
  - `cardboard_box_01`, 16,952
  - `hand_truck`, 13,220
  - `tool_cart`, 29,394
  
  Source: [Poly Haven](https://polyhaven.com/a/plastic_crate_01)
- Barriers: `modular_chainlink_fence`, 89,232 (chain-link, not a German Bauzaun mesh panel). `concrete_road_barrier`, 80,776 and `concrete_road_barrier_02`, 42,578 (Jersey barriers). Source: [Poly Haven](https://polyhaven.com/a/modular_chainlink_fence)
- Seating: `wooden_picnic_table`, 10,210. `outdoor_table_chair_set_01`, 9,828. `painted_wooden_bench`, 630. `folding_wooden_stool`, 6,324. `modular_street_seating`, 25,156. Source: [Poly Haven](https://polyhaven.com/a/wooden_picnic_table)
- Street and village: `street_lamp_01`, 30,610; `street_lamp_02`, 20,338; `fire_hydrant`, 86,316; `water_manhole_cover`, 6,301; `covered_car`, 12,592 (car under a tarp); `old_tyre`, 2,880. Source: [Poly Haven](https://polyhaven.com/a/covered_car)
- Festival and food-stall dressing: `standing_chalkboard_01`, 2,372 (menu board); `Megaphone_01`, 15,814; `spray_paint_bottles`, 5,040 (graffiti story prop). Source: [Poly Haven](https://polyhaven.com/a/standing_chalkboard_01)
- Trees and vegetation (very heavy, need decimation or LODs for a game):
  - `tree_small_02`, 4,652,585
  - `jacaranda_tree`, 312,356
  - `fir_tree_01`, 7,853,731
  - `pine_tree_01`, 17,427,094
  - `fir_sapling`, 433,021
  - `tree_stump_01`, 41,046
  - `grass_medium_01`, 1,606,633
  - `grass_medium_02`, 1,043,926
  - `grass_bermuda_01`, 223,596
  
  Source: [Poly Haven](https://polyhaven.com/a/fir_tree_01)

**Relevant Poly Haven textures (CC0, scans):**
- Mud and festival ground: `brown_mud`, `brown_mud_02`, `brown_mud_03`, `brown_mud_dry`, `brown_mud_leaves_01`, `brown_mud_rocks_01`, `muddy_tracks`, `mud_forest`, `aerial_mud_1`, `raked_dirt`, `park_dirt`, `dirt`, `dirt_floor`, `stony_dirt_path`. Source: [Poly Haven textures](https://polyhaven.com/textures)
- Grass ground: `grass_path_2`, `grass_path_3`, `grass_ground`, `sparse_grass`, `leafy_grass`, `withered_grass`, `aerial_grass_rock`, `grassy_cobblestone`, `grass_concrete_pavement`.
- Village paving: many `cobblestone_*` and `cobblestone_floor_01…13`, `patterned_paving(_02)`, `rectangular_paving`, `square_brick_paving`, `asphalt_01…07`, `worn_asphalt`, `gravel_*`.
- Rust and metal (Bauzaun, generator, keg wear): `rusty_metal(_02…_05)`, `rust_coarse_01`, `rusty_painted_metal`, `green_metal_rust`, `metal_grate_rusty`, `rusty_metal_grid`.
- Dirty interior surfaces: `dirty_concrete`, `dirty_tiles`, `dirty_carpet`.
- Fabric: only `fabric_pattern_05`, `fabric_pattern_07`, denim and leather. No tent PVC or tarpaulin scan was found.

### Inferences
- Poly Haven can supply about 40% of the prop list, CC0 and without attribution. It also fits the script-fetch workflow, because the API plus dl.polyhaven.org is open from this container.
- The trees and grass models are photogrammetry-scale (millions of polys) and must be decimated or turned into impostors for a real-time game.
- The plunger, cleaner bottles, broom, garden hose and wet floor sign directly cover the "cleaning crew" gameplay props.

### Gaps
- Keyword searches of the full Poly Haven model list for toilet (other than plunger and drain cleaner), keg, beer, tent, cone, pallet, wheelie bin, string or fairy lights, bunting, stage, stall, van or truck, cup and washing station returned no matching models.

## 3. ambientCG: CC0 decals and textures (dirt, mud, stains, rust, plastic, tent fabric)

### Takeaway
All ambientCG assets are CC0, including for commercial use, and the site has a dedicated "Decal" asset type. This container cannot reach ambientcg.com (proxy 403), so the specific decal names and the API listing could not be verified this session. In October 2025 ambientCG repackaged nearly all assets, which changed file structures and some file names, so old scripted download URLs may break.

### Cited Findings
- "Assets from ambientCG are available under the Creative Commons CC0 Public Domain License and may be used for commercial purposes, even if that means redistributing them as files." Source: [ambientCG](https://ambientcg.com)
- ambientCG defines a "Decal" asset type, described as a decal that can be applied on top of other materials, filterable on the /list page. Source: [ambientCG docs: asset types](https://docs.ambientcg.com/asset-types/)
- In the October 2025 repackaging, nearly all assets were updated with new files. This changed the structure and sometimes the file names. Source: [ambientCG docs update 2025-10-18](https://docs.ambientcg.com/updates/2025/10/18/repackaging-of-nearly-all-assets-on-ambientcg/)
- A third-party index describes the library as about 2,900 free CC0 assets, including decals. Source: [firecrawl index](https://www.firecrawl.dev/alexandria/agents/providers/ambientcg-com)
- **Observed (first-hand):** `ambientcg.com:443` was rejected by the agent proxy (HTTP 403) from this container, so `https://ambientcg.com/api/v2/full_json` could not be queried.
- Alternative decal sources (not CC0-verified):
  - TextureCan offers a "Leaky Dirt Decal" (Decals 0008) and an "Asphalt Puddle Map" (Decals 0006), described as free for commercial use, which is not stated as CC0. Sources: [TextureCan Decals 0008](https://www.texturecan.com/details/516/), [TextureCan Decals 0006](https://www.texturecan.com/details/427/)
  - OpenGameArt has an "environment decals" pack listed as CC0, but it is mostly signs. Source: [OpenGameArt](https://opengameart.org/content/environment-decals?page=3)

### Inferences
- To fetch ambientCG assets by script, either allow `ambientcg.com` in the session's network settings, or download once by hand and commit. Then query `https://ambientcg.com/api/v2/full_json?type=Decal` (and categories such as Plastic, Fabric, Rust, Ground, Leaking) and pin the exact asset IDs, because file names changed in 2025.
- Until ambientCG is reachable, Poly Haven's mud, grass and rust scans cover the ground and metal needs. Hand-painted or procedural decals (footprints, urine and puddle stains, graffiti tags) are the pragmatic path for toilet-specific grime.

### Gaps
- Not verified this session: whether ambientCG has specific decals (footprints, leaking or stain, graffiti, puddle) and tent PVC or tarpaulin fabric, or plastic materials and their IDs. The host was blocked and searches did not surface individual ambientCG decal pages.

## 4. Other sources and their licenses: Kenney, Quaternius, Poly Pizza, OpenGameArt, BlenderKit, Fab/Megascans, Free3D, CGTrader, Smithsonian

### Takeaway
Kenney and Quaternius are CC0 but stylized low-poly, so they do not fit a "realistic" look. Poly Pizza licenses vary per model (mostly CC-BY). BlenderKit's free assets allow commercial use, but downloads need the Blender add-on and an account. Fab's Standard License, which now covers Megascans (all free again since 12 Nov 2026), allows use in any engine, including commercial games, but downloads require an Epic/Fab login. CGTrader "Royalty Free" free models allow commercial use when built into a product, with no resale. Free3D's free-model terms vary per model.

### Cited Findings
- **Kenney:** all game assets on the asset pages are public domain (CC0), usable in commercial projects. Source: [kenney.nl/support](https://kenney.nl/support)
- **Quaternius:** CC0, commercial OK, no credit required. Resale of the raw assets as assets is not allowed (per secondary guides). Source: [Cinevva license guide](https://app.cinevva.com/guides/game-asset-licenses)
- **Poly Pizza:** the license varies per model, mostly CC-BY with a CC0 subset. Check each model. Source: [Cinevva free 3D model sites 2026](https://app.cinevva.com/guides/free-3d-model-sites)
- **BlenderKit:** "only has 2 available licenses" (Royalty Free and CC0), and "everything you download is available for commercial use". Source: [BlenderKit docs: Licenses](https://www.blenderkit.com/docs/licenses/)
- **Fab Standard License:** Epic says it lets you use the assets, including Megascans, in any game engine or tool. Free and paid Standard-licensed content share the same terms. Fab also lists CC-BY free assets. Sources: [Fab docs: licenses and pricing](https://dev.epicgames.com/documentation/en-us/fab/licenses-and-pricing-in-fab), [Megascans update, March 2025 (Epic forum)](https://forums.unrealengine.com/t/megascans-update-march-2025/2419561), [Fab EULA](https://www.fab.com/cla)
- **Megascans free again:** in November 2026 Epic made the remaining Megascans listings free from 12 Nov 2026, coverage describes it as "for good", and listings now show "Allows usage with AI: Yes". Assets claimed under the old UE-only Epic Content License should be re-acquired on Fab to get the Standard license. Sources: [CG Channel, Nov 2026](https://cgchannel.com/2026/11/epic-has-made-megascans-free-again-for-good-this-time), [Digital Production, 13 Nov 2026](https://digitalproduction.com/2026/11/13/quixel-megascans-free-again), [Question about Megascans license after Fab launch (Epic forum)](https://forums.unrealengine.com/t/question-about-megascans-license-after-fab-launch/2026269)
- **CGTrader:** free models under the Royalty Free license may be used commercially when incorporated into a product. No reselling. Some free models carry Editorial licenses (for example, ones that include brand logos), which are not usable in a game. Sources: [CGTrader help: Can I commercially use a free model?](https://help.cgtrader.com/hc/en-us/articles/360015122437-Can-I-commercially-use-a-free-model), [CGTrader forum](https://www.cgtrader.com/forum/selling-buying-3d-models/regarding-royalty-free-licenses)
- **Free3D:** the royalty-free license page covers "Stock Media Products". The terms for free models have to be checked per model page. Source: [Free3D royalty-free license](https://free3d.com/royalty-free-license)
- **Free3D beer garden furniture:** "Beer garden furniture" (Free3D id 4266) is a paid model ($7), not free. Source: [Free3D](https://free3d.com/3d-model/beer-garden-furniture-4266.html)

### Inferences
- Megascans on Fab is the richest source of realistic photoscans of ground, rocks, vegetation, decals and some props, and is legal for a commercial Steam game under the Fab Standard License in any engine. Megascans assets are not CC0 and cannot be redistributed as raw files. Downloads require a Fab login, so they cannot be pulled anonymously by script and have to be fetched by hand and committed (keep the files out of any public repo). This repo is public (github.io), so commit only engine-processed or derived assets, not raw Fab source files.
- BlenderKit needs an account and the Blender add-on, so it does not suit anonymous script fetching either.

### Gaps
- Not checked this session: the Smithsonian 3D (mostly CC0 museum objects, unlikely to include festival props), Kenney and Quaternius pack contents for specific items (cones, pallets, vans), and the exact BlenderKit royalty-free license text (for example, redistribution limits).
- Not checked: whether Fab Standard requires the "Professional" tier above a revenue threshold. One forum reply says the license has Personal and Professional tiers. Source: [Epic forum](https://forums.unrealengine.com/t/all-free-assets-including-ue-ones-are-now-standard-license-on-fab-meaning-no-commercial-use/2080626/2)

## 5. Vacuum truck (Saugwagen), service van, pickup, and the remaining German-specific props (Bierzelt, Bierzeltgarnitur, Bauzaun, keg, lights, bunting, stage, stalls, cups, wheelie bin, pallet, cone, hand-wash station, pressure washer)

### Takeaway
No free, permissively licensed vacuum or sewage truck was confirmed. Realistic vacuum trucks found are paid ($33–$189+), and one Free3D "Generic Vacuum Truck" has an unverified license. Free CC-BY truck models exist on Sketchfab, but they are not vacuum trucks. No free beer tent, Bierzeltgarnitur or Bauzaun-with-concrete-feet model of game quality was confirmed. The best lead is a Sketchfab "Construction Fence" (about 3.2k triangles, license unverified).

### Cited Findings
- **Free3D "Generic Vacuum Truck" (id 6171):** listed as "royalty-free"; the exact license terms are not verified. Source: [Free3D](https://free3d.com/3d-model/generic-vacuum-truck-6171.html)
- **Paid vacuum trucks:**
  - TurboSquid: White Vacuum Truck Peterbilt 537 Rigged, $189, editorial use only. Source: [TurboSquid](https://www.turbosquid.com/3d-models/white-vacuum-truck-peterbilt-537-rigged-3d-model-2063776)
  - TurboSquid: Vacuum truck, about $33. Source: [TurboSquid](https://www.turbosquid.com/3d-models/3d-model-vacuum-truck-2434012)
  - RenderHub: Vacuum Truck 8x4, $179. Source: [RenderHub](https://www.renderhub.com/jenek/vacuum-truck-8x4)
  - CGTrader: Industrial Vacuum Truck Volvo; septic tank truck. Sources: [CGTrader Volvo](https://www.cgtrader.com/3d-models/vehicle/truck/industrial-vacuum-truck-volvo), [CGTrader septic tank truck](https://www.cgtrader.com/3d-models/vehicle/truck/septic-tank-truck)
- **Free CC-BY trucks (not vacuum trucks) on Sketchfab:** "3D garbage & tow trucks" and a generic "truck". Sources: [Sketchfab garbage/tow trucks](https://sketchfab.com/3d-models/3d-garbage-tow-trucks-2067e9ddb55d41a5a09d450a6bc5aec3), [Sketchfab truck](https://sketchfab.com/3d-models/truck-eda924f23ba04cd5b1e5160abf2320fa)
- **Construction Fence** by nathansp: a temporary fence, about 3.2k triangles, the uploader calls it a practice piece. License not shown in the results. Source: [Sketchfab](https://sketchfab.com/3d-models/construction-fence-b4695ee8badb41caa1dd3e57bc9bbc70)
- **Benches with tables (CC-BY, generic pub or picnic style, not German folding Bierzeltgarnitur):**
  - HenryMead "Bench": CC-BY, about 1.6k triangles. Source: [Sketchfab](https://sketchfab.com/3d-models/bench-91353de90bed44d2aa560e4876f7476d)
  - Jamie McFarlane "Bench" (four-seat bench with table): CC-BY, 636 triangles. Source: [Sketchfab](https://sketchfab.com/3d-models/bench-48e8f27984694d3e8bbf536320d23728)
  - winiidwiid "Table and Bench": CC-BY, cartoon style. Source: [Sketchfab](https://sketchfab.com/3d-models/table-and-bench-a63150cb40ff423bb68a131f853464d8)
- **Beer tent:** searches found no free Sketchfab or Free3D "beer tent", "Bierzelt" or "festival tent" model. Source: [search result set incl. Sketchfab bench/picnic tags](https://sketchfab.com/tags/picnic-bench)
- **Traffic cones:** searches surfaced mainly paid listings on CGTrader, RenderHub and Superhive. One set includes "clean, dirty, muddy" variants. No free CC0 cone was confirmed. Pallets: no relevant results. Source: [CGTrader traffic cone listings](https://www.cgtrader.com/3d-models/exterior/street-exterior/traffic-cone-pack)

### Inferences
- The German-specific hero props (Dixi cabin, Bierzeltgarnitur folding table and bench, Bauzaun panel with concrete foot, Bierzelt) are simple, parametric shapes. Building them in-house in Blender with CC0 Poly Haven/ambientCG materials is likely faster and legally cleaner than hunting for free models, and it avoids CC-BY attribution and CC-BY-SA share-alike. The same goes for a traffic cone, pallet (EUR pallet 1200×800×144 mm), keg (KEG 50 L), plastic cup, wheelie bin (MGB 240 L), hand-wash station, mop bucket and pressure washer.
- Approach for a Saugwagen or service van: build a modular blockout truck (cab plus a cylindrical tank and hose reel), or buy a royalty-free (not editorial) CGTrader or TurboSquid model. Editorial-only licenses (such as the $189 Peterbilt) are not allowed in a game.

### Gaps
- No verified free sources were found for: string or fairy lights, bunting (Wimpelkette), stage, market or food stall, beer keg, plastic cup, wheelie bin, pallet, hand-washing station, plastic mop bucket, pressure washer (Kärcher-like), toilet paper, or a van or pickup. Sketchfab and ambientCG could not be searched directly from this session, and Kenney, Quaternius and Poly Pizza pack contents were not enumerated. These sources may hold low-poly versions of cones, pallets, crates, lights or vans, but they would be stylized, not realistic.
- The license of the Free3D vacuum truck and the Sketchfab construction fence remain unverified.
