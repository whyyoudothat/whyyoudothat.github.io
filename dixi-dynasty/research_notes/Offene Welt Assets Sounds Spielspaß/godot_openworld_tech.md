# Godot 4.5 Open-World Techniques and Permissive Code for "Dixi Dynasty" (procedural, GDScript-built at runtime)

Research date: 2026-12-10. Target: Godot 4.5.1, Forward+ (the project's `project.godot` uses `renderer/rendering_method="forward_plus"`).
Network note: from this build machine only github.com / raw.githubusercontent.com (and release-assets.githubusercontent.com via redirect) were reachable. docs.godotengine.org, godotengine.org, forum.godotengine.org, hexaquo.at and reddit were NOT reachable with WebFetch (DNS blocked). Godot documentation was therefore read from the official docs source repo (`github.com/godotengine/godot-docs`, branch `4.5`) via raw.githubusercontent.com.
All repos listed below were checked with `git ls-remote` (reachable on 2026-12-10). Licenses were read from each repo's LICENSE file on raw.githubusercontent.com.

### Verified repo / license table (quick reference)

| Purpose | Repo | License (verified file) | Notes |
|---|---|---|---|
| Terrain | https://github.com/TokisanGames/Terrain3D | MIT | v1.1.0-stable = Godot 4.5+; GDExtension (C++), binaries for Win/Linux/macOS/Android, no Web |
| Terrain (alt, GDScript) | https://github.com/Zylann/godot_heightmap_plugin | MIT | pure GDScript HTerrain; branches 1.x for Godot 4 |
| Roads | https://github.com/TheDuckCow/godot-road-generator | MIT | spline road meshes |
| Sky / day-night | https://github.com/TokisanGames/Sky3D | MIT | tags up to v2.1.0; Godot 4.3+, all renderers |
| Volumetric clouds | https://github.com/Bonkahe/SunshineClouds2 | MIT | Compositor-based volumetric clouds |
| Volumetric clouds (demo) | https://github.com/clayjohn/godot-volumetric-cloud-demo | MIT (Godot-style MIT text) | sky-shader clouds by Godot rendering lead |
| Grass (GPU, Ghost-of-Tsushima style) | https://github.com/2Retr0/GodotGrass | MIT | MultiMesh blades, wind, clumping, tile LOD |
| Grass (painter/addon) | https://github.com/IcterusGames/SimpleGrassTextured | MIT | Godot 4 grass addon |
| Scatter | https://github.com/HungryProton/scatter | MIT | procedural scattering (ProtonScatter) |
| Foliage painter | https://github.com/dreadpon/godot_spatial_gardener | MIT | editor-centric |
| Impostors (Godot 4) | https://github.com/zhangjt93/godot-imposter | Unlicense (public domain) | octahedral impostor baker, verified on 4.5.beta5 |
| Impostors (original) | https://github.com/wojtekpil/Godot-Octahedral-Impostors | MIT | Godot 3 only |
| Impostors (avoid) | https://github.com/hdrsniped/octahedral-impostor-lod-godot | custom "Octahedral Impostor LOD License" | not MIT/CC0 |
| VAT crowds | https://github.com/antzGames/Godot_Vertex_Animation_Textures_Plugin | MIT | MultiMeshInstance3D + VAT |
| VAT crowds | https://github.com/antzGames/OpenVAT-for-Godot | MIT | OpenVAT importer node |
| VAT shaders | https://github.com/G4ND44/Godot_VAT3 | MIT | SideFX Labs VAT3 port |
| Vehicle (arcade) | https://github.com/KenneyNL/Starter-Kit-Racing | MIT (assets CC0) | Godot 4.6 template, arcade controls |
| Vehicle (raycast RigidBody) | https://github.com/DAShoe1/Godot-Easy-Vehicle-Physics | MIT | Godot 4.2+ |
| Vehicle (sim) | https://github.com/Dechode/Godot-Advanced-Vehicle | MIT | sim-style |
| Ocean FFT | https://github.com/2Retr0/GodotOceanWaves | MIT | compute-shader FFT ocean |
| Ocean FFT | https://github.com/tessarakkt/godot4-oceanfft | MIT | FFT ocean + buoyancy |
| Rivers/water | https://github.com/Arnklit/Waterways | MIT | has a `godot4_5_1` branch |
| Dirt painting (reference only) | https://github.com/alfredbaudisch/GodotRuntimeTextureSplatMapPainting | NO LICENSE FILE | do not copy code; technique reference only |

---

## 1. Terrain: Terrain3D install from GitHub release + use fully from code; alternatives

### Takeaway
Terrain3D v1.1.0-stable (MIT) downloads fine with curl from GitHub release assets on this machine, loads in Godot 4.5.1, and can be created, filled from a noise heightmap, textured and populated with instanced meshes entirely from GDScript (verified headless). It is a GDExtension, so it works for desktop exports but not for Web exports.

### Cited Findings
- Latest Terrain3D release is v1.1.0 (30 Oct, "Latest"), supporting Godot 4.5 to 4.8+; v1.0.2 supports 4.4–4.7; asset zip named `Terrain3D_v1.1.0-stable.zip` — [Terrain3D releases](https://github.com/TokisanGames/Terrain3D/releases)
- Tags on the repo include `v1.0.0-stable`, `v1.0.1-stable`, `v1.0.2-stable`, `v1.1.0-rc1`, `v1.1.0-stable` (verified with `git ls-remote --tags`) — [Terrain3D repo](https://github.com/TokisanGames/Terrain3D)
- Download test (own test, 2026-12-10): `curl -L https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip` with `SSL_CERT_FILE=/root/.ccr/ca-bundle.crt` returned HTTP 200 and 45,665,295 bytes (valid zip), redirected to `release-assets.githubusercontent.com`. Guessing wrong asset names gives 404. The GitHub HTML releases page and `api.github.com` return 403 from this machine (repo not attached to session), so the exact asset filename must be known in advance (it is `Terrain3D_v<ver>-stable.zip` for v1.1.0). — [Terrain3D release asset](https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip)
- Zip contents: `addons/terrain_3d/` with `bin/libterrain.linux.{debug,release}.x86_64.so`, `libterrain.windows.release.x86_64.dll`, macOS frameworks, Android; `terrain.gdextension` has `compatibility_minimum = 4.5`; no web/wasm entry; `addons/terrain_3d/LICENSE.txt` is MIT ("Copyright (c) 2023-2026 Cory Petkovsek, Roope Palmroos, and Contributors") — [Terrain3D release zip](https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip)
- The release ships an official fully code-generated demo (`demo/src/CodeGenerated.gd`): creates `Terrain3D.new()`, sets `terrain.material.auto_shader_enabled = true`, `set_shader_param("auto_slope", 10)`, `set_shader_param("blend_sharpness", .975)`, assigns `Terrain3DTextureAsset`s via `terrain.assets.set_texture_asset(i, ta)`, sets `terrain.region_size = Terrain3D.SIZE_1024`, imports a 2048² `Image.FORMAT_RF` noise heightmap with `terrain.data.import_images([img, null, null], Vector3(-1024,0,-1024), 0.0, 150.0)`, reads heights with `terrain.data.get_height(pos)` and adds foliage via `terrain.instancer.add_transforms(0, xforms)`. Texture assets are packed: albedo RGB + height in alpha, normal RGB + roughness in alpha; `uv_scale` 0.02–0.03. Mesh assets: `Terrain3DMeshAsset.set_generated_type(TYPE_TEXTURE_CARD)`, `height_offset = 0.5`, `lod0_range = 128.0` — [Terrain3D CodeGenerated.gd in release zip](https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip)
- Own headless test with the downloaded `Godot_v4.5.1-stable_linux.x86_64` (after `--import` so `.godot/extension_list.cfg` registers the extension): `ClassDB.class_exists("Terrain3D") == true`; `terrain.data` is `null` immediately after `add_child()` and becomes valid after one `await process_frame`; importing a 512×512 RF heightmap with `region_size = 256` took 32 ms and produced 4 regions; `get_height()` returned correct values; default `collision.mode` = 1, `mesh_size` 48, `mesh_lods` 7. A warning appears unless `free_editor_textures = false` (assets not saved to file), and an error "Cannot find clipmap target or active camera … Set manually with set_clipmap_target() or set_camera()" appears without a camera — [own test using Terrain3D v1.1.0](https://github.com/TokisanGames/Terrain3D)
- Alternative pure-GDScript terrain: Zylann's HTerrain (MIT, "Copyright (c) 2016-2020 Marc Gilleron"), branches `1.0`, `1.2` etc. — [godot_heightmap_plugin](https://github.com/Zylann/godot_heightmap_plugin)
- Anti-tiling options for Godot 4 shaders: "Stochastic Texture Hex-Tiling (Mikkelsen's Adaptation)" (direct port of Mikkelsen's hex-tile demo with contrast ramp instead of histogram preservation), "Triplanar Stochastic Terrain Shader" (no UVs needed), "Hextiling triplanar terrain", "Stochastic Filter for Hiding Texture Tiling" (Godot 4.x) — [godotshaders hex-tiling](https://godotshaders.com/shader/stochastic-hex-tiling-mikkelsens-adaptation/), [Triplanar Stochastic Terrain](https://godotshaders.com/shader/triplanar-stochastic-terrain-shader/), [Hextiling triplanar terrain](https://godotshaders.com/shader/hextiling-triplanar-terrain/); technique origin: Heitz & Deliot "Procedural Stochastic Texturing by Tiling and Blending" — [Jason Booth, Stochastic Texturing](https://medium.com/@jasonbooth_86226/stochastic-texturing-3c2e58d76a14)
- An asset-library "Terrain Shader" (split texturing + stochastic + triplanar for Godot 4) is Apache-2.0 (permissive, commercial OK, attribution/NOTICE required) — [Godot Asset Library asset 1514 per search snippet](https://godotengine.org/asset-library/asset/1514)
- Road meshes: TheDuckCow godot-road-generator, MIT ("Copyright (c) 2025 Moo-Ack! Productions") — [godot-road-generator](https://github.com/TheDuckCow/godot-road-generator)

### Inferences
- Install script (build machine, reproducible, verified URL):
```bash
export SSL_CERT_FILE=/root/.ccr/ca-bundle.crt
curl -fL -o /tmp/t3d.zip https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip
unzip -o /tmp/t3d.zip 'addons/*' -d "$PROJECT_DIR"     # only addons/, skip demo/
godot --headless --path "$PROJECT_DIR" --import          # registers .gdextension (may print a crash backtrace on exit; extension_list.cfg is still written)
```
- Runtime creation pattern (adapted from official CodeGenerated.gd + own test). Use `ClassDB.instantiate("Terrain3D")` if the game must still parse when the addon is missing:
```gdscript
var terrain := Terrain3D.new()
terrain.free_editor_textures = false
terrain.region_size = Terrain3D.SIZE_1024      # or 256/512 for a village-scale map
add_child(terrain)
await get_tree().process_frame                 # terrain.data is null until then
terrain.set_camera(player_camera)              # or set_clipmap_target(player)
terrain.material.auto_shader_enabled = true    # slope-based rock/grass blend
terrain.material.set_shader_param("auto_slope", 10)
terrain.assets.set_texture_asset(0, grass_ta)  # albedo+height(A), normal+roughness(A)
terrain.assets.set_texture_asset(1, dirt_ta)
terrain.data.import_images([height_img_RF, null, null], Vector3(-1024,0,-1024), 0.0, 60.0)
# flatten zones (festival ground, stadium, rest stop, harbor quay): write heights before import, or terrain.data.set_height(pos, h) then terrain.data.update_maps()
```
- For roads/paths on Terrain3D, paint the control map (texture ID 2 = asphalt, 3 = gravel/trampled grass) along a Curve3D in the heightmap import step, and flatten heights along the spline; for asphalt with curbs use ribbon meshes (sweep a cross-section along `Curve3D.sample_baked_with_rotation()`) placed 2–5 cm above terrain with a `render_priority`/decal-like blend. The road-generator addon (MIT) is an option, but it is editor-oriented; verify its runtime API before depending on it.
- Fallback custom terrain (if a GDExtension is undesirable): 64×64 m chunks built with `SurfaceTool`/`ArrayMesh` at 1 m spacing (65×65 verts), 3 LODs via `GeometryInstance3D.visibility_range_*`, `HeightMapShape3D` collision per chunk, and a splat shader sampling an RGBA control texture. A compact stochastic-sampling helper (own code, Heitz/Deliot-style "3 random-offset samples on a triangle grid"):
```glsl
vec2 hash2(vec2 p){ return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453); }
vec4 stochastic(sampler2D tex, vec2 uv){
	vec2 skew = mat2(vec2(1.0,0.0), vec2(-0.57735027,1.15470054)) * (uv*3.4641016);
	vec2 base = floor(skew); vec3 t = vec3(fract(skew), 0.0); t.z = 1.0 - t.x - t.y;
	vec3 w; vec2 v1, v2, v3;
	if (t.z > 0.0){ w = vec3(t.z, t.y, t.x); v1 = base; v2 = base + vec2(0,1); v3 = base + vec2(1,0); }
	else { w = vec3(-t.z, 1.0-t.y, 1.0-t.x); v1 = base + vec2(1,1); v2 = base + vec2(1,0); v3 = base + vec2(0,1); }
	vec2 dx = dFdx(uv), dy = dFdy(uv);
	return w.x*textureGrad(tex, uv+hash2(v1), dx, dy) + w.y*textureGrad(tex, uv+hash2(v2), dx, dy) + w.z*textureGrad(tex, uv+hash2(v3), dx, dy);
}
```
  Cheaper alternative used by many terrains: blend the same texture at two scales (uv and uv*0.27) with a low-frequency noise mask, plus macro-variation tint from a 1 px/m noise texture. Terrain3D already has built-in macro variation and texture detiling parameters (verify parameter names in its docs).

### Gaps
- Terrain3D online docs (terrain3d.readthedocs.io) were not reachable; property names beyond those in CodeGenerated.gd and the own test (e.g. exact detiling uniform names, collision enum names) are unverified.
- Licenses of individual godotshaders.com shaders were not verified (site default license choices vary per shader: check each page before copying).
- Whether the GitHub releases HTML/API becomes reachable if the repo is attached with `add_repo` was not tested; direct asset URLs already work.

---

## 2. Dense realistic grass (MultiMesh chunks, wind, distance fade, colour variation)

### Takeaway
Use GPU-instanced MultiMesh tiles that follow the player (2Retr0/GodotGrass, MIT, is the best reference implementation: Ghost-of-Tsushima-style blades, scrolling-noise wind, clumping, tile LOD); fade blades out with distance and use per-instance/world-noise colour variation.

### Cited Findings
- GodotGrass: "Individual blades of grass are generated with GPU instancing via Godot's MultiMeshInstance node"; colour mixes a base and tip colour along the blade; blade normals are bent horizontally for a rounder look; blades perpendicular to the camera are widened in view space (Ghost of Tsushima); a cellular-noise "clumping factor" groups blade rotation; wind = scrolling Perlin noise sampled at different frequencies for wind direction (rotation offset) and strength (bend) plus a high-frequency low-amplitude flutter; LOD is tile-based by density, and the author notes "LOD swapping is very noticeable due to the tiled nature… Tile fade-in or seeded random blade placement can possibly alleviate this" — [2Retr0/GodotGrass README](https://github.com/2Retr0/GodotGrass) (MIT, "Copyright (c) 2024 Ethan Truong")
- SimpleGrassTextured: "This plugin for Godot 4 allows you to add grass and plants to your scene in a simple way" (MIT) — [SimpleGrassTextured](https://github.com/IcterusGames/SimpleGrassTextured)
- ProtonScatter (MIT) and Spatial Gardener (MIT, "Copyright (c) 2022 Greg Woods") are scattering/painting addons — [scatter](https://github.com/HungryProton/scatter), [godot_spatial_gardener](https://github.com/dreadpon/godot_spatial_gardener)
- Terrain3D has a built-in instancer with generated grass "texture cards" (`TYPE_TEXTURE_CARD`, `lod0_range`) fed by `terrain.instancer.add_transforms()` — [Terrain3D CodeGenerated.gd](https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip)
- A GodotFest 2025 talk ("Plants, Polygons and Pixels: large-scale vegetation rendering in Godot") covers scattering vegetation over an open world with LOD systems and impostors — [media.ccc.de GodotFest 2025](https://media.ccc.de/v/godotfest2025-plants-polygons-and-pixels-large-scale-vegetation-rendering-in-godot)

### Inferences
- Recommended layout (own design): ring of 16×16 m chunks within 40–60 m of the player; dense near chunks (≈ 30–60 blades/m² of 5–7-vertex blades or 6–10 cards/m² of crossed quads) and sparse far chunks; recycle MultiMeshInstance3D nodes as the player moves (re-fill `multimesh.buffer` with a single `PackedFloat32Array` assignment, which is far faster than per-instance `set_instance_transform`). Use `multimesh.use_colors = true` or `use_custom_data` for per-instance tint/height. Shadows off for grass (`cast_shadow = SHADOW_CASTING_SETTING_OFF`); rely on terrain AO and a darker base colour.
- Placement: sample height from Terrain3D `data.get_height()` or own heightfield; skip where the splat/control map says asphalt/gravel or inside festival-tent footprints; use a seeded RNG per chunk coordinate so chunks are deterministic (no popping on revisit).
- Grass shader core (own code, Godot 4 spatial):
```glsl
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;   // cheap foliage lighting
uniform vec3 base_col : source_color = vec3(0.10,0.16,0.04);
uniform vec3 tip_col  : source_color = vec3(0.45,0.55,0.20);
uniform sampler2D wind_noise : repeat_enable;   // tileable Perlin
uniform vec2 wind_dir = vec2(1.0, 0.3);
uniform float wind_speed = 0.06, wind_strength = 0.35;
uniform float fade_start = 35.0, fade_end = 55.0;
varying float h; varying vec3 wpos;
void vertex(){
	h = UV.y > 0.0 ? 1.0 - UV.y : 0.0;                    // 0 root .. 1 tip
	wpos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float n = texture(wind_noise, wpos.xz*0.02 + wind_dir*TIME*wind_speed).r;
	vec2 bend = normalize(wind_dir) * (n - 0.3) * wind_strength * h*h;
	bend += 0.03*h*vec2(sin(TIME*7.0 + wpos.x*3.0), cos(TIME*6.0 + wpos.z*3.0)); // flutter
	VERTEX.xz += (inverse(mat3(MODEL_MATRIX)) * vec3(bend.x,0.0,bend.y)).xz;
	float d = distance(wpos, CAMERA_POSITION_WORLD);
	VERTEX.y *= 1.0 - smoothstep(fade_start, fade_end, d);  // shrink into ground instead of alpha (no transparency cost)
}
void fragment(){
	float v = texture(wind_noise, wpos.xz*0.005).g;          // macro colour variation
	ALBEDO = mix(base_col, tip_col, h) * mix(0.8, 1.15, v) * COLOR.rgb;
	ROUGHNESS = 0.9; BACKLIGHT = vec3(0.25,0.3,0.1);
	AO = mix(0.4, 1.0, h); AO_LIGHT_AFFECT = 0.6;
}
```
  Shrinking blades by distance (instead of alpha fade) avoids transparency and the tile-pop artifact GodotGrass mentions; match far grass colour to the terrain albedo so the transition is invisible.
- Trampled grass at festival/campsite: drive a "trampled" mask texture (same painting tech as dirt, section 9) and scale blade height by it.

### Gaps
- No measured blade-count/FPS numbers for Godot 4.5 were found; performance must be profiled on target hardware.

---

## 3. Trees: wind sway, LOD, visibility ranges, octahedral impostors, far billboards

### Takeaway
Use the official Godot "Making trees" vertex-colour sway shader (in world space) as a base, mesh LOD + visibility ranges (Begin/End + margins, fade mode Dependencies for HLOD), and for far trees either octahedral impostors via zhangjt93/godot-imposter (Unlicense, Godot 4.x) or simple cross-billboard/impostor quads in a MultiMesh.

### Cited Findings
- Official tree shader: `render_mode depth_prepass_alpha, cull_disabled, world_vertex_coords;` — "There is no front/back culling (so leaves can be seen from both sides), and alpha prepass is used… for the sway effect, world coordinates are recommended, so the tree can be duplicated, moved, etc." Sway code: `float strength = COLOR.r * sway_strength; VERTEX.x += sin(VERTEX.x * sway_phase_len * 1.123 + TIME * sway_speed) * strength; VERTEX.y += sin(VERTEX.y * sway_phase_len + TIME * sway_speed * 1.12412) * strength; VERTEX.z += sin(VERTEX.z * sway_phase_len * 0.9123 + TIME * sway_speed * 1.3123) * strength;` with defaults `sway_speed = 1.0`, `sway_strength = 0.05`, `sway_phase_len = 8.0`; fragment sets `ROUGHNESS = 1.0` and `SSS_TRANSMITTANCE_COLOR = transmission` for back-lit leaves; trunk shader omits alpha (no prepass). The tutorial points to GPU Gems 3 (Crysis vegetation) for better sway — [Godot docs 4.5 "Making trees" (source)](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/shaders/making_trees.rst)
- Visibility ranges: properties Begin, Begin Margin, End, End Margin, Fade Mode; distance measured to "the center of the instance's AABB"; margins give hysteresis "This prevents LODs from popping back and forth too quickly". Fade modes: Disabled ("best performance as it doesn't force rendering to become transparent"), Self (alpha fade, performance impact), Dependencies ("intended for hierarchical LOD systems using Visibility parent") — [Godot docs 4.5 visibility_ranges.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/visibility_ranges.rst)
- zhangjt93/godot-imposter: "Imposter plugin for Godot 4.x… Simple implementation of octahedral impostors"; reuses/adapts wojtekpil's shaders; "Verified compatibility: Godot v4.5.beta5"; baking is done from an Imposter button in the 3D editor toolbar; baking resets the node transform. License file is the Unlicense ("free and unencumbered software released into the public domain") — [zhangjt93/godot-imposter](https://github.com/zhangjt93/godot-imposter)
- wojtekpil/Godot-Octahedral-Impostors (MIT) is the original Godot 3.2 implementation, not updated for Godot 4 — [wojtekpil repo](https://github.com/wojtekpil/Godot-Octahedral-Impostors); search summary of asset listings — [Godot Asset Library search results](https://godotengine.org/asset-library/asset/683)
- hdrsniped/octahedral-impostor-lod-godot bakes 144 views per object for Forward+/Mobile but its license is a custom "Octahedral Impostor LOD License" (asset page says Proprietary) — [hdrsniped repo](https://github.com/hdrsniped/octahedral-impostor-lod-godot)

### Inferences
- Improved world-space tree wind (own code; requires vertex colours R = branch/leaf flexibility, or derive from height if glTF trees have no vertex colours):
```glsl
uniform float trunk_bend = 0.015;   // whole-tree sway amplitude per metre of height
uniform float leaf_flutter = 0.04;
void vertex(){
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	vec3 origin = MODEL_MATRIX[3].xyz;
	float hgt = max(VERTEX.y, 0.0);
	float phase = dot(origin.xz, vec2(0.37, 0.71));                 // per-tree phase
	float gust = 0.6 + 0.4*sin(TIME*0.35 + origin.x*0.05);
	vec2 sway = vec2(sin(TIME*0.9 + phase), sin(TIME*0.7 + phase*1.3)*0.5) * trunk_bend * hgt*hgt * gust;
	float flex = COLOR.r;                                             // 0 = rigid
	vec3 flutter = vec3(sin(TIME*6.0 + wp.x*2.1), sin(TIME*7.3 + wp.y*1.7), sin(TIME*5.1 + wp.z*2.3)) * leaf_flutter * flex;
	VERTEX += (inverse(mat3(MODEL_MATRIX)) * vec3(sway.x, 0.0, sway.y)) + flutter;
}
```
  Without vertex colours, use `flex = smoothstep(trunk_height, tree_height, VERTEX.y)` and use a separate leaf material (glTF usually splits trunk/leaf materials).
- LOD chain from code (own): near: full mesh (Godot auto mesh LOD on import handles triangle reduction; `lod_bias` per instance), mid: `visibility_range_end = 120`, `end_margin = 10`; far: impostor/billboard MultiMesh `visibility_range_begin = 110`, `begin_margin = 10`, `end = 600`; use `VISIBILITY_RANGE_FADE_DEPENDENCIES` + `visibility_parent` when a whole grove becomes one HLOD mesh. Prefer fade mode Disabled (hysteresis only) for the bulk of trees because alpha fade forces transparent rendering during the transition.
- Far trees: a MultiMeshInstance3D of camera-facing quads with a 2×2/4×4 atlas of pre-rendered tree views (bake at runtime with a SubViewport + orthographic Camera3D once at load), shader `billboard`-style rotation around Y only, alpha scissor (`ALPHA_SCISSOR_THRESHOLD = 0.5`) instead of blending. Octahedral impostor baking in zhangjt93's addon is editor-driven; for a fully runtime pipeline, bake impostor atlases once via SubViewport and cache to `user://` (own suggestion; not verified that the addon exposes a runtime API).

### Gaps
- No Godot 4 runtime (non-editor) octahedral impostor baker with a permissive license was found.
- The GPU Gems 3 detail-bending approach was not ported/verified here.

---

## 4. Sky/atmosphere, clouds, fog, tonemapping, GI and Environment settings

### Takeaway
For daylight photorealism in Godot 4.5 Forward+: PhysicalSkyMaterial or Sky3D (MIT) for a dynamic sun, AgX tonemapping (white fixed at 16.29), SDFGI with Read Sky Light on and Y Scale 50–75% (works with procedural/runtime geometry, no baking), SSAO + SSIL, volumetric fog with low density and Sky Affect 0, glow subtle. VoxelGI/lightmaps require baking and are a poor fit for a runtime-generated world.

### Cited Findings
- Sky3D: "A dynamic day/night cycle for Godot Engine 4, written in GDScript"; "Supports Godot 4.3+, Forward, Mobile, and Compatibility renderers"; rotating sun/moon/stars, "Dynamic atmosphere, fog, and clouds", "Consolidated controls to manage lighting and camera exposure"; usage: remove existing WorldEnvironment, create a `Sky3D` node; "The biggest factors for Sky3D performance are Clouds and Reflections"; `cumulus_hq_noise` 3D noise costs about 0.5 ms (MIT, tags up to v2.1.0) — [Sky3D](https://github.com/TokisanGames/Sky3D)
- SunshineClouds2: fully volumetric clouds, version 2.0 "Rebuilt from the ground up to use the compositor system", later versions add MSAA support, "Godot fog compatibility slider", Metal/AMD support; MIT ("Copyright (c) 2025 David House") — [SunshineClouds2](https://github.com/Bonkahe/SunshineClouds2)
- clayjohn's volumetric cloud demo is MIT-licensed (Godot-style license text) — [godot-volumetric-cloud-demo](https://github.com/clayjohn/godot-volumetric-cloud-demo); a Habr article points to this demo and SunshineClouds and recommends CC0 HDRIs from Poly Haven — [Habr article (search snippet)](https://habr.com/en/articles/941320)
- AgX: "Uses a film-like tonemapping curve and desaturates bright values for a more realistic appearance. Better than other tonemappers at maintaining the hue of colors as they become brighter. The slowest tonemapping option. White is fixed at a value of 16.29, which makes AgX unsuitable for use with the Mobile rendering method." For Filmic/ACES-style mappers "For photorealistic lighting, recommended [White] values are between 6.0 and 8.0" — [Godot docs 4.5 environment_and_post_processing.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/environment_and_post_processing.rst)
- A community guide says AgX's default look is "quite desaturated", so raise contrast and saturation in the Environment Adjustments; it recommends PhysicalSky because it "automatically reacts to the sun's angle" — [hexaquo.at guide (search snippet only; site not fetchable)](https://hexaquo.at/pages/environment-and-light-in-godot-setting-up-for-photorealistic-3d-graphics/)
- SDFGI: Read Sky Light "should be enabled in outdoor scenes"; Bounce Feedback > 0 for multi-bounce ("if too bright… decrease Energy"); Y Scale "75% or even 50% can provide better quality and reduce light leaks"; Use Occlusion reduces leaks at a cost; Cascades / Min Cell Size / Cascade 0 Distance / Max Distance trade quality vs range — [Godot docs 4.5 using_sdfgi.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/global_illumination/using_sdfgi.rst). SDFGI is Forward+ only and "one of the most demanding" GI techniques — [Godot docs SDFGI (search snippet)](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html)
- GI choice: SDFGI "is fully automatic; it only needs to be enabled in the Environment resource… no baking is required" and is viable for procedurally generated levels "including when structures are generated during gameplay"; VoxelGI is viable for procedural levels only "if they are generated in advance" (bake takes seconds); lightmaps are "not viable for procedurally generated levels, as baking lightmaps is only possible from the editor"; ReflectionProbes can be real-time and are viable for procedural levels — [Godot docs 4.5 introduction_to_global_illumination.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/global_illumination/introduction_to_global_illumination.rst)
- Volumetric fog: "Length… For best quality fog, keep this as low as possible"; "Sky Affect… If set to 0.0, volumetric fog won't affect sky rendering"; Anisotropy near 1.0 = forward scattering (god-ray look toward the sun); GI Inject scales GI contribution; Temporal Reprojection blends frames to reduce noise — [Godot docs 4.5 volumetric_fog.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/volumetric_fog.rst)
- A community tutorial recommends volumetric fog in most outdoor scenes, higher density for cloudy weather, lower for clear noon, Sky Affect 1.0 only if fog should cover the sky, else 0.0 — [Godot forum "Realistic lighting in Godot 4" (search snippet; forum not fetchable)](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219)
- Physical units: direct sunlight ≈ 100000 lux; sun colour temperature: clear day 5500–6000 K, cloudy ≈ 6500 K, sunrise/sunset down to ≈ 1850 K; default camera Aperture 16 f-stops "is appropriate for outdoors"; typical shutter 1/50 s — [Godot docs 4.5 physical_light_and_camera_units.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/physical_light_and_camera_units.rst)
- Environment quality settings live in Project Settings in Godot 4, and the sun direction for sky shaders comes from the first 4 DirectionalLight3D nodes — [Godot docs environment & post-processing (search snippet)](https://docs.godotengine.org/en/4.5/tutorials/3d/environment_and_post_processing.html)

### Inferences
- Starting Environment for a sunny German village midday (own recommended values; tune on screen):
```gdscript
var env := Environment.new()
var sky := Sky.new(); var psky := PhysicalSkyMaterial.new()
psky.turbidity = 8.0; psky.mie_coefficient = 0.004; psky.ground_color = Color(0.25,0.24,0.2)
sky.sky_material = psky; sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL   # cheap radiance updates for slow time-of-day
env.background_mode = Environment.BG_SKY; env.sky = sky
env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.0
env.adjustment_enabled = true; env.adjustment_contrast = 1.08; env.adjustment_saturation = 1.12
env.ssao_enabled = true; env.ssao_radius = 1.5; env.ssao_intensity = 1.5
env.ssil_enabled = true
env.sdfgi_enabled = true; env.sdfgi_read_sky_light = true; env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_50_PERCENT
env.sdfgi_cascades = 4; env.sdfgi_min_cell_size = 0.4; env.sdfgi_bounce_feedback = 0.5
env.glow_enabled = true; env.glow_intensity = 0.3; env.glow_bloom = 0.02; env.glow_hdr_threshold = 1.2
env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.004; env.volumetric_fog_albedo = Color(0.9,0.92,1.0)
env.volumetric_fog_anisotropy = 0.6; env.volumetric_fog_length = 96.0; env.volumetric_fog_sky_affect = 0.0
env.fog_enabled = true; env.fog_light_color = Color(0.70,0.78,0.90); env.fog_density = 0.0006; env.fog_sky_affect = 0.3  # aerial perspective
var sun := DirectionalLight3D.new(); sun.light_energy = 1.2; sun.light_temperature = 5800.0   # temperature needs rendering/lights_and_shadows/use_physical_light_units? (see gaps)
sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
sun.directional_shadow_max_distance = 250.0; sun.light_angular_distance = 0.5   # soft PCSS-like sun shadows
```
  Project settings worth raising: `rendering/lights_and_shadows/directional_shadow/size = 8192`, soft shadow filter quality High, `rendering/anti_aliasing/quality/use_taa = true` (or FSR2 at 0.77 scale) — TAA strongly helps foliage/grass shimmer. Add `ReflectionProbe` (update mode Once) at the harbor and inside the stadium.
- HDRI vs procedural: HDRI (Poly Haven CC0) gives the most photoreal static sky + IBL, but has fixed sun direction; for a day cycle use PhysicalSky/Sky3D and layer clouds. Sky3D is GDScript (addon nodes can be instantiated from code: add `addons/sky_3d` and `Sky3D.new()`); its clouds are 2D/"cumulus" layers, so pair with SunshineClouds2 only if true volumetrics are needed (Compositor effect; extra GPU cost).
- God rays: volumetric fog with anisotropy 0.6–0.8 plus the DirectionalLight3D `light_volumetric_fog_energy` ≥ 1 produces light shafts through trees/stadium openings; keep fog Length short (64–128 m) for detail.
- SDFGI vs VoxelGI: for a large outdoor, runtime-generated world SDFGI is the only GI that needs no bake; use VoxelGI only for a small interior (e.g. inside a toilet cabin or warehouse) generated before play. On low-end GPUs disable SDFGI and rely on sky ambient + SSAO/SSIL.

### Gaps
- Reddit r/godot threads could not be retrieved (reddit not reachable, and search returned no reddit hits); hexaquo.at and the Godot forum tutorial were only seen as search snippets, so their exact numeric settings are unverified.
- Exact `light_temperature` behaviour depends on `rendering/lights_and_shadows/use_physical_light_units`; not verified in this session.
- No Godot 4.5 release-note page could be fetched (godotengine.org blocked) to confirm 4.5-specific rendering additions (e.g. SMAA, bent normals, specular occlusion, stencil).

---

## 5. Vehicle: arcade van on heightfield vs VehicleBody3D; MIT controllers; first-person enter/exit

### Takeaway
For a delivery van in a cleaning game, a kinematic/arcade controller (speed + steering + heightfield-sampled pitch/roll, à la Kenney's arcade starter kit) is more controllable and cheaper than VehicleBody3D; if real physics are wanted, DAShoe1's raycast RigidBody controller (MIT, Godot 4.2+, all tuning in one script with assists) is the best-documented MIT option.

### Cited Findings
- Kenney Starter Kit Racing: "basic template for a racing game in Godot 4.6", "Arcade-like vehicle controls", smoke effect, GridMap track, "3D Models & sounds (CC0 licensed)"; code MIT ("Copyright (c) 2023 Kenney") — [Starter-Kit-Racing](https://github.com/KenneyNL/Starter-Kit-Racing)
- Godot-Easy-Vehicle-Physics: "A ray cast based rigid body vehicle system for Godot 4.2 and above… designed to play well on a keyboard and be easy to configure. All parameters are contained in one script (vehicle.gd) and tooltips are provided"; features steering assist, countersteer assist, traction control, ABS, stability assist, in-air assist, automatic gearbox, locking differentials; MIT ("Copyright (c) 2024 David Shoemaker") — [Godot-Easy-Vehicle-Physics](https://github.com/DAShoe1/Godot-Easy-Vehicle-Physics)
- Godot-Advanced-Vehicle (sim-style), MIT ("Copyright (c) 2021 Dechode") — [Godot-Advanced-Vehicle](https://github.com/Dechode/Godot-Advanced-Vehicle)

### Inferences
- Kinematic van on a heightfield (own code; no physics engine for the chassis, use a ShapeCast/area for obstacle stops):
```gdscript
extends Node3D   # Van
@export var max_speed := 16.0      # m/s (~58 km/h village)
@export var accel := 4.0; @export var brake := 9.0; @export var drag := 0.6
@export var wheelbase := 3.3; @export var max_steer := deg_to_rad(32)
var speed := 0.0; var steer := 0.0
func _physics_process(dt):
	var throttle := Input.get_axis("brake", "accelerate")
	var target_steer := Input.get_axis("steer_right", "steer_left") * max_steer * lerp(1.0, 0.35, abs(speed)/max_speed)
	steer = move_toward(steer, target_steer, 1.8*dt)                 # steering rate limit
	if throttle * speed < 0.0: speed = move_toward(speed, 0.0, brake*dt)
	else: speed += throttle * accel * dt
	speed = clamp(speed - sign(speed)*drag*dt, -4.0, max_speed)
	rotate_y(speed / wheelbase * tan(steer) * dt)                     # bicycle model yaw rate
	var fwd := -global_basis.z; var p := global_position + fwd * speed * dt
	# sample ground at 4 wheel points (Terrain3D: terrain.data.get_height(); else raycast)
	var hfl := ground_h(p + global_basis * Vector3(-0.9,0,-1.6)); var hfr := ground_h(p + global_basis * Vector3(0.9,0,-1.6))
	var hrl := ground_h(p + global_basis * Vector3(-0.9,0, 1.6)); var hrr := ground_h(p + global_basis * Vector3(0.9,0, 1.6))
	p.y = lerp(global_position.y, (hfl+hfr+hrl+hrr)*0.25, 1.0 - exp(-12.0*dt))
	var pitch := atan2(((hfl+hfr)-(hrl+hrr))*0.5, 3.2); var roll := atan2(((hfl+hrl)-(hfr+hrr))*0.5, 1.8)
	$Body.rotation.x = lerp_angle($Body.rotation.x, pitch, 8.0*dt); $Body.rotation.z = lerp_angle($Body.rotation.z, -roll, 8.0*dt)
	if not blocked(p): global_position = p else: speed = -speed * 0.2   # bump-back on collision
```
  Add body lean from lateral acceleration (`speed*yaw_rate`), wheel spin = `speed / wheel_radius`, and engine audio pitch from speed.
- First-person enter/exit (own design): an `Area3D` at the driver door; on interact, tween the player camera (0.4–0.6 s, `Tween.TRANS_SINE`) to a `Marker3D` seat camera parented to the van body, disable the player `CharacterBody3D` (`process_mode = PROCESS_MODE_DISABLED`, hide body, disable collision layer), enable van input; head-look clamped (yaw ±110°, pitch −60..+45). On exit, find the first free point among door-side markers with `PhysicsDirectSpaceState3D.intersect_shape`, place the player there, re-enable. Keep the van as an `AnimatableBody3D` (sync_to_physics) so the player and NPCs collide with it while it moves.
- VehicleBody3D tuning if used: mass ~2500–3000 kg for a van, `suspension_stiffness` 40–60, `damping_compression` 0.3–0.5, `damping_relaxation` 0.5–0.8, `wheel_friction_slip` 2–3, centre of mass lowered via a child offset; Jolt Physics (Godot ≥4.4 option) is generally more stable (own experience-based estimate, not verified here).

### Gaps
- No MIT repo specifically implementing a kinematic heightfield car for Godot 4 was verified; Kenney's kit uses a physics sphere approach (implementation details not read in this session).

---

## 6. Large-world performance: visibility ranges/HLOD, occlusion culling, many skinned characters, MultiMesh crowds

### Takeaway
Combine automatic mesh LOD, per-object visibility ranges (hysteresis rather than alpha fade), runtime-built ArrayOccluder3D/BoxOccluder3D occluders for big buildings/stadium walls, and animation LOD (manual AnimationTree advance at reduced rates, disabled off-screen); push distant/background crowds into MultiMesh with vertex-animation textures (antzGames VAT plugin, MIT).

### Cited Findings
- Visibility ranges + hysteresis + fade modes (Disabled best performance; Self/Dependencies force transparency during fade; Dependencies for HLOD with visibility parent) — [Godot docs 4.5 visibility_ranges.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/visibility_ranges.rst)
- Occlusion culling: occluder shapes QuadOccluder3D, BoxOccluder3D, and "ArrayOccluder3D, whose points can't be modified in the editor but can be useful for procedural generation from a script"; toggle with `get_tree().root.use_occlusion_culling = true`; "Avoid moving OccluderInstance3D nodes during gameplay"; for large open scenes, terrain shape matters (pyramid-like structure advice); use primitive occluders instead of complex baked shapes where possible — [Godot docs 4.5 occlusion_culling.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/occlusion_culling.rst)
- "Animating thousands of fish with MultiMeshInstance3D": with skeletal animation "bones are animated on the CPU and so you end having to calculate thousands of operations every frame and it becomes impossible to have thousands of objects"; vertex animation in a vertex shader + MultiMesh "can render thousands of animated objects, even on low-end hardware" — [Godot docs 4.5 animating_thousands_of_fish.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/performance/vertex_animation/animating_thousands_of_fish.rst)
- antzGames Godot_Vertex_Animation_Textures_Plugin "extends the MultiMeshInstance3D node to support instanced vertex animations using vertex texture data", MIT, paired with a Blender add-on; OpenVAT-for-Godot provides an `OpenVATMultiMeshInstance3D` node with auto OpenVAT import (MIT); G4ND44/Godot_VAT3 is a SideFX Labs VAT3 port (MIT) — [VAT plugin](https://github.com/antzGames/Godot_Vertex_Animation_Textures_Plugin), [OpenVAT-for-Godot](https://github.com/antzGames/OpenVAT-for-Godot), [Godot_VAT3](https://github.com/G4ND44/Godot_VAT3) (licenses verified from LICENSE files; descriptions from search summary of listings: [awesome.ecosyste.ms](https://awesome.ecosyste.ms/projects/github.com%2Fantzgames%2Fgodot_vertex_animation_textures_plugin))

### Inferences
- Animation LOD for skinned NPCs (own code; Godot 4.x `AnimationMixer` API):
```gdscript
# on each NPC: AnimationTree (or AnimationPlayer) with callback_mode_process = ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
var acc := 0.0; var interval := 0.0
func _process(dt):
	acc += dt
	if acc >= interval:
		anim_tree.advance(acc); acc = 0.0
# a central CrowdManager updates `interval` every 0.25 s by distance + on-screen state:
#   < 15 m: 0 (every frame) | 15–35 m: 1/30 s | 35–70 m: 1/15 s | > 70 m or off-screen: 1/5 s (or stop & hide)
```
  Use `VisibleOnScreenNotifier3D` (`screen_entered/exited`) to stop animation and AI ticking off-screen; stagger AI "think" updates across frames (NPC i updates when `Engine.get_physics_frames() % 4 == i % 4`); use `Skeleton3D` modifiers (e.g. LookAt) only within ~10 m. Set `visibility_range_end` ≈ 80–120 m on full skinned NPCs and swap to VAT MultiMesh "extras" (stadium stands, festival crowd far side) beyond that.
- Stadium/festival crowd: one MultiMesh per character variant with VAT idle/cheer/clap loops; per-instance custom data = (animation offset, clip index, tint) so neighbours are desynchronised.
- Static village geometry: merge per-chunk props into fewer meshes (one `ArrayMesh` per 64 m chunk per material) to cut draw calls, then visibility-range the chunk; build `ArrayOccluder3D` boxes for houses/stadium walls/containers from their AABBs at generation time (occluders must not move).
- Physics: give far NPCs no `CharacterBody3D.move_and_slide()`; move them kinematically along navmesh paths and only enable collision near the player.

### Gaps
- No benchmark numbers for skinned-character counts in Godot 4.5 were found.
- The exact API of the antzGames VAT plugin (node properties, Blender export settings) was not read in this session.

---

## 7. NPC crowds: wander, queueing, foot sliding, smooth turning, no popping

### Takeaway
No single permissive Godot 4 crowd library was verified; build it from NavigationAgent3D (with RVO avoidance) + a small state machine (wander/queue/use toilet), drive locomotion blend by actual velocity and scale animation playback to the authored speed to kill foot sliding, and fade/visibility-range NPCs in and out at distance.

### Cited Findings
- MultiMesh/vertex animation is the documented route for thousands of animated instances (background crowds) — [Godot docs 4.5 animating_thousands_of_fish.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/performance/vertex_animation/animating_thousands_of_fish.rst)
- Visibility-range hysteresis prevents LODs/objects from popping back and forth at the transition edge — [Godot docs 4.5 visibility_ranges.rst](https://github.com/godotengine/godot-docs/blob/4.5/tutorials/3d/visibility_ranges.rst)
- Terrain3D includes a `RuntimeNavigationBaker.gd` demo for runtime navmesh baking over the terrain — [Terrain3D release zip demo/src](https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip)

### Inferences (own techniques and code; not sourced from a specific repo)
- Foot-sliding fix: measure each clip's authored root speed once (walk ≈ 1.4 m/s, jog ≈ 3.0 m/s: read from root-motion track or measure stride/cycle), then:
```gdscript
var v := Vector2(velocity.x, velocity.z).length()
anim_tree.set("parameters/Locomotion/blend_position", v)           # BlendSpace1D: 0 idle, 1.4 walk, 3.0 jog
var authored := 1.4 if v < 2.2 else 3.0
anim_tree.set("parameters/TimeScale/scale", clamp(v / authored, 0.7, 1.3) if v > 0.1 else 1.0)
```
  or drive movement from root motion (`AnimationMixer.root_motion_track`, `get_root_motion_position()`), which removes sliding entirely but makes path following looser. Clamp the scale range so cadence does not look odd.
- Smooth turning: never snap `look_at`; use `basis = basis.slerp(Basis.looking_at(dir), 1.0 - exp(-turn_rate*dt))` with turn_rate ≈ 6–8; limit linear acceleration (`velocity = velocity.move_toward(target, 3.0*dt)`); slow down before sharp corners (scale desired speed by `dot(current_dir, next_dir)`).
- Wander: pick random reachable points inside the NPC's zone (festival grounds, stadium concourse) with `NavigationServer3D.map_get_random_point()` or pre-scattered "interest points" (beer stand, stage front, bench); dwell 5–40 s with idle variants (phone, drinking, chatting pairs facing each other).
- Queueing at toilets/food stands: each queue is an array of slot `Marker3D`s along a line behind the door; NPC requests a slot from a `QueueManager`, walks to `slots[index]`, faces the door; when the front NPC leaves, everyone advances one slot (staggered 0.2–0.5 s per person to look natural). Impatience timer → emote / leave. Dirty toilet → NPC avoids that cabin (ties into gameplay).
- Avoidance: `NavigationAgent3D.avoidance_enabled = true`, radius 0.35–0.45 m, `max_neighbors` 8–10, `time_horizon_agents` ≈ 1.5 s; use `velocity_computed` signal to apply the safe velocity.
- Anti-popping: spawn/despawn only outside the view frustum or beyond ~80 m; for close-range spawns use a 0.5 s dither/alpha fade; randomise animation start offsets (`seek(randf()*length)`) so crowds are not in lockstep.

### Gaps
- No permissively licensed, Godot 4-verified crowd/queue system repository was found or verified in the time available.

---

## 8. Water for the harbor; boats bobbing

### Takeaway
For a harbor (sheltered, mostly calm) a cheap Gerstner/normal-scroll shader with depth-based colour and shoreline foam is enough; for open-sea realism use 2Retr0/GodotOceanWaves (MIT, compute-shader FFT) or tessarakkt/godot4-oceanfft (MIT). Boats bob by evaluating the same wave function on the CPU at 3–4 hull points.

### Cited Findings
- GodotOceanWaves: "open ocean rendering experiment… utilizing the inverse Fourier transform of directional ocean-wave spectra… A concise set of parameters is exposed, allowing for scriptable, real-time…" wave generation; lighting from the Atlas GDC talk BSDF with GGX; foam from negative Jacobian (Tessendorf), accumulating and dissipating; sea spray via GPUParticles3D; FFT implemented with a compute shader pipeline via RenderingDevice; TMA spectrum with wind speed, depth and fetch length parameters — [2Retr0/GodotOceanWaves](https://github.com/2Retr0/GodotOceanWaves) (MIT, "Copyright (c) 2024 Ethan Truong")
- godot4-oceanfft: MIT ("Copyright (c) 2022 Tessa Avery, Copyright (c) 2021 Achal Pandey"), default branch `devel` — [tessarakkt/godot4-oceanfft](https://github.com/tessarakkt/godot4-oceanfft)
- Waterways (rivers, MIT, "Copyright (c) 2021 Kasper Arnklit Frandsen") has branches `godot4_0` and `godot4_5_1` — [Arnklit/Waterways](https://github.com/Arnklit/Waterways)

### Inferences
- Harbor shader sketch (own): 3–4 Gerstner waves with amplitude 0.05–0.25 m, wavelengths 4–20 m (harbor basin), two scrolling normal maps for detail, `DEPTH_TEXTURE` + `hint_depth_texture` to compute water depth → mix shallow (turquoise-grey, North Sea/Baltic look) to deep colour and add shore/pier foam where depth < 0.3 m; `SCREEN_TEXTURE` refraction offset by normal; roughness 0.02–0.05; rely on SSR + a ReflectionProbe at the quay. Note that FFT oceans need RenderingDevice compute (Forward+/Mobile only).
- Boat bobbing (own):
```gdscript
func wave_h(p: Vector2, t: float) -> float:   # must mirror the shader's Gerstner sum
	var h := 0.0
	for w in waves:   # w = {dir: Vector2, amp, len, speed}
		var k := TAU / w.len
		h += w.amp * sin(k * w.dir.dot(p) - k * w.speed * t)
	return h
func _process(dt):
	var t := Time.get_ticks_msec() * 0.001   # pass the same time to the shader via set_shader_parameter, not TIME
	var bow := wave_h(Vector2(bow_pt.x, bow_pt.z), t); var stern := wave_h(Vector2(stern_pt.x, stern_pt.z), t)
	var port := wave_h(...); var stbd := wave_h(...)
	position.y = lerp(position.y, base_y + (bow+stern+port+stbd)*0.25, 1.0 - exp(-3.0*dt))
	rotation.x = lerp_angle(rotation.x, atan2(bow - stern, hull_len), 2.0*dt)
	rotation.z = lerp_angle(rotation.z, atan2(port - stbd, hull_beam), 2.0*dt)
```
  Shader `TIME` and CPU time diverge; feed a uniform `water_time` from the CPU each frame so boats and waves stay in sync.

### Gaps
- Visual quality/performance of GodotOceanWaves and oceanfft on Godot 4.5.1 was not tested in this session.

---

## 9. Dirt/grime: PowerWash-style mask cleaning, decals

### Takeaway
Implement cleaning with a per-object low-res dirt mask (Image + ImageTexture, or a SubViewport brush render target) that the material blends between clean and dirty layers; for toilet cabins, map hit points to mask pixels via box/planar projection in object space instead of UV lookups. The best-known Godot reference (alfredbaudisch, splat-map dirt removal) has no license file, so only its technique can be used.

### Cited Findings
- alfredbaudisch "Godot Engine In-game Splat Map Texture Painting (Dirt Removal Effect)": texture and splat-map painting in game, "World Vector3 to UV mapping methods", any/multiple brushes, multiple splat maps, mesh can be rotated/anywhere; an alternative uses vertex painting ("simpler, but less flexible and can produce rough results"). No LICENSE file found on the `master` branch (checked LICENSE, LICENSE.md, LICENSE.txt), so default copyright applies — [GodotRuntimeTextureSplatMapPainting](https://github.com/alfredbaudisch/GodotRuntimeTextureSplatMapPainting), tutorial: [alfredbaudisch blog](https://alfredbaudisch.com/blog/gamedev/godot-engine/godot-engine-in-game-splat-map-texture-painting-dirt-removal-effect/)
- The same Image/texture-painting idea is also used for terrain splat maps in Terrain3D (control map painting at runtime via `terrain.data`) — [Terrain3D](https://github.com/TokisanGames/Terrain3D)

### Inferences (own code)
- CPU mask painting (simple, robust, fine for 256–512 px masks; update ≤ 30 Hz):
```gdscript
var mask := Image.create_empty(512, 512, false, Image.FORMAT_R8)   # 255 = dirty
var tex: ImageTexture
func _ready(): mask.fill(Color(1,0,0)); tex = ImageTexture.create_from_image(mask); mat.set_shader_parameter("dirt_mask", tex)
func scrub(local_hit: Vector3, normal_local: Vector3, radius_px := 18, strength := 0.25) -> float:
	var uv := box_project(local_hit, normal_local)            # planar projection on the dominant axis of the cabin
	var c := Vector2i(uv * Vector2(mask.get_size())); var removed := 0.0
	for y in range(-radius_px, radius_px + 1):
		for x in range(-radius_px, radius_px + 1):
			var p := c + Vector2i(x, y)
			if p.x < 0 or p.y < 0 or p.x >= mask.get_width() or p.y >= mask.get_height(): continue
			var f := 1.0 - Vector2(x, y).length() / radius_px
			if f <= 0.0: continue
			var v := mask.get_pixelv(p).r; var nv := max(v - strength * f * f, 0.0)
			removed += v - nv; mask.set_pixelv(p, Color(nv, 0, 0))
	tex.update(mask)                                            # same size/format -> cheap upload
	return removed                                              # use for "% clean" scoring
```
  Keep a running dirty-sum so "% clean" needs no full re-scan. For larger masks or many simultaneous brushes, use a GPU path: SubViewport (`render_target_clear_mode = CLEAR_MODE_NEVER`) drawing a brush sprite with subtractive blend into the mask, and read back only for scoring every ~0.5 s.
- Material: `ALBEDO = mix(clean_albedo, dirt_albedo, mask * dirt_noise)`, roughness up and normal from a grime texture where dirty; a height-based threshold (`smoothstep(mask-0.1, mask+0.1, dirt_height_tex)`) makes cleaning edges look organic like PowerWash Simulator rather than a soft airbrush. Different dirt layers (mud, graffiti, "Fäkalien" stains, stickers) can be stacked in RGBA channels with different "hardness" (amount removed per pass).
- Decals: Godot `Decal` nodes for one-off stains/graffiti on the ground and cabin walls (`texture_albedo`, `texture_normal`, `upper_fade`/`lower_fade`, `distance_fade_enabled` with begin ≈ 30–40 m for performance); for cleanable decals, store a per-decal "cleanliness" and lerp `modulate.a`.
- Hit detection: raycast from the camera/spray nozzle each physics frame (or a cone of 3–5 rays), convert `result.position` with `cabin.global_transform.affine_inverse()`; for curved meshes use `result.face_index` with MeshDataTool barycentric UV lookup (exists for ConcavePolygonShape3D collisions; verify on 4.5).

### Gaps
- No MIT/CC0-licensed Godot 4 dirt-cleaning repository was verified; `alfredbaudisch/GodotInGameVertexPaintingDirtEffect` license not checked.
- `face_index` availability in 4.5 ray results was not verified in this session.

---

## 10. Community tips (Reddit r/godot etc.) for photoreal Godot 4 outdoors

### Takeaway
Reddit itself was unreachable from this environment and web search returned no reddit threads; the community tips found (forum/blog/Habr via search snippets) converge on: physical sky or HDRI with IBL, AgX + slight contrast/saturation boost, volumetric fog in most outdoor scenes, SDFGI/VoxelGI for bounce light, TAA, high-quality PBR (Poly Haven CC0) textures, and dense vegetation with LOD/impostors.

### Cited Findings
- Recommends PhysicalSky (reacts to sun angle), AgX as best tonemapper for high realism but desaturated by default → raise contrast and saturation in Adjustments — [hexaquo.at (search snippet)](https://hexaquo.at/pages/environment-and-light-in-godot-setting-up-for-photorealistic-3d-graphics/)
- Add volumetric fog to most outdoor scenes; density by weather; Sky Affect 0 unless fog should cover sky — [Godot forum tutorial (search snippet)](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219)
- Volumetric clouds demo and SunshineClouds for physically based skies; CC0 HDRIs from Poly Haven — [Habr (search snippet)](https://habr.com/en/articles/941320)
- A forum poster reported VoxelGI made their project look realistic, while others doubt Godot reaches Unreal-level photorealism — [Godot forum "Does Godot really have the power to create photorealistic games?" (search snippet)](https://forum.godotengine.org/t/does-godot-really-have-the-power-to-create-photorealistic-games/85467)
- Large-scale vegetation with geographic data, LOD systems and impostors is feasible for open worlds in Godot (GodotFest 2025 talk) — [media.ccc.de](https://media.ccc.de/v/godotfest2025-plants-polygons-and-pixels-large-scale-vegetation-rendering-in-godot)

### Inferences
- Biggest realism levers for this project (own ranking): (1) lighting pipeline (AgX, sky IBL, SDFGI/SSIL, soft sun shadows with angular distance, TAA), (2) ground detail (anti-tiled PBR terrain + dense grass with colour variation), (3) atmospheric depth (height/aerial fog, volumetric fog), (4) asset scale and wear (dirt decals, edge wear, roughness variation), (5) motion (wind on grass/trees, NPC animation quality without sliding).

### Gaps
- No reddit threads could be read; any "Reddit consensus" claims would be unsourced and were omitted.
