# Hyperrealistic open world in Godot 4.5.1 (Forward+): ground, grass, trees, fairground lighting, rides and booths, atmosphere, realistic fairground characters (Dixi Dynasty)

Research date: 2026-12-14. Scope: the game's own terrain is a flat grid displaced in a vertex shader from a heightmap, with a fragment shader that blends photo textures through a 1 m ground mask. It has about 66k generated trees (3 LODs plus impostors) and grass in 12 m tiles. The fixes below are for that setup.

**Access notes:**
- These worked from this container: `raw.githubusercontent.com`, `git clone` over https (sparse or blob-less clones are fine), `api.polyhaven.com`, and WebSearch.
- WebFetch could not resolve these hosts, so their pages were not read: helpx.adobe.com, community.adobe.com, craftpix.net, itch.io, docs.godotengine.org, developer.nvidia.com.
- Workaround for Godot docs: the docs source was read from the `godotengine/godot-docs` 4.5 branch, and the class reference from `godotengine/godot/4.5/doc/classes/*.xml`, both via raw.githubusercontent.
- Warning: `git ls-tree -l` on a blob-less Rocketbox clone fetches every blob lazily (several GB). Never use `-l` there.

**Related notes (not repeated here):**
- `Offene Welt Assets Sounds Spielspaß/godot_openworld_tech.md`: Terrain3D v1.1.0 install and code API, GodotGrass and SimpleGrassTextured licences, impostor repos, sky/fog basics.
- `Offene Welt Assets Sounds Spielspaß/assets_openworld.md`: Poly Haven tree, grass and HDRI lists.
- `Realistische 3D Assets und Technik/humans.md`: Rocketbox MIT licence, MPFB2 CC0 licence, retargeting.
- `Realistische 3D Assets und Technik/reddit_realism.md`: Environment settings and "what looks fake".

---

## 1. Ground and terrain realism: tiling breakup, height blending, triplanar, detail normals, wet/mud, trampled paths, roughness, Poly Haven textures

### Takeaway
A heightmap terrain with photo textures blended through a 1 m mask looks fake for four usual reasons:
1. One texture scale tiles visibly.
2. The bilinearly filtered 1 m mask gives soft, blurry, uniform transitions.
3. There is no large-scale colour variation.
4. Normals and roughness are flat or wrong.

Terrain3D's shader (MIT) is a complete, documented recipe that can be copied or used directly:
- Channel-packed albedo+height and normal+roughness, with AO folded into the normal length.
- **Height blending** with a sharpness value.
- Per-texture **detiling**: random rotation and shift per tile cell, sampled with `textureGrad`.
- **Dual scaling**: the same texture at a third of the UV scale from 100 to 170 m.
- **Macro variation**: two noise lookups that tint the albedo.
- **Normals rebuilt in the fragment shader** from heightmap derivatives.

The demo's real values are listed below. Poly Haven has fitting CC0 textures for every German biome in this game. The "aerial" sets cover 8–30 m per tile, so they work as macro or far textures.

### Cited Findings

**Texture preparation (Terrain3D docs, MIT):**
- Packing: `albedo_texture` = RGB albedo + A height; `normal_texture` = RGB normal (OpenGL) + A roughness. "A realistic terrain should use all of the textures you have available"; without height you lose height blending. — [Terrain3D texture_prep.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/texture_prep.md)
- AO can be folded into a normalized normal map: `unpacked_normal_vector * (sqrt(ao) * 0.5 + 0.5)`. Without an AO map, AO is approximated from the normal map. — [texture_prep.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/texture_prep.md)
- Self-made height maps should be centred at 0.5 grey, with contrast set so that troughs and peaks "reach just about 0 and 1". This matters because height blending compares heights. — [texture_prep.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/texture_prep.md)
- Import settings: `Mode: VRAM Compressed`, `Normal Map: Disabled` (because roughness sits in alpha), `Mipmaps Generate: On`, optionally `High Quality` (BPTC instead of DXT5). The demo uses 1024² textures. All albedo textures must share one size and format, and so must all normal textures (Texture2DArrays). — [texture_prep.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/texture_prep.md)
- Godot expects OpenGL normals (+Y). Substance Painter and Unreal produce DirectX normals, which need the green channel inverted. Some "roughness" maps are gloss maps and must be inverted. — [texture_prep.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/texture_prep.md)
- Poly Haven's file API offers `nor_gl` and `nor_dx`, plus `Diffuse`, `Displacement`, `Rough`, `AO` and `arm`, at 1k/2k/4k/8k. Example: `https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/forest_ground_04/forest_ground_04_diff_2k.jpg`. Always take `nor_gl`. — [api.polyhaven.com/files/forest_ground_04](https://api.polyhaven.com/files/forest_ground_04)

**Shader techniques in Terrain3D (source read from the repo):**
- `Terrain3DTextureAsset` properties and defaults: `uv_scale` 0.1, `detiling_rotation` 0.0 ("rotates UV lookups in a detiling pattern"), `detiling_shift` 0.0 ("laterally shifts UV lookups"), `normal_depth` 1.0, `ao_strength` 0.5, `roughness` 0.0 (a ± modifier), `displacement_scale`/`offset`. — [Terrain3DTextureAsset.xml](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/doc_classes/Terrain3DTextureAsset.xml)
- Material uniforms (`src/shaders/*.glsl`):
  - `blend_sharpness` 0.5
  - `dual_scale_texture`, `dual_scale_reduction` 0.3, `tri_scale_reduction` 0.3, `dual_scale_near` 100.0, `dual_scale_far` 170.0
  - `macro_variation1`/`2` (colours), `macro_variation_slope` 0.333, `noise1_scale` 0.04, `noise1_angle`, `noise1_offset`, `noise2_scale` 0.076
  - `mipmap_bias` 1.0, `bias_distance` 512, `distant_normal_scale` 2.0
  - `world_noise_*`: background hills outside regions, visual only
  
  — [Terrain3D src/shaders](https://github.com/TokisanGames/Terrain3D/tree/main/src/shaders)
- **Macro variation (2 lookups):**
  ```glsl
  noise1 = texture(noise_texture, rotate(uv*noise1_scale*.1 + noise1_offset, noise1_angle)).r;
  noise2 = texture(noise_texture, uv*noise2_scale*.1).r;
  macrov = mix(macro_variation1, vec3(1), noise1) * mix(macro_variation2, vec3(1), noise2);
  albedo.rgb *= mix(vec3(1), macrov, clamp(normal.y + macro_variation_slope, 0, 1));
  ```
  The tint therefore fades out on steep slopes. — [macro_variation.glsl](https://github.com/TokisanGames/Terrain3D/blob/main/src/shaders/macro_variation.glsl)
- **Dual scaling:** `far_factor = smoothstep(dual_scale_near, dual_scale_far, distance)`. The chosen texture is sampled a second time at `uv_scale * dual_scale_reduction` (×0.3), with its own random per-cell rotation and shift for detiling, and blended in by distance. This removes the "same pattern every 3 m" look from 100 m onward. — [dual_scaling.glsl](https://github.com/TokisanGames/Terrain3D/blob/main/src/shaders/dual_scaling.glsl)
- **Derivatives:** "Features like UV rotation, UV scale, detiling, and projection break the continuity of texture UVs. So we must use `textureGrad()`." One `dFdx`/`dFdy` pair is reused and rotated or scaled per lookup. Without this, detiled textures show seams or mip artefacts. — [shader_design.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/shader_design.md)
- **Normals:** "Clipmap terrain vertices are farther apart at lower LODs, causing certain things like normals to look strange when viewed in the distance. Because of this, we calculate normals by taking derivatives from the heightmap in `fragment()`." — [shader_design.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/shader_design.md)
- **Control map interpolation:** Terrain3D turns off GPU filtering on the control map and does its own bilinear interpolation of the four surrounding texels, then applies **height blending**. At distance the 4-tap blend is skipped. It uses "5-20 lookups per pixel depending on terrain distance". Colour map and macro variation are multiplied onto albedo afterwards. — [shader_design.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/shader_design.md)

**Demo values (Terrain3D `project/demo/data`):**
- Material: `blend_sharpness` 0.5, `auto_slope` 0.45, `dual_scale_near` 100, `dual_scale_far` 170, `dual_scale_reduction` 0.3, `macro_variation1` Color(0.855, 0.8625, 0.9) (bluish-grey), `macro_variation2` Color(0.9, 0.885, 0.81) (warm), `noise1_scale` 0.04, `macro_variation_slope` 0.333, `macro_variation_enabled` true.
- Texture assets: `detiling_rotation` 0.161, `normal_depth` 1.4 and 1.5, `ao_strength` 1.0, `roughness` -0.05.

  — [Terrain3D demo M_terrain.tres / assets.tres](https://github.com/TokisanGames/Terrain3D/tree/main/project/demo/data)

**Workflow and pitfalls:**
- Recommended workflow: let the autoshader (slope-based) texture most areas, then hand-paint only where needed. The colour-paint tool multiplies, so it can only darken. — [Terrain3D Texturing docs](https://terrain3d.readthedocs.io/en/latest/docs/texture_painting.html) (search snippet)
- Terrain3D supports SDFGI and VoxelGI, but **no lightmaps** ("no static mesh, nor UV2 channel"). This also applies to the custom GPU-displaced grid, so baked light pools on the ground are impossible. Use decals or emissive projections instead (see Q4). — [Terrain3D tips.md](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/tips.md)
- Terrain3D 1.0 added better texture projection on cliffs: "Textures map accurately onto vertical surfaces… even when vertices are stretched". — [Digital Production, Terrain3D 1.0](https://digitalproduction.com/2025/04/01/terrain3d-1-0-godots-landscape-tool-levels-up.md) (search snippet)
- Known pitfall: normal maps applied inconsistently across adjacent terrain pieces made grass, mud and rock look wrong. — [kronis.dev blog](https://blog.kronis.dev/blog/terrains-in-godot-not-quite-ready-yet/) (search snippet)
- Ground realism also depends on scattered rocks, logs and debris on top of the texture, not the texture alone. — [Unity forum "Great Grass Dilemma"](https://discussions.unity.com/t/the-great-grass-dilemma/770055) (search snippet)
- Godot anti-tiling shaders already on godotshaders (hex-tiling after Mikkelsen, triplanar stochastic) are listed in the existing note — [godot_openworld_tech.md §1](../Offene%20Welt%20Assets%20Sounds%20Spielspa%C3%9F/godot_openworld_tech.md)

**Poly Haven ground textures (CC0). Names verified against `api.polyhaven.com/assets?t=textures` on 2026-12-14. Sizes are real-world dimensions from the API, so the tile size in m sets `uv_scale`.**

| Use in Dixi Dynasty | Poly Haven IDs (real size per tile) |
|---|---|
| Meadow ground under grass blades | `grass_ground` (2.51 m, up to 16k), `leafy_grass` (2 m), `sparse_grass` (2 m), `withered_grass` (2 m; late-summer / dry patches) |
| Trampled path / Trampelpfad | `grass_path_2`, `grass_path_3` (1 m each), `dirt_floor` (2.07 m), `park_dirt` (3 m), `stony_dirt_path` (2.17 m) |
| Forest floor | `forest_ground_04` (3.15 m), `forest_leaves_02` (3 m), `forest_leaves_03` (2.3 m), `forest_leaves_04` (1.5 m), `forrest_ground_01` / `forrest_ground_03` (2 m; double "r" is the real ID), `leaves_forest_ground` (1.26 m), `forest_floor` (2.14 m), `dry_decay_leaves` (2 m), `brown_mud_leaves_01` (1.3 m; the user's "brown_mud_leaves" is `brown_mud_leaves_01`) |
| Fields / Acker | `farm_soil` (2 m), `raked_dirt` (2 m), `dry_mud_field_001` (3 m, up to 16k) |
| Mud, tyre tracks, wet zones | `brown_mud`, `brown_mud_02`, `brown_mud_03`, `brown_mud_dry`, `brown_mud_rocks_01` (1.3 m each), `muddy_tracks` (2.25 m), `mud_forest` (2.35 m), `aerial_mud_1` (8 m, macro) |
| Gravel paths, car parks | `gravel_floor` (2.25 m), `gravel_road` (2 m), `gravel_ground_01` (3 m), `rocky_trail` (2 m), `leaf_scattered_gravel` (1.8 m), `flower_scattered_gravel` (1.8 m), `tarred_gravel` (2.2 m) |
| Festplatz / village surfaces | `cobblestone_floor_01`–`_13`, `grassy_cobblestone` (2 m), `grass_concrete_pavement` (1.97 m), `wood_chip_path` (2.1 m), `asphalt_01`–`_07` |
| Lake shore / campsite beach | `coast_sand_01`, `coast_sand_02` (15 m aerial), `coast_sand_03` (3 m), `coast_sand_04` (3.94 m), `coast_sand_05` (25 m aerial), `damp_sand` (2.04 m), `dry_river_pebbles` (2 m), `clean_pebbles` (2 m), `floor_pebbles_01` (3 m) |
| Vineyard soil, dry slopes | `dry_ground_01`, `dry_ground_rocks` (4 m), `rocks_ground_01`–`_09` (2–3 m), `rock_ground` (1.5 m) |
| Macro / far layers (8–30 m per tile) | `aerial_grass_rock` (15 m; API tags "moss, grass, cliff, cave, rock face", so it is a mossy rock face, better for cliffs than for flat meadow), `aerial_ground_rock` (20 m), `dirt_aerial_02` (20 m), `dirt_aerial_03` (25 m), `aerial_mud_1` (8 m), `aerial_sand` (15 m) |

— [Poly Haven API asset list](https://api.polyhaven.com/assets?t=textures); [api.polyhaven.com/info/aerial_grass_rock](https://api.polyhaven.com/info/aerial_grass_rock) (author Rob Tuytel, CC0)

### Inferences
**Recommended fix list for the custom terrain, in priority order (own synthesis of the Terrain3D recipe):**
1. **Height blending instead of linear mask blending.** For each texel of the 1 m mask, blend the materials with:
   ```glsl
   w_i = mask_i * pow(height_i + eps, k)
   ```
   or Terrain3D's `exp2(sharpness*log2(weight + h))` form, using k ≈ 4–8 (blend_sharpness 0.5–0.8). Mud then fills the gaps between grass tufts and gravel pokes through, instead of a 1 m wide cross-fade.
2. **Break up the 1 m mask grid.** Perturb the mask lookup UV with low-frequency noise at an amplitude of about 0.3–0.6 m, so boundaries are not axis-aligned 1 m steps. Do the bilinear interpolation of the 4 neighbouring texels manually, then height-blend. Never let the GPU filter a categorical mask (IDs). That only works for per-material weight channels.
3. **Detiling:** use a random rotation per UV cell with `detiling_rotation` ≈ 0.16 (≈ ±58°), as in the demo. Organic ground like grass, leaves and mud can take up to 1.0. Directional textures such as `muddy_tracks` and cobbles must stay at 0. Always sample with `textureGrad`.
4. **Two scales per material:** use the near tile at its real size (about 2–3 m). From 100 to 170 m, blend in the same texture at ×0.3 UV, or swap the far layer to an aerial texture (15–25 m). The dirt and grass far layers can come from `dirt_aerial_02` and `aerial_grass_rock` respectively, tinted green.
5. **Macro variation:** two noise lookups at 25 m and 130 m wavelength (Terrain3D's 0.04/0.076 × 0.1 per texel at 1 m spacing ≈ 250 m and 130 m). Tint towards a cool grey-green and a warm yellow (demo colours above). Add a hand-painted or AI-generated 2.5 km "colour map" at 1–2 m/px for field patterns and dry patches. This is the single biggest win against a uniform look from a distance.
6. **Normal detail:** normals come from heightmap derivatives in `fragment()` plus a detail normal per material. Set `normal_depth` to 1.2–1.5, not 1.0, because photo-scanned ground is usually too flat after compression.
7. **Roughness:** dry soil and grass 0.85–1.0, leaves 0.7–0.9, wet mud 0.25–0.45, puddles 0.03–0.1.
8. **Wet and mud zones:** a "wetness" channel in the mask (or a separate 1 m/px R8 map) does the following:
   - multiplies albedo by about 0.55–0.7, saturating it slightly;
   - lowers roughness by 0.4–0.6;
   - flattens the normal (mix towards up by wetness);
   - in the lowest height texels (height < wetness threshold), sets roughness to ~0.05 and blends to a dark sky-reflecting colour, which gives puddles.

   This is standard PBR wetness practice (training knowledge; no source fetched).
9. **Trampled paths:** paint a "wear" channel along splines (players, NPC desire lines between booths and the Dixi toilets).
   - Raise mud/dirt weight and lower grass density in the grass system by the same mask, so there are no blades on paths.
   - Darken and lower roughness at the path centre (compacted soil).
   - Edges should be noisy, not smooth.
10. **Triplanar only where slope > ~35°** (river banks, vineyard terraces, cliffs). Terrain3D uses a "projection" path for this. Triplanar everywhere costs 3× the lookups.
11. **Scatter on top:** small rocks, twigs, leaves, cigarette butts, bottle caps and trampled paper cups around the Kirmes (decals or MultiMesh) hide the texture/grass seam.
12. **Alternative: switch the terrain to Terrain3D v1.1.0.** It is already verified to run headless with 4.5.1 (existing note). It gives all of the above out of the box. Pack Poly Haven `diff` + `disp` and `nor_gl` + `rough` (+ `AO`) with its packer or a Python/PIL script.

Texture budget: 2k is enough for 2–3 m tiles at first-person eye height (≈ 0.7–1 mm/px). With 8–10 materials in two Texture2DArrays at 2048² BPTC, that is about 2 × 10 × 5.3 MB ≈ 110 MB VRAM including mips (rough estimate).

### Gaps
- No measured cost numbers of Terrain3D vs a custom shader on mid-range GPUs were found.
- terrain3d.readthedocs.io was not fetched directly (GitHub doc sources were read instead).
- No Reddit or YouTube thread specifically about "custom vertex-displaced terrain looks fake" was readable (reddit.com not accessible). Community tips come from Godot forum and doc snippets.
- The real visual fit of each Poly Haven texture to a German meadow was not checked image by image. Only names, tags and sizes were verified, so look at thumbnails before choosing (https://polyhaven.com/a/<id>).

---

## 2. Grass: dense realistic grass in Godot 4.5

### Takeaway
2Retr0/GodotGrass (MIT, "Copyright (c) 2024 Ethan Truong") is the best open reference implementation. Its code contains concrete numbers worth copying:
- 5 m tiles, up to 100 blades/m² at LOD0 thinning to 0.04/m², over a 200 m radius;
- blades widen with distance to hide thinning;
- base/tip/SSS colours;
- a custom `light()` with wrap-diffuse and view-light SSS;
- Perlin wind in two frequencies with domain-warp flutter;
- cellular-noise clumping;
- player "crushing" within about 1 m;
- normals and colour fading towards the terrain with distance.

Its main weakness is visible tile LOD popping, which the author admits.

### Cited Findings
- Technique summary:
  - blades are MultiMesh-instanced;
  - colour mixes base→tip along the height;
  - normals are bent horizontally for a rounder look;
  - AO is a vertical darkening;
  - blades perpendicular to the camera are widened in view space (Ghost of Tsushima);
  - "Subsurface scattering is modeled by adding a separate color based on the angle between the view and light vector";
  - a cellular-noise "clumping factor" clumps rotation, height and max bend;
  - wind scrolls Perlin noise at different frequencies for direction and strength, plus "a high-frequency, low-amplitude simplex domain warp… 'jittering' motion at blades' tips";
  - "Grass shadow mapping is enabled by default… (at a *very* high performance cost)".
  
  — [GodotGrass README](https://github.com/2Retr0/GodotGrass)
- LOD caveat: "LOD swapping is very noticable due to the tiled nature… Tile fade-in or seeded random blade placement can possibly alleviate this". Also: "GPU instancing in Godot can only be achieved using… MultiMeshInstance… positions… calculated on the CPU — a compute shader-based approach could permit a more-performant and dynamic LOD system." — [GodotGrass README](https://github.com/2Retr0/GodotGrass)
- Concrete values from `main.gd`:
  - `TILE_SIZE := 5.0`, `MAP_RADIUS := 200.0`
  - Per-tile multimesh `row_size = ceil(tile_size * lerp(0, 10, density))`, so at most 10 blades per metre per row (50×50 = 2,500 blades per 5 m tile = 100 blades/m²)
  - LOD densities 1.0, 0.5, 0.25, 0.1, 0.02, which is about 100, 25, 6.25, 1 and 0.04 blades/m²
  - High-poly mesh for the first two LODs, low-poly after that
  - Jitter = 0.45 × spacing
  
  — [GodotGrass main.gd](https://github.com/2Retr0/GodotGrass/blob/main/main.gd)
- Shader values (`assets/shaders/spatial/grass.gdshader`):
  - `render_mode cull_disabled, ensure_correct_normals`
  - `base_color` (0.05, 0.2, 0.01), `tip_color` (0.5, 0.5, 0.1), `subsurface_scattering_color` (1.0, 0.75, 0.1)
  - Height variation `mix(0.4, 2.0, mix(hash, clump, 0.8))`, width `×mix(0.6, 1.0, hash)`
  - Distance widening `VERTEX.x *= 1.0 + min(ease_in_quartic(0.033*camera_distance), 75.0)`
  - Crushing: `crushed_factor = min(player_distance² × 1.2, 1.0)` (fully flattened at the player, normal beyond about 0.9 m), with `global uniform vec3 player_position`
  - Wind direction noise at `pos.zx*0.005/wind_speed + TIME*0.005*wind_speed`, strength noise at `pos.xz*0.025/wind_speed + TIME*0.05`, squared, ×0.6–0.7
  - Fragment: normals rotated ±0.12π across the blade width; with distance, the normal blends to (0, 1, 0) and the colour to `mix(base, tip, 0.5)*0.5`; `ROUGHNESS = mix(1.0, 0.4, ease_out_quartic(height))`; `ANISOTROPY = 0.85`
  - `light()`: `DIFFUSE_LIGHT += (pow(4.0, dot(NORMAL, LIGHT))/4.0 + max(-dot(VIEW, LIGHT), 0.0)*0.5*sss_color) * ATTENUATION * LIGHT_COLOR`
  
  — [GodotGrass grass.gdshader](https://github.com/2Retr0/GodotGrass/blob/main/assets/shaders/spatial/grass.gdshader)
- Hexaquo's grass series (full-geometry grass in Godot) applies wind bending before the MultiMesh random rotation. — [hexaquo part 3](https://hexaquo.at/pages/grass-rendering-series-part-3-animating-and-interacting-with-grass-in-godot/) (search snippet)
- Other options:
  - SimpleGrassTextured (MIT, painter addon) — [existing note](../Offene%20Welt%20Assets%20Sounds%20Spielspa%C3%9F/godot_openworld_tech.md)
  - malidos grass-shader-example (CC0, Godot 4.x MultiMesh) — [awesome.ecosyste.ms](https://awesome.ecosyste.ms/projects/github.com%2Fmalidos%2Fgrass-shader-example) (search snippet)
  - "Stylized Cartoon Grass" shader code is MIT but stylized — [godotshaders](https://godotshaders.com/shader/stylized-cartoon-grass/)
- Poly Haven grass models are too heavy for blades but usable as references or texture sources: `grass_medium_01` 1.6M polys, `grass_medium_02` 1.04M, `grass_bermuda_01` 224k. Flowers and weeds: `dandelion_01` 64k, `nettle_plant` 46k, `celandine_01` 1.7M, `periwinkle_plant` 67k, `fern_02` 6.2k, `moss_01` 246k. — [Poly Haven API models](https://api.polyhaven.com/assets?t=models)

### Inferences
- **Colour from the terrain.** In the grass vertex shader, sample the same macro-variation noise and colour map the terrain uses, and multiply `base_color`/`tip_color` by it. Then grass and ground share their large-scale hue, and the distance fade into the terrain disappears. Also sample the wear/path mask and set the blade height to 0 or discard where it is above about 0.5.
- **For the 12 m tiles:**
  - Keep the 12 m tiles but use GodotGrass-like densities: about 60–100 blades/m² within 0–15 m, about 20 within 15–40 m, about 5 within 40–80 m, and beyond that only the terrain with a "grass-coloured" albedo and a fuzzy detail normal.
  - Use per-blade fade-out instead of whole-tile swaps: scale blade height to 0 over the last 20% of each LOD band, using a per-instance hash so blades thin randomly. This is the "seeded random placement" fix the author suggests.
  - Blade mesh: 5–7 vertices for LOD0 (3 segments), 3 vertices (one triangle) for far LODs.
- **Clumps and species variety.** Real German meadows are not one blade type. Mix in about 10–20% of other species as separate MultiMeshes or per-instance mesh variants:
  - seed heads such as Wiesen-Fuchsschwanz or Knaulgras: taller blades with a thickened tip card;
  - clover and dandelion rosettes at ground level;
  - patches of yarrow or daisy flowers.

  Cut grass on the Festplatz should be short (5–10 cm), uniform and slightly yellowed. Meadows and roadsides should be 30–60 cm with seed heads.
- **Shadows:** keep grass shadow casting off (very expensive per the README). Fake self-shadowing with the vertical AO term, plus a darker base colour where trees cast shadow: sample the DirectionalLight shadow through the `light()` ATTENUATION, which still works on receive.
- **Interaction:** pass up to 8–16 positions (player, NPC feet, vehicles) in a global uniform array, or render a small top-down "trample" texture around the player and read it in the vertex shader. The trample texture can also persist (grass stays flattened for 10–30 s along paths).

### Gaps
- No published frame-time numbers for GodotGrass, or for any Godot 4.5 grass system at a given blade count and GPU, were found. Measure in the game.
- Not verified whether GodotGrass runs unmodified in 4.5.1 (it uses an ImGui addon in `main.gd`).

---

## 3. Trees: bark, leaf cards, alpha-to-coverage, soft normals, translucency, wind hierarchy, usable CC0/MIT trees, impostors

### Takeaway
Generated trees look "procedural" mostly because of four things:
1. Flat-shaded leaf cards (noisy light/dark speckle).
2. Aliased alpha edges.
3. No light transmission.
4. Uniform rigid wind.

The fixes, all available in Godot 4.5:
- Transfer spherical or "crown-shaped" normals to the leaf cards.
- Use alpha scissor with **Alpha Edge Blend (alpha-to-coverage)** plus **MSAA ≥ 2×**.
- Use `backlight` or SSS transmittance on leaves.
- Use a three-level wind (trunk sway → branch bend → leaf flutter) driven by per-vertex data written by the generator.

ez-tree (MIT) gives tested preset parameters. Its bark textures are ambientCG (CC0). Poly Haven trees are far too heavy to use as meshes (0.3–17M polys), but their bark textures fit German species.

### Cited Findings
**Alpha antialiasing and transparency (Godot docs and class reference):**
- Godot has three alpha antialiasing modes: Disabled, **Alpha Edge Blend** ("also known as alpha to coverage") and **Alpha Edge Clip** ("alpha to coverage + alpha to one"). "Alpha Antialiasing Edge must always be set to a value that is strictly below the alpha scissor threshold. The default of 0.3 is a sensible value with an alpha scissor threshold of 0.5." — [godot-docs 4.5 standard_material_3d.rst](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/standard_material_3d.rst)
- "For best results, MSAA 3D should be set to at least 2× in the Project Settings when using alpha antialiasing… Without MSAA, a fixed dithering pattern is applied on the material's edges, which isn't very effective." — [standard_material_3d.rst](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/standard_material_3d.rst)
- `TRANSPARENCY_ALPHA_HASH` "cut[s] off all values below a spatially-deterministic threshold… supports casting shadows. Alpha hashing is suited for hair". `alpha_hash_scale` is recommended between 0 and 2. `TRANSPARENCY_ALPHA_DEPTH_PRE_PASS` discards alpha < 0.99 in the depth prepass and < 0.1 in the shadow pass. — [BaseMaterial3D.xml (4.5)](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/BaseMaterial3D.xml)
- `backlight_enabled` / `backlight` color "represents the light passing through an object". `subsurf_scatter_transmittance_enabled` is the alternative. — [BaseMaterial3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/BaseMaterial3D.xml)
- Community example (TreeIt-derived Godot tree shader): `BACKLIGHT = texture(texture_backlight, UV).rgb * backlight_color.rgb;` with alpha scissor, on branch/leaf material only. — [godotshaders TreeIt tree shader](https://godotshaders.com/?p=7953) (search snippet)
- A forum user fixed too-transparent leaves by switching to alpha scissor + "alpha edge blend". — [Godot forum: transparent leaves](https://forum.godotengine.org/t/transparant-leaves-cull-disabled/111149) (search snippet)

**Soft normals, translucency and wind (external references):**
- Soft foliage normals: "Leaf cards keep their own flat normals, so a crown made of cards shades as noisy patches of light and dark. The usual fix is a proxy sphere, a Data Transfer modifier…". Trunk faces keep their own normals. — [Foliage Prep docs (Superhive)](https://superhivemarket.com/products/foliage-prep/docs) (search snippet; commercial Blender addon, cited only for the technique)
- Leaf translucency is light transmitted through thin leaf layers. Physically based models (4 textures per side) are too costly for real time, and Habel precomputes the transport. — [Kusternig CESCG 2008](https://www.old.cescg.org/CESCG-2008/papers/VUT-Kusternig-Alexander.pdf); [Habel PhD 2009](https://www.cg.tuwien.ac.at/research/publications/2009/Habel_2009_PhD/Habel_2009_PhD-Thesis.pdf) (search snippets)
- Wind: "a complex hierarchy of branches to which leaves are attached, all of which interact with a turbulent wind field". — [Habel RAV 2010](https://www.cg.tuwien.ac.at/research/publications/2010/Habel_RAV_2010/Habel_RAV_2010-paper.pdf) (search snippet). CryEngine 2 / Crysis vegetation animation (main bending + detail bending) is in GPU Gems 3 ch. 16 — [GPU Gems 3 ch16](https://developer.nvidia.com/gpugems/GPUGems3/gpugems3_ch16.html) (page not fetchable here)

**ez-tree (MIT):**
- "MIT License, Copyright (c) 2024 Daniel Greenheck".
- Presets in `src/lib/presets/`: `ash_small`, `ash_large`, `aspen_large`, `oak_large`, `pine_medium`, `pine_large`, `bush_1`, `bush_2`, `bush_3`.
- Bark textures shipped in `src/app/public/textures/bark/` are `Bark001`, `Bark007`, `Bark013`, `Bark015` at 1K-JPG (Color, NormalGL, Roughness). These are ambientCG IDs.
- Leaf textures: `leaves/aspen.png`, `oak.png`, `ash.png`, `pine.png`.

— [ez-tree repo](https://github.com/dgreenheck/ez-tree)

- `oak_large` preset values:
  - `branch.levels` 3; `children` {0: 9, 1: 5, 2: 3}; `angle` {1: 54, 2: 43, 3: 32}°
  - `length` {0: 47.7, 1: 29.39, 2: 17.62, 3: 7.16}; `radius` {0: 3, …}
  - `taper` {0: 0.73, 1: 0.42, 2: 0.69, 3: 0.75}; `gnarliness` {0: -0.04, 1: 0.16, 2: -0.06, 3: 0.09}; `twist` {0: -0.23, 1: 0.42}
  - `sections` {0: 16, 1: 9, 2: 8, 3: 3}; `segments` {0: 12, 1: 5, 2: 3, 3: 3}
  - `force` up 0.02
  - `leaves`: `billboard: "double"`, `angle` 36, `count` 10, `start` 0.16, `size` 4.5, `sizeVariance` 0.7, `alphaTest` 0.5
  - Bark: `Bark001`, `textureScale` (1, 10)
  
  — [ez-tree oak_large.json](https://github.com/dgreenheck/ez-tree/blob/main/src/lib/presets/oak_large.json)

**Poly Haven (CC0):**
- Tree models are verified as too heavy for 66k instances: `pine_tree_01` 17.4M polys, `fir_tree_01` 7.85M, `island_tree_03` 4.76M, `island_tree_01` 3.73M, `pine_sapling_medium` 9.78M, `fir_sapling_medium` 2.31M, `fir_sapling` 433k, `pine_sapling_small` 398k, `jacaranda_tree` 312k, `dead_tree_trunk` 102k, `dead_tree_trunk_02` 156k. — [Poly Haven API models](https://api.polyhaven.com/assets?t=models)
- Bark textures for Central European species: `jolcham_oak_bark_01` (oak), `pine_bark`, `knotted_pine_bark`, `bark_brown_01`/`_02`, `bark_willow`/`bark_willow_02` (willow by the lake), `tree_bark_03`, `bark_platanus` (plane tree, typical on German village squares), `trident_maple_bark` (maple-like), `japanese_cedar_bark`/`metasequoia_bark` (spruce/fir-like fibrous). — [Poly Haven API textures](https://api.polyhaven.com/assets?t=textures)

**Impostors:**
- zhangjt93/godot-imposter is a Godot 4 port of wojtekpil's octahedral impostors, reported "verified… with Godot v4.5.beta5". This search reports it as MIT, but the existing note recorded **Unlicense**, so check its LICENSE file before use. hdrsniped "Octahedral Impostor LOD" uses a custom licence ("free… with credit"), so avoid it under the CC0/MIT policy. — [search summary](https://github-users.yhajoa.workers.dev/zhangjt93/godot-imposter/blob/master/README.md); [Asset Library 5528](https://godotengine.org/asset-library/asset/5528)
- **Cosmo Tree Gen** is MIT and **requires Godot 4.6+** (flagged). It bakes a static or octahedral billboard impostor as the last LOD on export. — [Godot Asset Store: cosmo-tree-gen](https://store.godotengine.org/asset/cosmonaut-frog/cosmo-tree-gen/) (search snippet)

### Inferences
**Leaf cards (own recipe):**
- Use 0.3–0.6 m cards holding 5–20 leaves each (cluster textures, not single leaves).
- Material: alpha scissor 0.5, Alpha Edge Blend with edge 0.3, MSAA 3D 2× (4× on high settings), `cull_disabled`.
- Normals: transfer from an ellipsoid fitted to the crown in the generator itself. Set the leaf vertex normal to `normalize(vertex - crown_center)`, blended about 70/30 with the card normal. In the fragment shader, flip the normal for back faces (`if (!FRONT_FACING) NORMAL = -NORMAL;`) only when not using the spherical normal.
- Translucency: `backlight` ≈ (0.35, 0.45, 0.12) × leaf albedo, or the GodotGrass-style `light()` term `max(-dot(VIEW, LIGHT), 0) × 0.4 × sss_color` (warm yellow-green).
- Hue: vary hue/value per instance ±5–8% with INSTANCE_CUSTOM, and darken leaves towards the crown centre (fake self-occlusion = `mix(0.45, 1.0, distance_to_center/crown_radius)`).

**Bark:**
- Triplanar is not needed. Use cylindrical UVs with V along the branch: ez-tree uses textureScale y = 10 on the trunk.
- Use `jolcham_oak_bark_01` for oaks and `pine_bark` for conifers, with `normal_depth` 1.2–1.5 and roughness 0.85–1.0.
- Add a moss/green tint on the upward-facing side of the trunk: `mix(bark, moss, smoothstep(0.3, 0.8, NORMAL.y_world) * moss_amount)`.
- Darken the lowest 0.5 m (soil splash).

**Wind (Crysis-style, own summary from training knowledge; GPU Gems page not fetched):**
- The generator writes per-vertex data into `COLOR` / `CUSTOM0`:
  - R = branch-level stiffness / bend weight (0 at trunk base → 1 at twig tips);
  - G = per-branch random phase;
  - B = leaf-edge flutter weight (0 at petiole → 1 at leaf tip).
- Vertex shader:
  1. Trunk sway: bend the whole tree by `wind_strength * (h/H)^2 * 0.02–0.05` rad at 0.1–0.3 Hz plus a gust noise.
  2. Branch bend: `R * sin(TIME*1.5–2.5 + G*TAU) * 0.05–0.15` along the wind direction.
  3. Leaf flutter: `B * sin(TIME*6–12 + G*TAU + pos*3) * 0.02–0.05` m along the normal.
- Use the same global `wind_direction`/`wind_strength` uniforms as the grass and bunting so everything moves together.
- Disable flutter beyond about 80 m and sway in impostors (or a 2-frame sway in the impostor shader).

**Impostors:**
- Octahedral, 8×8 or 12×12 views, 2048² atlas per species with albedo+alpha and normal+depth. Switch at 120–200 m with `visibility_range_end` + `visibility_range_fade_mode = Self` and a 10–20 m fade margin.
- For 66k trees, one MultiMesh per species per 256 m cell for impostors.

**What to make with which source:**
- Build German species with the existing generator: Stieleiche (oak), Rotbuche (beech), Fichte (spruce), Kiefer (pine), Birke (birch), Linde (lime; classic village tree at the Festplatz), Kastanie, and Obstbäume (apple, pear) for the farm festival.
- Use AI-generated leaf-cluster atlases (allowed by the user), or photos of real leaves on a white background.
- ez-tree presets show which parameter ranges look plausible.

### Gaps
- The origin and licence of ez-tree's leaf PNGs (`oak.png` etc.) are not stated in the README. Do not copy them without checking. The bark is ambientCG (CC0) by ID.
- No Poly Haven bark for beech (smooth grey) or birch (white) exists. Make it with AI or photos, or tint `bark_platanus`.
- No decimated or LOD versions of Poly Haven trees were found.
- The GPU Gems 3 ch. 16 text could not be fetched (developer.nvidia.com not resolvable here), so the vertex-colour channel layout above is from memory.
- No Godot-specific benchmark of alpha-to-coverage + MSAA vs alpha hash + TAA on dense foliage was found.

---

## 4. Fairground lighting, bunting, Ferris wheel, Kettenkarussell, booths

### Takeaway
LED strings "give no light" because in Godot an emissive material only lights itself. Real light needs actual Light3D nodes, which are capped by the clustered-element budget (default 512 lights+decals+probes in view).

The fairground recipe:
- Strings: build them along catenary curves, with bulbs as one MultiMesh using HDR emission (energy 4–16) and Glow on.
- Lights: add one shadowless OmniLight3D per 6–10 m of string (range 5–8 m, attenuation ≈ 1–2, distance fade from about 30–40 m, `light_volumetric_fog_energy` 0 on most).
- Light pools: fake them on the ground with emissive Decals, because terrain cannot take lightmaps.
- Bunting: a separate cloth-like vertex shader.

Ride kinematics follow simple physics. A Kettenkarussell runs at about 9–11 rpm with 35–45° chain angle. A transportable Ferris wheel turns at about 1–2.5 rpm.

### Cited Findings
**Godot lighting facts (4.5 class reference):**
- `rendering/limits/cluster_builder/max_clustered_elements` default = **512**. — [ProjectSettings.xml 4.5](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/ProjectSettings.xml)
- `Light3D.distance_fade_enabled`: the light "will smoothly fade away when far from the active Camera3D starting at distance_fade_begin. This acts as a form of level of detail… after which it will be culled and not sent to the shader at all." Default `distance_fade_begin` = 40.0. — [Light3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Light3D.xml)
- `shadow_enabled` "has a significant performance cost. Only enable shadow rendering when it makes a noticeable difference". — [Light3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Light3D.xml)
- `light_volumetric_fog_energy`: "If set to 0.0, computing volumetric fog will be skipped for this light, which can improve performance for large amounts of lights". — [Light3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Light3D.xml)
- `light_size` makes the light fade out more slowly and gives PCSS soft shadows, "can be used to simulate area lights to an extent". `light_projector` (texture) requires shadows on. — [Light3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Light3D.xml)
- `OmniLight3D.omni_range` default 5.0. `omni_attenuation` default 1.0; "Use a value of 2.0 for physically accurate lights as it results in the proper inverse square attenuation". — [OmniLight3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/OmniLight3D.xml)
- `Decal.texture_emission` + `emission_energy` (default 1.0) "will make the decal emit light". `upper_fade`/`lower_fade` default 0.3. `distance_fade_enabled` culls decals. `normal_fade` limits projection to surfaces facing the decal. — [Decal.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Decal.xml)
- Glow defaults (Environment): `glow_hdr_threshold` 1.0, `glow_intensity` 0.8, `glow_strength` 1.0, `glow_bloom` 0.0, `glow_blend_mode` 2 (Softlight), `glow_hdr_scale` 2.0, `glow_hdr_luminance_cap` 12.0, levels 3 and 5 enabled. — [Environment.xml 4.5](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)

**General emissive-light practice:**
- Emission is "evaluated in the fragment shader only when rendering that specific emissive surface, affecting only itself". Add point lights at the emitters so they light nearby surfaces, and make emissive values much brighter than the scene so bloom picks them up. — [Don McCurdy: Emission and bloom](https://www.donmccurdy.com/2024/04/27/emission-and-bloom/) (search snippet)
- Bloom is far cheaper than many real lights. — [three.js forum: light emitting objects](https://discourse.threejs.org/t/light-emitting-objects/24533) (search snippet)
- Unreal string-light tools:
  - place a spline wire with sag, bulbs and real point lights, with chase/twinkle patterns;
  - thin wires "vanish at distance once they are too small to fill a pixel", so one tool uses a world-position-offset trick to keep them visible.
  
  — [UE forum: Ultimate String Lights](https://forums.unrealengine.com/t/scalawag-ultimate-string-lights-system/2877854.md); [Polycount: String Lights for UE](https://polycount.com/discussion/235120/documentation-string-lights-for-unreal-engine) (search snippets)

**Kettenkarussell (chain swing ride):**
- Mobile Kettenkarussell (schausteller.de data sheet): 32 seats (4 with extra belts for children from 3 years), footprint 16.0 × 16.0 m, height 7.0 m. — [schausteller.de Geschäft 49](https://schausteller.de/geschaefte/pdf/generate/detail/49) (search snippet)
- Zierer Wave Swinger "Wellenflug" (showman Mario Blume): footprint 19 × 19 m, 80 kW, height 16 m. Wave Swinger variants with 32 and 48 seats exist, and the ride premiered in Germany in 1972. — [Coasterpedia: Wellenflug (Mario Blume)](https://coasterpedia.net/wiki/Wellenflug_(Mario_Blume)); [Ride Extravaganza: Wave Swinger](https://www.ride-extravaganza.com/?p=39) (search snippets)
- Swing physics (conical pendulum): `tanθ = ω²·r/g`, with `r = r_arm + L·sinθ` (use the swung-out radius); chain tension `T = m·g/cosθ`. A textbook variant has a 10 m radius and 56.5° between pole and chain. — [PhysicsForums: swinging fairground ride](https://physicsforums.com/threads/how-do-you-calculate-speed-and-tension-in-a-swinging-fairground-ride.444300); [Pearson: giant swing at a county fair](https://www.pearson.com/channels/physics/asset/63880636/the-giant-swing-at-a-county-fair-consists-of-a-vertical-central-shaft-with-a-num) (search snippets)

**Riesenrad (Ferris wheel):**
- Small transportable wheel: 16 m on a semi-trailer, 10 panorama gondolas, 20 t. — [schausteller.de Geschäft 1307](https://www.schausteller.de/geschaefte/pdf/generate/detail/1307) (search snippet)
- Historic "Russenrad": at most 12 m high, 6–12 gondolas. — [muenchen.de: Russenrad](https://www.muenchen.de/veranstaltungen/fahrgeschaefte/russenrad) (search snippet)
- Hamburger Dom wheel: about 60 m, 42 gondolas, ride about 12–15 min. — [wandernundmehr FAQ](https://www.wandernundmehr.at/faq/wie-gro-ist-das-riesenrad-auf-dem-hamburger-dom) (search snippet)
- Umadum Munich: 78 m, 27 gondolas, one revolution in 30 min. — [muenchen.de Umadum](https://www.muenchen.de/sehenswuerdigkeiten/aussichtspunkte/umadum-muenchen) (search snippet)
- Chance Rides "Giant Wheel" (portable fair wheel) spec sheet: "Ride speed 2.5 rpm", "Ride duration 2 min". The large R80 XL observation wheel: 2–4 revolutions per hour. — [Chance Rides Giant Wheel spec 2024](https://chancerides.com/wp-content/uploads/2025/01/Giant-Wheel-Spec-Sheet_2024.pdf); [R80 XL spec](https://www.chancerides.com/wp-content/uploads/2016/06/r80XL_spec_sheet.pdf) (search snippets)
- London Eye: about 0.26 m/s rim speed, 30 min per revolution. — [Firgelli: Ferris wheel mechanism](https://www.firgelliauto.com/blogs/mechanisms/ferris-wheel) (search snippet)

**Booths (Buden) and vending trailers:**
- Verkaufsanhänger body: 5,898 × 2,352 mm. — [truckscout24 listing](https://www.truckscout24.de/tsp/ts-219-19-708) (search snippet)
- Grill/Imbisswagen: inside about 4,200 × 2,200 × 2,300 mm, outside about 5,700 × 2,300 × 2,910 mm. — [truckscout24 listing](https://www.truckscout24.de/tsp/ts-219-12-413) (search snippet)
- Dreibein-Schwenkgrill: 1,600 mm high with a 45 cm grate; another model is 150 cm high with a 46 cm grate. — [eBay product](https://www.ebay.de/p/1958453394); [Kaufland product](https://www.kaufland.de/product/175594711/) (search snippets)
- schausteller.de has a data sheet for a Schwenkgrill-Imbiss business (dimensions not visible in the snippet). — [schausteller.de Geschäft 2073](https://schausteller.de/geschaefte/pdf/generate/detail/2073)

### Inferences
**Own calculations with the cited formula (`tanθ = ω²r/g`, `r = r_arm + L sinθ`):**

| Ride geometry | Chain angle θ | Rotation | Period | Seat speed |
|---|---|---|---|---|
| Arm radius 4.5 m, chain 4 m (fits a 16 m footprint) | 35° | 9.6 rpm | 6.25 s | 6.8 m/s |
| Same | 40° | 10.3 rpm | 5.82 s | 7.6 m/s |
| Same | 45° | 11.0 rpm | 5.43 s | 8.5 m/s |
| Arm 6 m, chain 5 m (Wellenflug size) | 45° | 9.7 rpm | 6.19 s | 9.7 m/s |

**Kettenkarussell implementation:**
- Each seat is a conical pendulum. Do not use physics joints. Compute the target `θ = atan(ω²r/g)` each frame (iterate r twice) and ease the actual angle towards it with a damped spring (ζ ≈ 0.3, natural frequency `sqrt(g/L)` ≈ 1.5 rad/s for L = 4 m). That gives the slow outward swing at start-up and the wobble when the rotor tilts.
- Wave Swinger "wave" motion: tilt the rotor top ±5–8° and rotate the tilt direction slowly at about 0.1–0.2 Hz.
- Ride cycle: 10 s ramp-up, 90–150 s at full speed, 15 s ramp-down.
- Seats: 32 at 11.25° spacing. Chains are 2 thin cylinders per seat. Add a seat-sway lag per seat (random phase ±0.05 rad).

**Ferris wheel implementation:**
- 1–2 rpm while running (a 16 m wheel at 2.5 rpm already moves 2.1 m/s at the rim; 1.5 rpm = 1.26 m/s looks calmer), 0 while loading.
- Gondolas must counter-rotate to stay upright. Add a pendulum spring on each gondola (`θ'' = -(g/l)·sinθ - c·θ' + forcing` from the wheel's angular acceleration) so they swing a few degrees on start and stop.
- Bulbs on spokes and rim (often several hundred) as one MultiMesh, with chase patterns driven by `INSTANCE_ID` in the shader (`emission *= step(0.5, fract(INSTANCE_ID/8.0 - TIME*2.0))`).

**Festoon strings (LED Lichterketten):**
- Geometry: sample a catenary between poles A and B. The parabola approximation `y(t) = lerp(yA, yB, t) - 4·s·t·(1-t)` with sag `s` = 3–6% of the span is visually identical. Use `Curve3D` or direct maths, generate a thin tube (4 sides, 6–8 mm) or a ribbon facing the camera.
- Keep the wire visible far away: in the vertex shader, widen the ribbon to at least about 1 px (`width = max(w, distance * 2.0*tan(fov/2)/viewport_height)`), as the UE tool does with WPO.
- Bulbs: one MultiMesh, bulb every 0.5–1.0 m, slight random tilt (bulbs hang under the wire), `emission_energy` about 6–12 at night, 0.5–1 by day (drive it from the sun elevation). Use warm 2,200–2,700 K for festoon bulbs, mixed RGB for LED garlands. Glow on in night profiles: blend mode Additive or Screen, `glow_hdr_threshold` about 1.0–1.5, levels 2–5, intensity 0.6–1.0.
- Real light:
  - OmniLight3D every 6–10 m along the string, `omni_range` 5–8 m, `light_energy` 0.5–2.
  - `omni_attenuation` 1.0–2.0 (2.0 = physically correct inverse square but needs more energy).
  - `shadow_enabled = false`; `distance_fade_enabled = true`, begin 30–40 m, length 10 m.
  - `light_volumetric_fog_energy` 0 except a few "hero" lights.
  - Budget: keep fewer than about 150–200 lights visible at once, well under the 512 clustered elements together with decals.
- Light pools on the ground: an emissive Decal (radial soft gradient, warm colour) under each lamp cluster or booth front, 2–4 m wide, `emission_energy` 0.5–2. Decals also work on the GPU-displaced terrain because they project in screen space.
- Booth fronts: a SpotLight3D or rectangular emissive strip under the awning, plus an emissive decal on the ground in front of the counter.
- Bunting (Wimpelketten): triangular pennants about 20 × 30 cm every 25–30 cm, alternating colours. Use one MultiMesh per string, with each pennant 2 triangles × 3–4 rows. Vertex shader:
  ```glsl
  d = vertex distance from the rope edge (0..1)
  offset_normal = wind * d^1.5 * sin(TIME*4–7 + instance_phase + d*2)
  twist about the rope axis = 0.1–0.3 rad * d
  ```
  Use `cull_disabled` and `backlight` ≈ 0.4 × albedo (thin fabric glows against the sun), roughness 0.8–0.9. Drive it from the same global wind uniform as grass and trees.
- Carousel ("still looks bad") — what typically sells a Kirmes carousel:
  - hundreds of small bulbs on the rounding board and the canopy edge;
  - mirror and painted panels on the centre column (AI-generated panel art is allowed and cheap);
  - gilded or carved trim (normal-mapped);
  - horses/vehicles moving up and down on poles, about 0.3–0.5 m stroke, 1–2 cycles per revolution, phase-shifted per row;
  - organ/fair music;
  - a polished wooden floor reflecting the bulbs (SSR or a ReflectionProbe).
- Booth set (all must be built in-house; no CC0 sources found):
  - **Bratwurststand:** trailer 5.7 × 2.3 × 2.9 m with front flap awning, plus a Schwenkgrill (tripod 1.5–1.6 m, round grate ~45–60 cm, chain, sausages as MultiMesh), smoke particles, mustard/ketchup dispensers.
  - **Popcornstand / Zuckerwatte:** glass popcorn kettle cabinet with warm inner light; candy-floss machine drum.
  - **Mandelbrennerei:** copper kettle and red-and-white "Gebrannte Mandeln" signage.
  - **Schießbude:** counter, airguns on chains, paper rosettes and roses, rows of tin targets, plush prizes hanging from the ceiling, bright fluorescent tubes.
  - Glass, steam and smoke get a big realism boost from volumetric FogVolumes with emission inside booths.

### Gaps
- No manufacturer data was found for Kettenkarussell rotor speed, chain angle or rotor diameter. The values above are own physics estimates consistent with the 16 m and 19 m footprints.
- Carousel (Pferdekarussell) rotation speed and horse stroke are not sourced.
- Festoon bulb spacing and the lumen of real Kirmes LED strings are not sourced.
- No CC0 or MIT 3D models of German Kirmes booths, rides or Schwenkgrills were found.
- docs.godotengine.org was not fetchable. Godot facts come from the 4.5 class XML and docs .rst sources on GitHub.

---

## 5. Atmosphere: fog, height fog, sun shafts, aerial perspective, SDFGI/SSAO/SSIL, AgX/exposure

### Takeaway
For a 2.5 km summer world:
- Exponential depth fog at very low density (~0.0003–0.0006) with **Aerial Perspective 0.5–1.0** (fog colour taken from the sky) and a little **Sun Scatter**.
- A thin volumetric fog with forward-scattering anisotropy (0.6–0.8) and `length` 64–128 m for near sun shafts.
- Local FogVolumes for lake mist and booth smoke.
- AgX tonemapping. `tonemap_white` is ignored with AgX.
- SDFGI with 4 cascades, plus SSAO. SSIL is optional.

The existing `reddit_realism.md` covers SDFGI and AgX background. Below are the exact 4.5 defaults and semantics.

### Cited Findings
- Environment defaults (4.5): `fog_mode` 0 (exponential), `fog_density` 0.01, `fog_aerial_perspective` 0.0, `fog_sun_scatter` 0.0, `fog_sky_affect` 1.0, `fog_height` 0.0, `fog_height_density` 0.0, `fog_depth_begin` 10, `fog_depth_end` 100, `fog_light_color` (0.518, 0.553, 0.608). — [Environment.xml 4.5](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- `fog_aerial_perspective`: "blends between the fog's color and the color of the background Sky, as read from the radiance cubemap… useful to simulate aerial perspective in large scenes with low density fog… not very useful for high-density fog… Must have background_mode set to BG_SKY". The docs add that it "can be used in large open world levels to provide a better sense of depth, or to avoid color discontinuities between the sky and fog colors". If both are > 0, sun scatter is applied on top of aerial perspective. — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml); [environment_and_post_processing.rst 4.5](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/environment_and_post_processing.rst)
- `fog_sun_scatter` "renders the scene's directional light(s) in the fog color depending on the view angle… the sun is 'piercing' through the fog". `fog_height_density` is negative to make fog increase with height. — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- Volumetric fog defaults: `density` 0.05, `albedo` white, `emission` black, `anisotropy` 0.2, `length` 64.0, `detail_spread` 2.0, `gi_inject` 1.0, `ambient_inject` 0.0, `sky_affect` 1.0, temporal reprojection on (0.9).
  - Anisotropy: "Fog and mist scatter light slightly forward".
  - Length: "For best quality fog, keep this as low as possible".
  - GI inject only takes VoxelGI and SDFGI into account.
  
  — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- Volumetric fog has a finite range, so "enable both non-volumetric fog and volumetric fog at the same time". Because it is single-scattering only, "fog tends to need a little bit of emission to soften the harsh shadows". It can cause banding at higher densities. FogVolume textures should be 64³ or lower. Volumetric fog is Forward+ only. — [godot-docs 4.5 volumetric_fog.rst](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/volumetric_fog.rst)
- FogVolume `height_falloff`: high = sharp, low = smooth, 0 = uniform. Negative density subtracts fog (for example, clear fog inside tents). — [volumetric_fog.rst](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/volumetric_fog.rst)
- Tonemap: `tonemap_white` "For photorealistic lighting, recommended values are between 6.0 and 8.0… **ignored when using TONE_MAPPER_LINEAR or TONE_MAPPER_AGX**". — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- SDFGI defaults: `cascades` 4, `min_cell_size` 0.2, `cascade0_distance` 12.8, `max_distance` 204.8, `bounce_feedback` 0.5, `y_scale` 1 (enum: 75%), `use_occlusion` false, `read_sky_light` true. A lower min cell size "can cause stuttering when the camera moves fast". — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- SSAO defaults: radius 1.0, intensity 2.0, power 1.5, detail 0.5, horizon 0.06. SSIL defaults: radius 5.0, intensity 1.0. A larger SSIL radius can give "long spikes surrounding light sources". — [Environment.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/Environment.xml)
- `CameraAttributesPhysical` is recommended "when physical accuracy is important, such as for photorealistic rendering". Put CameraAttributes on the Camera3D rather than on the WorldEnvironment. — [environment_and_post_processing.rst](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/environment_and_post_processing.rst)

### Inferences
**Starting presets** (own values derived from the semantics above; tune by eye).

Exponential fog maths: `fog = 1 - exp(-density·d)`. Density 0.00045 gives about 36% at 1 km and 59% at 2 km, which is hazy summer air.

**Day preset:**
- Fog: `fog_mode` Exponential, `fog_density` 0.0003–0.0006, `fog_aerial_perspective` 0.7–1.0, `fog_sun_scatter` 0.1–0.3, `fog_sky_affect` 0.0–0.2.
- Volumetric fog: density 0.002–0.006, anisotropy 0.6–0.75, length 96–128, detail_spread 2–3, `ambient_inject` 0.2–0.4, emission very dark blue-grey (0.02), `light_volumetric_fog_energy` 1 on the sun and 0 on all fair lights.
- Exposure and GI: AgX with `tonemap_exposure` ≈ 1.0 (use CameraAttributesPractical auto-exposure gently instead of hand exposure), SDFGI 4 cascades, `min_cell_size` 0.2–0.4, `y_scale` 75%, `bounce_feedback` 0.3–0.5, half-res GI, SSAO radius 1.0–1.5 / intensity 1.5–2.0 (helps grass/terrain contact).

**Evening / night fair preset:**
- Fog: `fog_density` 0.0008–0.0015, volumetric density 0.01–0.02, anisotropy 0.5.
- Fair lights: 3–6 "hero" lights with fog energy 1–3 so beams show in the haze above the Kirmes. Ferris wheel bulbs glow through the haze via emission + glow.
- Glow: strong glow on Additive/Screen (threshold ~1.0).

**Lake at dawn:**
- A FogVolume box 200 × 8 × 200 m over the water, density 0.05–0.1, `height_falloff` 0.5–1.0, light-grey albedo, slight emission.

Avoid volumetric banding by keeping density low, using the default `volume_depth` and temporal reprojection, and adding film grain (see `github_godot.md` Q7).

### Gaps
- No outdoor-specific numeric presets from official Godot sources exist. All numbers above are derived values, not quotes.
- AgX `white`/`contrast` controls (PR #106940) exist, but which release they landed in was not verified (noted in the existing `reddit_realism.md`).
- No 4.6+ atmosphere features were verified. Any SSR rewrite is reported only by a third party in the existing note.

---

## 6. Characters: user's links, Mixamo terms, Rocketbox professions, MPFB2 via bpy, dressing via BoneAttachment3D

### Takeaway
None of the user's links gives realistic, licence-clean 3D vendors:
- **itch.io** free character assets are mostly stylized or low-poly. CC0 options are Quaternius, plewr and Craftix; the realistic ones found are paid.
- **CraftPix** freebies are mostly 2D and forbid redistributing source files.
- **Eneba** is a shop article listing games with character creators (inspiration only, no assets).
- **Mixamo** is royalty-free inside games but requires an Adobe login and forbids standalone redistribution, so raw FBX must **not** go into a public GitHub repo.

The licence-clean path:
- **Microsoft Rocketbox (MIT)**: 117 avatar folders, including **Chef_Female_01** (verified: white chef jacket, long white apron, white cap), Gardener, Delivery, Construction and Party outfits, plus casual adults.
- **MPFB2 (CC0 output)**, scripted with `bpy` from PyPI (versions up to 5.3.1 available), for custom body types (the "funny" vendors).
- Procedural aprons, hats and props attached with BoneAttachment3D, or re-skinned in Blender.

### Cited Findings
**Rocketbox avatar list** (verified via blob-less `git clone` of microsoft/Microsoft-Rocketbox, `git ls-tree`, 2026-12-14). There are 117 folders with FBX under `Assets/Avatars/`:
- **Adults:** Female_Adult_01–17, Male_Adult_01–21, Female_Party_01–02.
- **Children:** Female_Child_01–02, Male_Child_01–02.
- **Professions:**

  | Profession | Folders |
  |---|---|
  | Business | Female_01–04, Male_01–07 |
  | **Chef** | **Chef_Female_01** (only chef) |
  | Construction | Female_01, Male_01–08 |
  | **Delivery** | **Delivery_Male_01** |
  | Party | Female_Party_01–02 |
  | Fire | Female_01–03, Male_01–07 |
  | **Gardener** | **Gardener_Male_01** |
  | Medical | Female_01–03, Male_01–05 |
  | Military | Female_01–02, Male_01–06 |
  | Pilot | Female_01–02, Male_01–03 |
  | Police | Female_01, Male_01–07 |
  | Security | Female_01, Male_01 |
  | Sports | Female_01–02, Male_01–04 |
  | **Wood** | **Wood_Male_01** |

- **No** waiter, male chef, butcher, vendor-with-apron (besides the chef), or Tracht/Dirndl avatars exist.

— [Microsoft-Rocketbox Assets/Avatars](https://github.com/microsoft/Microsoft-Rocketbox/tree/master/Assets/Avatars)

- Files per avatar:
  - `Export/<Name>.fbx` and `Export/<Name>_facial.fbx`;
  - `Textures/f110_body_color|normal|specular.tga` and `f110_head_*` (Chef_Female_01);
  - `m106_*` plus `m106_opacity_color.tga` (Gardener_Male_01);
  - a 1280×720 preview `<Name>.png`.
  
  The Chef_Female_01 preview shows a white double-breasted chef jacket, a long white apron to the shins, a white cap and black shoes (own inspection of the preview image). — [Chef_Female_01 preview](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Avatars/Professions/Chef_Female_01/Chef_Female_01.png)
- Rocketbox is MIT ("Copyright (c) 2020 Microsoft"), with 417 animations added in 2022. Godot import needs a spec/gloss → roughness conversion. — [existing humans.md](../Realistische%203D%20Assets%20und%20Technik/humans.md); [Rocketbox LICENSE](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/LICENSE.md)

**MPFB2 (MakeHuman Plugin for Blender):**
- Code is GPLv3; bundled assets and output are CC0. It requires Blender ≥ 4.2. It exports glTF, FBX, USD and Alembic. — [CG Channel 2025](https://www.cgchannel.com/2025/03/check-out-open-source-blender-character-generation-plugin-mpfb-2) (search snippet); [humans.md](../Realistische%203D%20Assets%20und%20Technik/humans.md)
- Scripting API (repo `script_samples/`, 10 samples including `10_complete_character_export_fbx.py`):
  - `HumanService.create_human()`;
  - `HumanObjectProperties.set_value("gender", 1.0, entity_reference=human)` (also `african`, `asian`, `caucasian`, …);
  - `TargetService.reapply_macro_details(human)`;
  - `HumanService.set_character_skin(path, basemesh, skin_type="GAMEENGINE")`;
  - `HumanService.add_builtin_rig(basemesh, "game_engine")`;
  - `HumanService.add_mhclo_asset(path, basemesh, asset_type="Clothes", material_type="GAMEENGINE")`;
  - `ExportService.create_character_copy(...)` + `bake_modifiers_remove_helpers(...)`, then `bpy.ops.export_scene.fbx(...)`.
  
  Scripts must use a `dynamic_import` quirk because extensions live at unknown module paths. Skins, eyes, hair and clothes need the **`makehuman_system_assets` pack** ("Skipping … not found (makehuman_system_assets pack required)"). — [mpfb2 script_samples](https://github.com/makehumancommunity/mpfb2/tree/master/script_samples)
- `RandomizationService` creates seeded random phenotypes from a spec. Macro dict: gender, age, muscle, weight, proportions, height, cupsize, firmness, race mix. Distributions: flat, bell, pyramid, peak. Age anchors: baby, child, young, old. — [mpfb2 docs/services/randomizationservice.md](https://github.com/makehumancommunity/mpfb2/blob/master/docs/services/randomizationservice.md)
- `bpy` is on PyPI (`pip index versions bpy` → 5.3.1, 5.3.0, 5.2.x, 5.1.x; own check 2026-12-14).
- Earlier sessions found static.makehumancommunity.org blocked from this container, which is where the asset pack is hosted. — [humans.md](../Realistische%203D%20Assets%20und%20Technik/humans.md)

**Mixamo (Adobe):**
- Official FAQ as quoted by others: characters and animations can be used "royalty free for personal, commercial, and non-profit projects", including films and video games. — [itch.io post quoting the FAQ](https://itch.io/post/113301) (search snippet)
- Embedded use only: "as long as they are embedded and you are not selling only the characters or animation data". An older Adobe-staff post says you may not "distribute the files to customers or non-team members". Putting Mixamo files in an asset-store package is probably against the terms. Credit is not required. — [Adobe community Mixamo FAQ](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775); [Unity discussions](https://discussions.unity.com/t/asset-rejected-due-to-licenses-required-for-third-party-assets/871153) (search snippets)
- Separate "Additional Terms" on AI/ML exist but could not be read. — [Adobe community](https://community.adobe.com/questions-696/commercial-use-of-mixamo-characters-in-ai-generated-videos-grok-imagine-1656292) (search snippet)

**CraftPix freebies:**
- Commercial use allowed; "no attribution or link back… required"; selling games with the assets allowed.
- Reselling or redistributing "the art source files… or slightly modified version" is prohibited.

— [itch.io posts quoting the licence](https://itch.io/post/5266050) (search snippets; craftpix.net/file-licenses not fetchable here)

**itch.io free character assets:**
- CC0 and rigged: "Universal Base Characters" by Quaternius ("CC0 License", compatible with the Universal Animation Library); plewr "3D Rigged Character" (CC0, low poly, `characterRIGGED.glb`); Craftix "Adventurers" (CC0, stylized).
- Realistic PBR humans found (oudarya "Ravi" $5, "Henry" $9.99) are **paid**.
- Kenney psx character: rigged, but PSX style.

— [quaternius.itch.io/universal-base-characters](https://quaternius.itch.io/universal-base-characters); [plewr.itch.io/3d-rigged-character](https://plewr.itch.io/3d-rigged-character); [craftix.itch.io/adventurers](https://craftix.itch.io/adventurers); [oudarya.itch.io/ravi](https://oudarya.itch.io/ravi) (search snippets; itch.io not fetchable here)

**Eneba** "Spiele mit Charaktererstellung" is an editorial shop article. Games named include Cyberpunk 2077 ("Gritty Cybernetic Body Modification"), Dragon Age: Inquisition and Dragon Age: The Veilguard ("Modern, Stylish Heroic Character Creator"). — [Eneba hub](https://www.eneba.com/hub/?p=35847) (search snippet)

**BoneAttachment3D (4.5):**
- `bone_name`; `override_pose` (default false, which always follows the bone); `use_external_skeleton` + `external_skeleton` when the attachment is not a child of the Skeleton3D. — [BoneAttachment3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5/doc/classes/BoneAttachment3D.xml)

### Inferences
**Licence decisions:**
- **Rocketbox, MPFB2 output, Quaternius: use.** These are fine in a public repo (MIT or CC0); credit Microsoft (MIT notice).
- **Mixamo: avoid in the public repo.** Raw FBX in a public GitHub repo would let anyone extract the files, which is exactly the standalone redistribution the terms forbid. It also requires an Adobe ID. If used at all, keep the files in a private or ignored folder and ship them only inside the exported `.pck`. Recommendation: skip it, because Rocketbox already has 417 clips.
- **CraftPix: avoid.** Raw files cannot go into a public repo, and it is mostly 2D anyway.

**Cast list from Rocketbox + procedural clothing:**

| Role | Base avatar | Changes |
|---|---|---|
| Wurstbraterin am Schwenkgrill | Chef_Female_01 as is | Swap the cap for a Kopftuch or baseball cap |
| Second cook | Chef_Female_01 | Retint the jacket |
| Male Bratwurst cook | Male_Adult_* (a heavier one) | Skinned apron + white paper chef hat (Schiffchen) via BoneAttachment3D on the head bone |
| Popcorn / Zuckerwatte seller | Female_Adult_* or Male_Adult_* | Striped short apron + paper cap |
| Schießbuden-Besitzer | Male_Adult_* | Waistcoat-coloured retint, cigarette prop |
| Farm festival | Gardener_Male_01, Wood_Male_01 | Farmer or forester as is |
| Delivery and setup | Delivery_Male_01, Construction_* | Beer delivery, Kirmes setup crew, Dixi service crew |
| Lake lifeguard | Sports_* | As is |
| Wine festival "Weinkönigin" | Female_Party_* | Sash |

**Aprons:**
- Do not use rigid BoneAttachment3D for an apron; it would clip with the legs while walking. Model it in Blender (or with MPFB's MakeClothes / `add_mhclo_asset`) and weight-transfer it from the body (Data Transfer modifier, vertex groups). Export it as an extra skinned MeshInstance3D sharing the avatar's Skeleton3D.
- Procedural textures: white/striped cotton, stains (mustard, grease) via an AI-generated decal atlas.

**Rigid attachments** with BoneAttachment3D (`bone_name` = the Biped head/hand bone names in the Rocketbox skeleton, for example "Bip01 Head" / "Bip01 R Hand"; check the actual names after import):
- Chef hats, paper caps, glasses, cigarettes.
- Grill tongs, popcorn scoop, candy-floss stick, beer glass, airgun.

Hand props need a "hold" pose. Rocketbox has idle/talk clips; add a simple turning-sausages loop as an additive upper-body animation (procedural wrist rotation ±40° at 0.5 Hz).

**"Funny but realistic":**
- Get the humour from proportions within realistic limits, via MPFB phenotype: weight 0.8–1.0, age old, muscle low for the jolly Bratwurst-Opa; very tall and thin for the Schießbude guy.
- Add exaggerated idle behaviours: yawning, eating their own sausage, waving the tongs, arguing with the neighbour booth. Add voice barks and props (oversized mustard bottle, sweat-stained cap).
- Do not use cartoon geometry.

**Character creator idea (inspired by the Eneba list):** expose the MPFB macro sliders (gender, age, weight, muscle, height) plus 3–4 Rocketbox outfit textures as a simple "Schausteller" creator. MPFB's `RandomizationService` with bell distribution and deviation ≈ 0.15 gives plausible crowd variety.

### Gaps
- Mixamo's current official FAQ and Terms (helpx.adobe.com, community.adobe.com) could not be read directly. Whether the AI/ML "Additional Terms" affect game use is unverified, and so is whether Adobe ID login is still mandatory (assumed from common knowledge).
- Not verified: whether MPFB2 runs inside the pip `bpy` module headless (it is a Blender extension needing installation into that bpy's extension repo), and whether the `makehuman_system_assets` pack can be downloaded from this container.
- Only the Chef and Gardener previews were inspected. Other Rocketbox outfits were not viewed.
- The exact Rocketbox bone names in Godot after import were not checked here; see humans.md for the BoneMap notes.
- The CraftPix licence text and the itch.io pages were read only via search snippets.

---

## 7. Community tips (Reddit, YouTube, TikTok, X, forums) on photoreal Godot outdoors

### Takeaway
Reddit, TikTok and X content was not directly readable; searches returned no Reddit threads. The consistent advice from Godot forum and doc snippets:
- Use an autoshader/slope texturing base plus hand-painted detail.
- Normal maps everywhere.
- Rocks, logs and debris to hide ground textures.
- Low-density fog with aerial perspective.
- Accept that "photoreal is not one click".

The YouTube references that matter are the Ghost of Tsushima GDC grass talk and SimonDev's grass video, both cited by GodotGrass.

### Cited Findings
- Godot forum: normal mapping is the first tool to give flat terrain "an illusion of bumpiness". — [Godot forum: Roads and flat terrain](https://forum.godotengine.org/t/roads-and-flat-terrain/143178) (search snippet)
- Godot forum thread "Tips for creating a landscape in Godot" exists (content not read). — [Godot forum](https://forum.godotengine.org/t/tips-for-creating-a-landscape-in-godot/77845)
- Rocks, trees and logs do much of the work of making ground feel real; some textures look poor tiled at landscape scale. — [Unity discussions](https://discussions.unity.com/t/the-great-grass-dilemma/770055) (search snippet)
- YouTube references used by GodotGrass:
  - SimonDev, "How do Major Video Games Render Grass?" (2023) — [YouTube](https://www.youtube.com/watch?v=bp7REZBV4P4)
  - Eric Wohllaib, "Procedural Grass in 'Ghost of Tsushima'", GDC 2021 — [YouTube](https://www.youtube.com/watch?v=Ibe1JBF5i5Y)
  
  — [GodotGrass README](https://github.com/2Retr0/GodotGrass)
- "Creating a photorealistic scene is not something that can be done in 1 click"; use an HDR sky outdoors and volumetric fog unless the scene should be very clear. — [Godot forum, via existing reddit_realism.md](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219)
- Ground pitfall: inconsistent normal maps across adjacent terrain chunks. — [kronis.dev](https://blog.kronis.dev/blog/terrains-in-godot-not-quite-ready-yet/) (search snippet)

### Inferences
Priority order for the user's complaints (own synthesis):
1. **Ground:** apply the Q1 recipe (height blend + mask jitter + detiling + dual scale + macro colour map), or move to Terrain3D.
2. **Grass:** match grass colour to terrain colour and use per-blade LOD fade.
3. **Trees:** spherical normals + alpha-to-coverage with MSAA 2× + backlight + 3-level wind.
4. **Lights:** HDR emissive bulbs + glow + about 1 real light per 6–10 m + emissive ground decals.
5. **Atmosphere:** low exponential fog with aerial perspective + thin forward-scattering volumetrics.
6. **Set dressing:** litter, rocks, puddles and paths at the Kirmes.

Each step is independently testable with screenshots from fixed camera positions (before/after).

### Gaps
- No Reddit, TikTok or X posts were accessible (reddit.com and others not reachable or not returned by search). Community sentiment there is unverified.
- No YouTube video transcripts were read. Only titles and URLs cited by GodotGrass are listed.
