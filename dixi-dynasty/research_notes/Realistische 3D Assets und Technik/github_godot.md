# Open-Source Godot 4.x Repos and Addons for a Realistic First-Person Cleaning Game (as of Dec 2026)

Context and method notes for the report writer:
- The target project (`dixi-dynasty/project.godot`) is on **Godot 4.5, Forward+** (`config/features=PackedStringArray("4.5", "Forward Plus")`). Compatibility notes below are judged against 4.5. Godot 4.6 has been stable since late January 2026 (patches 4.6.1 to 4.6.3), and 4.7 is in development. — [Godot 4.6 release page](https://godotengine.org/releases/4.6/); [CG Channel, 27 Jan 2026](https://www.cgchannel.com/2026/01/discover-5-key-features-for-cg-artists-in-godot-4-6/); [Godot 4.6.3 maintenance post](https://godotengine.org/article/maintenance-release-godot-4-6-3/)
- **Tooling limits during research:** the GitHub REST API (`api.github.com`), the Godot Asset Library API (`godotengine.org`, which returned 403 to curl), and `godotshaders.com` (DNS blocked for WebFetch) could not be queried directly from this session. Most version, license and date data below therefore comes from Asset Library listing pages and edit records as surfaced by web search, plus a few GitHub pages fetched with WebFetch. **Star counts were only retrievable for a few repos.** Asset Library edit records sometimes disagree with each other on version and date, and where they do this is noted.
- Godot 4.6 changes worth knowing: Jolt is now the default 3D physics engine for *new* projects, and existing projects keep their setting. — [Godot 4.6 release page](https://godotengine.org/releases/4.6/); [80.lv](https://80.lv/articles/godot-4-6-is-out)

---

## Q1: First-person controllers (head bob, crouch, footsteps by surface, stair stepping). Which are maintained for 4.3 to 4.5, and what can be reused?

### Takeaway
For a cleaning sim, the strongest permissive base is **COGITO** (MIT; v1.1.6 for Godot 4.5.1, Apr 2026). It is a full immersive-sim template with player controller, interaction components, inventory, wieldables, save/load and gamepad support. For a lighter controller, use **Quality Godot First Person 2** (MIT, about 215 stars). The original "quality-godot-first-person" repo is archived. Add stair stepping and surface footsteps from small MIT addons.

### Cited Findings
- **COGITO – Immersive Sim Template** by Philip Drobar (Phazorknight), MIT. The Asset Library lists v1.1.6 for **Godot 4.5.1**, dated 2026-04-24. The license text reads "MIT License, Copyright © 2025 Phazorknight + Contributors". — [Asset Library #2536](https://www.godotengine.org/asset-library/asset/2536); [GitHub Phazorknight/Cogito](https://github.com/Phazorknight/Cogito)
  - Features: sprint, crouch, slide, ladders, and component-based interactions (doors, drawers, carryables, turn-wheels, elevators, readables, keypads). It also has an inventory system, a quest system, save/load and full gamepad support. — [COGITO docs "About"](https://cogito.readthedocs.io/en/latest/about.html); [Asset Library #2536](https://www.godotengine.org/asset-library/asset/2536)
  - The wieldable system covers projectile weapons, raycast weapons, throwables, a flashlight and animated consumables. "All other included assets either made by Philip Drobar or one of the contributors, published under MIT." — [COGITO docs](https://cogito.readthedocs.io/en/stable/about.html)
  - Caveat from the maintainers: "COGITO v1.1 is not 100% bug-free… hobbyist open source software". Recent Asset Library entries point to **Codeberg** as the repository, so check which repo is canonical. The direct GitHub URL returned 404 on WebFetch during this research. — [Asset Library #2536](https://www.godotengine.org/asset-library/asset/2536); [GitHub Readme](https://github.com/Phazorknight/Cogito/blob/main/Readme.md)
- **ColormaticStudios/quality-godot-first-person** (v1): MIT ("credit Colormatic Studios"). **Archived Jan 25, 2024**, read-only. Targets Godot 4.1/4.2. Features: in-air momentum, motion smoothing, FOV smoothing, head bob, crouch, sprint. The README points to `quality-godot-first-person-2` as the maintained successor. — [GitHub](https://github.com/ColormaticStudios/quality-godot-first-person)
- **ColormaticStudios/quality-godot-first-person-2**: MIT (credit Colormatic Studios), **215 stars**, 12 forks, 110 commits, no tagged releases. Features: extremely configurable, in-air momentum, motion smoothing, FOV smoothing, movement animations, crouch, sprint, two reticles (one animated), controller/gamepad support, in-editor tools. The reusable code is in `addons/fpc/`, with `test_world.tscn` as a demo. Stairs and slopes are handled only through the wiki's guidance on "Stop on Slope", max slope angle and snap length. Footsteps are not mentioned. — [GitHub](https://github.com/ColormaticStudios/quality-godot-first-person-2)
- **StairsSteppingBody3D** (Visssarion/Stairs-Stepping-Body), MIT. An extension that lets a CharacterBody3D go up and down stairs. Listed as Godot 4.3, v1.0.2. — [Asset Library edit 15150](https://godotengine.org/asset-library/asset/edit/15150)
- **StairsCharacter3D** (mrjshzk/StairsCharacter3D), MIT. A C++ class built on CharacterBody3D that replaces `move_and_slide()` with `move_and_stair_step()`. It emits step-up and step-down signals, was only tested with cylinder colliders, and targets Godot 4.4. — [Asset Library edit 16077](https://www.godotengine.org/asset-library/asset/edit/16077)
- **Godot Material Footsteps** (COOKIE-POLICE/godot-material-footsteps), MIT, v2.5.0. Detects the surface via metadata, GridMap, HTerrain, Terrain3D or direct material lookup. — [Asset Library #4122](https://godotengine.org/asset-library/asset/4122); [edit 21580](https://www.godotengine.org/asset-library/asset/edit/21580)

### Inferences
- For a realistic cleaning game, COGITO's interaction, inventory and wieldable framework is closer to "tool switching between pressure washer, brush and bucket" than a bare controller is. It is also heavier and opinionated. A practical approach is to cherry-pick its interaction components and wieldable pattern, or to use QGFPC2's `addons/fpc` for movement only.
- Stair stepping should come from StairsSteppingBody3D (GDScript, 4.3) or StairsCharacter3D (C++ GDExtension, 4.4, and needs a build per platform). On a 4.5 project the GDScript option is lower-risk.
- Because Jolt is the default in 4.6, test the step and snap behavior if the project is ever upgraded or switches physics engine.

### Gaps
- No star counts or last-commit dates for COGITO, StairsSteppingBody3D, StairsCharacter3D or Material Footsteps, because the GitHub API was blocked.
- These were not verified, but are commonly cited and worth checking manually: `majikayogames/SimpleFPSController` (stairs stepping tutorial code), `JheKWall/Godot-Stair-Step-Demo`, and `rbarongr/GodotFirstPersonController`. License and maintenance status are unconfirmed.
- Whether QGFPC2 officially supports 4.5 is not stated on its page.

---

## Q2: PowerWash-style dirt cleaning (paint into a dirt mask). What Godot code exists, and how does PowerWash Simulator do it?

### Takeaway
No official FuturLab technical breakdown of PowerWash Simulator's dirt rendering was found. The public record only confirms it is a Unity game with a "dirt layering system", and that its grime is multi-layered and cleaned in stages. In Godot, the standard recipe is: raycast hit, then UV lookup (MeshDataTool or a trimesh), then paint into a mask (Image or SubViewport, or GPU compute), then a shader lerps clean and dirty materials by that mask. Several MIT addons implement parts of this. The best maintained one is **GPU Texture Painter** (MIT, v1.4.0, Mar 2026). Godot 4.7-dev adds a native **DrawableTexture2D**, which is still experimental and not available in 4.5.

### Cited Findings
- **PowerWash Simulator tech (public info):** The original game runs on Unity. — [Wikipedia](https://en.wikipedia.org/wiki/PowerWash_Simulator)
  - A Unity-forum announcement for a launch livestream with the devs listed a "Dirt layering system" among the topics, with no technical detail in text. — [Unity Discussions](https://forum.unity.com/threads/powerwash-simulator-launch-live-on-twitch.1112185/)
  - The multilayer dirt system works as a gameplay progression mechanic. — [80.lv, Level Design of PowerWash Simulator](https://80.lv/articles/level-design-of-powerwash-simulator)
  - Dirt is layered grime that can be cleaned in stages. This comes from a third-party case study, so it is secondary. — [TechVerdi case study](https://techverdi.com/case-study/power-wash-game-case-study/)
  - In-game UX features worth copying: a toggleable dirt highlight (orange, with 7 colors for color-vision deficiency) and a "Dirt Details" readout showing dirt type and remaining "health". — [Kotaku](https://kotaku.com/powerwash-sim-devs-on-making-cleaning-fun-advanced-cro-1847319502); [Steam discussion](https://steamcommunity.com/app/1290000/discussions/0/4353365966426924959)
  - PowerWash Simulator 2 replaced surface-specific cleaning liquids with a universal, auto-refilling soap. — [PC Gamer](https://www.pcgamer.com/games/sim/powerwash-simulator-2-introduces-a-new-tool-that-makes-washing-mud-from-a-billboard-more-enjoyable-than-ever); [Epic interview](https://store.epicgames.com/news/powerwash-simulator-2-futurlab-interview-nick-mccarthy-sequel-add-leave-out)
  - Community reimplementations (Unreal) use a **render target as the grime opacity mask** that the object writes to. — [The Rookies tech demo](https://www.therookies.co/projects/86531); [RumblingTurtle/ue_powerwash (UE5)](https://github.com/RumblingTurtle/ue_powerwash)
- **GPU Texture Painter** (maantho/gpu-texture-painter), **MIT** per Asset Library, v1.4.0, 2026-03-16. — [Asset Library #4486](https://www.godotengine.org/asset-library/asset/4486); [Asset Library user maantho](https://godotengine.org/asset-library/asset?user=maantho); [GitHub](https://github.com/maantho/gpu-texture-painter)
- **namelessvoid/godot-ingame-mesh-painter**, MIT. A "simple in-game mesh painter based on MeshDataTool and material overlay". — [awesome.ecosyste.ms entry](https://awesome.ecosyste.ms/projects/github.com%2Fnamelessvoid%2Fgodot-ingame-mesh-painter)
- A described working hybrid approach: build a trimesh from the mesh for raycasting, use MeshDataTool for UV lookup, and replace the albedo with a SubViewport (TextureRect of the original albedo) to paint into. — [Reddit r/godot via search, vertex/texture painter thread](https://red.127.pp.ua/r/godot/comments/1gqdf4x/vertextexture_painter_addon_for_godot_4)
- **bikemurt/godot-vertex-painter**, MIT. Paints vertex colors on MeshInstance3D, and v2.0 no longer requires StaticBodies. Vertex colors are a low-cost alternative mask for high-poly meshes. — [GitHub](https://github.com/bikemurt/godot-vertex-painter); [Asset Library edit 10661](https://www.godotengine.org/asset-library/asset/edit/10661)
- **godotshaders.com "Dirt Cleaning Shader"**, updated for Godot 4.3. It blends clean and dirty textures with a mask. A collider on the plane receives a mouse raycast, the hit is converted to plane-local coordinates, and a mask is drawn and passed to the shader. The per-shader license was not retrievable (site blocked). — [godotshaders.com](https://godotshaders.com/shader/dirt-cleaning-shader/)
- Pitfall: a Godot forum report says `MeshDataTool.get_vertex_uv` returned unexpected values in Godot 4, with a linked engine issue. — [Godot Forum](https://forum.godotengine.org/t/get-vertex-uv-returns-absurd-values/93049)
- **DrawableTexture2D** (native "draw to texture via blit calls", `blit_rect`) landed in the **4.7 dev** cycle. It was held out of 4.6 and is marked experimental, so its API may change. — [Godot 4.7 dev 1 snapshot](https://godotengine.org/article/dev-snapshot-godot-4-7-dev-1/); [class docs (latest)](https://docs.godotengine.org/en/latest/classes/class_drawabletexture2d.html); [proposal #7379](https://github.com/godotengine/godot-proposals/issues/7379)
- Official **Compute Texture Demo** (MIT, Godot team) uses a compute shader to write a height texture used by a material shader (a rain ripple effect). This is a template for GPU-side mask writing. — [Asset Library #2764](https://godotengine.org/asset-library/asset/2764)
- Forum discussion on building a cleaning shader in Godot. — [Godot Forum "Attempting a cleaning system shader"](https://forum.godotengine.org/t/attempting-a-cleaning-system-shader/101365)

### Inferences
- Recommended architecture for the project on 4.5:
  1. A per-object dirt mask (R8 or RGBA8, 256 to 1024 px, with unique non-overlapping UV2 or lightmap-style UVs).
  2. Brush stamping on the GPU, following the GPU Texture Painter or Compute Texture Demo pattern, or with a SubViewport. CPU `Image.set_pixel` plus `ImageTexture.update()` is fine for small masks but stalls on large ones.
  3. A ShaderMaterial that mixes dirty and clean albedo/roughness by mask, with multiple channels for PowerWash-style layered grime (e.g. R = mud, G = moss, B = rust, each needing different "tool strength").
  4. Track a "% clean" per object by counting mask pixels, done asynchronously or with a downsampled mip, to drive progress UI and a "dirt highlight" toggle.
- Plan to migrate to DrawableTexture2D once 4.7 is stable. Until then, rely on the MIT addons.

### Gaps
- No primary FuturLab or GDC talk describing PowerWash Simulator's dirt shader or render-texture implementation could be found. The livestream recording content was not retrievable. Treat any claim about its exact technique as speculation.
- Stars and maintenance status for namelessvoid/godot-ingame-mesh-painter were not retrievable. `rodzill4/godot-material-spray` was surfaced, but its license and Godot 4 compatibility are unverified.
- The license of the "Dirt Cleaning Shader" on godotshaders.com is unknown (the site was blocked). It could be CC0, MIT or GPLv3.

---

## Q3: Grass, foliage, terrain. Which addons are permissive and maintained?

### Takeaway
**Terrain3D** (MIT, v1.1.0 for Godot 4.5) is the clear, actively maintained terrain choice. **HTerrain** (MIT) has not had a release since v1.7.2 (July 2023, Godot 4.1). For scattering foliage, **Spatial Gardener**, **ProtonScatter** and **SimpleGrassTextured** are all MIT, but none has an explicitly confirmed 4.5 build.

### Cited Findings
- **Terrain3D** (TokisanGames), **MIT**. The Asset Library shows v1.1.0 for Godot 4.5, with a 1.1.0 entry dated 2026-10-30. A separate "GD 4.4" entry ships 1.0.2. The GitHub releases page seen in search still showed v1.0.2-stable as newest, so it may be cached, and the sources conflict. — [Asset Library #5572](https://godotengine.org/asset-library/asset/5572); [GitHub releases](https://github.com/TokisanGames/Terrain3D/releases); [Godot store](https://store.godotengine.org/asset/tokisangames/terrain3d/); [Digital Production on 1.0](https://digitalproduction.com/2025/04/01/terrain3d-1-0-godots-landscape-tool-levels-up.md)
  - It can import HTerrain heightmaps. — [search summary of Terrain3D README](https://www.Github.com/TokisanGames/Terrain3D)
- **HTerrain / godot_heightmap_plugin** (Zylann), MIT, v1.7.2 dated 2023-07-31, ported to Godot 4.1. No newer release was found. — [Asset Library #1999](https://godotengine.org/asset-library/asset/1999)
- **TerraBrush** (spimort), a terrain heightmap editor for Godot 4.3, with a fork for 4.4. License not verified. — [GitHub spimort/TerraBrush](https://github.com/spimort/TerraBrush); [fork DarthIF](https://github.com/DarthIF/TerraBrush)
- **Spatial Gardener (Godot 4.x)** (dreadpon), MIT. The latest edit found was v1.4.1 for Godot 4.4. A forum user reports it "does work in 4.6 stable after a patch" (anecdotal). — [Asset Library #2037](https://godotengine.org/asset-library/asset/2037); [releases](https://www.github.com/dreadpon/godot_spatial_gardener/releases); [Godot Forum 4.6 scatter thread](https://forum.godotengine.org/t/mesh-scatter-paint-tools-for-godot-4-6/135963)
- **ProtonScatter** (HungryProton/scatter), MIT ("This add-on is published under the MIT license"). Godot 4 users should use the v3 branch. One forum user reported poor performance. — [GitHub](https://www.github.com/HungryProton/scatter); [Godot Forum](https://forum.godotengine.org/t/mesh-scatter-paint-tools-for-godot-4-6/135963)
- **SimpleGrassTextured** (IcterusGames), MIT. The Asset Library edit lists Godot 4.0. — [Godot store](https://store.godotengine.org/asset/icterusgames/simplegrasstextured/); [Asset Library edit 7209](https://godotengine.org/asset-library/asset/edit/7209)
- **Godot Material Footsteps** already supports HTerrain and Terrain3D surface detection, which links terrain to the footstep system. — [Asset Library #4122](https://godotengine.org/asset-library/asset/4122)

### Inferences
- Portable-toilet sites (construction sites, festivals) need little large-scale terrain. A Terrain3D patch, or simply hand-modeled ground meshes with decals, plus SimpleGrassTextured or Spatial Gardener for grass tufts, should be enough. For a 4.5 project, Terrain3D 1.1.0 is the only one with explicit 4.5 labeling.

### Gaps
- No direct confirmation that Spatial Gardener, ProtonScatter or SimpleGrassTextured work on 4.5 specifically. Test them in a branch.
- The `2Retr0/GodotGrass` (compute-shader grass) and `2Retr0/GodotOceanWaves` repos could not be checked (GitHub API blocked). License and status are unverified.

---

## Q4: Water, puddles, wet surfaces, rain, decals, particles (spray, splash, mist, flies, smoke)

### Takeaway
Most usable water and rain material is in **individual godotshaders.com shaders** (license per shader: CC0, MIT or GPLv3, so each must be checked), the official **Compute Texture Demo** (MIT), and **TCA Weather System** (MIT, 4.6+). For particles, the MIT collections are **GDQuest godot-4-vfx-assets** and **gennai's 13 VFX samples**. Decals and footprints are best built on Godot's native `Decal` node. No mature MIT footprint or splatter addon was found.

### Cited Findings
- **Rain Puddles V3** (godotshaders.com): wind-scrolled normals plus a rain-ripple data texture. MIT, which the page notes requires attribution. — [godotshaders.com](https://godotshaders.com/shader/rain-puddles-v1/)
- **Rain puddles with ripples and reflections** (godotshaders.com): CC0. A post-process shader that adds puddles and SSR to horizontal surfaces and requires a full-screen mesh. — [godotshaders.com](https://godotshaders.com/shader/rain-puddles-with-ripples-and-reflection/)
- **Rain Drop (floor effect)**: listed as CC0/MIT, but it is 2D canvas-item only. — [godotshaders.com](https://godotshaders.com/shader/rain-drop-floor-effect/)
- **Compute Texture Demo** (Godot Engine, MIT): a compute shader writes a height texture that a material turns into rain-drop water ripples. — [Asset Library #2764](https://godotengine.org/asset-library/asset/2764)
- **TCA Weather System**: MIT, Godot 4.6+, with procedural raindrop ripples and a water shader. — [Asset Library #4960](https://godotengine.org/asset-library/asset/4960)
- **GDQuest godot-4-vfx-assets**: free, open-source Godot 4 VFX (particles, shaders), listed MIT. — [awesome.ecosyste.ms](https://awesome.ecosyste.ms/projects/github.com%2Fgdquest-demos%2Fgodot-4-vfx-assets)
- **gennai VFX samples**: 13 samples in one GitHub repo, switched to MIT, including a water bolt with splash, fire, lightning and dust. The author says shaders and GDScript were written with an AI assistant and then fixed by hand. — [Godot Forum thread](https://forum.godotengine.org/t/godot-4-vfx-packs-by-gennai-i-add-each-new-one-in-this-thread/146096); [Free Water Bolt VFX (UNDALUX Lite)](https://godotengine.org/asset-library/asset/edit/25293)
- **Stylized 3D Fire and Smoke VFX**: code MIT, smoke made from particle systems plus a custom shader material. Hosted on itch.io. — [itch.io](https://knowercoder.itch.io/3d-fire-and-smoke)
- Background on GPUParticles improvements in Godot 4 (trails, sub-emitters, collision, turbulence) is in the official article. — [Godot blog](https://godotengine.org/article/improvements-gpuparticles-godot-40)

### Inferences
- For a pressure-washer jet: GPUParticles3D with collision (heightfield or SDF), sub-emitters for splash on impact, a mist/spray billboard with soft particles, and a `Decal` with fading wetness (darkening albedo and lowering roughness) placed at hit points. A wet-surface look can be added to the dirt-mask shader with a second "wetness" channel decaying over time, so no separate addon is needed.
- For flies around portable toilets: GPUParticles3D with turbulence and an attractor, using a few-pixel quad or a tiny mesh. No dedicated addon is needed.

### Gaps
- No well-known, maintained MIT **footprint, blood or dirt splatter decal system** for Godot 4 was found in this research. One would likely have to be written on `Decal` nodes, or on a pooled MultiMesh of projected quads.
- "godot-vfx-library" as a named repo was not found.

---

## Q5: NPC crowds (navigation, queueing, behavior trees, animation)

### Takeaway
Use the engine's **NavigationAgent3D with RVO avoidance** (built in) for movement. Use **LimboAI** (MIT, C++/GDExtension, BT and HSM, with builds for 4.4–4.5 and 4.6+) or **Beehave** (MIT, GDScript, v2.9.2 for 4.5) for behavior. No ready-made open-source "queue at toilet" crowd demo was found, so queueing logic must be custom (e.g. a slot-based queue with a target position per slot).

### Cited Findings
- **LimboAI** (limbonaut), MIT. Combines Behavior Trees and State Machines. The Asset Library has a "4.4-4.5" build at v1.6.0 (2026-03-02) and a "4.6+" build at v1.8.1. The README's "Supported Godot Engine: 4.2" line appears stale. — [GitHub](https://www.Github.com/limbonaut/limboai); [Asset Library #4852 (4.6+)](https://godotengine.org/asset-library/asset/4852); [Asset Library #3787 (4.4)](https://godotengine.org/asset-library/asset/3787); [edit 21207 (4.4-4.5)](https://godotengine.org/asset-library/asset/edit/21207)
- **Beehave** (bitbrain), MIT, v2.9.2, Godot 4.5, dated 2026-02-09. — [Asset Library #1349](https://www.godotengine.org/asset-library/asset/1349); [edit 20761](https://godotengine.org/asset-library/asset/edit/20761)
- **NavigationAgent3D avoidance**: uses RVO, and the `velocity_computed` signal delivers a safe velocity that is applied via `move_and_slide()`. It requires `avoidance_enabled = true`. Priorities, layers and masks control who avoids whom. Avoidance does not affect pathfinding, and perfectly head-on opposite agents can fail to pass. — [Godot docs: Using NavigationAgents (4.7)](https://docs.godotengine.org/en/4.7/tutorials/navigation/navigation_using_navigationagents.html)
- **Godot 4.6 added inverse kinematics** (modifier-based IK), which helps NPC foot placement and "hand on door" poses. — [desdelinux summary](https://blog.desdelinux.net/en/Godot-4.6-release-Jolt-Physics-IK-modern-theme/); [Godot 4.6 release page](https://godotengine.org/releases/4.6/)
- **TPS Demo** (godotengine/tps-demo): code is MIT per the Asset Library. A secondary OpenEmbedded recipe lists "CC-BY-3.0 & MIT", which suggests the art is CC-BY 3.0 and needs attribution. This needs checking in the repo's LICENSE.md. It is a good reference for an AnimationTree locomotion blend setup. — [Asset Library #2710](https://godotengine.org/asset-library/asset/2710); [OpenEmbedded recipe](https://layers.openembedded.org/layerindex/recipe/415054)

### Inferences
- LimboAI is more robust (C++, with a visual debugger, BT plus HSM in one) but requires matching the GDExtension build to the engine version. Beehave is pure GDScript and simpler to vendor. For a few dozen visitors (queue, wait, complain, leave), either works. Beehave has less friction on 4.5.
- Walk/idle blending: AnimationTree with a BlendSpace1D on speed, fed from `velocity.length()` of the NavigationAgent3D-driven body, is the standard pattern. Character retargeting is built into Godot 4's importer (SkeletonProfileHumanoid and BoneMap), so Mixamo-style animations can be shared across NPCs.

### Gaps
- No open-source Godot 4 NPC-crowd or queueing demo combining NavigationAgent3D and an AnimationTree was found by search.
- The godot-demo-projects 3D navigation demos and their license files were not opened (GitHub was blocked).

---

## Q6: Interaction, inventory and tool switching, viewmodel and weapon sway

### Takeaway
**COGITO** (MIT) is the most complete permissive reference for raycast interaction, inventory and wieldable tools. For viewmodel arms and sway, MIT options include **Simple FPS Weapon System** (Jeh3no, 4.4) and **OpenFPS**. The GDQuest **godot-4-fps-arms** rig is open source, but its license was not confirmed.

### Cited Findings
- COGITO: wieldables (raycast weapon, projectile, throwable, flashlight, animated consumable), component-based interaction, inventory, all MIT. — [COGITO docs](https://cogito.readthedocs.io/en/stable/about.html)
- **Simple FPS Weapon System** (Jeh3no): MIT, camera tilting and HUD, Godot 4.4. — [Asset Library #4105](https://www.godotengine.org/asset-library/asset/4105); [Godot store](https://store.godotengine.org/asset/jeheno/simple-fps-weapon-system/)
- **OpenFPS** (IMYdev): code MIT, hitscan weapon and HUD, gun-only. — [GitHub](https://github.com/IMYdev/OpenFPS)
- **Godot-FPS-Template** (AxelReviron): per-weapon sway properties, weapons loaded through `weapon_controller.gd`. License not stated in the results. — [GitHub](https://github.com/AxelReviron/Godot-FPS-Template)
- **GDQuest godot-4-fps-arms**: an open-source FPS arm rig. License not confirmed. — [GitHub](https://github.com/gdquest-demos/godot-4-fps-arms)
- **COBRA FPS Feel Kit** exists on the Asset Library (camera feel). License not verified. — [Asset Library #4536](https://godotengine.org/asset-library/asset/4536)

### Inferences
- Interaction prompts ("[E] Open door", "[LMB] Spray") are simple to build: a RayCast3D on the camera, an `Interactable` group or component with `get_prompt()`, and a Label in the HUD. COGITO's component pattern can be reused directly.
- Tool sway and bob: lerp the viewmodel transform toward the camera with an offset derived from mouse delta and `velocity`. This is about 20 lines and does not justify a dependency.

### Gaps
- Licenses for Godot-FPS-Template, godot-4-fps-arms and COBRA FPS Feel Kit are unverified. Check LICENSE files before copying.

---

## Q7: Post-processing (LUT grading, film grain, chromatic aberration, lens dirt, sharpen) and realistic rendering references

### Takeaway
**HotSpudLab godot-post-effect-stack** (MIT, 11 effects including LUT ColorGrading, ChromaticAberration and Grain) is the most complete, but it targets Godot **4.7**, so it is not drop-in for 4.5. **Post Process** by KorinDev/ItsKorin (MIT, 4.2+) and **FilmGrain** (etodd, MIT) work on older versions. godotshaders.com shaders each carry their own license (CC0, MIT or **GPLv3**), and GPLv3 ones are unusable for a closed-source commercial game.

### Cited Findings
- **HotSpudLab godot-post-effect-stack**: MIT, 11 bundled effects including ColorGrading (LUT), ChromaticAberration and Grain. Targets Godot 4.7, and some features need Forward+. — [Godot store](https://store.godotengine.org/asset/hotspudlab/post-effect-resource/)
- **Post Process** (KorinDev / formerly ItsKorin, `Godot-Post-Process-Plugin`): MIT, targets Godot 4.2. Includes chromatic aberration, blur, grain, glitch, vignette and others. Some effects are flagged as not working well. Older listings are now renamed "[OLD] Post Process". — [Asset Library #2604](https://godotengine.org/asset-library/asset/2604); [edit 10912](https://godotengine.org/asset-library/asset/edit/10912)
- **FilmGrain** (etodd): MIT, v0.1.2, Godot 4.2, grain only. — [Asset Library #4565](https://godotengine.org/asset-library/asset/4565)
- **Filtr** (chuumberry): MIT post-processing presets tool with chromatic aberration. — [itch.io](https://chuumberry.itch.io/filtr)
- **godotshaders.com licensing**: authors choose CC0, MIT, GNU GPL v3, or a "Shadertoy port" label. The Shadertoy label grants no new license, and the original Shadertoy license applies, which is often CC BY-NC-SA, i.e. non-commercial. The license covers code only, not screenshots or bundled assets, and is listed at the bottom of each post. — [godotshaders.com/license](https://godotshaders.com/license/); [FAQ](https://godotshaders.com/faq/)
- **TPS Demo**: MIT code, art possibly CC-BY 3.0 (see Q5). — [Asset Library #2710](https://godotengine.org/asset-library/asset/2710)
- **3D Graphics Settings Demo** (official, MIT) shows how to toggle SSAO, SSIL, SDFGI, glow, AA and resolution scale at runtime, and is a good base for quality presets. — [Asset Library #2738](https://godotengine.org/asset-library/asset/2738)

### Inferences
- On 4.5 Forward+, most "realistic" grading can be done with built-in `Environment` (tonemap AgX or Filmic, adjustments with a **color correction LUT texture** via `adjustment_color_correction`, glow, SSAO, SSIL, SDFGI or VoxelGI, volumetric fog) plus one CompositorEffect or full-screen quad for grain, chromatic aberration and lens dirt. Copy individual CC0 or MIT shaders rather than adopting a whole stack.
- Flag: never copy a godotshaders.com shader marked "GPL v3" or "Shadertoy port" into the game without checking the original license.

### Gaps
- Exact repository URL, stars and 4.5 compatibility for HotSpudLab's stack, beyond the store listing, were not verified.
- The Calinou/godot-sponza license (code vs. Sponza asset license) was not verified.

---

## Q8: Audio (footsteps, ambient zones), save systems, settings menus, Steam

### Takeaway
**GodotSteam** (MIT, GDExtension build for 4.4+, so it covers 4.5; dev moved to Codeberg) is the standard Steamworks integration. For settings: **Settings + Menus** (MIT, Godot 4.5+, pure GDScript, persists to `user://settings.json`) and **Smart Graphics Settings** (MIT, 4.4, hardware-based presets). For footsteps, use **Godot Material Footsteps** (MIT). For save/load, COGITO includes a system. Otherwise Godot's built-in `ResourceSaver` or JSON is enough.

### Cited Findings
- **GodotSteam GDExtension 4.4+**: MIT. Listings disagree on the version (4.18 dated 2026-03-28 on the asset page vs. 4.23.2 dated 2026-11-01 in the user listing). Upstream development is on Codeberg. The 4.1–4.3 build is deprecated. — [Asset Library #2445](https://godotengine.org/asset-library/asset/2445); [Asset Library user listing](https://www.godotengine.org/asset-library/asset?user=Gramps); [edit 24913](https://godotengine.org/asset-library/asset/edit/24913); [GitHub](https://github.com/GodotSteam/GodotSteam)
- **Settings + Menus**: MIT, v1.4.0, Godot 4.5+. A drop-in options menu with audio, video, controls and accessibility panels, pure GDScript with no dependencies, saved to `user://settings.json`. — [Asset Library #5346](https://www.godotengine.org/asset-library/asset/5346); [edit 24248](https://www.godotengine.org/asset-library/asset/edit/24248)
- **Smart Graphics Settings**: MIT, v0.1.2, Godot 4.4. Default presets per hardware capability, with saving and restoring user settings. — [godotassetlibrary.com](https://godotassetlibrary.com/asset/m7BfH9/smart-graphics-settings); [edit 16058](https://www.godotengine.org/asset-library/asset/edit/16058)
- **Settings Menu Lite**: MIT, v1.0.1, Godot 4.2. Only volume, fullscreen and VSync. — [Asset Library #5505](https://godotengine.org/asset-library/asset/5505)
- **Sweet Settings** targets Godot 4.7+. License not stated. — [Godot store](https://store.godotengine.org/asset/sweetpea/sweet-settings/)
- **Godot Game Settings** (#859) is MIT but aimed at Godot 3.3, so it is not usable. — [Asset Library #859](https://www.godotengine.org/asset-library/asset/859)
- **Godot Material Footsteps** (MIT) supports surface detection by metadata, material, GridMap, HTerrain and Terrain3D. — [Asset Library #4122](https://godotengine.org/asset-library/asset/4122)
- COGITO includes save and load. — [Asset Library #2536](https://www.godotengine.org/asset-library/asset/2536)

### Inferences
- Ambient audio zones need no addon. Use Area3D with AudioStreamPlayer3D, attenuation, Godot's audio bus effects (reverb per bus) and Area3D `reverb_bus` overrides.
- For a 4.5 project, "Settings + Menus" is the only settings addon explicitly labeled 4.5+.

### Gaps
- These were not verified because GitHub was blocked, but are likely relevant: `nathanhoad/godot_sound_manager`, `hugemenace/resonate` (audio managers), `PunchablePlushie/godot-game-settings` (GGS for Godot 4), `Maaack/Godot-Game-Template` (menus, settings, scene loader), and `derkork/godot-safe-resource-loader` (protects against code injection when loading `.tres` save files). All are believed to be MIT, but this was **not confirmed in this session**.

---

## Q9: What license and header obligations apply when reusing these files?

### Takeaway
Nearly everything listed is **MIT**. Keep the copyright line and the MIT permission notice with any copied or substantial portion: ship the repo's `LICENSE` inside the addon folder and list it in a credits or third-party-licenses screen. CC0 has no obligations. CC-BY art (possibly the TPS demo assets) needs visible attribution. GPLv3 (some godotshaders.com shaders) and Shadertoy-derived shaders (often CC BY-NC-SA) are **unusable** for a commercial closed-source game.

### Cited Findings
- MIT requires that "the above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software". — [OSI MIT license text](https://opensource.org/license/mit)
- QGFPC (v1 and v2) explicitly asks for "MIT License (credit Colormatic Studios)". — [GitHub QGFPC2](https://github.com/ColormaticStudios/quality-godot-first-person-2)
- COGITO's license is "MIT License, Copyright © 2025 Phazorknight + Contributors", and its included assets are also MIT. — [Asset Library #2536](https://www.godotengine.org/asset-library/asset/2536); [COGITO docs](https://cogito.readthedocs.io/en/stable/about.html)
- On godotshaders.com, the MIT option "does require attribution (credit)" (as stated on Rain Puddles V3). The license covers only code, not featured images or assets. Shadertoy ports keep the original Shadertoy license. — [Rain Puddles V3](https://godotshaders.com/shader/rain-puddles-v1/); [godotshaders license](https://godotshaders.com/license/)
- TPS demo: MIT code, possible CC-BY-3.0 art. — [OpenEmbedded recipe](https://layers.openembedded.org/layerindex/recipe/415054)
- Godot itself is MIT, and Godot exports must include its license text (there is a "Godot Licensing" asset to help with credits). — [Asset Library edit "Godot Licensing"](https://www.godotengine.org/asset-library/asset/edit/14875)

### Inferences
- Practical policy for the project: vendor addons under `addons/<name>/` with their `LICENSE` intact. Keep a `THIRD_PARTY_LICENSES.md` (or an in-game credits screen) listing name, URL, license and copyright holder for each. For single shaders copied from godotshaders.com, paste a header comment such as `// <shader name> by <author>, <URL>, license: MIT/CC0`.
- GDExtension (C++) addons such as LimboAI, StairsCharacter3D, GodotSteam and Terrain3D also bundle third-party libraries. GodotSteam ships the Steamworks SDK redistributables, which are under Valve's SDK terms, not MIT. Check each addon's `LICENSE` and `THIRDPARTY` files.

### Gaps
- Not verified whether Terrain3D, LimboAI or GodotSteam bundle third-party code needing extra notices. Inspect their repositories.
- The Valve Steamworks SDK redistribution terms were not researched here.

---

## Quick reference table (permissive, relevant to Godot 4.5)

| Need | Pick | License | 4.5 status | Source |
|---|---|---|---|---|
| FP controller + interaction + inventory + save | COGITO | MIT | v1.1.6 for 4.5.1 (Apr 2026) | [AL #2536](https://www.godotengine.org/asset-library/asset/2536) |
| Lightweight FP controller | quality-godot-first-person-2 (`addons/fpc`) | MIT (credit Colormatic) | 215 stars; 4.5 not stated | [GitHub](https://github.com/ColormaticStudios/quality-godot-first-person-2) |
| Stair stepping | StairsSteppingBody3D / StairsCharacter3D | MIT | 4.3 / 4.4 | [AL edit 15150](https://godotengine.org/asset-library/asset/edit/15150), [16077](https://www.godotengine.org/asset-library/asset/edit/16077) |
| Surface footsteps | Godot Material Footsteps | MIT | v2.5.0 | [AL #4122](https://godotengine.org/asset-library/asset/4122) |
| Dirt-mask painting | GPU Texture Painter; ingame-mesh-painter; vertex-painter | MIT | v1.4.0 Mar 2026 | [AL #4486](https://www.godotengine.org/asset-library/asset/4486) |
| Terrain | Terrain3D | MIT | v1.1.0 for 4.5 | [AL #5572](https://godotengine.org/asset-library/asset/5572) |
| Foliage scatter | Spatial Gardener / ProtonScatter / SimpleGrassTextured | MIT | 4.4 / 4.1+ / 4.0 listed | see Q3 |
| Rain/ripples | Compute Texture Demo; TCA Weather (4.6+) | MIT | demo / 4.6+ | [AL #2764](https://godotengine.org/asset-library/asset/2764) |
| VFX | GDQuest godot-4-vfx-assets; gennai samples | MIT | n/a | see Q4 |
| Behavior trees | Beehave (GDScript) / LimboAI (C++) | MIT | 2.9.2 for 4.5 / 1.6.0 for 4.4–4.5 | see Q5 |
| Post-processing | Post Process (KorinDev), FilmGrain; HotSpudLab stack (4.7) | MIT | 4.2+ / 4.7 | see Q7 |
| Settings menu | Settings + Menus; Smart Graphics Settings | MIT | 4.5+ / 4.4 | see Q8 |
| Steam | GodotSteam GDExtension 4.4+ | MIT (+ Steamworks SDK terms) | 4.4+ build | [AL #2445](https://godotengine.org/asset-library/asset/2445) |
| Unusable | godotshaders GPLv3 shaders, Shadertoy ports (often NC), HTerrain only if 4.5+ features needed (stale, not a license issue) | — | — | [godotshaders license](https://godotshaders.com/license/) |
