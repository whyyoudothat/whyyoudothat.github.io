# Sound design for physics and ambience (Dixi Dynasty, Godot 4.5.1): downloadable free sounds and how to implement them

Research date: 2026-12-14. All "verified" statements about downloads were tested from this cloud container (curl / git / ffprobe). Notes on network access from this container:
- **Works:** `raw.githubusercontent.com` (any public repo), `git clone https://github.com/...` (including `--filter=blob:none --sparse`), `huggingface.co/datasets/.../resolve/main/...`, GitHub *search* API (`gh api search/repositories`).
- **Blocked or 403:** `archive.org`, `freesound.org`, `cdn.freesound.org`, `kenney.nl`, `opengameart.org`, `sfxmint.com` (all proxy `connect_rejected`). `codeload.github.com` tarballs and `api.github.com/repos/<owner>/<repo>` returned 403 "GitHub access to this repository is not enabled for this session" for repos not attached to the session. So use **raw URLs or git clone**, not ZIP downloads.
- WebFetch could not reach docs.godotengine.org, asoundeffect.com, gamedeveloper.com, mitp-content-server.mit.edu or gta.com.ua. Godot facts below come from the engine's own doc XML and C++ source on GitHub (tag `4.5.1-stable`). AAA facts come from search-result summaries.

---

## Q1. Which GitHub repos mirror Kenney's CC0 audio packs (Impact Sounds, RPG Audio, Interface Sounds)? Exact raw URLs and licence check

### Takeaway
Two mirrors are confirmed and download from the container. **lavenderdotpet/CC0-Public-Domain-Sounds** contains Kenney Impact Sounds, RPG Audio, Interface, UI, Digital, Casino, Voiceover and Music Jingles, together with Kenney's original `License.txt` (CC0). **Boyquotes/kenney-impact-sounds-for-godot** is a Godot-ready copy of Impact Sounds under a CC0 LICENSE. The Kenney footsteps cover only carpet/concrete/grass/snow/wood, 5 takes each, at about 85 kbps OGG. That is fine as a fallback, but the Oculus pack (Q3) is better for realistic walking.

### Cited Findings
- `Boyquotes/kenney-impact-sounds-for-godot` holds 130 OGGs under `addons/kenney impact sounds/`: `footstep_{carpet,concrete,grass,snow,wood}_000..004.ogg` and `impact_{bell_heavy,generic_light,glass_heavy/light/medium,metal_heavy/light/medium,mining,plank_medium,plate_heavy/light/medium,punch_heavy/medium,soft_heavy/medium,tin_medium,wood_heavy/light/medium}_000..004.ogg`. Its LICENSE is the CC0 1.0 legal code. — [repo](https://github.com/Boyquotes/kenney-impact-sounds-for-godot); [LICENSE](https://raw.githubusercontent.com/Boyquotes/kenney-impact-sounds-for-godot/HEAD/LICENSE)
- Example raw URL (verified; Vorbis, 44.1 kHz stereo, 0.78 s, about 85 kbps): `https://raw.githubusercontent.com/Boyquotes/kenney-impact-sounds-for-godot/HEAD/addons/kenney%20impact%20sounds/footstep_grass_000.ogg` — [file](https://raw.githubusercontent.com/Boyquotes/kenney-impact-sounds-for-godot/HEAD/addons/kenney%20impact%20sounds/footstep_grass_000.ogg)
- `lavenderdotpet/CC0-Public-Domain-Sounds` (top-level LICENSE = CC0 1.0) has these folders: `kenney_impactsounds` (133 files), `kenney_rpgaudio` (55), `kenney_interfacesounds` (103), `kenney_uiaudio` (55), `kenney_digitalaudio`, `kenney_casinoaudio`, `kenney_voiceoverpack`, `kenney_musicjingles`. — [repo](https://github.com/lavenderdotpet/CC0-Public-Domain-Sounds); [LICENSE](https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/HEAD/LICENSE)
- Kenney's original licence text is in the mirror: "Impact Sounds (1.0) … Creation date: 19-12-2019 … License: (Creative Commons Zero, CC0) … free to use in personal, educational and commercial projects. Support us by crediting Kenney or www.kenney.nl (this is not mandatory)". — [kenney_impactsounds/License.txt](https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/HEAD/kenney_impactsounds/License.txt)
- Kenney RPG Audio in the same mirror includes `kenney_rpgaudio/Audio/footstep00..09.ogg`, `creak1..3.ogg`, `doorOpen_1..2.ogg`, `doorClose_1..4.ogg`, `cloth1..4.ogg`, `dropLeather.ogg`, `chop.ogg`. — [repo tree](https://github.com/lavenderdotpet/CC0-Public-Domain-Sounds/tree/HEAD/kenney_rpgaudio/Audio)
- Other Kenney audio mirrors found by GitHub search (CC0 per GitHub licence field, contents listed but not audited file-by-file):
  - `ismetcabbar9-oss/kenney-audio-assets`: folders "Digital sounds (60)", "Casino sounds (50)", "UI sounds (50)", "RPG sounds (50)".
  - `zuujis-cc0/opengameart-kenney-sound-effect`: RPGsounds_Kenney, kenney_interfaceSounds, casino and voiceover packs, plus a LICENSE and MANIFEST.tsv.
  - `Boyquotes/kenney-rpg-audio-for-godot` and `Calinou/kenney-ui-audio` (Hugo Locurcio).
  - `mge372585-png/kenney-audio-packs` contains `kenney_impact-sounds.zip`, `kenney_interface-sounds.zip`, `kenney_digital-audio.zip`, but the repo has no licence field.
  — [GitHub search API results](https://api.github.com/search/repositories?q=kenney+audio); [ismetcabbar9-oss](https://github.com/ismetcabbar9-oss/kenney-audio-assets); [zuujis-cc0](https://github.com/zuujis-cc0/opengameart-kenney-sound-effect)
- `Robj1925/free-sfx-library` re-hosts the whole lavender collection plus Kenney Interface/UI audio. Its LICENSE-NOTES says every file is CC0, public domain or Unlicense, "Each license was read in the source itself … on 2026-11-29", and the original licence texts are copied into `licenses/<source>/`. — [LICENSE-NOTES.md](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/LICENSE-NOTES.md)
- `KenneyNL/Starter-Kit-FPS` (Kenney's own GitHub org) contains `sounds/jump_a.ogg`, `jump_b.ogg`, `jump_c.ogg`, `land.ogg`. — [repo](https://github.com/KenneyNL/Starter-Kit-FPS)

### Inferences
- For the game, `lavenderdotpet/CC0-Public-Domain-Sounds` is the best single source. It holds all the Kenney packs and many more CC0 packs (mud, plastic, wood/metal, splashes; see Q3) under one CC0 LICENSE.
- Kenney footsteps are short and fairly "game-y" at 85 kbps. Use them for carpet, snow and wood if needed, and use Oculus FEET (Q3) for grass, dirt, concrete and wood walk/run/land.

### Gaps
- I did not verify the asset licence of `KenneyNL/Starter-Kit-FPS` (the repo licence field was not read). Kenney's assets are normally CC0, but check that repo's LICENSE before using `jump_*.ogg` / `land.ogg`.
- Kenney has no gravel, mud or water footsteps.

---

## Q2. FSD50K on Hugging Face: fetching single clips without 30 GB, file layout, per-clip licence, and clip IDs for each need

### Takeaway
`Fhrozen/FSD50k` on Hugging Face stores FSD50K as **one WAV file per clip** (51,213 files). Any single clip downloads directly as `https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/{dev|eval}/{freesound_id}.wav` (verified for 18 clips). The per-clip licence is in `metadata/{dev,eval}_clips_info_FSD50K.json`. Filter to CC0 (about 37 % of dev clips), use CC-BY with credits, and **reject CC-BY-NC and Sampling+**. The clips are 44.1 kHz 16-bit **mono**, so they suit 3D emitters better than wide stereo beds.

### Cited Findings
- **Layout of `Fhrozen/FSD50k`:**
  - `clips/dev/`, `clips/eval/`
  - `labels/dev.csv` (3.3 MB), `labels/eval.csv`, `labels/vocabulary.csv`
  - `metadata/dev_clips_info_FSD50K.json` (22.5 MB), `metadata/eval_clips_info_FSD50K.json` (4.5 MB), `metadata/pp_pnp_ratings_FSD50K.json`, `metadata/class_info_FSD50K.json`
  - Dataset tag: `license:cc-by-4.0`. Not gated.
  — [HF API tree](https://huggingface.co/api/datasets/Fhrozen/FSD50k/tree/main); [dataset page](https://huggingface.co/datasets/Fhrozen/FSD50k)
- From the README:
  - "All clips are provided as uncompressed PCM 16 bit 44.1 kHz mono audio files."
  - The `fname` "is the Freesound id".
  - "Each clip has its own license as defined by the clip uploader in Freesound … These licenses are CC0, CC-BY, CC-BY-NC and CC Sampling+."
  - "FSD50K as a whole … is released under CC-BY [4.0]".
  — [README](https://huggingface.co/datasets/Fhrozen/FSD50k/blob/main/README.md)
- Licence counts in `dev_clips_info_FSD50K.json` (my count): CC-BY 3.0 = 20,017; CC0 = 14,959; CC-BY-NC 3.0 = 4,616; Sampling+ = 1,374. Each entry has `title`, `description`, `tags`, `license`, `uploader`. — [metadata file](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/metadata/dev_clips_info_FSD50K.json)
- The FSD50K vocabulary (200 classes) has no specific class for vacuum cleaner, rustling leaves, tyre squeal or pressure washer. The closest classes are `Domestic_sounds_and_home_sounds`, `Wind`, `Screech`/`Squeak`, `Hiss`, `Splash_and_splatter`, `Liquid`, so a title/tag text search is needed. — [vocabulary.csv](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/labels/vocabulary.csv)
- Other HF copies:
  - `philgzl/fsd50k` (cc-by-4.0 tag; `data/` shards).
  - `CLAPv2/FSD50K` (`data/` shards, no licence tag).
  - `Atotti/fsd50k-cc0-Qwen3-Omni-captioned` (CC0 subset with AI captions, parquet).
  - `HughXuechen/fsd50k-cc0-curated-v1` (cc0-1.0 tag, `fsd50k_cc0_dev_curated_v1_manifest.csv`, preprocessed audio).
  — [HF dataset search](https://huggingface.co/api/datasets?search=fsd50k)

**Clip IDs found by searching labels, titles and tags.** Columns: ID, split, licence, uploader, title, duration where I downloaded and ffprobed it. URL = `https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/<split>/<ID>.wav`. Sources: [dev metadata](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/metadata/dev_clips_info_FSD50K.json), [eval metadata](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/metadata/eval_clips_info_FSD50K.json), [labels](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/labels/dev.csv).

- **Footsteps on grass (CC0):**
  - 319206 dev worthahep88 "Dry Grass Crunch.wav" (3.24 s, verified)
  - 362249 dev DSOADigital "grass footsteps fast"
  - 335176 dev jorgepotter "Walking_Grass"
  - 48248 dev stomachache "footstepswetgrass"
  - 155920 dev Shadowedhunter "Grass Running"
  - 381194 dev hmoosher "yellow grass"
  - CC-BY 3.0 alternatives: 167157 eval kMoon "Footsteps_Grass"; 370931 dev sjturia "stepping on crunchy grass"
- **Footsteps on gravel (CC0):**
  - 398778 dev Anthousai "footsteps - gravel 01" (8.67 s, verified)
  - 267499 eval purplewalrus23 "Footsteps_On_Rough_Gravel" (8.96 s, verified)
  - 166510 / 223154 dev Yoyodaman234 "dirt/gravel footstep 2/3"
  - 419931 dev "Walk on a gravel"
  - 364702 eval alegemaate "Walk Gravel"
  - 422743 / 422747 / 422758 dev KieranKeegan "Footsteps_Gravel_1/3/4"
  - 74924 dev epsilon24 "Steps sand beach" (lake/campsite beach)
- **Mud / wet (CC0):**
  - 30934 dev aust_paul "mud of jungle footsteps" (5.99 s, verified)
  - 189229 dev Starvolt "Wet Footsteps 1 Rear"
  - 404472 dev "walking on wet road"
  - 335760 dev j1987 "wet_rubber_footsteps"
- **Wood / decks (CC0):**
  - 154663 dev crcavol "Footsteps_Deck_Walking" (marina jetty)
  - 119132 dev esperri "Footsteps on Hardwood"
  - 266528 eval "Footsteps On Wood Stairs"
  - 204468 dev harleto "woman_walking_on_stage" (festival stage)
- **Stone / concrete / asphalt (CC0):**
  - 219673 eval harrietniamh "Footsteps on Concrete"
  - 431902 dev "Footsteps on concrete"
  - 422756 / 422762 dev KieranKeegan "Footsteps_Stone_2/4"
  - 258004 dev DallasBass "Walking down the mountain river (steps stones)"
- **Jump / land (CC0):**
  - 422751 dev KieranKeegan "Landing_Forest_1"
  - 148796 dev SpliceSound "Footsteps, Solid Wood, … Jumping"
  - 346692 / 346693 / 346695 dev Adam_N "Body fall_04/03/01" (heavy landing or fall)
- **Door creak / squeak (CC0):**
  - 104096 dev RutgerMuller "Wooden Door Squeaking Opened Slowly 3"
  - 104095 / 104097 / 104098 / 104102 / 104103 dev RutgerMuller "Wooden Door Squeaking Short/1/2/3"
  - 109825–109831 dev uwesoundboiz "TubeSqueak0x" (rubbery squeaks)
- **Plastic door / portable toilet (CC0):**
  - **422675 dev Lynx_5969 "Plastic Door Close.wav"**, description "Plastic entrance door sound effect." (0.53 s, verified)
  - **429131 dev leonelmail "Toilet Door Saniraty Door Opens Hits Close"**, "Rio de Janero Airport - Toilet door … opens hits close." (2.19 s, verified)
  - 369106 dev newagesoup "VSH-49-plastic-crack-bright-slam-med"
  - **369107 dev newagesoup "VSH-50-thump-bright-plastic-slam-med"** (1.37 s, verified)
  - 217389 / 217390 dev 18hiltc "Tapping Plastic"
- **Door slam (CC0):**
  - 131876 dev sKydran "Door Slam"
  - 164663 dev Adam_N "Door_slam_2"
  - 217796 dev kd_jack "Door slam far"
  - 104528 dev skyumori "Door_Close_Sqeuak_02"
- **Latch / lock (CC0):**
  - 235661 dev Coonick "Unlocking Door"
  - 119077 eval domrodrig "Door opening; unlocking_1-2"
  - 128178 eval FunnyMan374 "Unlock and Lock the Front door"
  - CC-BY 3.0: 197306 dev beerbelly38 "door_latch_open"; 138320 dev Tdude9000 "Wooden_Door_Closing_with_MetalLatch"
- **Pressure washer / spray (CC0):**
  - **434660 dev CLaforet "StartingPowerWasher.wav"** (27.1 s, verified). The description says it is several pull-start cranks, then the engine catches, runs briefly and sputters out. That makes it a petrol motor, not spray.
  - 164685 dev Adam_N "Spray 3"
  - 178751 eval forestclay "Febreze Spray" (Hiss)
  - 328879 dev einaveinav23 "water hose.wav" (9.5 s), but its description says "Water running down the drain of the sink", so it is not a hose.
- **Vacuum (CC0):**
  - **94293 eval higginsdj "vacuum_cleaner_motor_24_96_mono"** (10.06 s, verified)
  - **94284 eval higginsdj "Vacuum_cleaner_suction_3_zones_24_96_mono"** (24.26 s, verified)
  - 50763 / 50764 dev RutgerMuller "Vacuum Cleaner 2/3"
  - 28012 / 28013 dev Konamiuss "Vacuum_Low"/"Vacuum_Power"
  - 154783 / 154790 eval jpkweli "Vacuum Turning On and Running"/"Turning Off"
  - 146200 dev brumbar "Vacuum Cleaner"
  - 213567 eval Woodylein "Dyson DC35 Engine"
  - CC-BY 3.0: 430632 dev InspectorJ "Vacuum Cleaner, On Idle Off, Close, A"
- **Crowd chatter / walla (CC0):**
  - **320469 dev Alcappuccino "Amusement Park 'Prater' in Vienna"**, "People talking and laughing, fun rides in the background, no music" (8.36 s, verified; ideal for the Kirmes)
  - 174229 eval cognito perceptu "restaurant.wav", "conference hall … meal … about 80 people. Jumbled voices, the tink of plates" (18.8 s, verified; beer tent / wine festival)
  - 222993 dev ZyryTSounds "People (talking)" (18.8 s, verified)
  - 121877 eval Flylab "folla_fiera" (book fair stand, 11.7 s, verified)
  - 184833 dev Gauraa "Crowd"
  - 233206 eval polanko
  - 17123 eval "crowd small hall"
  - CC-BY 3.0: 96937 / 96938 eval Tomlija "kst walla 90"; 72433 eval jppi_Stu "sw_MealChatter_LargeRoom"; 98230 dev Smokey_B "VA State Fair #5"
- **Stadium (CC0):**
  - 133833 dev zedkah "west ham bubbles" (football crowd singing)
  - 130568 eval benfree "RoaringCrowd"
  - 102103 dev sagetyrtle "crowd_applause_04"
- **Wind (CC0):**
  - 238040 dev raremess "!rm_tree_wind" (9.23 s, verified)
  - 104078 dev RutgerMuller "Wind Low Short"
  - 135034 eval MrLindstrom "Windloop6sec"
  - 165345 dev "light wind blowing"
  - 180328 dev Aeonemi "Soft Wind Blowing"
  - 162252 dev qubodup "High Seas Wind Ambient Noise" (marina)
- **Leaves rustle:** CC0 is thin: 238040 (tree wind); 235755 dev elliotlp "Crumple Dry Leaf 1"; 209620 eval Soundscape_Leuph "leaves2" (also labelled Chatter/Traffic). CC-BY 3.0 is better:
  - 129427 / 129429 dev le_abbaye_Noirlac "Tree Rustle 3/1"
  - 386667 dev laurenmg95 "rustling_leaves"
  - 253612 dev xtrgamr "LEAVES"
  - 27977 dev Corsica_S "walking in leaves"
  - 235514 eval ceberation "Footsteps on leaves"
- **Birds (CC0):**
  - 122618 eval urupin "Chaffinch" (a common German bird)
  - 148155 dev LeicesterSoundmap "Birdsong at Equity Road"
  - 164483 / 164489 dev Adam_N "Birdsong single isolated"/"Tweeting"
- **Engine (CC0):**
  - 149193 eval videog "tractor idling" (farm festival)
  - 113180–113210 dev victormalloy: Aston/Porsche/Maserati ignitions and revs (sports cars, not a van)
  - CC-BY 3.0, closer to a van: 102858 dev dobroide "20100804.van.idling.departing"; 89948 dev Loffy "car_inside_start_idle_diesel_engine"; 75362 dev the_bloke33 "Diesel Car Star Rev Stop"; 195455 / 195456 dev phenoxy "DieselCarThrottles"
- **Tyre squeal (CC0):**
  - 104026 dev RutgerMuller "Tires Squeaking", "Rubber tires breaking and squeaking on the streets of Hilversum" (2.0 s, verified)
  - 178889 eval martian "car park skiding corner" (7.24 s, verified)
  - 131385 dev musicmasta1 "CarStartSkidCrash"
  - CC-BY 3.0: 71736–71739 dev audible-edge "Chrysler LHS tire squeal 01–04"; 217542 dev Iberian_Runa "Car Breaking Skid 01"; 425861 dev Soundholder "VW Golf II Diesel … Brake Tyres Friction"
- **Thud / plastic impacts (CC0):**
  - 346692–346695 Adam_N body falls
  - 264879 eval Mafon2 "Three dull thumps with hammer"
  - 125166 eval "soft-plastic-pings"
  - 369106 / 369107 newagesoup plastic slams
- **Splash (CC0):**
  - 164591–164594 dev Adam_N "Water splash 1–4"
  - 148317 eval timgormly "Medium Splash 1"
  - 119908 dev ftpalad "Dunking in Water"
- **Funfair / farm (CC0):**
  - 320469 (Prater)
  - 242138 eval HarryPeeks "Arcade Change"
  - 148931 eval cloudyeyetavern "Cowbell.wav"
  - 116135 dev Barbamiz "Rooster and chicks"

### Inferences
- Workflow: download the four metadata/label files once (about 30 MB), filter `license` containing `publicdomain/zero` (CC0) or `/by/` (CC-BY 3.0), then fetch only the wanted IDs. The search script used for this research does exactly this; it can be rebuilt with about 40 lines of Python using the JSON keys above.
- For CC-BY 3.0 clips, credit as "<title> by <uploader> (freesound.org/s/<id>/), CC BY 3.0, via FSD50K". For tidiness, also credit FSD50K (CC BY 4.0) as the curated source. The user's rule allows CC-BY with credits; CC-BY 3.0 has the same attribution obligation as 4.0.
- FSD50K clips are raw Freesound uploads: levels vary, some have handling noise, and many are mono field recordings. Plan to trim, normalise and loop-crossfade before import, and listen to every clip, because labels can be wrong.

### Gaps
- I did not listen to the clips. Quality judgements rest on titles, descriptions, durations and the `pp_pnp` "present and predominant" ratings only.
- No CC0 FSD50K clip is a genuine pressure washer *spray*, a portable-toilet door *creak*, or a van at varying RPM. These need synthesis or layering (Q6).
- I did not inspect the contents of the alternative HF copies (`HughXuechen/...`, `Atotti/...`).

---

## Q3. Other CC0 / CC-BY packs on GitHub or HF (Meta Oculus Audio Pack, lavender CC0, Robj1925, EternityForest, wyzowl, etc.)

### Takeaway
The best realistic find is **Meta's official `facebookincubator/Meta-open-sound`**. It contains the full **Oculus Audio Pack 1** (289 sounds / 508 files, 48 kHz OGG at about 140–155 kbps, CC BY 4.0) with walk/run/land footsteps on grass, dirt, concrete, wood, metal and snow, plus a European daytime city bed, a restaurant crowd loop, wind-in-trees loops, a construction site, a farm, a lake shore, water lapping, car engine loops and plastic drops. The second-best source is **lavenderdotpet/CC0-Public-Domain-Sounds** (CC0), which has 25 mud squelches, 12 plastic thumps, plastic case/lid sounds, wood/metal slams and squeaks, splashes and stones.

### Cited Findings
- **Meta Open Sound (facebookincubator):** the repo LICENSE is CC0. The README states "The Oculus Audio Pack is CC BY 4.0 … you must credit it". It lists "Oculus Audio Pack 1 | 508 | CC BY 4.0 | 289 game and VR sound effects: footsteps on six surfaces, … doors, ambience loops …". OGGs are in the repo; full-quality WAVs are attached to the `oculus-audio-pack-v<version>` GitHub Release. — [README](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/README.md); [pack README](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/README.md)
- Pack details: "46.8 minutes of audio; 34 sounds are seamless loops"; "Sample rate: 48000 Hz (508)"; "Bit depth: 16-bit"; "Channels: 1 (456) · 2 (52)"; footsteps have "five takes per gait"; files are named in UCS style (`ogg/<stem>.ogg`); `index/<UCS>.json` gives a `summary` and `takes[]` per sound. — [pack README](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/README.md)
- Required credit line: *"Oculus Audio Pack 01" by Oculus VR, LLC (https://developers.meta.com/vr/downloads/package/oculus-audio-pack-1/), licensed under CC BY 4.0. Files renamed to the UCS naming convention; OGG previews transcoded from the original WAVs.* — [ATTRIBUTION.md](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/ATTRIBUTION.md); [LICENSE (CC BY 4.0)](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/LICENSE)
- Oculus pack sounds relevant to Dixi Dynasty. Base URL: `https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/ogg/<name>.ogg`. — [FEET](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/FEET.json), [AMB](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/AMB.json), [CRWD](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/CRWD.json), [WIND](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/WIND.json), [VEH](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/VEH.json), [WATR](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/WATR.json), [PLAS](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/PLAS.json), [DOOR](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/DOOR.json), [VEGE](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/VEGE.json), [MACH](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/index/MACH.json)
  - **Footsteps** (Walk/Run: 5 takes `_01.._05`; Land: 2 takes):
    - `FEETHmn_ShoeGrassWalk_OS_0[1-5]`, `…GrassRun…`, `…GrassLand_OS_0[1-2]`
    - `FEETHmn_ShoeDirt{Walk,Run,Land}`
    - `FEETHmn_ShoeConcrete{Walk,Run,Land}`
    - `FEETHmn_ShoeWood{Walk,Run,Land}`
    - `FEETHmn_ShoeMetal{Walk,Run,Land}`
    - `FEETHmn_ShoeSnow{Walk,Run,Land}`
    - Verified: `FEETHmn_ShoeGrassWalk_OS_01.ogg` = 48 kHz mono, 0.55 s, about 144 kbps.
  - **Ambience loops:**
    - `AMBUrbn_CityEuroDaytime_LOOP_01` ("European city during the day: street activity, voices and traffic in an old-town setting"; 82.5 s stereo, verified)
    - `AMBCnst_ConstructionSiteMedium_LOOP_01`
    - `AMBFarm_FarmGeneric_LOOP_01`
    - `AMBForst_Forest_LOOP_01`, `AMBForst_ForestBirds_OS_01..03`, `AMBForst_Night_LOOP_01`
    - `AMBLake_LakeShore_LOOP_01`
    - `AMBSea_BeachWavesStonesBirds_LOOP_01`
    - `AMBHome_RoomTone_LOOP_01/02`
    - `AMBUndwtr_Underwater_LOOP_01`
  - **Crowd:** `CRWDConv_Restaurant_LOOP_01` ("busy restaurant interior: diners chatting, cutlery and plates"; 47.9 s stereo, verified).
  - **Wind:** `WINDVege_LightWindTreesBirds_LOOP_01` (74 s, verified), `WINDVege_WindTreesBirdsFlies_LOOP_01`, `CLOTHFlp_FlagFlapping_LOOP_01`.
  - **Foliage:** `VEGELeaf_MovementThroughBushes_OS_01..03`.
  - **Vehicle:**
    - `VEHCar_CarEngineSlow_LOOP_01` (only 4.16 s, verified) and `VEHCar_CarEngineHigh_LOOP_01`
    - `VEHCar_CarStartRunStop_OS_01/02`
    - `VEHDoor_CarDoorOpen/Close_OS_01`, `VEHDoor_CarTrunkClose_OS_01`, `VEHMech_CarShiftStick_OS_01`
  - **Water:**
    - `WATRLap_WaterLapping_LOOP_01` (marina)
    - `WATRFlow_CreekInWoods_LOOP_01`, `WATRFlow_River_LOOP_01`
    - `WATRPlmb_FaucetWaterRun_LOOP_01`
    - `WATRPlmb_ToiletFlushEuropean_OS_01`
    - `WATRPlmb_ValveTurn_OS_01`
  - **Plastic:** `PLASImpt_PlasticBottleDrop_OS_01`, `PLASImpt_PlasticCupDrop_OS_01`, `PLASImpt_PlasticObjDrop_OS_01`, `PLASImpt_PlasticObjOnMetalDrop_OS_01`.
  - **Doors / hardware:**
    - `DOORHdwr_OfficeDoorLock_OS_01`, `DOORHdwr_SlidingDoorLock_OS_01`, `DOORHdwr_*Knob_OS_01`
    - `DOORWood_OfficeDoorClose_OS_01`
    - `DOORSlid_SlidingDoorOpen/Close_OS_01`
    - `DOORMetl_HatchOpen/Close_OS_01`
  - **Machines / tools:**
    - `MACHFan_Fan_LOOP_01` + `FanStart`/`FanOff`
    - `MACHMisc_MachineGeneric_LOOP_01/02`
    - `TOOLPowr_PowerTool_OS_01..05`, `TOOLPowr_CircularSaw_OS_01` (construction site)
  - **Impacts:** `WOODImpt_LargeWoodDrop_OS_01`, `METLImpt_BucketDrop_OS_01`, `METLImpt_MetalObjDrop_OS_01..04`, `OBJBag_ToolBagDrop_OS_01`, `OBJBag_CanvasCaseDrop_OS_01`.
  - **Body / animals:** `CLOTHMvmt_ClothingMovement_OS_01..04`, `HMNBrth_Male/FemaleBreathing_OS_01`, `BIRDFowl_Chicken_OS_01`, `BIRDFowl_Duck_OS_01`.
- **lavenderdotpet/CC0-Public-Domain-Sounds (CC0)** contains these useful files. Base URL: `https://raw.githubusercontent.com/lavenderdotpet/CC0-Public-Domain-Sounds/HEAD/<path>`; spaces become `%20`. — [repo](https://github.com/lavenderdotpet/CC0-Public-Domain-Sounds)
  - `25-CC0-mud-sfx/mud_01..25.ogg` (verified `mud_01.ogg`: 48 kHz stereo, 0.48 s, about 412 kbps)
  - `BB_Retail Therapy Sample Pack/` (16-bit 44.1 kHz WAV): `Plastic Thump 1..12.wav` (verified #1: 2.63 s), `Plastic Case 1..3.wav`, `Plastic Lid 1.wav`, `Plastic Clatter 1..4.wav`, `Plastic Rattle 1..5.wav`, `Pushing Plastic 1..3.wav`, `Rolling Bin of Plastic 1..4.wav`, `Beefy Thud 1..2.wav`, `Crumple Thick Plastic 1..3.wav`, `Squeaky Rustling.wav`
  - `100-CC0-SFX/slam_01..07.ogg`, `door_close_01..04.ogg`, `door_open.ogg`, `splash_01..02.ogg`, `toilet_01..02.ogg`
  - `100-CC0-wood-metal-SFX/wood_squeak_01..02.ogg`, `lock_open_01.ogg`, `wood_slam_01..04.ogg`, `metal_slam_01.ogg`, `wood_falling_01..06.ogg`, `metal_falling_01..02.ogg`, `wood_hit_01..09.ogg`, `metal_hit_01..05.ogg`
  - `100-cc0-sfx-2/sfx100v2_footstep_wet_01..03.ogg`, `sfx100v2_footstep_wood_01..04.ogg`, `sfx100v2_stones_01..03.ogg` (gravel-like), `sfx100v2_lock_open_01.ogg`, `sfx100v2_door_01..05.ogg`
  - `40-cc0-water-splash-slime-sfx/` (bubbles, `loop_water_01..03`, `loop_rain`, `slime_01..12`)
  - `30-cc0-sfx-loops/pump_01..02.ogg`, `machine_01..11.ogg`, `water_flowing.ogg`, `noise_01..03.ogg`
  - `75-cc0-breaking-falling-hit-sfx/bfh1_falling_01..07.ogg`, `bfh1_hit_01..03.ogg`
  - `warfork-cc0/sounds/world/ft_step1..3.ogg`, `water_in.ogg`, `water_out.ogg`
- **Robj1925/free-sfx-library** (1.6 GB, 7,939 files) is CC0/PD/Unlicense per its notes. Its `CATALOG.csv` lists path, source, category, duration, sample rate, channels and sha256 per file. Sources include sfx-kit (Wyzowl), soundkit, plinkfx, Kenney, barty-motion-graphics, jinglescript-sfx (which "five clips generated … with Stable Audio 3"), redeclipse-ambience, stargate-sample-pack and lavender. Notable items:
  - `sounds/jinglescript-sfx/door-creak.wav`, `footstep-concrete.wav`
  - `sounds/redeclipse-ambience/city_15.ogg` (65.5 s), `city_16.ogg`, `eerie_wind.ogg`
  - `sounds/soundkit/sfx/stadium-crowd-applause.wav`, `crowd-clapping.wav`
  — [LICENSE-NOTES](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/LICENSE-NOTES.md); [CATALOG.csv](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/CATALOG.csv)
- **wyzowl/sfx-kit** (CC0 LICENSE; 48 kHz 24-bit WAV per catalogue) is mostly UI/motion-graphics sounds but includes:
  - `sounds/interface/click-latch-{soft,medium,firm}.wav`
  - `sounds/mechanical/mechanical-latch-{light,heavy}.wav`
  - `sounds/foley/foley-plastic-touch.wav`, `foley-plastic-slide.wav`
  - `sounds/everyday-props/props-splash.wav`
  — [LICENSE](https://raw.githubusercontent.com/wyzowl/sfx-kit/HEAD/LICENSE); [repo](https://github.com/wyzowl/sfx-kit); [CATALOG row format](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/CATALOG.csv)
- **EternityForest/Free-SFX**: README says "Public domain sound effects, all in .opus format". It contains:
  - `Owlish/Sound Effects Pack/Footsteps/grass_footsteps.opus` (verified 3.8 s, 48 kHz, about 40 kbps Opus), `grassy-footstep2..4.opus`, `hard-footstep1..4.opus`, `running-shoes-1..2.opus`, `stumble.opus`
  - `Owlish/.../Water/spray-bottle.opus`
  - `Freesound/Foley/260130__splicesound__hand-digging-dirt-leaves-crunch.opus`
  - `rubberduck/Mud/*`, `rubberduck/WaterSplashSlime/*`
  - `Superpowers/medieval-fantasy/forest-ambience.opus`
  — [README](https://raw.githubusercontent.com/EternityForest/Free-SFX/HEAD/README.md); [repo](https://github.com/EternityForest/Free-SFX)
- **petroulacl/fps-asset-kit** states it is "CC0/public-domain" and includes "Fantozzi's Footsteps (12 sounds)": `sfx/footsteps/Fantozzi-footsteps/{flac,ogg}/Fantozzi-Sand{L,R}{1..3}` and `Fantozzi-Stone{L,R}{1..3}` (left/right feet). — [README](https://raw.githubusercontent.com/petroulacl/fps-asset-kit/HEAD/README.md)
- **constructive-io/media-engine-library-foley** (CC0 per GitHub licence field) has single FLACs including `sounds/footsteps.flac`, `wind.flac`, `murmur.flac`, `door.flac`, `impact.flac`, `birds.flac`, `room-tone.flac`. I did not audit its contents. — [repo](https://github.com/constructive-io/media-engine-library-foley)
- **flreey/sfxmint-cc0-sound-effects (HF, cc0-1.0):**
  - Only 294 sample MP3s are on HF. The full 7,335-sound library lives at sfxmint.com, which is blocked from this container.
  - The npm package `sfxmint` is about 120 KB and contains no audio.
  - "Every sound is AI-generated" (Stable Audio 3), and the README warns that shipping on Steam requires an AI-content disclosure.
  — [HF README](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects/blob/main/README.md); [npm](https://registry.npmjs.org/sfxmint)
- **Rejected or caution (licence unclear or NC):**
  - `CLAPv2/sonniss_game_effects` and `CLAPv2/epidemic_sound_effects` have no licence tag on HF.
  - `FoleyBench/*` and `mteb/FoleyBench` are `cc-by-nc-sa-4.0`.
  - `benjamin-paine/freesound-laion-640k-commercial-16khz-*` is cc-by-4.0 but only 16 kHz, which is too low-fidelity for game SFX.
  — [HF search: sound-effects](https://huggingface.co/api/datasets?search=sound-effects); [HF search: foley](https://huggingface.co/api/datasets?search=foley); [HF search: freesound](https://huggingface.co/api/datasets?search=freesound)
- Verified fetch patterns:
  - Single file: `curl -sLO "https://raw.githubusercontent.com/<owner>/<repo>/HEAD/<path-with-%20>"`
  - Subtree: `git clone --filter=blob:none --sparse https://github.com/facebookincubator/Meta-open-sound.git && cd Meta-open-sound && git sparse-checkout set corpora/oculus-audio-pack` (the sparse-checkout pattern is documented in Meta's README)
  - When listing file names in a blobless clone, use `git ls-tree -r --name-only HEAD`, not `-l`. The `-l` flag forces a lazy fetch of every blob.
  — [Meta README quick start](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/README.md)

### Inferences
- **Recommended source per need.** Primary sources are listed first; fallbacks follow in parentheses.
  - **Footsteps:**
    - grass / dirt / concrete / wood / metal: Oculus FEET (CC BY 4.0)
    - gravel: FSD50K CC0 398778 / 267499 / 4224xx (lavender `sfx100v2_stones_0x`, Fantozzi Stone/Sand)
    - mud: lavender `mud_01..25` (CC0)
    - wet / water: lavender `sfx100v2_footstep_wet_0x` + splashes
    - carpet / snow: Kenney
  - **Ambience:**
    - village / fair beds: Oculus `AMBUrbn_CityEuroDaytime` + `CRWDConv_Restaurant` (beer tent) + FSD50K 320469 Prater (Kirmes)
    - lake / campsite: `AMBLake_LakeShore`, `WATRLap_WaterLapping`, `AMBForst_Night`
    - farm: `AMBFarm_FarmGeneric` + FSD50K tractor 149193 + chicken/duck
    - construction site: `AMBCnst_ConstructionSiteMedium` + `TOOLPowr_*`
    - wind: Oculus `WINDVege_*` + FSD50K 238040
  - **Portable toilet:**
    - slam: FSD50K 422675, 429131, 369107 + lavender `Plastic Thump n`
    - creak: lavender `wood_squeak_0x`, FSD50K 104096 pitched up and band-passed, or synthesis
    - latch: wyzowl `mechanical-latch-*`, `click-latch-*`, Oculus `DOORHdwr_SlidingDoorLock`
  - **Vacuum:** FSD50K higginsdj 94293 (motor) + 94284 (suction) as loops.
  - **Pressure washer:** no recording exists, so synthesise (Q6). Optionally layer FSD50K 434660 (petrol engine run segment) for a petrol unit, or Oculus `MACHMisc_MachineGeneric_LOOP` for an electric unit.
  - **Van:** Oculus `VEHCar_CarEngineSlow/High_LOOP_01` crossfaded by RPM, plus `VEHCar_CarStartRunStop`, `VEHDoor_*`.
  - **Tyre skid:** FSD50K 104026 / 178889 (CC0).
  - **Impacts:** Kenney `impact_*` + Oculus `PLASImpt_*`, `WOODImpt_*`, `METLImpt_*` + lavender `bfh1_*`.
- One credits file is enough: Oculus pack (CC BY 4.0), any CC-BY FSD50K clips, plus optional courtesy credits for CC0 authors such as Kenney.

### Gaps
- I did not listen to the files. Loop seams, noise floors and whether the restaurant/city beds contain English speech that would sound wrong in a German fair are unverified. The Euro city bed is described as "old-town", but its language content is unknown.
- The Oculus engine loops are 4 s and from a passenger car, not a diesel van. A proper multi-RPM van recording set under CC0 was not found.

---

## Q4. Godot 4.5 implementation techniques and parameter values

### Takeaway
Godot 4.5.1 already has the needed parts:
- `AudioStreamRandomizer` with avoid-repeat playback and log-uniform pitch jitter
- `AudioStreamPlayer3D` with distance low-pass, `max_distance` and `max_polyphony`
- `Area3D` reverb buses and bus overrides for "inside the toilet" filtering
- `AudioStreamPolyphonic` for pooled one-shots

The one serious caveat is the **Web export**: its default playback type is "Sample", which **does not support AudioEffects** (low-pass, reverb).

### Cited Findings
- `AudioStreamRandomizer`:
  - `playback_mode` default 0 = `PLAYBACK_RANDOM_NO_REPEATS`: "Pick a stream at random according to the probability weights … but avoid playing the same stream twice in a row whenever possible". Other modes: `PLAYBACK_RANDOM`, `PLAYBACK_SEQUENTIAL`.
  - `random_pitch` default 1.0 ("1 means no variation").
  - `random_volume_offset_db` default 0.0.
  — [AudioStreamRandomizer.xml @4.5.1-stable](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/AudioStreamRandomizer.xml)
- In the 4.5.1 source, pitch is drawn **log-uniformly between 1/random_pitch and random_pitch** (`range_from = log(1/random_pitch_scale)`, `range_to = log(random_pitch_scale)`, `pitch = exp(from + randf()*(to-from))`). Volume is drawn uniformly in ±`random_volume_offset_db`. — [audio_stream.cpp L802–809](https://github.com/godotengine/godot/blob/4.5.1-stable/servers/audio/audio_stream.cpp#L802-L809)
- `AudioStreamPlayer3D` defaults:
  - `unit_size` 10.0 ("Higher values make the sound audible over a larger distance")
  - `max_db` 3.0
  - `max_distance` 0.0 (off; "always works in a linear fashion")
  - `attenuation_model` 0 = `ATTENUATION_INVERSE_DISTANCE`; also `INVERSE_SQUARE` (1), `LOGARITHMIC` (2), `DISABLED` (3)
  - `attenuation_filter_cutoff_hz` 5000 ("set this to 20500" to disable)
  - `attenuation_filter_db` -24
  - `max_polyphony` 1 ("Playing additional sounds after this value is reached will cut off the oldest sounds")
  - `area_mask` 1 (which Area3D layers can redirect it to reverb or other buses, e.g. an "underwater" bus)
  — [AudioStreamPlayer3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/AudioStreamPlayer3D.xml)
- `Area3D` audio:
  - `reverb_bus_enabled`, `reverb_bus_name`
  - `reverb_bus_amount` (0–1, 0.1 steps)
  - `reverb_bus_uniformity` (0–1)
  - `audio_bus_override` + `audio_bus_name` (redirect sounds inside the area to another bus)
  — [Area3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/Area3D.xml)
- ProjectSettings:
  - `audio/general/3d_panning_strength` default 0.5, "tuned for headphones"
  - `audio/general/default_playback_type.web` default 1 = **Sample**: "Sample allows for lower latency on the web platform at the cost of flexibility (AudioEffects are not supported)"
  - "Forcing Stream on the Web platform may cause high audio latency and crackling"
  — [ProjectSettings.xml](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/ProjectSettings.xml)
- `AudioStreamPlaybackPolyphonic.play_stream(stream, from_offset=0, volume_db=0, pitch_scale=1.0, playback_type=0, bus="Master")` returns an ID. Use it to fire many one-shots (impacts) from one player. — [AudioStreamPlaybackPolyphonic.xml](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/AudioStreamPlaybackPolyphonic.xml)
- `AudioStreamGenerator`:
  - `buffer_length` default 0.5 s ("Lower values result in less latency, but require the script to generate audio data faster … risk for audio cracking")
  - `mix_rate` default 44100
  — [AudioStreamGenerator.xml](https://raw.githubusercontent.com/godotengine/godot/4.5.1-stable/doc/classes/AudioStreamGenerator.xml)
- The current project synthesises SFX offline into sample arrays at `const RATE := 22050` (`scripts/audio/synth.gd`). Comment in the file: "Platzhalter, bis echte Sound-Assets da sind". It uses buses `SFX` and `Music` and spawns `AudioStreamPlayer3D` in `scripts/autoload/audio.gd`. — local files `/home/user/whyyoudothat.github.io/dixi-dynasty/scripts/audio/synth.gd`, `/home/user/whyyoudothat.github.io/dixi-dynasty/scripts/autoload/audio.gd`
- Footstep practice from industry and community sources:
  - Detect surface via raycast → physical material / surface type → switch parameter. — [Audiokinetic footsteps material management](https://www.audiokinetic.com/en/footsteps-material-management-using-wwise-unreal-engine-4-unity-3d); [Unreal forum](https://forums.unrealengine.com/t/different-footstep-sounds-on-different-materials/3170)
  - Use multiple variations per surface with randomised pitch. — [bugnet.io](https://bugnet.io/blog/footstep-sounds-matter-more-than-you-think)
  - Keep jitter in the audio asset, not in gameplay code; example pitch range about 0.92–1.08. — [uhiyama-lab UE5 note](https://uhiyama-lab.com/en/notes/ue/sound-cue-vs-sound-wave-best-practices/)
- Ambience structure in middleware practice:
  - Beds plus one-shot "sweeteners", with crossfades at zone exit. — [Eon Altar ambience system](https://www.gamedeveloper.com/audio/video-game-audio-under-the-hood-eon-altar-ambience-system)
  - Wwise recommends 3D spot loops for most assets and 2D sweeteners for specific shots. — [Audiokinetic blog](https://blog.audiokinetic.com/en/designing-ambience-systems-in-wwise/)

### Inferences
Starting values to tune; these are my recommendations, not sourced numbers.

- **Footsteps:**
  - One `AudioStreamRandomizer` per surface × gait (walk/run/land): `playback_mode = RANDOM_NO_REPEATS`, `random_pitch = 1.06` (≈ ±6 %, log-symmetric), `random_volume_offset_db = 2.0`.
  - Trigger on distance travelled on the ground, not on a timer: accumulate `horizontal_speed * delta` and fire when it exceeds a stride length (walk ≈ 0.75 m, sprint ≈ 1.3 m; crouch 0.5 m with -6 dB).
  - Alternate L/R by adding a 0.97/1.03 pitch offset or using Fantozzi L/R files.
  - Surface detection order:
    1. raycast down 1.2 m from the player, then read collider metadata (`set_meta("surface", "gravel")`) or a `PhysicsMaterial` resource name;
    2. for the terrain, sample a splat/terrain-mask texture at the hit UV or world XZ;
    3. water: player inside a water `Area3D` → wading set.
  - Play the player's own steps on a non-positional `AudioStreamPlayer` at about -10 dB so first-person panning does not wobble. NPC steps use `AudioStreamPlayer3D` with `unit_size ≈ 3`, `max_distance ≈ 25`, `max_polyphony = 2`.
  - Landing: pick `*Land` by surface, scale volume by fall speed (e.g. `linear_to_db(clamp(v_impact/8.0, 0.2, 1.0))`), and add a body-thud layer (FSD50K 346692) above about 6 m/s.
- **Grass swish layer:** a looping foliage-brush noise (Oculus `VEGELeaf_MovementThroughBushes` or band-passed noise) whose volume follows `remap(speed, 0, 6, -40, -12) dB`, active only when `surface == grass/meadow` and the grass is tall. Duck it by 3 dB on each footstep so the step transient stays readable.
- **Wind:**
  - A 2D stereo bed (Oculus `WINDVege_LightWindTreesBirds`) on an `Ambience` bus.
  - A gust LFO: smoothed random target every 4–12 s, ramp 1.5–3 s, gain range -24…-10 dB.
  - The same gust value drives an `AudioEffectLowPassFilter` cutoff of 600 → 2500 Hz on a `Wind` bus, plus shader wind strength so visuals and audio agree.
  - Elevation or openness (lake, vineyard ridge) adds +4 dB.
- **Leaf rustle near trees:**
  - Do not put a player on every tree. Keep a pool of 4–6 `AudioStreamPlayer3D` "leaf emitters" and each 0.5 s move them to the nearest trees within 20 m of the listener, using a spatial hash of tree positions.
  - Settings: `unit_size ≈ 4`, `max_distance ≈ 22`, volume driven by the gust LFO, random start offset on loops so they do not phase.
  - Different tree types use different loops (conifer hiss vs broadleaf rustle). This mirrors Ghost of Tsushima's "tall grass on one side, bamboo on the other" behaviour (see Q5).
- **Crowd walla:**
  - One looping `AudioStreamPlayer3D` per crowd cluster (beer tent, Kirmes midway, stadium stand, wine stands): `attenuation_model = LOGARITHMIC`, `unit_size ≈ 15–25`, `max_distance ≈ 70`, `volume_db ≈ -14…-20`, `attenuation_filter_cutoff_hz ≈ 3000` (distant walla loses intelligibility), random `from_offset`.
  - Density tiers rather than volume (see Q5): sparse bed for < 10 NPCs, dense bed above.
  - Close NPCs (< 6 m) get individual murmurs or laughs on their own short 3D players with `max_polyphony = 1`.
  - Put walla on a `Walla` bus with a soft compressor and duck it -4 dB when the player talks or a dialogue line plays.
- **Portable-toilet door:**
  - Read `angular_velocity.y` of the door `RigidBody3D` / `HingeJoint3D` each physics frame.
  - **Creak:** a looping squeak (lavender `wood_squeak_0x` or synthesised, Q6) with `volume = remap(abs(ω), 0.05, 2.0 rad/s, -40, -6 dB)` and `pitch = 0.8 + 0.25*abs(ω)`. It is silent below 0.05 rad/s and fades out over 80 ms when ω drops.
  - **Slam:** on closing contact (angle < 2° with ω < -0.5 rad/s, or `body_entered` against the frame), pick from {FSD50K 422675, 429131, 369107, lavender Plastic Thump 1–12} with `volume = linear_to_db(clamp(|ω|/6, 0.15, 1))`, plus a 60–90 ms latch click.
  - A wobble rattle tail (lavender `Plastic Rattle 1..5`) only when |ω| > 3.
- **Inside the toilet:**
  - An `Area3D` covering the cabin with `audio_bus_override = true` → bus `Interior_Small` (LowPass 900–1500 Hz on outside sounds is done via a separate `Outside` bus) and `reverb_bus_enabled` with a tiny-room reverb (room_size 0.1, damping 0.8, wet 0.15).
  - Simplest occlusion in Godot: route all ambience/walla to an `Outside` bus and tween its `AudioEffectLowPassFilter.cutoff_hz` from 20000 → 1200 Hz and volume -8 dB while the door is closed with the player inside. Raycast occlusion for every emitter is not needed.
- **Pressure washer:**
  - Two loops (motor + spray hiss) on one 3D player each.
  - Trigger ramps the spray volume (attack 40 ms, release 120 ms). The motor pitch drops 3–5 % under load while the trigger is held (an unloader valve effect).
  - Raycast from the nozzle: hit distance `d` drives spray brightness (LowPass cutoff `lerp(9000, 3000, clamp(d/3,0,1))`) and an "impact" layer volume (`remap(d, 0.2, 3.0, -6, -30 dB)`). The impact layer's band-pass centre depends on the surface (plastic cabin 400–900 Hz drumming, concrete 2–4 kHz hiss).
- **Vacuum / suction hose:** the motor loop (94293) plus a suction loop (94284). When the nozzle is blocked (raycast < 5 cm or touching the target), pitch the motor +8 % and low-pass the suction to 1.5 kHz for the classic "blocked hose" whine.
- **Van engine:**
  - Two-loop crossfade (idle/low = `VEHCar_CarEngineSlow_LOOP_01`, high = `VEHCar_CarEngineHigh_LOOP_01`).
  - `rpm01 = (rpm-800)/(4500-800)`; low loop pitch = `lerp(0.8, 1.6, rpm01)`, high loop pitch = `lerp(0.6, 1.2, rpm01)`; equal-power crossfade around rpm01 0.35–0.65.
  - Throttle adds +3 dB and a low-shelf.
- **Tyre skid:** lateral slip `|v·right|` above 2.5 m/s, or longitudinal slip during braking, drives the skid loop's volume (−30 → −6 dB) and pitch (0.9 → 1.1), separately for each tyre contact.
- **Impacts:** `RigidBody3D.contact_monitor = true`, `max_contacts_reported = 2`; on `body_entered`, compute relative velocity along the contact normal. Below 0.6 m/s, play nothing. Otherwise choose light/medium/heavy by speed and the material pair, then `play_stream` on a shared `AudioStreamPolyphonic` pool (max 16 voices) with per-body cooldown 0.12 s.
- **Voice limiting:** global budget about 24–32 voices. Per-category caps: footsteps 6, impacts 8, walla 4, emitters 6. Cull 3D players beyond `max_distance` by stopping them (not just silencing) and restart with a random `from_offset` when back in range.
- **Web export:** if Dixi Dynasty ships as a Web build (the repo lives under a GitHub Pages site), filters and reverbs will not work with the default Sample playback. Either accept dry sound on the web, set `playback_type` to Stream only on a few critical players, or bake filtered variants (e.g. "outside_muffled" versions of the beds) and crossfade between them.
- **Synth sample rate:** `synth.gd` renders at 22,050 Hz, which caps content at about 11 kHz. Noise-based sounds (spray hiss, wind, leaves, skid) will sound dull, so render them at 44,100 Hz.

### Gaps
- docs.godotengine.org could not be fetched, so the Godot manual pages (e.g. "Audio buses", "Audio streams") were not read. Only the class reference XML and the source code were checked.
- Exact CPU cost of `AudioStreamGenerator` versus pre-baked `AudioStreamWAV` in a Web build was not measured.

---

## Q5. How AAA games layer ambience (GTA V, RDR, The Last of Us, Ghost of Tsushima, Spider-Man 2, Prototype)

### Takeaway
AAA open worlds combine several elements:
- many small rule-driven ambient zones and static emitters (GTA V: 949 zones, 1,210 rules)
- beds plus randomised one-shots driven by time, weather and region
- biome-aware wind that changes timbre with nearby vegetation
- walla that becomes individual voices as the player approaches
- density layers instead of simple gain changes
- occlusion/obstruction plus per-environment reverb for interiors

### Cited Findings
- GTA V talk "The Sound of Grand Theft Auto V" (Alastair MacGregor, Rockstar North, GDC 2014). — [GDC Vault](https://gdcvault.com/play/1021165/The-Sound-of-Grand-Theft)
- Slide figures, as reported by a search summary of the slide PDF: GTA IV had 86 ambient zones, 57 rules and 198 static emitters; GTA V had 949 zones and 1,210 rules. The environment is framed as something that "produces sound, affects sounds within it, and responds to sound". The PDF could not be fetched directly to confirm. — [slides PDF (search summary)](https://gta.com.ua/img/news/sound-of-gta5-gdc2014.pdf)
- Red Dead Redemption (2010) audio director Jeffrey Whitcher credited a "rich and flexible" ambience system (George Williamson, Rockstar North). — [Designing Sound interview](https://designingsound.org/2010/08/20/red-dead-redemption-exclusive-interview-with-audio-director-jeffrey-whitcher/)
- Ghost of Tsushima:
  - The GDC talk "Big World, Small Team: Designing a Scalable Ambience System" describes an adaptive system reacting to time, weather, region and other parameters for a world 14× larger than the studio's previous games. — [GDC Vault](https://www.gdcvault.com/play/1026976/contactUs)
  - The audio team says that skirting grassland on one side and bamboo forest on the other, "the wind will sound like tall grass rustling on your one side and clacking bamboo on the other". — [A Sound Effect](https://www.asoundeffect.com/ghost-of-tsushima-sound/)
  - Trees, grass, cloth and ropes all respond to a shared wind simulation. — [PlayStation Blog](https://blog.playstation.com/?p=345372)
  - Ghost of Yōtei "plays back one shots of bird species, insects, amphibians, wind gusts, etc. procedurally based on sub-biomes around the listener". — [PlayStation Blog](https://blog.playstation.com/?p=411201)
- The Last of Us: Jonathan Lanier's GDC 2014 talk "Aural Immersion: Audio Technology in The Last of Us" covers "ensuring the audibility of important dialogue, adjusting the mix dynamically based on game state, and dealing with obstruction/occlusion issues". — [GDC Vault](https://www.gdcvault.com/play/1020444/Aural-Immersion-Audio-Technology-in)
- Audio lead Phil Kovats: the team "already had occlusion and obstruction and reverb environments, and so we could set the different environments to sound differently". — [A Sound Effect interview](https://www.asoundeffect.com/?p=487608)
- Marvel's Spider-Man 2: distant street voices are recorded with walla groups, and pedestrians "may switch (from walla when distant in a group) to solo lines or simple conversations" as the player approaches. — [GamesRadar](https://gamesradar.com/marvels-spider-man-2-developer-created-the-sounds-of-new-york-city-by-getting-a-bunch-of-people-to-talk-and-walk-around-in-circles)
- Prototype: crowd density is layered (a low-density midground for groups of about 10, a denser layer for larger groups), because "a crowd sound of 40 people faded to a quarter the amplitude does not sound like a crowd of 10". — [Game Developer](https://www.gamedeveloper.com/audio/dynamic-game-audio-ambience-bringing-i-prototype-i-s-new-york-city-to-life)
- Planet Coaster: the crowd system uses Wwise marker callbacks and an early-reflection bus for distance filtering. — [Audiokinetic blog](https://blog.audiokinetic.com/en/planet-coaster-crowd-audio-additional-layers-part-3)

### Inferences
- Scaled-down recipe for Dixi Dynasty, per location:
  1. a stereo 2D bed (wind/air tone, location bed such as the Euro city or the farm);
  2. 3D spot loops at real sources (beer tent walla, generator hum, fairground ride, lake lapping, motorway rumble at the rest stop);
  3. a one-shot scheduler spawning random 3D sweeteners every 3–15 s within 10–40 m (birds by time of day, distant laugh or shout, cowbell, clinking glasses at the wine festival, Kirmes ride screams);
  4. a weather/time controller scaling 1–3;
  5. interior zones (`Area3D`) with reverb and an "outside" low-pass.
- Lesson from Prototype: build two or three walla density loops per crowd type (sparse, medium, dense) and crossfade by the number of NPCs nearby, rather than turning one loop up and down.

### Gaps
- No GDC slides or transcripts could be read directly (GDC Vault and the slide mirrors are not reachable). The figures above come from search summaries.
- I found no reliable public source on RDR2's or TLOU's internal ambience emitter counts or parameter values.
- r/GameAudio could not be checked (reddit is blocked).

---

## Q6. Procedural synthesis recipes for the gaps (pressure washer, plastic door creak/slam, vacuum, plus wind)

### Takeaway
The pressure washer spray and the portable-toilet hinge creak have no suitable free recording and should be synthesised or layered. Door creaks are classically modelled as **stick-slip friction**: slip events fire at a rate proportional to driving velocity or force, and higher normal force gives longer sticking and a lower creak pitch. Wind is classically **noise + filter + slow gust modulation, with an optional modulated delay for howling**.

### Cited Findings
- Stick-slip creak:
  - Each stick-to-slip transition can produce a noise; door squeaks are hinge stick-slip. — [Altair community](https://community.altair.com/discussion/33838/some-friction-at-home)
  - "Slip events generated at random with frequency proportional to force", with amplitude from the accumulated force. — [Wikibooks: Designing Sound in SuperCollider / Creaking door](https://en.wikibooks.org/wiki/Designing_Sound_in_SuperCollider/Creaking_door)
  - Static friction proportional to normal force gives "higher normal force causes longer sticking, therefore a lower creaking frequency". — [UBC JASS creaking demo](https://www.cs.ubc.ca/~kvdoel/jass/creaking/creaking.html)
  - The `garjan` Rust crate models stick-slip with a phase accumulator advanced by velocity; a slip fires at a threshold, with jitter and noise mix. — [garjan friction.rs](https://docs.rs/crate/garjan/1.0.0/source/src/friction.rs)
  - `Limulo/door-sim` drives a procedural creaking-hinge model from a physical door-spring simulation using Pure Data via libpd in a modified Godot. — [GitHub](https://github.com/Limulo/door-sim)
- Wind: Andy Farnell's *Designing Sound*, Practical 18 "Wind", builds a gust generator (noise with filtering and amplitude modulation), a "squall" sub-patch, a howling variant using a modulated delay line, and a complete wind scene. Practical 23 (fans) and 24 (jet engine: noise + band-pass + oscillators) are related. — [MIT Press companion, Practical 18](https://mitp-content-server.mit.edu/books/content/sectbyfn/books_pres_0/8375/designing_sound.zip/practical18.html) (search summary; the page itself was not fetchable)

### Inferences
These recipes are my own design suggestions with starting values, to bake into `AudioStreamWAV` at 44.1 kHz with the existing `Synth` approach or to run live via `AudioStreamGenerator`.

- **Plastic hinge creak (portable toilet):**
  - Velocity-driven impulse train: phase += `k * |ω|` per sample with k tuned so 0.5 rad/s ≈ 25–40 slips/s, fully open swing ≈ 120 slips/s; ±25 % jitter per interval.
  - Each slip is a 2–4 ms decaying noise burst fed through 3 parallel resonant band-passes at about 1.1 kHz, 2.3 kHz and 3.7 kHz (Q 8–15) for a thin plastic or aluminium hinge "eek".
  - Add a low body resonance (180–260 Hz, Q 4) at 20 % level for the hollow plastic cabin.
  - Pitch of the resonators varies ±5 % with slowly wandering normal force.
- **Plastic slam:**
  - Transient: 5 ms broadband click (high-passed noise > 2 kHz).
  - Body: 3–4 decaying sines (≈ 140, 310, 520, 870 Hz, decays 60–180 ms) plus band-passed noise at 400–900 Hz, decay 120 ms.
  - Rattle tail: 4–8 random micro-impacts over 150–300 ms at -18 dB.
  - Latch click at +40–70 ms: two 1–2 ms clicks through a 3–5 kHz resonator.
  - Scale the body decay and the low partial's gain with impact speed.
  - Better still: layer the synthesised tail under the CC0 recordings (FSD50K 422675 / 369107, lavender Plastic Thump).
- **Pressure washer (electric, typical consumer unit):**
  - Motor: sum of a ~48–50 Hz fundamental plus harmonics 2–8 at decreasing levels. Add a pump pulsation (an axial pump typically has several pistons, so a pulse rate of a few × rotation) as amplitude modulation 15–25 % at about 140–150 Hz, plus band-limited mechanical noise (200–2000 Hz, -18 dB).
  - Spray: white noise → high-pass 1.5 kHz → peaking boost +6 dB at 5–7 kHz, with slow random AM (±1.5 dB, 3–8 Hz) for turbulence.
  - Impact on a surface: a noise burst train (density 300–800/s) through surface resonators (plastic 300–900 Hz bands, concrete broadband 2–6 kHz), gain from raycast distance.
  - Trigger off: a 150 ms pressure-release "pshh" (noise down-sweep 6 → 1 kHz) plus the motor restarting or idling.
  - These are physics-informed estimates, not measurements of a real device.
- **Vacuum / suction hose:**
  - Universal motor whine: a saw or square at 300–600 Hz (≈ 20–35k rpm motor) low-passed at 3 kHz, plus broadband airflow noise band-passed 500–4000 Hz.
  - Blocked nozzle: raise the whine 8–12 % (unloaded motor speeds up) and narrow the airflow band to 1–2 kHz with a resonant peak (Q 6).
  - Recordings exist (FSD50K 94293 / 94284), so synthesis is optional.
- **Wind** (in the spirit of Farnell's gust recipe):
  - Pink or brown noise → band-pass with centre 300–900 Hz modulated by a gust value g ∈ [0,1] (centre = 300 + 700·g, Q 0.7–1.5) → gain −30 + 20·g dB.
  - g follows a smoothed random walk (new target every 3–10 s, ramp 1–4 s).
  - Optional "howl" layer near buildings or the portable-toilet vent: a narrow band-pass (Q 20–40) at 400–1200 Hz with its centre gliding with g.
  - Leaf rustle: high-passed noise (> 2 kHz) with fast random AM (20–60 Hz grain bursts) scaled by g × tree proximity.
- **Tyre squeal fallback:** a sine or band-limited saw at 800–1500 Hz with vibrato 6–12 Hz, plus noise through a 1–3 kHz band-pass, amplitude from slip speed. Prefer the CC0 recordings (FSD50K 104026 / 178889) when they fit.

### Gaps
- I could not open Farnell's Pd patches (MIT Press host blocked), so exact filter values from the book are not quoted.
- I found no published spectral measurements of portable-toilet (HDPE cabin) doors or of consumer pressure washers. The frequency values above are estimates to tune by ear.
