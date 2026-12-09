# Realistic, free, commercially usable rigged + animated 3D humans for Godot 4.5 (Dixi Dynasty)

Research date: 2026-12-09. Context: we want to replace the photo billboards with rigged, animated 3D people: festival guests, a worker in a hi-vis vest, and the first-person player body. Downloads have to run by script or curl from a cloud container.

Verification notes. Some items below were **checked hands-on from the cloud container**:
- git partial clone and raw.githubusercontent.com downloads worked.
- FBX files were parsed with a small Python script to count triangles and read bone names.
- The CMU BVH index was searched with grep.
- Thumbnails were viewed.

Hosts **blocked by this session's network policy** (seen while working): quaternius.com, opengameart.org, kenney.nl, static.makehumancommunity.org, api.sketchfab.com, frontiersin.org, mocap.cs.cmu.edu. Other hosts used for assets (ambientcg.com, freesound.org, pixabay.com) were blocked too. github.com HTML/codeload (zip) for microsoft/Microsoft-Rocketbox returned 403 through the proxy. **raw.githubusercontent.com and `git clone` over https worked.**

---

## 1. Which CC0 / CC-BY / MIT sources have *realistic* (not low-poly/cartoon) rigged humans with animations?

### Takeaway
**Microsoft Rocketbox (MIT)** is the best fit by a wide margin:
- 115 semi-realistic rigged humans, including construction workers, security staff and a "Female_Party" outfit.
- 417 matching mocap-style animation clips: walk, idle, waiting, talk/listen gestures, drink, crouch, sit, cheer, dance, drunk idle/walk, "work".
- Everything is downloadable file-by-file from raw.githubusercontent.com with no login. This was verified from the container.

**MakeHuman/MPFB2 (CC0 output)** is the second realistic option. It means generating characters ourselves in Blender. Quaternius / Kenney / Poly Pizza are CC0 but stylized or low-poly, so they are not realistic.

### Cited Findings

**A. Microsoft Rocketbox Avatar Library — RECOMMENDED**
- **What it is:** "The Microsoft Rocketbox Avatar library consists of 115 characters and avatars fully rigged and with high definition that was developed over the course of 10 years."
  - The README describes it as having "relatively low-poly meshes" and calls it "the go-to asset among research laboratories worldwide".
  - Repo: https://github.com/microsoft/Microsoft-Rocketbox — [README](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/README.md)
- **License: MIT.** The README says "12/2020: Updated license to MIT" and "The library of avatars is now released under MIT License."
  - LICENSE.md starts "MIT License / Copyright (c) 2020 Microsoft" — [LICENSE.md](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/LICENSE.md)
  - **Attribution requirement:** MIT only requires including the copyright notice + permission notice "in all copies or substantial portions". For a Steam game, put "Microsoft Rocketbox Avatar Library — Copyright (c) 2020 Microsoft — MIT License" plus the license text in the credits or third-party-licenses file.
  - The README also asks research users to cite the paper (Gonzalez-Franco et al. 2020, Frontiers in VR, DOI 10.3389/frvir.2020.561558). This is a request for research, not a license condition. — [README](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/README.md)
- **Updates listed in the README:**
  - "4/2022: Release of 417 animations compatible with the Microsoft Rocketbox Avatars (in Assets/Animations)"
  - "2/2022: Release of avatars with facial blendshapes (15 visemes, 48 FACS…)"
  - "6/2022: ARkit compatible blendshapes"
  - Companion libraries: MoveBox (https://github.com/microsoft/MoveBox-for-Microsoft-Rocketbox) and Headbox (https://github.com/openVRlab/Headbox) — [README](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/README.md)
- **Poly levels:** The README mentions "hipoly", "midpoly", "lowpoly" and "ultralowpoly" levels, selected in the Unity import script. — [README](https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/README.md)
- **Repo tree (own `git clone --filter=blob:none` from the container, 2026-12-09):**
  - `Assets/Avatars/Adults`: Female_Adult_01–17, Male_Adult_01–21, Female_Party_01/02.
  - `Assets/Avatars/Children`: 2 female, 2 male.
  - `Assets/Avatars/Professions`: Business ×11, Chef_Female_01, **Construction_Female_01 + Construction_Male_01–08**, Delivery_Male_01, Fire ×10, **Gardener_Male_01**, Medical ×8, Military ×8, Pilot ×5, Police ×8, **Security_Female_01 / Security_Male_01**, Sports ×6, Wood_Male_01.
  - `Assets/Animals`: chickens, cows, dogs, horses, pigs, sheep… (nice for a village festival).
  - `Assets/Animations`: 471 FBX files in three folders, `all_animations_max_motextr_static` (326 = in-place), `_xy` (71) and `_xyz` (74) (root-motion variants).
  - Source: https://github.com/microsoft/Microsoft-Rocketbox/tree/master/Assets
- **Per-avatar files:**
  - `Export/<Name>.fbx` (body)
  - `Export/<Name>_facial.fbx` (with facial blendshapes)
  - `Textures/*.tga`: body/head color, normal and specular (+ opacity for hair)
  - a `<Name>.png` preview
  - Example: `Assets/Avatars/Adults/Male_Adult_01/Export/Male_Adult_01.fbx` — https://github.com/microsoft/Microsoft-Rocketbox/tree/master/Assets/Avatars/Adults/Male_Adult_01
- **Measured by us:**
  - Male_Adult_01.fbx = 521 KB, 1 mesh, **7,440 triangles**, 80 skinned bones.
  - Construction_Male_01.fbx = **10,260 triangles**.
  - FBX version 7400 (animations 7700).
  - TGA textures are 12,582,956 bytes each, i.e. **2048×2048 RGB** (opacity 2048×2048 RGBA).
  - That is roughly 90 MB of TGA per avatar, so convert to PNG/WebP or VRAM-compressed in Godot.
  - Download: https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Avatars/Adults/Male_Adult_01/Export/Male_Adult_01.fbx
- **Skeleton = 3ds Max Biped naming:**
  - Bones are named `Bip01 Pelvis, Bip01 Spine, Bip01 Spine1, Bip01 Spine2, Bip01 Neck, Bip01 Head, Bip01 L Clavicle, Bip01 L UpperArm, Bip01 L Forearm, Bip01 L Hand, Bip01 L Finger0..42, … Bip01 L Thigh/Calf/Foot/Toe0`.
  - Plus about 30 facial bones (jaw, lips, eyelids, eyebrows, cheeks).
  - Animation FBX files have 121 nodes, because they include the `…Nub` end bones.
  - Single take "Take 001". Measured by parsing the FBX.
  - Animation download: https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Animations/all_animations_max_motextr_static/m_drink_drinking.max.fbx (5.8 MB, HTTP 200).
- **Realism level (own visual check of the preview PNGs):**
  - Semi-realistic "Sims/early-2010s VR" look: photo-based textures, correct proportions, real clothing (plaid shirt + jeans + tool belt + hard hat; blue overalls + white hard hat; grey security uniform).
  - Clearly more realistic than Quaternius/Kenney, but below current AAA or scan quality. About 7–10k tris, fine for a crowd.
  - **No hi-vis vest outfit exists.** The closest are Construction_Male_04 (blue overalls, hard hat) and Construction_Male_01. The MIT license allows editing the body TGA to paint on an orange/yellow vest with reflective stripes, or attaching a separate vest mesh.
  - Preview: https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Avatars/Professions/Construction_Male_04/Construction_Male_04.png
- **Animation names relevant to us** (from repo tree; the m_ and f_ variants exist for most):
  - **Walk:** `m_walk_neutral_01..03`, `m_walk_slow_01/02`, `m_walk_stroll_01/02`, `m_walk_fast_*`, `m_walk_drunk`, `m_waiting_walk`, `m_walk_start/stop`, `m_turn_left/right_60/90/120/180(_to_walk)`
  - **Idle / stand-wait:** `m_idle_neutral_01..09`, `m_idle_waiting_01/02`, `m_idle_look_around_01..03`, `m_idle_breathe_*`, `m_idle_scratch_head_*`, `m_idle_yawn_01`, `m_idle_nervous_*`, `m_idle_drunk_01/02`, `m_drunk_gestic_01/02`
  - **Talk:** `m_gestic_talk_neutral_01..05`, `…_relaxed`, `…_angry`, `…_excited`, `m_gestic_listen_*`, `m_gestic_laugh_*`, `m_gestic_shrug_*`, `m_cell_phone_talk_*`
  - **Drink:** `m_drink_drinking`, `m_drink_idle` (and f_)
  - **Sit:** `m_sit_chair_*`, `m_sit_table_*`, `m_sit_down_*`, `m_sit_stand_up_*`
  - **Crouch:** `m_crouch_in`, `m_crouch_idle`, `m_crouch_gestic`, `m_crouch_out`
  - **Festival:** `m_cheer_01..05`, `m_claphands_*`, `m_dancing_neutral/cool/silly/sexy/aggressive`, `m_take_picture`, `m_wave_*`, `m_knock_door`, `m_try_door_inwards/outwards`, `m_listen_door` (perfect for "queue at the Dixi and rattle the door")
  - **Work:** `m_work_mid`, `m_work_table`, `m_trolley_idle`
  - **NO** dedicated scrubbing / mopping / pressure-washing clip.
  - Source: https://github.com/microsoft/Microsoft-Rocketbox/tree/master/Assets/Animations

**B. MakeHuman / MPFB2 (MakeHuman Plugin for Blender) — CC0 output, realistic but self-generated**
- **License split** — [MPFB2 LICENSE.md](https://raw.githubusercontent.com/makehumancommunity/mpfb2/master/LICENSE.md):
  - Code is GPLv3.
  - "The assets are defined as any data contributing to the output from MPFB. This includes: The base mesh and proxies, Targets and modifiers, Textures, Clothes (any MHCLO-based asset), Rigs, poses and expressions… These assets have been released under CC0 1.0 Universal."
  - On output: "As the assets have been released under CC0, there is no limitation on what you can do with this combined output… the MakeHuman team makes no claim whatsoever over output such as: Exports to files (FBX, OBJ, DAE, MHX2...)"
- **Attribution:** none required (CC0). Caveat: community-contributed assets downloaded from the MakeHuman asset repository can carry their own license (often CC0, sometimes CC-BY), so check each one. This caveat is our inference; the asset site could not be fetched because static.makehumancommunity.org is blocked.
- **MPFB2 itself:** It is a Blender extension (https://extensions.blender.org/add-ons/mpfb/), repo https://github.com/makehumancommunity/mpfb2. CG Channel (2025) reports the code is GPLv3 and assets CC0 — [CG Channel](https://www.cgchannel.com/2025/03/check-out-open-source-blender-character-generation-plugin-mpfb-2).
- **Godot pipeline:**
  - Export glTF from Blender with "export textures" / "apply modifiers". Godot 4 can't import .blend reliably, so glTF is recommended — [Godot forum tutorial](https://forum.godotengine.org/t/creating-a-character-for-games-in-godot-using-makehuman/56447).
  - Retargeting MakeHuman models in Godot 4.2 was reported as problematic by one user — [Godot forum](https://forum.godotengine.org/t/retargeting-animations-to-makehuman/56348).
  - An open MPFB issue asks for a direct Godot export path — [mpfb2 issue #152](https://github.com/makehumancommunity/mpfb2/issues/152).
- **Animations:** MPFB ships rigs and poses but **no walk/idle clip library**. Animations must come from elsewhere (Rocketbox, CMU, Quaternius UAL, Mixamo) via retargeting. Inference, consistent with the LICENSE listing "Rigs, poses and expressions" only.
- **Realism:** Semi-realistic. Skin and clothes quality is similar to Rocketbox or slightly lower with default assets. Polycount depends on proxy choice. *Not measured.*

**C. Quaternius — CC0 but stylized**
- **Universal Animation Library (UAL1):**
  - "Free to use in personal, educational and commercial projects. (CC0 License)", over 120 animations, a "universal humanoid rig" compatible with Unreal/Godot/Unity.
  - The free "Standard" version is a subset (Godot Asset Store listing: "STANDARD free version with a portion of the models and no Godot project"; one source says 45 animations are in Standard).
  - Sources: https://quaternius.com/packs/universalanimationlibrary.html ; https://quaternius.itch.io/universal-animation-library ; https://store.godotengine.org/asset/quaternius/universal-animation-library/ ; [80.lv](https://80.lv/articles/get-your-hands-on-over-120-ready-to-use-game-animations)
  - Contents: "locomotion in 8 directions, jog, sprint, push, crawling, swimming, sitting, death animations" — [OpenGameArt](https://opengameart.org/content/universal-animation-library)
- **UAL2:** CC0, 130+ clips (combat, parkour, farming, fishing, zombie) — https://quaternius.com/packs/universalanimationlibrary2.html ; [Digital Production 2026-02-10](https://digitalproduction.com/2026/02/10/130-animations-one-rig-zero-drama/)
  - "Farming" might contain hoe/shovel-like motions. Exact clip list not verified, because quaternius.com is blocked.
- **Universal Base Characters:**
  - CC0, 6 characters (Superhero/Regular/Teen, male/female), 20 hairstyles, ~13k tris average, FBX + glTF, Godot 4.3 source files.
  - Tagged "stylized", so **not realistic**.
  - https://quaternius.itch.io/universal-base-characters ; https://quaternius.com/packs/universalbasecharacters.html
- **Ultimate Modular Men/Women:** low-poly stylized (Quaternius house style). Only a file-name trace was found; license page not fetched.

**D. Kenney / Poly Pizza / OpenGameArt**
- Kenney assets are CC0 but blocky/low-poly. kenney.nl and opengameart.org are blocked in this container. Search returned nothing usable on realistic animated humans from Poly Pizza or Kenney.
- **Inference:** these are unsuitable for a realistic look.

**E. Renderpeople free samples**
- Free models are "subject to the same terms of use as the charged models in the shop, so they may be used for commercial purposes, like visualization" — [Renderpeople free page](https://renderpeople.com/free-3d-model) (via search snippet).
- Rigged versions: "10-15k polycount (retopologized quads), 8k high-resolution textures" — same source.
- **Very realistic photogrammetry**, but only a handful of free characters (e.g. "Eric rigged 001", "Carla rigged 001", "Rosy"). See [CG Channel 2017](https://www.cgchannel.com/2017/11/download-four-free-renderpeople-rigged-3d-characters), [2019](https://www.cgchannel.com/2019/07/download-four-new-free-renderpeople-stock-3d-characters/) and [2018 animated character](https://www.cgchannel.com/2018/11/download-a-free-renderpeople-animated-character/).
- **License conflict:** the same model is listed under "Extended Use Licensing" on RenderHub (https://www.renderhub.com/renderpeople/eric-rigged-001) but as "CC Attribution" on Sketchfab (https://sketchfab.com/3d-models/eric-rigged-001-rigged-3d-business-man-a46bc9f67aaa415bb4f3241eef900e7f).
- Renderpeople's general EULA historically restricts redistribution of the raw asset and real-time/game use. Real-time/game use was *not verified* for 2026; the license file in the download must be read.

**F. Sketchfab CC0/CC-BY humans**
- Download API needs an authenticated user: "downloading models requires users to be authenticated with a Sketchfab account" (OAuth2).
  - Endpoint: `https://api.sketchfab.com/v3/models/{UID}/download`, which returns temporary glTF/USDZ links.
  - Apps must display the CC license.
  - Sources: [Download API guidelines](https://sketchfab.com/developers/download-api/guidelines), [Downloading models](https://sketchfab.com/developers/download-api/downloading-models)
- In this container, api.sketchfab.com is **blocked** by network policy. A personal API token could work if the host is allowlisted (an inference).

**G. Mixamo (Adobe)**
- Needs a free Adobe ID login, so it is **not scriptable** from our container.
- License per Adobe community/FAQ answers: characters and animations usable royalty-free in commercial games without attribution; the restriction is no reselling/redistributing the raw assets.
  - [Adobe community Mixamo FAQ](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775); [Mixamo characters for commercial games](https://community.adobe.com/t5/mixamo-discussions/mixamo-characters-for-commercial-games/td-p/11815020)
- The official helpx text was not retrieved. The sources are forum posts from Adobe staff.
- Mixamo has a huge clip library, including "Mopping"/"Sweeping"-type clips. This is from memory and *not verified*, so treat it as a gap.

**H. Ready Player Me — DEAD**
- Netflix acquired Ready Player Me in Dec 2025 ([TechCrunch 2025-12-19](https://techcrunch.com/2025/12/19/netflix-acquires-gaming-avatar-maker-ready-player-me/)). The public platform, avatar creator and developer APIs went offline on **31 Jan 2026** ([Wikipedia](https://en.wikipedia.org/wiki/Ready_Player_Me); [FrameVR](https://learn.framevr.io/blog/rpm-closure); [Avatar SDK migration guide](https://avatarsdk.com/blog/2026/07/07/ready-player-me-migration-guide/)).
- Also not realistic; it was a cartoonish style.

**I. Unreal MetaHuman**
- In June 2025 MetaHuman moved under the standard Unreal EULA. MetaHumans count as "non-engine products", so they "can be used in games created in other engines, like Unity or Godot, without incurring the 5% cut". Free under $1M/year revenue.
  - [CG Channel 2025-06-04](https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/); [Digital Production](https://digitalproduction.com/2025/06/05/metahumans-graduate-ready-for-unity-godot-and-the-fab-cash-register/); [Unreal EULA change log](https://www.unrealengine.com/eula-change-log/unreal)
- **Caveats:**
  - It requires an Epic account and Unreal Engine/MetaHuman Creator to author and export, so it **can't be scripted from the container**.
  - Very heavy (≈100k+ tris, many textures, a complex rig of RigLogic + corrective joints). That polycount is a general knowledge estimate, not verified.
  - It is the most realistic option, but a big pipeline effort for Godot.

**J. Reallusion Character Creator / ActorCore**
- Export to game engines requires paid licenses ("export license version"). The CC base topology/rig remains "the property of Reallusion". Letting players change clothing in-game may need an Enterprise license.
  - [Reallusion content store](https://www.reallusion.com/contentstore/charactercreator-official.html); [Content policy](https://www.reallusion.com/license/content.html); [Software EULA](https://www.reallusion.com/Content/EULA/AP/EULA_AP.htm)
- No free export tier was found. **Not suitable.**

**K. AXYZ (anima/4D people)**
- No information retrieved (not searched in depth). Historically commercial, with a few free samples behind an account. Treat as a gap.

### Inferences
- **Recommendation: Rocketbox as the single base.**
  - Use Male/Female_Adult_*, Female_Party_* and Business_* as festival guests.
  - Use Construction_Male_04 / Construction_Male_01 (retextured with a hi-vis vest), or Security_*, as the worker.
  - Use one Adult or Construction avatar as the player body. In first person, hide the head bone or use a separate arms/legs mesh.
  - Use the Rocketbox animations for walk, idle, wait, talk, drink, sit, crouch, cheer, dance, drunk and door-knock.
  - Add CMU mocap (public, commercial OK) for **mop/sweep/wash-window**. There is no Rocketbox clip for that.
- 7–10k tris per character at 2K textures is a good budget for 20–50 festival NPCs plus LODs (Godot auto-LOD).
- The TGA textures must be converted: Godot imports TGA, but repo size/VRAM matter. Note that Rocketbox uses spec/gloss maps from 3ds Max, not PBR. In Godot set metallic 0 and roughness ≈0.6–0.8, and ignore or invert the specular map. Material setup needs manual work: the README itself warns that Max materials import wrongly in Unity, and hair needs alpha-scissor/alpha-hash.
- MakeHuman/MPFB2 is the fallback if more variety or a precise hi-vis outfit is needed (it has CC0 clothes; a hi-vis vest would have to be modeled). It also needs headless Blender in the container.

### Gaps
- Exact polycounts of Rocketbox "hipoly/midpoly/lowpoly" variants. The FBX we measured contained a single mesh of 7.4k or 10.3k tris. Whether the other LODs live inside the `_facial` FBX or the Unity script decimates is unclear. The Frontiers paper (frontiersin.org) is blocked in this container.
- No Godot-specific Rocketbox project or repo was found by search.
- Quaternius UAL exact clip names and Standard-vs-Pro split could not be verified (quaternius.com, itch.io pages not fetched).
- Renderpeople's current (2026) EULA regarding real-time/game use was not retrieved.
- AXYZ was not researched.

---

## 2. Which can be retargeted to one skeleton in Godot 4 (SkeletonProfileHumanoid / BoneMap)?

### Takeaway
All candidates (Rocketbox Biped, CMU BVH, Quaternius UAL, Mixamo, MakeHuman) are standard humanoids and can be mapped to Godot's **SkeletonProfileHumanoid** via a **BoneMap** in the import dialog. Godot 4.5's auto-mapper regexes explicitly cover Biped-style names (`pelvis`, `thigh`, `calf`, `clavicle`, `up.*arm`, `(low|fore).*arm`, standalone ` L `/` R ` side tokens). Rocketbox should therefore auto-map mostly cleanly; the fingers may need manual fixes.

### Cited Findings
- **Godot workflow:** select Skeleton3D in the Advanced Import dialog, create a BoneMap, and set the profile to SkeletonProfileHumanoid. Auto-mapping uses bone-name pattern matching. "Fix Silhouette" handles A-pose models, and T-pose isn't required with the humanoid profile. Animations are imported "As AnimationLibrary" with the same BoneMap/profile.
  - [Godot 4.5 docs: Retargeting 3D Skeletons](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/retargeting_3d_skeletons.html); [Godot blog: Animation retargeting in Godot 4.0](https://godotengine.org/article/animation-retargeting-in-godot-4-0/)
- **Godot warning:** the option to strip/overwrite bone rests "can produce horrible results if the original Bone Rest set externally is important". For that case the docs point to the Realtime Retarget Module. — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- **Godot 4.5 auto-mapper source** (`editor/scene/3d/bone_map_editor_plugin.cpp`, tag 4.5-stable), read by us:
  - Pick-lists include "hip", "pelvis", "waist", "torso", "spine", "foot", "ankle", "knee", "shin", "calf", "leg", "up.*leg", "thigh", "toe", "ball", "hand", "wrist", "palm", "finger", "shoulder", "clavicle", "collar", "(low|fore).*arm", "elbow", "up.*arm", "arm", "neck", "head", "eye", "jaw".
  - Left/right detection regexes: `(?<![a-zA-Z])left` and `(?<![a-zA-Z0-9])l(?![a-zA-Z0-9])` (same for r/right).
  - So "Bip01 L Thigh" maps to LeftUpperLeg, "Bip01 R Forearm" to RightLowerArm, and so on.
  - Source: https://raw.githubusercontent.com/godotengine/godot/4.5-stable/editor/scene/3d/bone_map_editor_plugin.cpp
- **Skeletons of the candidates:**
  - **Rocketbox:** Bip01 Biped with 80 skinned bones incl. facial (measured). Root "Bip01" → "Bip01 Pelvis" → Spine/Spine1/Spine2 → Neck → Head; L/R Clavicle → UpperArm → Forearm → Hand → Finger0..4 (3 joints each); Thigh/Calf/Foot/Toe0. — [repo](https://github.com/microsoft/Microsoft-Rocketbox)
  - **CMU BVH:** joints `Hips LHipJoint LeftUpLeg LeftLeg LeftFoot LeftToeBase RHipJoint … LowerBack Spine Spine1 Neck Neck1 Head LeftShoulder LeftArm LeftForeArm LeftHand LeftFingerBase LeftHandIndex1 LThumb …`, recorded at 120 fps (Frame Time .0083333). Measured on 14_13.bvh. — https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/data/014/14_13.bvh
    - **Godot cannot import BVH natively.** Convert BVH to FBX/glTF in Blender first (Blender's BVH importer + glTF exporter, headless).
  - **Quaternius UAL:** "universal humanoid rig… compatible with Unreal Engine, Godot and Unity, ready for retargeting"; also "Compatible with other common rigs (Mixamo for example)". An itch.io user reports it works with Mixamo via Godot's humanoid profile. — [Godot Asset Store](https://store.godotengine.org/asset/quaternius/universal-animation-library/); [itch.io](https://quaternius.itch.io/universal-animation-library)
  - **MakeHuman/MPFB:** retargeting MocapOnline animations to MakeHuman in Godot 4.2.1 failed for one user — [Godot forum](https://forum.godotengine.org/t/retargeting-animations-to-makehuman/56348). MPFB's "game engine" rig or a Mixamo-compatible rig is preferable (inference).
- Godot 4.3+ imports FBX natively via ufbx, so FBX2glTF is no longer needed. — [Godot docs: Available 3D formats](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)

### Inferences
- **Simplest path:** keep all Rocketbox avatars and Rocketbox animations on their native Biped skeleton. They share it, so no retargeting is needed. Apply the BoneMap + SkeletonProfileHumanoid only for **foreign** clips (CMU mop/sweep, Quaternius UAL, Mixamo). Use one saved `BoneMap` resource (`rocketbox_bonemap.tres`) on all Rocketbox imports so the bone names become "Hips/Spine/LeftUpperLeg…", and every humanoid clip then plays on every character.
- The CMU BVH skeleton has an extra `LHipJoint`/`RHipJoint`, `LowerBack` and `Neck1`, and its rest pose isn't a T-pose. Expect some cleanup (rest fix, foot sliding). Blender-side retargeting to the Rocketbox skeleton, then export to glTF, may give better results than Godot's import-time retarget.
- Rocketbox animations come as `.max.fbx` with a single take "Take 001". Name each clip on import (Godot's AnimationLibrary import, or a script setting `_subresources` in `.import` files).

### Gaps
- Not tested in an actual Godot 4.5 editor import: whether Rocketbox's Biped auto-maps 100% (especially the Finger0 = thumb convention, and the `Bip01` root vs `Bip01 Pelvis` hips) and whether its bind pose needs "Fix Silhouette".
- No public Godot 4 project using Rocketbox or MPFB characters with retargeted animations was found.

---

## 3. Which are GitHub-hosted (raw downloads work from our container)?

### Takeaway
**Rocketbox (MIT) and the CMU BVH mirrors are on GitHub and downloadable file-by-file from raw.githubusercontent.com.** Both were verified with HTTP 200 from this container. Partial `git clone --filter=blob:none` also works for listing. MPFB2 code is on GitHub, but its asset pack and Blender are separate. Quaternius, Kenney, OpenGameArt, Sketchfab, Mixamo, Rokoko and Renderpeople are **not** GitHub-hosted, and several of those hosts are blocked here.

### Cited Findings
- **Rocketbox:**
  - Raw downloads work (FBX binary header received, HTTP 200). Rocketbox files are stored as normal git blobs, not LFS pointers. The `.gitattributes` check returned 404, so there is no LFS.
  - URL pattern: `https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Avatars/<Adults|Professions|Children>/<Name>/Export/<Name>.fbx`, plus `/Textures/<id>_body_color.tga` etc. Animations: `https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/Assets/Animations/all_animations_max_motextr_static/<clip>.max.fbx`.
  - `github.com/.../tree/...` HTML and `codeload.github.com` zip were 403 through the proxy; `git clone --filter=blob:none --no-checkout --depth 1 https://github.com/microsoft/Microsoft-Rocketbox.git` worked. Own test, 2026-12-09.
  - Repo: https://github.com/microsoft/Microsoft-Rocketbox
- **CMU mocap BVH mirrors:**
  - https://github.com/una-dinosauria/cmu-mocap (2,548 .bvh files under `data/0XX/XX_YY.bvh`, plus `cmu-mocap-index-text.txt`). Identical README at https://github.com/meshula/cmu-mocap.
  - Raw download of `data/014/14_13.bvh` returned HTTP 200, 2.48 MB, 3,265 frames. Own test.
  - Categorized previews: https://github.com/Shriinivas/cmubvh
- **MPFB2:** code at https://github.com/makehumancommunity/mpfb2. The LICENSE.md raw fetch worked (the CC0 assets license is quoted above).
- **Bandai Namco dataset:** on GitHub (https://github.com/BandaiNamcoResearchInc/Bandai-Namco-Research-Motiondataset), but its license is non-commercial (see section 4).
- **Hosts blocked in this session (proxy 403 / DNS fail):** quaternius.com, opengameart.org, kenney.nl, static.makehumancommunity.org, api.sketchfab.com, www.frontiersin.org, mocap.cs.cmu.edu. Observed in this session's proxy logs.

### Inferences
- A download script can fetch a curated set of about 20 avatars plus about 40 clips from Rocketbox (~1–2 GB including TGA textures; textures dominate at ~90 MB per avatar). It should then convert TGA to PNG (PIL is available in the container) before committing to the repo.
- Quaternius UAL would need quaternius.com or itch.io to be allowlisted, or a manual download by the user.

### Gaps
- Whether itch.io / store.godotengine.org downloads work from the container was not tested (not probed, per network policy).

---

## 4. Animation sources with permissive licenses (walk, idle, talk, drink, sit, crouch, and especially cleaning: scrubbing / mopping / pressure-washing)

### Takeaway
- **Rocketbox (MIT)** covers all "festival guest" motions: walk, idle, wait, talk, drink, sit, crouch, cheer, dance, drunk, door-knock.
- **CMU Graphics Lab mocap** is the best free source of **cleaning** motions and is explicitly free for commercial use: mop floor, sweep floor, wash windows, drink soda, squat/bend.
- **No free pressure-washer clip exists.** Approximate it by procedurally aiming a held lance on an idle/stand pose with IK, or adapt "wash windows".
- **Avoid** Bandai Namco (CC BY-NC) for a commercial Steam game.
- **100STYLE (CC BY 4.0)** is usable with attribution, for stylistic walks.

### Cited Findings
- **CMU Graphics Lab Motion Capture Database.**
  - Usage rights in the BVH conversion's READMEFIRST: "CMU places no restrictions on the use of the original dataset, and I (Bruce) place no additional restrictions on the use of this particular BVH conversion."
  - It quotes mocap.cs.cmu.edu: "Use this data! This data is free for use in research and commercial projects worldwide. If you publish results obtained using this data, we would appreciate it if you would … add this text to your acknowledgments section: 'The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.'"
  - **Attribution is requested, not required.** Add it to the credits anyway.
  - Source: [READMEFIRST.txt](https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/READMEFIRST.txt)
  - Note: a Hugging Face mirror tags it cc-by-4.0, which conflicts with the "no restrictions" reading ([HF CMUMDB](https://huggingface.co/datasets/ckinpdx/CMUMDB)). The primary CMU text says free for commercial use.
- **CMU clips relevant to Dixi Dynasty**, from [cmu-mocap-index-text.txt](https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/cmu-mocap-index-text.txt). URL pattern: `https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/data/0SS/SS_TT.bvh`.
  - **mop floor:** 14_13, 14_15
  - **sweep floor:** 13_23, 13_24, 13_25, 14_16
  - **wash windows** (≈ wiping/scrubbing a vertical surface, useful for scrubbing Dixi walls and doors): 13_20, 13_21, 13_22, 14_10, 14_11, 14_12; also 15_04/15_05/15_11/15_12 (mixed with other actions)
  - **drink soda:** 13_07, 13_08, 13_09, 14_04, 14_05, 14_37
  - **bend over, scoop up, rise:** 02_06; **wash self:** 02_10
  - **sit on stool / stand up:** 13_01–13_06, 14_27–14_36
  - **walk:** 02_01, 02_02, 07_01…
  - "friends meet, hang out": 18_12/19_12
  - 698 index lines match walk/idle/stand/wait/talk/crouch/kneel/squat.
- **Rocketbox animations (MIT):** full list in section 1. Clip names include walk, idle_waiting, gestic_talk, drink_drinking, crouch_*, sit_*, cheer, dancing, idle_drunk, knock_door. — https://github.com/microsoft/Microsoft-Rocketbox/tree/master/Assets/Animations
- **100STYLE:**
  - Licensed "under a Creative Commons Attribution 4.0 International License". Creative/commercial users should credit "The 100STYLE Dataset - Ian Mason".
  - Xsens capture at 60 fps, 100 locomotion styles, 4M+ frames, BVH. Downloads are on Zenodo (16.2 GB) or Google Drive; not GitHub.
  - Sources: [100STYLE page](https://ianxmason.github.io/100style); [Zenodo](https://zenodo.org/record/8127870)
- **Bandai Namco Research Motiondataset:** README lists both datasets as "CC BY-NC 4.0" (secondary sources even say BY-NC-ND), so it is **not usable commercially**.
  - [README](https://github.com/BandaiNamcoResearchInc/Bandai-Namco-Research-Motiondataset/blob/master/README.md); [AUTOMATON](https://automaton-media.com/en/news/20220430-12213/)
- **Quaternius UAL 1/2:** CC0, no attribution needed. Locomotion, sitting, crawl, push; UAL2 adds "farming" and others. Free Standard version is a subset. No cleaning clips confirmed. — [quaternius.com UAL](https://quaternius.com/packs/universalanimationlibrary.html); [UAL2](https://quaternius.com/packs/universalanimationlibrary2.html)
- **Rokoko free motion assets:**
  - "can be used in any animation, VFX, game, 3D project you want, including for commercial use".
  - Requires a free Rokoko account plus the Rokoko Studio app. **Not scriptable.**
  - The free count has varied over time (150 to 263).
  - Sources: [Rokoko free mocap assets](https://www.rokoko.com/ja/mocap/free-mocap-assets); [Rokoko Motion Library](https://www.rokoko.com/motion-library); [CG Channel 2020](https://www.cgchannel.com/2020/03/get-150-free-mocap-moves-from-rokokos-motion-library)
- **Mixamo:** royalty-free in commercial games, no attribution, no raw redistribution. Needs an Adobe ID, so it is **not scriptable**. — [Adobe community FAQ](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775)

### Inferences
- **Concrete pipeline proposal:**
  1. Script-download the Rocketbox avatars and clips plus CMU 14_13/14_15 (mop), 13_23/14_16 (sweep), 13_20/14_10 (wash windows) and 13_08 (drink).
  2. Batch-convert BVH to glTF in headless Blender (if Blender/bpy can be installed from PyPI; package registries are typically allowed).
  3. Import everything in Godot with one humanoid BoneMap.
- **Player body (first-person):** play the CMU mop or wash-windows clip on the player's own Rocketbox body. Hide the head and neck (or set `Skeleton3D` bone scale to 0). Optionally blend the upper body only, via an AnimationTree with a bone filter on Spine and up, so the legs follow locomotion.
- **Pressure-washing:** use the Rocketbox `m_idle_neutral` / `m_crouch_idle` pose plus a two-bone IK (`SkeletonIK3D`, deprecated in 4.x; prefer `LookAtModifier3D`/`SkeletonModifier3D`-based IK in 4.4+) holding the lance toward the target. This is an inference, not verified.
- Rocketbox `m_knock_door`, `m_try_door_inwards/outwards`, `m_idle_waiting_*`, `m_idle_nervous_*` and `m_waiting_walk` suit "guests queuing for the Dixi" gameplay.

### Gaps
- Free *pressure-washing* or *scrubbing-with-brush-at-ground-level* mocap: none found with a commercial-OK license.
- Mixamo's exact clip names for cleaning ("Mopping", "Sweeping", "Wiping") were not verified (login needed).
- CMU clip quality (marker noise, 120 fps, non-T-pose rest) was not evaluated visually; only the headers were checked.
- Whether Blender/bpy can be pip-installed in this container was not tested.

---

### Quick ranking table (fit for Dixi Dynasty)

| # | Source | License / attribution | Script download w/o login? | Format | Realism / polys | Animations | Fit |
|---|---|---|---|---|---|---|---|
| 1 | Microsoft Rocketbox https://github.com/microsoft/Microsoft-Rocketbox | MIT. Include the copyright notice "Copyright (c) 2020 Microsoft" + MIT text in credits/licenses | **Yes** (raw.githubusercontent.com, verified) | FBX 7.4 + TGA 2K | Semi-realistic, 7.4k–10.3k tris (measured), 80 bones Biped + facial | 417 clips: walk, idle, wait, talk, drink, sit, crouch, cheer, dance, drunk, door-knock, work; **no cleaning** | ★★★★★ guests, worker (retexture vest), player body |
| 2 | CMU mocap BVH https://github.com/una-dinosauria/cmu-mocap | Free for research & commercial; acknowledgment requested (not required) | **Yes** (raw GitHub, verified) | BVH 120 fps | n/a (motion only) | **mop, sweep, wash windows**, drink, sit, walk, squat | ★★★★★ cleaning motions |
| 3 | MakeHuman MPFB2 https://github.com/makehumancommunity/mpfb2 | Code GPLv3; assets and output CC0, no attribution | Code yes; assets and Blender separately | glTF/FBX via Blender | Semi-realistic, configurable | Rigs/poses only | ★★★☆☆ variety / fallback |
| 4 | 100STYLE https://ianxmason.github.io/100style | CC BY 4.0; credit "The 100STYLE Dataset - Ian Mason" | Zenodo / GDrive (not GitHub) | BVH 60 fps | n/a | 100 walk styles | ★★☆☆☆ |
| 5 | Quaternius UAL / Base Characters https://quaternius.com | CC0 | quaternius.com blocked here; itch.io/Godot store not tested | FBX/glTF | **Stylized**, ~13k tris | 120+/130+ clips (Standard = subset) | ★★☆☆☆ (anims only) |
| 6 | Mixamo https://www.mixamo.com | Royalty-free in games, no attribution, no redistribution | **No** (Adobe ID) | FBX | Stylized chars | Huge library | ★★☆☆☆ manual only |
| 7 | Rokoko free assets https://www.rokoko.com/motion-library | Commercial OK | **No** (account + app) | FBX | n/a | 150–263 free clips | ★★☆☆☆ manual only |
| 8 | Renderpeople free https://renderpeople.com/free-3d-model | Same terms as paid (commercial "visualization"; game use unclear) | Unclear | FBX etc. | Photoreal scan, 10–15k, 8K tex | Few rigged, 1 animated | ★★☆☆☆ license risk |
| 9 | MetaHuman | UE EULA; usable in Godot since 6/2025, free < $1M revenue | **No** (Epic + UE) | FBX via UE | AAA realistic, very heavy | Via UE | ★☆☆☆☆ effort |
| 10 | Sketchfab CC0/CC-BY | Per model; CC-BY needs credit | **No** (OAuth; api.sketchfab.com blocked) | glTF | Varies | Varies | ★☆☆☆☆ |
| ✗ | Bandai Namco Motiondataset | CC BY-NC 4.0, **non-commercial** | GitHub yes | BVH | — | — | Not allowed |
| ✗ | Ready Player Me | Service shut down 31 Jan 2026 | — | — | — | — | Dead |
| ✗ | Character Creator / ActorCore | Paid export license | No | — | — | — | Not free |
