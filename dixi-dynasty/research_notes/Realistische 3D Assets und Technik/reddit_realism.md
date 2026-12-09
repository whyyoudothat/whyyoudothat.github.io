# Community advice on making Godot 4 look realistic, and on using AI for indie assets (for a first-person outdoor festival scene, Godot 4.5 Forward+)

Research context and limits (read first):
- Research date: 2026-12-09. Godot versions relevant: 4.3 (compositor effects), 4.4 (AgX, lightmap shadowmasks), 4.5 (SMAA, specular occlusion, bent normals, shader baker), 4.6 (SSR rewrite, per one third-party source).
- **Network restrictions in this session:** reddit.com, docs.godotengine.org, forum.godotengine.org, pcgamer.com and hexaquo.at could not be fetched (host blocked or fetch refused). Reddit thread content could NOT be read directly; the search engine also returned almost no Reddit URLs. Findings below therefore come from search-result summaries of Godot docs, the Godot forum, GitHub repos/PRs (fetched directly), and news coverage. Where a claim comes only from a search snippet and not a fetched page, it is marked "(snippet)". To get real r/godot, r/gamedev, r/IndieDev experiences, the session needs reddit.com and forum.godotengine.org allowed.
- Items marked "(training knowledge, unverified)" are in Inferences only, never presented as cited facts.

## 1. Which Environment / rendering settings give realism in Godot 4 (Forward+)

### Takeaway
For a large outdoor daytime scene, the community and docs point to: SDFGI (no baking, works for open worlds) or LightmapGI if the scene is static and performance matters; AgX (4.4+) or ACES tonemapping; an HDR sky/HDRI; light volumetric fog; SSAO (+ 4.5 specular occlusion); TAA or FSR2 (with render scale) rather than FXAA; and modest camera post effects (grain, very low chromatic aberration, camera motion blur via add-on). No single setting makes it photoreal; asset quality and composition matter as much.

### Cited Findings
**Global illumination (SDFGI vs VoxelGI vs LightmapGI)**
- SDFGI is Forward+-only (not Mobile/Compatibility), demanding, best on recent dedicated GPUs; integrated/older GPUs need tweaks — [Godot docs: SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) (snippet)
- SDFGI tuning knobs: lower Min Cell Size = more accurate GI/reflections but slower; higher Probe Ray Count = better quality, more GPU; Bounce Feedback > 0.0 = multiple bounces, "more realistic indirect lighting at a small performance cost"; Y Scale at 75% or 50% "can improve quality and reduce light leaks without a performance cost in most game scenes" — [Godot docs: SDFGI (4.4)](https://docs.godotengine.org/en/4.4/tutorials/3d/global_illumination/using_sdfgi.html) (snippet)
- SDFGI "Use Occlusion" reduces light leaks but costs performance, enable only if needed; SDFGI suffers when the camera moves fast — [Godot docs: SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) (snippet)
- Docs comparison: LightmapGI = best performance, but SDFGI "can support large open worlds without any need for baking"; SDFGI is less accurate than LightmapGI; on low-end/integrated GPUs, LightmapGI is the suggested alternative. Performance tips: enable `rendering/global_illumination/gi/use_half_resolution`; for small levels decrease `sdfgi_cascades` (between 1 and 4) — [Godot docs: Introduction to GI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/introduction_to_global_illumination.html) (snippet)
- Godot 4.4 LightmapGI added shadowmasks (baked distant shadows + dynamic near shadows) and bicubic lightmap sampling for smoother baked shadows — [Godot 4.4 release](https://godotengine.org/releases/4.4/); [CG Channel: 5 key features in Godot 4.4](https://www.cgchannel.com/2025/03/5-key-features-for-cg-artists-in-godot-4-4/) (snippet)
- Godot forum tutorial: VoxelGI and SDFGI both need ambient light source set to "Background" to work; for noon, set ambient light sky contribution to 0 (forum-user advice, ~2 years old) — [Godot Forum: Realistic lighting in Godot 4](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219) (snippet)

**Tonemapper / exposure**
- AgX was added in Godot 4.4; it gives a "movie-like look", is modeled after Blender 4.0's AgX view transform but simplified for real-time, and handles very bright scenes better than earlier modes — [Godot 4.4 release](https://godotengine.org/releases/4.4/) (snippet)
- AgX cost (PR benchmark, 4.4 beta 4): AgX 1.19 ms vs ACES 1.07 ms, Filmic 1.0 ms, Linear 0.82 ms; curve rewrite brought AgX to ~1.05 ms — [GitHub PR #102435 "Improve AgX tonemapping curve"](https://github.com/godotengine/godot/pull/102435) (snippet)
- A later PR adds `white`, `contrast`, and future HDR-output support to AgX — [GitHub PR #106940](https://github.com/godotengine/godot/pull/106940) (snippet; which release it landed in was not verified — check Environment inspector in 4.5/4.6)
- Godot class docs: Linear can make bright lighting look blown out; ACES desaturates highlights "in a more realistic fashion" — [Environment class docs, via search](https://rokojori.com/en/labs/godot/docs/4.4/environment-class) (snippet)
- Forum advice: Linear or ACES for realism, Reinhard/Filmic for stylized; use an HDR sky outdoors; add volumetric fog unless the scene should be very clear; "creating a photorealistic scene is not something that can be done in 1 click" — [Godot Forum: Realistic lighting tutorial](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219); [Godot Forum: Does Godot have the power for photorealistic games?](https://forum.godotengine.org/t/does-godot-really-have-the-power-to-create-photorealistic-games/85467) (snippets)
- Note conflict: the forum post (pre-4.4) recommends ACES/Linear; after 4.4, AgX exists and is promoted by the engine for bright scenes. For a bright midday meadow, AgX is the modern choice; ACES remains a cheap fallback.

**Anti-aliasing / upscaling**
- When FSR2 is the 3D scaling mode, it provides its own temporal AA and the Use TAA setting is ignored; FSR2 at native res is more expensive than TAA at native res, only worth it with GPU headroom; on slow GPUs FSR1/bilinear at a lower scale may be better — [Godot docs: Resolution scaling](https://docs.godotengine.org/en/stable/tutorials/3d/resolution_scaling.html); [Godot docs: 3D antialiasing](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) (snippets)
- Godot 4.5 has built-in SMAA 1x (higher quality than FXAA; formerly the Godot-SMAA add-on) — [CG Channel: Godot 4.5](https://www.cgchannel.com/?p=170196); [Digital Production: Godot 4.5 dev 5](https://digitalproduction.com/2025/06/03/header-godot-4-5-dev-5-shaders-colors-abstracts-galore/) (snippets)

**Godot 4.5-specific realism features**
- Ambient occlusion now also produces specular occlusion (also on non-lightmapped objects), based on ambient light; a project setting restores old look — [Godot 4.5 dev snapshot 4](https://godotengine.org/article/dev-snapshot-godot-4-5-dev-4/); [CG Channel](https://www.cgchannel.com/?p=170196) (snippets)
- Bent normal maps supported in Forward+ and Mobile for specular occlusion and indirect lighting — [CG Channel: Godot 4.5](https://www.cgchannel.com/?p=170196) (snippet)
- Shader baker export option pre-compiles shaders per platform to reduce load times/stutter — [CG Channel](https://www.cgchannel.com/?p=170196); [Godot 4.5 dev 5](https://godotengine.org/article/dev-snapshot-godot-4-5-dev-5/) (snippets)
- Godot 4.6: third-party write-up describes an SSR rewrite and lightmapper improvements (not verified against official notes) — [StraySpark: Godot 4.6 rendering deep dive](https://www.strayspark.studio/blog/godot-46-rendering-deep-dive-ssr-lightmapper-performance) (snippet)

**Camera post effects (grain, CA, motion blur, DSLR emulation)**
- Camera motion blur add-on (Bauxitedev, ported to Godot 4): per-pixel blur from camera linear+angular velocity; only camera motion, not moving objects — [GitHub: motion-blur-godot-4.0](https://github.com/davisbrandon02/motion-blur-godot-4.0); [Bauxitedev/godot-motion-blur](https://www.Github.com/Bauxitedev/godot-motion-blur) (snippets)
- Forum user: "real" motion blur needs the compositor compute shaders introduced in 4.3; lighter alternative is passing camera rotation to a blur shader — [Godot Forum: How do I make camera motion blur](https://forum.godotengine.org/t/how-do-i-make-camera-motion-blur/102196) (snippet)
- Free MIT film-grade shader (grain + vignette + chroma): keep chroma at 1–3 "or it looks broken"; grain amount 0.12–0.25 reads as film — [Godot Forum: Free MIT shader film grade](https://forum.godotengine.org/t/free-mit-shader-trailer-title-card-film-grade-grain-vignette-chroma-for-godot-4/146412) (snippet)
- "Realistic Photography Camera" shader emulates DSLR/film-camera settings, listed as requiring Godot 4.6+ — [godotshaders.com](https://godotshaders.com/shader/realistic-photography-camera/) (snippet)
- Add-on packs: FilmGrain plugin — [Asset Library 4565](https://godotengine.org/asset-library/asset/4565); Post Process (CA, vignette, grain, screen shake; "some effects may not look the best") — [Asset Library 2604](https://godotengine.org/asset-library/asset/2604); Juicee (33 game-feel effects incl. screen shake) — [Asset Library 5218](https://godotengine.org/asset-library/asset/5218) (snippets)

**Reference scene**
- A Lumberyard Bistro port into Godot was used as an AAA-lighting showcase/test case — [godot issue #74965](https://github.com/godotengine/godot/issues/74965) (snippet)

### Inferences
Concrete starting checklist for the festival meadow (combines cited facts with my own knowledge; items not cited above are training knowledge, unverified, test in-engine):
- GI: SDFGI on, Y Scale 50–75%, Bounce Feedback ~0.3–0.5, cascades 4 (meadow is not huge), `gi/use_half_resolution` on; Use Occlusion off unless the portable toilet interiors leak light (they likely will — consider a small ReflectionProbe/interior ambient or a LightmapGI bake for static props). Alternative for performance: LightmapGI bake of static props/tent + no SDFGI (training knowledge: lightmaps only affect static geometry; dynamic people need probes).
- Environment: Sky = PanoramaSkyMaterial with a daytime HDRI (e.g. Poly Haven, CC0 — training knowledge) or PhysicalSkyMaterial; ambient = Background/Sky; reflected light = Sky; tonemap = AgX (white ~ default, raise exposure slightly if washed out); SSAO on (radius ~1, intensity ~1–2), SSIL optional (cheap-ish bounce from tents/toilets onto grass), SSR off or low (few reflective surfaces outdoors besides plastic; plastic toilets benefit slightly); glow on with low intensity/threshold ~1.0 for sun highlights only; volumetric fog very low density (0.001–0.01) for aerial perspective, or plain depth fog with sky affect — training knowledge, unverified.
- DirectionalLight3D: sun elevation 25–45° (low-ish sun gives long shadows and form; flat noon light looks "CG" — widely repeated art advice, not sourced here), shadow mode PSSM 4 splits, max distance ~100–150 m, blend splits on, Project Settings soft shadow filter quality "Soft Low/Medium"; light angular distance ~0.5° for realistic sun penumbra (PCSS-like in Godot 4); training knowledge, unverified.
- Camera: FOV 70–80° horizontal-ish (Godot Camera3D fov is vertical by default, keep_aspect = keep_height; 70–75 vertical feels very wide) — training knowledge; CameraAttributesPractical with auto-exposure gently on (min/max sensitivity) or CameraAttributesPhysical for real exposure values; subtle DOF far blur only.
- AA: TAA + 3D scale 1.0 on desktop; FSR2 at 0.67–0.77 scale only if GPU headroom; SMAA (4.5) as cheap post AA in combination — training knowledge for exact numbers.
- Post: grain 0.12–0.25 equivalent, chromatic aberration very low, vignette subtle, camera-only motion blur add-on.

### Gaps
- No Reddit thread content could be read (reddit.com blocked); community opinions on AgX vs ACES, SDFGI artifacts on foliage, etc. not directly verified from Reddit.
- Exact default values / recommended numeric ranges from the Godot Environment docs page could not be fetched (docs.godotengine.org blocked).
- No source found on Godot contact shadows / PCSS settings specifically (Godot uses light "size"/angular distance for soft shadows — training knowledge only).
- No sourced recommendation on FOV for realism.

## 2. What makes scenes look "fake", and fixes (set dressing, grime, variation)

### Takeaway
Recurring culprits: perfectly uniform surfaces (one roughness value), wrong scale (textures/objects not real-world size), sterile or over-cluttered composition, and no imperfections. Fixes: subtle roughness/bump variation, real-world scale, few purposeful well-placed wear marks/decals rather than many, asymmetry. Evidence here is mostly from archviz/render guides, not game-specific Reddit threads.

### Cited Findings
- A single roughness value across a whole surface "does not occur in the physical world"; subtle bump and roughness maps break up reflections — [Studio Kalex: Why do our 3D renders look fake](https://studiokalex.com/blog/why-3d-renders-look-fake-photorealism-fixes); [360 Archviz: Why does my 3D render look fake](https://360archviz.com/rendering-guide/why-does-my-3d-render-look-fake-common-causes-of-the-cgi-look-and-how-studios-fix-them/) (snippets)
- Scale errors are a frequent giveaway (e.g. a brick texture so large bricks look bigger than a human head); match models/textures to real-world scale — [360 Archviz](https://360archviz.com/rendering-guide/why-does-my-3d-render-look-fake-common-causes-of-the-cgi-look-and-how-studios-fix-them/); [Will Gibbons: 7 tips for realistic rendering](https://www.willgibbons.com/realistic-rendering/) (snippets)
- Wear should be subtle ("barely perceptible"); too many scratches look fake, but a few well-placed marks add "a huge amount of realism"; use procedural shaders or decals for variation — [Will Gibbons](https://www.willgibbons.com/realistic-rendering/); [3DCGI Studio: 7 pro tips](https://3dcgistudio.com/2025/02/14/what-makes-a-great-3d-render-7-pro-tips-for-photorealism/) (snippets)
- Clutter: conflicting advice — too much clutter makes scenes busy/fake vs. clutter must serve a purpose — [Relebook: realistic interior scene](https://www.relebook.com/articles/build-realistic-interior-scene-3d-assets); [360 Archviz](https://360archviz.com/rendering-guide/why-does-my-3d-render-look-fake-common-causes-of-the-cgi-look-and-how-studios-fix-them/) (snippets)
- Eyes are trained to recognize tiny flaws; asymmetry makes light look real — [Studio Kalex](https://studiokalex.com/blog/why-3d-renders-look-fake-photorealism-fixes); [Google ARCore design: realism](https://developers.google.com/ar/design/content/realism) (snippets)
- PBR texture packing: ARM/ORM texture = AO (R), Roughness (G), Metallic (B) — matches Godot's ORM material mode — [Godot Forum: Realistic lighting tutorial](https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219) (snippet)

### Inferences
Applied to the festival scene (training knowledge, unverified, but standard practice):
- Grass: never a flat green plane. Use MultiMesh grass with wind vertex shader, color variation via world-space noise, mixed in dry/yellow patches, mud/trampled paths near toilets and tent entrances (terrain splat or decals), small clutter (cups, cans, cigarette butts, wristband scraps, toilet paper).
- Portable toilets: plastic is a mid-roughness dielectric with slight roughness noise; add Decal nodes (Godot 4 has native Decal) for dirt streaks at the base, splash marks, sticker/graffiti, mud on door sill; vertex-color AO/dirt in cavities; slight random rotation/offset per unit, varied door states, a couple of differently colored units.
- People: avoid billboards and T-poses; idle animations with random offsets, varied clothing colors, mixed groups; even crude animation beats static meshes.
- Storytelling props: queue barriers, a hand-wash station, bins overflowing, a lost shoe, beer crates, cable ramps, fence banners.
- Ambient sound (crowd murmur, distant bass, wind, flies near toilets) strongly sells realism (common gamedev advice; no source fetched).

### Gaps
- No Reddit/r/gamedev threads could be read; game-specific "what looks fake" lists are inferred from archviz guides.
- No sourced data on Godot Decal performance limits or vertex-color dirt workflows.

## 3. How realistic "job simulator" / bodycam indie games achieve their look

### Takeaway
Only Unrecord was covered by found sources: photogrammetry (Megascans) environments in UE5, plus a camera-lens layer (fisheye-like distortion, noise, bloom, interlacing, tuned head bob, free hand movement). No sources were found for PowerWash Simulator, Toilet Management Simulator, Gas Station Simulator or Supermarket Simulator art pipelines.

### Cited Findings
- Unrecord runs on Unreal Engine 5; environments mix Megascans, Unreal Marketplace assets and custom assets — [Bodycam Wiki: Bodycam vs Unrecord](https://bodycam.wiki/comparison/bodycam-vs-unrecord); [Wikipedia: Unrecord](https://en.wikipedia.org/wiki/Unrecord) (snippets)
- Epic's photogrammetry library and virtual texturing credited as major contributors to the look — [Guided.news: Why Unrecord looks so realistic](https://guided.news/en/special/unrecord-why-it-is-not-fake/) (snippet)
- Camera layer: fisheye-style lens distortion with textured noise, bloom, interlacing, pixelated faces, tuned head bob, timestamp overlay; custom aiming system with free hand motion — [PC Gamer: Unrecord announcement](https://www.pcgamer.com/unrecord-announcemen/); [DesignTAXI](https://designtaxi.com/news/423177/Viral-Bodycam-Game-Footage-Unsettles-Many-Because-It-Looks-Too-Real/); [Bodycam Wiki](https://bodycam.wiki/comparison/bodycam-vs-unrecord) (snippets)

### Inferences
- The bodycam trick works because the "camera artifacts" (distortion, compression, exposure pumping, motion blur, shake) make viewers read the image as recorded footage, masking asset imperfections. A Godot equivalent: full-screen shader with barrel distortion + vignette + grain + slight CA, CameraAttributes auto-exposure with fast adaptation, handheld noise-based camera sway (Perlin noise on rotation, small amplitude) and walk head bob. This is a viable "cheap realism" route for an indie Godot game where assets cannot reach Megascans quality. (Inference; no Godot-specific source.)
- Job simulators (PowerWash etc.) generally rely on clean readable stylized-realistic assets and satisfying interaction rather than photorealism (training knowledge, unverified).

### Gaps
- No sources on PowerWash Simulator, Toilet Management Simulator, Gas Station Simulator, Supermarket Simulator, or Lethal Company art direction were found within the call budget.
- How Unrecord's distortion is implemented (post-process vs camera model) was not found.

## 4. Using AI for indie game assets and code; image-to-3D licenses; Steam AI disclosure

### Takeaway
Open image-to-3D models usable for commercial game props: TRELLIS / TRELLIS.2 (MIT, but some CUDA dependencies have their own licenses; 16 GB / 24 GB VRAM), TripoSR (MIT, ~6 GB VRAM, vertex colors by default, lower quality). Hunyuan3D-2 is NOT licensed for use in the EU, UK or South Korea — important if the developer is in Germany. Community/vendor consensus: AI 3D is fine for static props and prototypes after cleanup in Blender; animated characters still need manual retopo/rigging. Steam (Jan 2026 revision) requires disclosure only for AI content shipped to/consumed by players or used in marketing; behind-the-scenes efficiency tools (e.g. code assistants) are not the focus.

### Cited Findings
**Licenses / specs (fetched directly from GitHub)**
- TRELLIS: "TRELLIS models and the majority of the code are licensed under the MIT License"; submodules (diffoctreerast, modified FlexiCubes) have their own licenses; nvdiffrast is optional; outputs radiance fields, 3D Gaussians, meshes; GLB export via `postprocessing_utils.to_glb`; requires NVIDIA GPU with ≥16 GB; tested on Linux — [GitHub: microsoft/TRELLIS](https://github.com/microsoft/TRELLIS)
- A GitHub issue asks whether nvdiffrast's NVIDIA non-commercial license limits TRELLIS commercial use; no official answer seen — [TRELLIS issue #305](https://github.com/microsoft/TRELLIS/issues/305) (snippet)
- TRELLIS.2: MIT; nvdiffrast and nvdiffrec each "governed by its own License"; outputs GLB with PBR (Base Color, Roughness, Metallic, Opacity), exported OPAQUE by default (enable transparency manually); requires ≥24 GB NVIDIA GPU; arXiv 2512.14692 (late 2025) — [GitHub: microsoft/TRELLIS.2](https://github.com/microsoft/TRELLIS.2)
- TripoSR: MIT (code, pretrained models, demo); vertex colors by default, `--bake-texture` for a texture; ~6 GB VRAM; <0.5 s on A100 — [GitHub: VAST-AI-Research/TripoSR](https://github.com/VAST-AI-Research/TripoSR)
- Stable Fast 3D: outputs UV-unwrapped textured GLB and predicts material parameters "so the assets can be easily integrated into a game"; ~6 GB VRAM; license is in LICENSE.md (not readable on fetch) — [GitHub: Stability-AI/stable-fast-3d](https://github.com/Stability-AI/stable-fast-3d)
- Hunyuan3D-2 Community License: "DOES NOT APPLY IN THE EUROPEAN UNION, UNITED KINGDOM AND SOUTH KOREA"; >1M MAU needs separate license; "Tencent claims no rights in Outputs You generate"; may not use outputs to improve other AI models; Notice file required in distributions; Hong Kong law — [GitHub: Hunyuan3D-2 LICENSE](https://github.com/Tencent-Hunyuan/Hunyuan3D-2/blob/main/LICENSE)
- Newest Hunyuan3D versions are hosted-only (Tencent HY 3D web / Tencent Cloud API); last open-weight self-hostable release is Hunyuan3D 2.1 (June 2025) — [ai-game.dev: Best AI 3D generators](https://ai-game.dev/blog/best-ai-3d-model-generators-for-games) (snippet)

**Quality / workflow experiences**
- AI 3D works best for concepts, grayboxing and reviewed static props; animated heroes still need topology, rigging and engine QA; Meshy meshy-t2.5 Smart Topology outputs triangle meshes 100–30,000 faces; Tripo P2.0 marketed as native quad topology for games — [Wavect: AI 3D generators for game dev 2026](https://wavect.io/blog/ai-3d-model-generators-game-development-2026/) (snippet)
- itch.io user: models "aren't perfect" but can be fixed in Blender by moving vertices — [itch.io blog: generate 3D game assets by AI](https://itch.io/blog/748617/generate-3d-game-assets-by-ai) (snippet)
- Meshy CEO: most users don't use AI models as-is; cleanup in ZBrush/Blender is the practical workflow — [XR AI Spotlight interview](https://xraispotlight.substack.com/p/the-future-of-3d-generative-ai-with) (snippet; vendor perspective)
- Tripo claims "production-ready low-poly assets in as little as two seconds" (Smart Mesh P1.0, vendor claim) — [Barchart/press release](https://www.barchart.com/story/news/936837/tripo-ai-introduces-smart-mesh-p1-0-defining-a-new-phase-for-ai-3d-production) (snippet)

**Steam AI disclosure**
- 2024 framework: Content Survey AI section with "pre-generated" (made with AI tools before release) and "live-generated" (created while the game runs; must describe guardrails against illegal content); disclosures shown on store page; overlay button to report illegal live-generated content — [GameSpot](https://www.gamespot.com/articles/game-developers-will-need-to-disclose-ai-use-on-steam/1100-6520235/); [VGC](https://www.videogameschronicle.com/news/steam-pages-will-now-disclose-which-games-use-ai-generated-content/); [The Register](https://www.theregister.com/2024/01/10/developers_steam_ai/) (snippets)
- January 2026 revision (reported 16–18 Jan 2026): disclosure applies to generative AI content in marketing materials or content that "ships with your game, and is consumed by players"; "efficiency gains through the use of these tools are not the focus of this section" — i.e. AI coding helpers/back-office use not the focus — [PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/); [GamingOnLinux](https://gamingonlinux.com/2026/01/valve-tweak-steam-ai-disclosure-form-for-developers-to-clarify-its-for-content-consumed-by-players); [VGC](https://www.videogameschronicle.com/news/valve-has-significantly-rewritten-steams-rules-for-how-developers-much-disclose-ai-use) (snippets)
- GosuGamers frames it as scope-narrowing, not removal: the yes/no question still covers the game, store page, Steam community assets and marketing — [GosuGamers](https://www.gosugamers.net/entertainment/news/77861-steam-revises-ai-policy-while-keeping-generative-content-disclosure-intact) (snippet)
- Developers remain responsible for copyright/legality of AI content; uncontrolled live AI can lead to removal — [Outlook Respawn](https://respawn.outlookindia.com/gaming/gaming-news/valve-clarifies-steam-ai-policy-focus-shifts-to-content-consumed) (snippet)

### Inferences
- For a German/EU developer: avoid Hunyuan3D-2 open weights entirely for shipped assets (license excludes EU). Safest open options: TripoSR (MIT, simplest), TRELLIS/TRELLIS.2 (MIT core; check nvdiffrast/nvdiffrec licenses if they're used in the export path — arguably outputs aren't affected, but not confirmed).
- If AI-generated meshes/textures (e.g. toilets, props) ship in the game, tick the "pre-generated" AI disclosure on Steam; Claude/ChatGPT-written code alone does not appear to require it after Jan 2026.
- Practical pipeline: generate → Blender (decimate/retopo, fix scale to real metres, re-UV, bake textures, add roughness variation) → export glTF → Godot import with LODs.

### Gaps
- Stable Fast 3D license text not readable (training knowledge: Stability AI Community License, free under $1M annual revenue — unverified).
- No actual Reddit user reports read; indie sentiment is from itch.io/vendor blogs.
- Official Steamworks documentation page wording not fetched.

## 5. Performance for mid-range PCs / Steam Deck

### Takeaway
Measure with the profiler; on weaker GPUs prefer TAA + reduced 3D render scale (or FSR1) over FSR2, keep SDFGI cheap (half-res GI, fewer cascades, no occlusion) or switch to LightmapGI, and lower volumetrics/fog first. Provide a quality preset menu.

### Cited Findings
- If lowering resolution scale barely helps, too many effects (SDFGI, SSAO, SSR) are enabled for the GPU — [Godot docs: Resolution scaling](https://docs.godotengine.org/en/stable/tutorials/3d/resolution_scaling.html) (snippet)
- FSR2 decreases performance at a given scale but improves quality; only worth it with headroom; FSR1 needs a lower scale to match FSR2 performance — [Godot docs: Resolution scaling](https://docs.godotengine.org/en/stable/tutorials/3d/resolution_scaling.html) (snippet)
- SDFGI: half-resolution GI setting; reduce cascades for smaller levels; LightmapGI for integrated GPUs — [Godot docs: Introduction to GI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/introduction_to_global_illumination.html) (snippet)
- Third-party report: Steam Deck 24 → 31 FPS (low settings) upgrading Godot 4.5 → 4.6 (single author's benchmark) — [StraySpark](https://www.strayspark.studio/blog/godot-46-rendering-deep-dive-ssr-lightmapper-performance) (snippet)
- General Steam Deck guide: 1152×720 or 1024×640 internal res + FSR; set volumetrics/fog/god rays to Low first — [letallplay.org](https://letallplay.org/blog/12-fieldtested-ways-to-boost-steam-deck-performance-without-mods/); [androidexperto](https://androidexperto.com/best-fps-settings-for-steam-deck-performance/) (snippets; generic, not Godot-specific)
- Godot 4.5 shader baker reduces shader-compile stutter/load times — [CG Channel](https://www.cgchannel.com/?p=170196) (snippet)

### Inferences
- Grass is likely the biggest cost: use MultiMeshInstance3D, visibility ranges (GeometryInstance3D visibility_range_end + fade) to cull grass beyond ~30–50 m, cast_shadow off for grass blades, and let a textured terrain carry the distance (training knowledge).
- Use automatic mesh LOD (Godot 4 generates LODs on import) and visibility ranges for people/toilets; cap shadow max distance; disable SSR/SSIL on "Medium"; volumetric fog off on "Low" (training knowledge).
- Ship low/medium/high presets toggling SDFGI, SSAO, SSIL, volumetric fog, shadow size, render scale, and AA mode.

### Gaps
- No Godot-specific Steam Deck benchmark for SDFGI/volumetric fog found.
- No sourced numbers for grass/MultiMesh budgets in Godot.
