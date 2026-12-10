# Sounds for "Dixi Dynasty" (Godot 4.5): free commercial-use SFX/ambience reachable from GitHub + Hugging Face, AI generators, procedural synthesis, Godot techniques

Research date: 2026-12-10. Everything marked "verified" was tested live from this build machine (curl / git through the agent proxy, CA bundle `/root/.ccr/ca-bundle.crt`). Scratch evidence (file lists, metadata) is in `/tmp/claude-0/s/713081836082/scratchpad/` (trees/*.names, fsd/*.json) and is not durable.

## 1. What can the build machine actually download?

### Takeaway
GitHub (git clone, raw.githubusercontent.com, release asset downloads) and Hugging Face (API, small files and LFS/Xet-backed large files) both work. Every other asset host that was tested was refused by the proxy with 403. So the plan should be: Kenney/CC0 mirrors on GitHub, plus the **FSD50K mirror on Hugging Face**, which has thousands of individually downloadable CC0/CC-BY Freesound clips with per-clip license metadata.

### Cited Findings
- `git ls-remote https://github.com/godotengine/godot-demo-projects HEAD` returned a commit hash. Shallow and blobless clones (`git clone --filter=blob:none --no-checkout --depth 1`) of 20 repos succeeded (verified). Repo: [godot-demo-projects](https://github.com/godotengine/godot-demo-projects)
- `raw.githubusercontent.com` returns HTTP 200. Test downloads were valid Ogg Vorbis files: the Meta toilet flush (48 kHz mono), the Kenney metal latch, the lavender toilet_01 and the LokiF fly_1 (verified). Example: [raw LICENSE](https://raw.githubusercontent.com/godotengine/godot-demo-projects/master/LICENSE.md)
- GitHub **release downloads work**. `https://github.com/godotengine/godot/releases/download/4.5-stable/SHA512-SUMS.txt` → 302 → `release-assets.githubusercontent.com` → 200 (verified). The HTML page `github.com/godotengine/godot/releases` returned 403, so only the direct `/releases/download/...` URLs work. [Godot releases](https://github.com/godotengine/godot/releases/download/4.5-stable/SHA512-SUMS.txt)
- The `gh api` repo-scoped endpoints (`repos/{owner}/{repo}/...`) are refused for repos that are not attached to this session. `gh api search/repositories` works. To get a file listing, use `git clone --filter=blob:none --no-checkout --depth 1 <url> && git ls-tree -r --name-only HEAD`. Do **not** use `ls-tree -l`: it lazily fetches every blob (verified the hard way).
- Hugging Face results (verified):
  - `huggingface.co/api/...` returns 200.
  - `/resolve/main/README.md` returns 307 → 200.
  - A ranged GET on an LFS `.pt` file returned **206 from `us.aws.cdn.hf.co` (xet-bridge)**, so large-file downloads work.
  - A full FSD50K WAV download worked: `clips/dev/242004.wav` is RIFF PCM, 16-bit, mono, 44.1 kHz. [FSD50K mirror](https://huggingface.co/datasets/Fhrozen/FSD50k)
  - Gated repos return 401 without a login. stable-audio-open-small `model_config.json` returned 401 (verified). [SAO small](https://huggingface.co/stabilityai/stable-audio-open-small)
- The proxy refused these hosts with HTTP 403 ("this session's network settings don't allow this host"): freesound.org, kenney.nl, opengameart.org, polyhaven.com, archive.org, pixabay.com, sonniss.com, itch.io, zenodo.org (the original FSD50K host), cdn.jsdelivr.net and quaternius.com. sourceforge.net also returned 403. docs.godotengine.org did not resolve (verified in this session).
- pypi.org/simple and registry.npmjs.org returned 200. files.pythonhosted.org answered 404 on its bare host, so it is reachable (verified).

### Inferences
- Poly Haven did not answer from this session (exit code 000). It has no audio library anyway, so it is irrelevant for sounds.
- The Godot class reference can be read from GitHub instead of docs.godotengine.org: `raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/<Class>.xml`.

### Gaps
- `codeload.github.com` archive ZIP downloads (`/archive/refs/heads/main.zip`) were not tested. Only the bare host was hit, and it returned 400. Use `git clone` instead.
- Git LFS objects stored on GitHub (`media.githubusercontent.com`) were not tested. None of the recommended repos needed LFS.

## 2. GitHub repositories with CC0 / commercial-OK sound files (verified reachable, licence read, contents listed)

### Takeaway
Six GitHub sources cover most of the list:

| Source | License | What it covers |
|---|---|---|
| Meta-open-sound, Oculus Audio Pack | CC BY 4.0, credit line required | European toilet flush, burps, door locks, efforts/grunts, car engine and doors, birds, wind with flies, EU city ambience, crowd restaurant loop |
| Robj1925/free-sfx-library | CC0 / PD / Unlicense | toilet, plop, splash, slime, pump, door and footstep packs |
| EternityForest/Free-SFX | CC0 | flies, coughs, grass footsteps, spray bottle |
| Kenney RPG / Impact / Interface / UI mirrors | CC0 | latch, doors, coins, footsteps on grass/concrete/wood, UI clicks |
| wyzowl/sfx-kit | CC0 | cash register, coins, latches, splash, UI |
| minetest_game | CC BY-SA 3.0 (footsteps) | grass/gravel/wood/dirt footsteps; use only if share-alike is acceptable |

Nothing on GitHub covers farts, pee, vomit, brass band or pressure washer well. FSD50K covers those (section 3).

### Cited Findings

#### A. facebookincubator/Meta-open-sound (Meta Creative Audio team)
- Repo: https://github.com/facebookincubator/Meta-open-sound (★35). 1,583 audio files. Root LICENSE is CC0 1.0 and covers the instruments. **The Oculus Audio Pack 1 (289 SFX, 508 files) is CC BY 4.0.** [README](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/README.md)
- Required credit: *"Oculus Audio Pack 01" by Oculus VR, LLC (https://developers.meta.com/vr/downloads/package/oculus-audio-pack-1/), licensed under CC BY 4.0. Files renamed to the UCS naming convention; OGG previews transcoded from the original WAVs.* [ATTRIBUTION.md](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/corpora/oculus-audio-pack/ATTRIBUTION.md)
- Formats: the repo holds OGG previews. The README says source-quality WAV ZIPs are attached to the GitHub Releases, and release downloads work from this machine. [README](https://raw.githubusercontent.com/facebookincubator/Meta-open-sound/HEAD/README.md)
- Relevant files, all under `corpora/oculus-audio-pack/ogg/` (listing verified):
  - Toilet flush: `WATRPlmb_ToiletFlushEuropean_OS_01.ogg` and `WATRPlmb_ToiletFlushAmerican_OS_01.ogg`. The European one downloads as 48 kHz mono Vorbis (verified).
  - Faucet: `WATRPlmb_FaucetOn/Off/WaterRun_LOOP`. Valve: `WATRPlmb_ValveTurn`.
  - Burps: `HMNBurp_Burp_OS_01..03`.
  - Breathing: `HMNBrth_Male/FemaleBreathing`.
  - Non-verbal effort grunts: `VOXEfrt_Male01Effort`, `VOXEfrt_Male02Effort`, `VOXEfrt_Female01/02Effort`. Also `VOXMale_Male01/02Hurt_OS_01..03` and `VOXMale_GroanCreepy`.
  - Door hardware: `DOORHdwr_*Lock`, `*Knob`, `MECHLock_DoorLockKey/UnlockKey_OS_01..03`, `DOORKnck_OfficeDoorKnock`.
  - Doors: `DOORMetl_HatchOpen/Close`, `DOORSlid_*`, `DOORWood_*`, `DOORGlas_*`.
  - Plastic impacts: `PLASImpt_PlasticCupDrop`, `PlasticObjDrop`, `PlasticBottleDrop`, `PlasticObjOnMetalDrop`.
  - Vehicle: `VEHCar_CarEngineSlow_LOOP_01`, `VEHCar_CarEngineHigh_LOOP_01`, `VEHCar_CarStartRunStop_OS_01/02`, `VEHDoor_CarDoorOpen/Close`, `VEHDoor_CarTrunkClose`, `VEHMech_CarShiftStick`.
  - Coins: `OBJCoin_CoinDrop_OS_01`, `OBJCoin_CoinsUI_LOOP_01`. Glass: `GLASImpt_GlassBottleDrop`, `GLASBrk_GlassBottleBreak`.
  - Ambience: `AMBUrbn_CityEuroDaytime_LOOP_01`, `CRWDConv_Restaurant_LOOP_01`, `WINDVege_LightWindTreesBirds_LOOP_01`, `WINDVege_WindTreesBirdsFlies_LOOP_01`, `AMBForst_ForestBirds_OS_01..03`, `AMBFarm_FarmGeneric_LOOP_01`, `AMBCnst_ConstructionSiteMedium_LOOP_01`.
  - Footsteps (72 files): `FEETHmn_Shoe{Concrete,Grass,Dirt,Wood,Metal,Snow}{Walk,Run,Land}_OS_xx`.
  - Cloth: `CLOTHMvmt_*`. Swooshes: `SWSH_*`, `WHSH_*`. Cartoon: `TOONBoing_BounceCartoony_*`. Power tools: `TOOLPowr_PowerTool_OS_01..05`.
  - UI sets: `UIA*` and `UIC*` (≈50 files).

#### B. Robj1925/free-sfx-library: 7,517 audio files aggregated from CC0/PD/Unlicense sources
- Repo: https://github.com/Robj1925/free-sfx-library (★1, about 1.6 GB). LICENSE-NOTES says every file in `sounds/` is CC0 1.0, public domain or Unlicense. Licenses were read in each source on 2026-11-29, and the original licence texts are copied to `licenses/<source>/`. [LICENSE-NOTES.md](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/LICENSE-NOTES.md)
- Sub-sources:
  - `sounds/lavender-cc0-sounds/` (4,389 files, CC0): OpenGameArt-style packs such as "100-CC0-SFX", "100-cc0-sfx-2", "40-cc0-water-splash-slime-sfx", "30-cc0-sfx-loops", "25-CC0-mud-sfx", "bb - Bottle Plops (Apr 2021)", the Kenney packs, and "warfork-cc0" (343 files).
  - `plinkfx` (2,192 synthesized sounds, CC0).
  - `sfx-kit` (320).
  - `soundkit` (297).
  - `stargate-sample-pack` (342).
  - [LICENSE-NOTES.md](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/LICENSE-NOTES.md)
- Relevant paths (listing verified):
  - Toilet: `sounds/lavender-cc0-sounds/100-CC0-SFX/toilet_01.ogg` and `toilet_02.ogg`. toilet_01 downloads as 48 kHz stereo Vorbis (verified).
  - Plops: `.../100-CC0-SFX/plop_01.ogg` and `plop_02.ogg`.
  - Splashes: `.../100-CC0-SFX/splash_01/02.ogg`, `.../40-cc0-water-splash-slime-sfx/splash_01..15.ogg`, `slime_01..16.ogg`, `bubble_01..03.ogg`, `loop_water_01..03.ogg`.
  - Pump loops: `.../30-cc0-sfx-loops/pump_01/02.ogg`. Other loops: `water_flowing.ogg`, `water_boiling.ogg`.
  - Doors: `.../100-CC0-SFX/door_close_01..04.ogg` and `door_open.ogg`; `.../100-cc0-sfx-2/sfx100v2_door_01..05.ogg`.
  - Footsteps: `sfx100v2_footstep_wet_01..03`, `sfx100v2_footstep_wood_01..04`.
  - Falling and impacts: `75-cc0-breaking-falling-hit-sfx/bfh1_*`.
  - Mud: `25-CC0-mud-sfx`.
  - UI clicks: `kenney-ui-audio`, `kenney-interface-sounds`, `jinglescript-sfx/glass-clink.wav`, `jinglescript-sfx/coin-drop.wav`.
- Caveat from LICENSE-NOTES: five `jinglescript-sfx` clips were generated with Stable Audio 3. [LICENSE-NOTES.md](https://raw.githubusercontent.com/Robj1925/free-sfx-library/HEAD/LICENSE-NOTES.md)

#### C. EternityForest/Free-SFX: 1,127 files, mostly Opus
- Repo: https://github.com/EternityForest/Free-SFX. LICENSE is CC0 1.0. The README says "Public domain sound effects, all in .opus format". [LICENSE](https://raw.githubusercontent.com/EternityForest/Free-SFX/HEAD/LICENSE), [README](https://raw.githubusercontent.com/EternityForest/Free-SFX/HEAD/README.md)
- Relevant files:
  - **Flies:** `LokiF/Swamp/fly_1.ogg` (44.1 kHz stereo Vorbis, verified), `fly_2.opus`, `fly_3.opus`.
  - Coughs: `Owlish/Sound Effects Pack/Human/cough1..3.opus`.
  - Footsteps: `Owlish/Sound Effects Pack/Footsteps/grass_footsteps.opus`, `grassy-footstep2..4`, `hard-footstep1..4`, `stumble.opus`.
  - Water: `Owlish/.../Water/spray-bottle.opus`, `tap-water-1/2.opus`.
  - Duplicates of the rubberduck packs: `rubberduck/SFX100/toilet_01/02`, `plop_01/02`, `splash_01/02`; `rubberduck/WaterSplashSlime/*`; `rubberduck/Loops/pump_01/02`; `rubberduck/Mud`.
  - UI: `UI/UI_001..040.opus`.
- Godot 4 can import Opus only inside Ogg containers.

#### D. Kenney packs mirrored on GitHub (Kenney's own licence is CC0)
- **Kenney RPG Audio**: https://github.com/Boyquotes/kenney-rpg-audio-for-godot (LICENSE CC0 1.0). Files under `addons/kenney rpg audio/` (URL-encode the spaces as `%20`):
  - `metal_latch.ogg`, `metal_click.ogg`
  - `door_open_1/2.ogg`, `door_close_1..4.ogg`
  - `footstep_0..9.ogg`
  - `handle_coins.ogg`, `handle_coins_2.ogg`
  - [LICENSE](https://raw.githubusercontent.com/Boyquotes/kenney-rpg-audio-for-godot/HEAD/LICENSE)
  - Downloaded `metal_latch.ogg` = 48 kHz Vorbis (verified).
- **Kenney Impact Sounds**: https://github.com/Boyquotes/kenney-impact-sounds-for-godot (CC0). 130 files under `addons/kenney impact sounds/`:
  - `footstep_grass_000..004.ogg`, `footstep_concrete_000..004`, `footstep_wood_000..004`, `footstep_carpet_*`, `footstep_snow_*`
  - `impact_glass_light/medium/heavy_*`, `impact_wood_*`
- **Kenney Interface Sounds**: https://github.com/Calinou/kenney-interface-sounds (100 WAV, `kenney_interface_sounds/click_001..005.wav`, `glass_00x.wav` etc.). LICENSE.txt: "License: (Creative Commons Zero, CC0)… free to use in personal, educational and commercial projects". [LICENSE.txt](https://raw.githubusercontent.com/Calinou/kenney-interface-sounds/HEAD/LICENSE.txt)
- Kenney UI audio: https://github.com/Calinou/kenney-ui-audio (★27).
- https://github.com/zuujis-cc0/opengameart-kenney-sound-effect (CC0, 618 files) mirrors these OpenGameArt Kenney packs: 50 RPG, 51 UI, 54 Casino, 63 Digital, 85 jingles, Interface, Sci-Fi, Voiceover. [README](https://raw.githubusercontent.com/zuujis-cc0/opengameart-kenney-sound-effect/HEAD/README.md)
- https://github.com/Mcamento8/open-game-sfx-index (1,451 files: Kenney packs plus OGA "512 retro" by Juhani Junkala, including `misc/burp.wav` and vehicle loops). GitHub reports its licence as NOASSERTION, so check per pack (search result via GitHub API).
- https://github.com/KenneyNL/Starter-Kit-FPS (official Kenney): only 11 sounds (`sounds/walking.ogg`, `land.ogg`, `jump_*.ogg`…). Low value.

#### E. wyzowl/sfx-kit: 320 original SFX, CC0
- https://github.com/wyzowl/sfx-kit (★174). LICENSE CC0; README: "Free for any use, commercial or not: CC0, no credit required". It is also mirrored as the HF dataset `wyzowl/sfx-kit`. [README](https://raw.githubusercontent.com/wyzowl/sfx-kit/HEAD/README.md)
- Relevant WAVs:
  - Money: `sounds/money/money-register.wav`, `money-coin-drop.wav`, `money-coins-pour.wav`, `money-coin-stack.wav`, `money-notes.wav`.
  - Mechanical: `sounds/mechanical/mechanical-latch-light/heavy.wav`, `mechanical-lock-light/heavy.wav`.
  - Props: `sounds/everyday-props/props-splash.wav`. Celebration: `sounds/celebration/celebration-popper.wav`.
  - Appear/vanish (usable for a comic foam burst): `appear-poof`, `appear-burst`.
  - UI: `sounds/interface/click-*` (36 files), `pops/*`, `whooshes/*`.

#### F. Other repos checked
- https://github.com/luanti-org/minetest_game. Footsteps in `mods/default/sounds/`: `default_grass_footstep.1-3.ogg`, `default_gravel_footstep.1-4.ogg`, `default_wood_footstep.1-2.ogg`, `default_dirt_footstep.1-2.ogg`, `default_hard_footstep.1-3.ogg`. These are **CC BY-SA 3.0 (Mito551)**. The water footsteps are CC BY 3.0 (AGFX); `default_metal_footstep` is CC0. [default README](https://raw.githubusercontent.com/luanti-org/minetest_game/HEAD/mods/default/README.md)
- https://github.com/petroulacl/fps-asset-kit claims CC0 in its description, but the repo has no LICENSE file. Its footsteps are `footsteps_flac/Fantozzi-Sand/Stone L/R 1-3`. The blobless clone ballooned to 727 MB.
- https://github.com/godotengine/godot-demo-projects contains only a few generic WAVs (`vehicles/engine.wav`, `sound_coin.wav`). The licence per asset was not checked.
- https://github.com/mshark1/audio-mcp-assets (CC0) has retro/UI WAVs (`sfx-retro-ui/ui_click.wav`, `game_coin.wav`…).

### Inferences
- **Per-need mapping from the GitHub sources:**
  - Plastic door: Meta `DOORMetl_Hatch*` or `PLASImpt_*` layered with a Kenney `door_close_*`.
  - Latch/lock click: Kenney `metal_latch`, Meta `DOORHdwr_*Lock`, wyzowl `mechanical-latch-*`.
  - Flush: Meta `ToiletFlushEuropean`, lavender `toilet_01/02`. The foot-pump stroke can be built from lavender `pump_01/02` plus a short water gush.
  - Poop plop: lavender `plop_01/02`, `bb - Bottle Plops`, `slime_*`.
  - Splash/puddle: `40-cc0-water-splash-slime-sfx/splash_01..15`, `sfx100v2_footstep_wet_*`.
  - Flies: LokiF `fly_1..3`, Meta `WINDVege_WindTreesBirdsFlies_LOOP_01`.
  - Coughs: Owlish `cough1..3`. Burps: Meta `HMNBurp_*`, OGA `burp.wav`.
  - Grunting/straining: Meta `VOXEfrt_*` and `VOXMale_*Hurt`.
  - Van: Meta `VEHCar_*` (car, not van; pitch it down 5–15% for a diesel van) and `VEHDoor_*`.
  - Coins/cash: Kenney `handle_coins`, wyzowl `money-register`.
  - Glass clink: Kenney `impact_glass_light_*`, `jinglescript-sfx/glass-clink.wav`.
  - Birds/wind: Meta `WINDVege_*` and `AMBForst_ForestBirds_*`. EU city/crowd: Meta `AMBUrbn_CityEuroDaytime`, `CRWDConv_Restaurant`.
  - Footsteps: Kenney grass/concrete/wood and Meta grass/concrete/dirt/wood. Gravel is missing on GitHub except as CC BY-SA in minetest; use FSD50K instead.
  - UI: Kenney Interface/UI, wyzowl `interface/*`.
- Many of these repos are recent mirrors with low star counts (often built for AI agents). Their licence claims were read from the mirrors' own LICENSE files, not from the original authors. Kenney (CC0) and Meta (official facebookincubator org) are the most trustworthy. For the others, keep the mirrors' `licenses/` folders in the project's third-party-notices.
- Fetch recipe for a single file: `curl -fL -o x.ogg "https://raw.githubusercontent.com/<owner>/<repo>/HEAD/<path with %20>"`. For many files: `git clone --depth 1 --filter=blob:none --sparse <url> && git sparse-checkout set <dir>`.

### Gaps
- None of the GitHub sources has convincing **fart, pee stream, vomit, pressure washer, brass band, lighter, or festival-crowd** recordings. Those come from FSD50K (section 3) or synthesis (section 4).
- The Meta-open-sound release asset names (WAV ZIPs) were not enumerated, because the releases page HTML is 403. Use `git ls-remote --tags` plus known asset names, or keep the OGGs.
- Audio quality of individual files was not auditioned.

## 3. Hugging Face audio datasets (reachable): FSD50K is the key source

### Takeaway
**FSD50K** (51,197 human-labelled Freesound clips, 200 AudioSet classes, 44.1 kHz 16-bit mono WAV) is mirrored at `huggingface.co/datasets/Fhrozen/FSD50k`. Every clip is a separate file, and each clip's licence is in the metadata JSON. Filtering to CC0 gives 138 farts, 163 burps, 156 coughs, 125 toilet flushes, 288 footsteps, 183 crowds, 421 brass clips and more, all downloadable from this machine. The other HF sources are either AI-generated (SFXMint), 16 kHz only (freesound-laion-commercial), or not usable.

### Cited Findings
- Fhrozen/FSD50k:
  - The mirror is "a copy from the original one located at Zenodo". The dataset as a whole is CC BY 4.0. Clips are "uncompressed PCM 16 bit 44.1 kHz mono", 0.3–30 s, labelled with 200 AudioSet-ontology classes.
  - Files: `clips/dev/<id>.wav`, `clips/eval/<id>.wav`, `labels/dev.csv`, `labels/eval.csv`, `labels/vocabulary.csv`, `metadata/dev_clips_info_FSD50K.json`, `metadata/eval_clips_info_FSD50K.json`. The JSON gives title, tags, uploader and license URL for each clip (verified).
  - [HF dataset](https://huggingface.co/datasets/Fhrozen/FSD50k), [LICENSE-DATASET.md](https://huggingface.co/datasets/Fhrozen/FSD50k/raw/main/LICENSE-DATASET.md)
  - Original paper: [Fonseca et al., FSD50K](https://arxiv.org/abs/2010.00475)
- Counts computed from the metadata, as CC0 / CC-BY / non-commercial. Exclude the NC and Sampling+ clips. [metadata JSON](https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/metadata/dev_clips_info_FSD50K.json)
  - Bodily sounds:

    | Class | CC0 | CC-BY | NC |
    |---|---|---|---|
    | Fart | 138 | 450 | 32 |
    | Burping_and_eructation | 163 | 113 | 31 |
    | Cough | 156 | 155 | 52 |
    | Breathing | 326 | 240 | — |
    | Sigh | 87 | 27 | — |
    | Gasp | 59 | 39 | — |

  - Water:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Toilet_flush | 125 | 105 |
    | Trickle_and_dribble | 169 | 89 |
    | Pour | 177 | 97 |
    | Splash_and_splatter | 270 | 200 |
    | Gurgling | 81 | 134 |
    | Drip | 149 | 137 |
    | Water_tap_and_faucet | 238 | 148 |
    | Liquid | 809 | 581 |

  - Insects:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Insect | 221 | 276 |
    | Buzz | 55 | 76 |

  - Crowd and music:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Crowd | 183 | 203 |
    | Chatter | 217 | 173 |
    | Cheering | 116 | 159 |
    | Applause | 170 | 267 |
    | Brass_instrument | 421 | 566 |
    | Trumpet | 127 | 496 |
    | Laughter | 458 | 486 |

  - Environment:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Bird vocalization | 394 | 395 |
    | Wind | 245 | 147 |

  - Footsteps:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Walk_and_footsteps | 288 | 206 |
    | Run | 180 | 107 |

  - Doors and mechanisms:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Door | 738 | 624 |
    | Slam | 270 | 228 |
    | Knock | 226 | 109 |
    | Squeak | 278 | 279 |
    | Mechanisms | 603 | 640 |

  - Vehicles:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Engine | 655 | 537 |
    | Idling | 107 | 73 |
    | Engine_starting | 104 | 82 |
    | Truck | 55 | 74 |
    | Vehicle_horn | 95 | 65 |

  - Objects and other:

    | Class | CC0 | CC-BY |
    |---|---|---|
    | Coin_(dropping) | 276 | 167 |
    | Chink_and_clink | 246 | 133 |
    | Glass | 492 | 592 |
    | Fire | 237 | 185 |
    | Crackle | 159 | 136 |
    | Thump_and_thud | 285 | 132 |
    | Whoosh | 166 | 181 |
    | Hiss | 136 | 98 |
    | Power_tool | 90 | 73 |
    | Zipper | 191 | 131 |
    | Keys_jangling | 136 | 72 |

- Example CC0 clips found by title/tag search (path → title, uploader). All are at `https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/<path>`. [HF dataset](https://huggingface.co/datasets/Fhrozen/FSD50k)
  - **Fart:** `dev/242003.wav` "Fart 02", `dev/242004.wav` "Fart 01" (junkfood2121), `dev/266450.wav` "Chair Fart", `dev/190484.wav` "FART 2.mp3".
  - **Pee:** `dev/238300.wav` "peeing in a puddle" (kywr). Flush: `dev/346061.wav` "Flush_toilet.wav", `dev/360819.wav` "160921_0017 toilet flush.wav", `dev/324122.wav` "public bathroom (enviromental)".
  - **Vomit:** `dev/370710.wav` "Vomiting on the ground - Remixed" (Podsburgh), `dev/263508.wav` "Burp or Puke.wav". Burps: `dev/232451..232454.wav` "burp29–32" (Reitanna).
  - Cough: `dev/51136.wav` "Coughing Young Man", `dev/323692.wav` "clear throat4", `dev/368380.wav` "Cigarette girl".
  - **Flies:** `dev/390733.wav` "Buzzing Insect Short" (FunWithSound).
  - **Lighter:** `dev/430523.wav` "18-Encendedor.wav", `dev/426797.wav` "ISQUEIRO" (Portuguese for lighter), `dev/434145.wav` "Candle lighting.wav".
  - **Pressure washer:** `dev/434660.wav` "StartingPowerWasher.wav" (CLaforet; the only matching clip).
  - Scrubbing brush: `dev/389247.wav` "Cepillo1.wav", `dev/389270.wav` "cepillo2.wav" ("cepillo" = brush).
  - **Gravel footsteps:** `dev/422758.wav` "Footsteps_Gravel_4", `dev/419931.wav` "Walk on a gravel", `dev/394856..394859.wav` "tlf-walking_running_gravel_0x", `dev/401346.wav` "SFX_Steps_Gravel_Run", `dev/432686.wav` "Boots gravel wind".
  - **Grass footsteps:** `dev/411148.wav` "running in grass", `dev/395564.wav` "Running in forest/grass".
  - **Distant brass band:** `dev/340937.wav` "Marching band approaching during parade", `dev/340936.wav` "Marching band drumming in parade" (SoundsAreGr8).
  - **Diesel/idle:** `dev/385929.wav` "S010_Engine_Idle_Mono", `dev/401552.wav` "SFX_Car_Engine_Outside_Idle", `dev/433866.wav` "Cars - truck idling and revving". Horns: `dev/66586.wav` "car_horn-2x", `dev/125520.wav` "car-horn.wav".
  - **Beer clink:** `dev/416288.wav` "Empty Beer Bottles Clinking, Clanking", `dev/404477.wav` "Glass Clink", `dev/433721.wav` "Cheers!.wav", `dev/416732.wav` "pablo_giraldo_beer…". Coins: `dev/63520.wav` "money1", `dev/423340.wav` "Silver Quarter 2".
  - Door slams: `dev/104525.wav` and `dev/104527.wav` "Door_Close_Sqeuak". Crowd: `dev/184833.wav` "Crowd", `dev/354056.wav` "BaseballGameApplause".
  - **CC-BY only (credit needed):** "Male grunts and groans" `dev/404327.wav` (pfranzen), "Renault Master F3500 dCi135 Exterior Passby Slow" (Soundholder; a real Euro van), "Diesel engine idle/start" `dev/423607`/`423606` (Mativve), "running on the gravel" (Taira Komori).
- Other HF datasets (API verified):
  - `flreey/sfxmint-cc0-sound-effects` is tagged CC0. It holds 294 sample MP3s plus `catalog.csv` for 7,335 sounds whose WAV/MP3 files live on sfxmint.com, which this machine is probably blocked from. The card says "Every sound is AI-generated. 7,280 were made with Stability AI's Stable Audio 3 models … Shipping a game on Steam … means disclosing AI-generated content." [Dataset card](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects)
  - `benjamin-paine/freesound-laion-640k-commercial-16khz-{tiny…full}` is limited to commercial-permitting licences but **resampled to 16 kHz** (20k–403k sounds, 1.8–37.5 GB parquet). The full-rate parent `benjamin-paine/freesound-laion-640k` is ~679 GB, carries a per-sample license class (CC0, CC-BY-4.0, CC-BY-3.0, CC-BY-NC…, Sampling+), and omits URLs. [commercial-16khz](https://huggingface.co/datasets/benjamin-paine/freesound-laion-640k-commercial-16khz-full), [640k](https://huggingface.co/datasets/benjamin-paine/freesound-laion-640k)
  - `Chr0my/freesound.org` claims a blanket CC-BY-SA-3.0 for 554,849 scraped clips. That claim is unreliable, because Freesound clips carry mixed licences. [Card](https://huggingface.co/datasets/Chr0my/freesound.org)
  - `Soundsnap/Professional-Sound-Effects-Audio` is gated (manual) and licensed "other". FoleyBench is CC-BY-NC-SA. Neither is usable. (HF API search)

### Inferences
- **Recommended fetch pipeline:** download the two metadata JSONs and the two label CSVs (~31 MB). Filter `license` containing `publicdomain/zero` (CC0), optionally also `/by/` (CC-BY 3.0/4.0). Then select by class and/or a tag regex and `curl` each `resolve/main/clips/{dev|eval}/{id}.wav`. The script used here is `/tmp/claude-0/s/713081836082/scratchpad/scripts/fsdsearch.py` (scratch; the logic is about 20 lines of Python).
- For CC-BY clips, record uploader, title and license in a credits file. FSD50K `fname` values appear to equal Freesound sound IDs (e.g. 425873 "water baltic sea…" by Soundholder), so credit links can be `https://freesound.org/s/<id>/`.
- FSD50K clips are weakly labelled and capped at 30 s. Many are noisy or multi-source, so audition before use, and trim and normalize. Avoid tag-only hits: the "slip|fall" and "latch|lock" regexes mostly returned rain and clocks.
- The `Insect`/`Buzz` classes with "fly" in title/tags give 72 CC0 hits, but many are wings or birds. The LokiF `fly_*` files (GitHub) plus synthesis (section 4) are more reliable for houseflies.

### Gaps
- No CC0 clip specifically of a **portable plastic toilet** (Dixi/portaloo/porta-potty) exists in FSD50K: a regex for portaloo/porta potty/chemical toilet/dixi gave 0 hits.
- No clean "pressure washer spraying" clip was found; there is only one start-up clip.
- No "Blaskapelle/oompah" clip was found; there are only marching band clips.
- The per-clip licences in FSD50K metadata reflect the licence at collection time (2020). Freesound licences are irrevocable, but this was not re-checked against freesound.org, which is blocked.

## 4. Local AI sound-generation models: commercial-use licence check (HF API, December 2026)

### Takeaway
Almost all well-known text-to-audio SFX models have **non-commercial weights**: AudioLDM, AudioLDM2, AudioGen, Tango, Tango2, MMAudio, MusicGen. TangoFlux is research-only. Stable Audio Open and Open Small use the Stability AI Community License and are **gated** (they need an HF login, which breaks the "no login" rule). The commercially permissive candidates are **EzAudio** (MIT tag on HF) for SFX and **ACE-Step** (Apache-2.0 / MIT) for music such as an oompah band. Their output quality, CPU speed and training-data provenance need testing.

### Cited Findings
- Licence tags and gating from the HF API, model by model:
  - `cvssp/audioldm`, `cvssp/audioldm-l-full`, `cvssp/audioldm2`, `cvssp/audioldm2-large`: **cc-by-nc-sa-4.0**. [audioldm2](https://huggingface.co/cvssp/audioldm2)
  - `facebook/audiogen-medium` and `facebook/musicgen-small`: **cc-by-nc-4.0**. [audiogen](https://huggingface.co/facebook/audiogen-medium)
  - `declare-lab/tango` and `declare-lab/tango2`: **cc-by-nc-sa-4.0**. [tango2](https://huggingface.co/declare-lab/tango2)
  - `hkchengrex/MMAudio`: **cc-by-nc-4.0**. [MMAudio](https://huggingface.co/hkchengrex/MMAudio)
  - `haoheliu/audioldm_48k`: cc-by-nc-4.0.
  - `stabilityai/stable-audio-open-1.0` and `stable-audio-open-small`: license "other", gated "auto"; a file fetch returned 401 without a login (verified). [SAO 1.0](https://huggingface.co/stabilityai/stable-audio-open-1.0)
  - `tencent/HunyuanVideo-Foley`: license "other".
- TangoFlux's README says the model is "created for non-commercial, research-only purposes under the UK data copyright exemption". It is bound by the Stability AI Community License and the WavCaps "only academic uses" restriction. [TangoFlux README](https://raw.githubusercontent.com/declare-lab/TangoFlux/main/README.md)
- `OpenSound/EzAudio` carries `license: mit` on its HF card ("diffusion-based text-to-audio generation model … sound effects"). Checkpoints `ckpts/s3/ezaudio_s3_l.pt` / `_xl.pt` and the VAE `ckpts/vae/1m.pt` are downloadable; a ranged download returned 206 (verified). [EzAudio card](https://huggingface.co/OpenSound/EzAudio)
- ACE-Step music models: `ACE-Music/ACE-Step-v1-3.5B` is apache-2.0; `ACE-Music/Ace-Step1.5` and `ACE-Music/acestep-v15-xl-turbo` are mit (HF API search). [ACE-Step v1](https://huggingface.co/ACE-Music/ACE-Step-v1-3.5B)
- The SFXMint dataset shows that Stable Audio–generated sounds are being released as CC0 and notes Steam's AI-content disclosure requirement. [SFXMint card](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects)

### Inferences
- If generative models are used at all, use them offline at build time, not in-game: EzAudio for one-off SFX ("plastic portable toilet door slam", "fart in plastic cabin") and ACE-Step for a short Bavarian brass march loop. Disclose AI-generated content on the Steam store page.
- Running a diffusion model on CPU is feasible for a few seconds of audio but slow. Batch generation overnight is realistic; interactive iteration is not.
- An MIT tag on the weights does not settle training-data rights. EzAudio's card mentions synthetic captions and pretraining data whose licences were not checked here, so treat that as a residual risk.

### Gaps
- The terms of the Stability AI Community License (believed to allow commercial use below an annual-revenue threshold) could not be read here, because the repos are gated (401). Not verified this session.
- The license field of the HunyuanVideo-Foley "other" license was not read. Possible territorial exclusions (the EU, which would matter for a German developer) are **unverified**.
- EzAudio and ACE-Step CPU inference speed and quality were not tested. The GitHub licence of the EzAudio code repo was not confirmed.

## 5. Procedural synthesis recipes (DSP) that can replace or augment samples

### Takeaway
Procedural synthesis is best for loops and highly repetitive layers: fly buzz, pee stream, pressure-washer jet, crowd murmur bed, wind, and fart variations. Recorded samples are better for one-shot "hero" sounds such as the door slam and flush. Existing references:
- Andy Farnell's *Designing Sound* practicals: Footsteps, Insects, Wind, Pouring, River, Bubbles, Fire, Motors, Car, Door Creak, Switches, Birds. Ports exist for Max and Faust.
- An open fart physical model (CompuFart, MIT).
- A documented source-filter fart algorithm (fartgen; method only, no licence).
- sfxr-style generators for Godot (MIT).

### Cited Findings
- *Designing Sound* (Farnell, MIT Press 2010) teaches building SFX "from first principles" with Pure Data, treating sound as process rather than data. Companion patches are online. [Review, Leonardo](https://muse.jhu.edu/article/467138/pdf); [MIT Press listing](https://penguinrandomhouse.ca/books/655213/designing-sound-by-andy-farnell/9780262014410)
- The practicals ported to Max 7 at https://github.com/unriginal/Designing-Sound-Max-Patches (no licence file) include: Footsteps, Insects, Wind, Pouring, River, Rain, Bubbles, Fire, Motors, Car, DSEngine, Fans, Door Creak, Switches, Birds, Mammals, Rolling Can, Bouncing Ball, Explosions, Thunder, Clock, Telephone Bell (file listing verified).
- Faust ports: https://github.com/lucretiomsp/DesigningSoundWithFaust (GPL-2.0). Pd ports: https://github.com/thturin/environment_sounds_compilation_PD (GPL-3.0) (GitHub search API). GPL code can be used as a reference to re-implement, not to ship.
- **CompuFart** (MIT, Cmajor): "generates sound by physically modeling wind passing through" a sphincter. Pressure is applied to an artificial sphincter whose physical parameters set pitch and timbre. Controls: Pressure envelope, Pitch envelope/glide, `Pinch`, `Cheek`, `Strain`, `Strain Intensity`. It ships "Toilet Bowl" and "Church Pew" reverb presets. [README](https://raw.githubusercontent.com/alexmfink/compufart/HEAD/README.md), [repo](https://github.com/alexmfink/compufart)
- The **fartgen** (Rust) README describes a source-filter algorithm. Note: the repo has no LICENSE file (raw LICENSE returned 404), so re-implement it rather than copy it. [README](https://raw.githubusercontent.com/starquake/fartgen/HEAD/README.md)
  1. Pressure envelope with a quick attack, a wandering sustain and a sagging release. Optional "sputter" bursts that shorten as gas runs out.
  2. A train of Rosenberg-style glottal flow pulses with per-cycle jitter, shimmer, opening-width variation and skipped cycles. Period doubling adds growl. Pitch follows pressure, with drift and register jumps.
  3. A noise slap at each closure, turbulence noise, and a breathy hiss when pressure is too low to oscillate.
  4. "Wetness": low-frequency gurgle plus bubble pops, i.e. damped sines with rising pitch.
  5. Two cavity resonances (235–295 Hz and 3× that), a low-pass for clothing, DC removal, `tanh` saturation, and an optional small tiled-room reverb.
- fartgen cites Flatology's analysis of more than 2,000 recordings, which found energy concentrated at 200–300 Hz (sharpest near 275 Hz), plus weak 500–800 Hz content for squeaky ones. Its tests require the spectral peak to fall at 190–330 Hz. This is a secondary source for the Flatology figure. [fartgen README](https://raw.githubusercontent.com/starquake/fartgen/HEAD/README.md)
- sfxr-family generators (GitHub search API):
  - **godot-sfxr** (tomeyro, MIT, ★208) adds an `SfxrStreamPlayer` node to Godot.
  - **gdfxr** (timothyqiu, MIT, ★201) is an sfxr editor plugin for Godot.
  - **jsfxr** (grumdrig) is Unlicense.
  - **rFXGen** (raysan5) is Zlib.
  - [godot-sfxr](https://github.com/tomeyro/godot-sfxr), [gdfxr](https://github.com/timothyqiu/gdfxr), [jsfxr](https://github.com/grumdrig/jsfxr), [rfxgen](https://github.com/raysan5/rfxgen)
- Godot's runtime-synthesis hook is `AudioStreamGenerator`. `buffer_length` defaults to 0.5 s; "lower values result in less latency, but require the script to generate audio data faster". `mix_rate` defaults to 44100. [AudioStreamGenerator.xml](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/AudioStreamGenerator.xml)
- Code-generated CC0 SFX libraries exist and show the approach: plinkfx ("Game sound effects as code: 300 CC0 SFX … a CLI to WAV/OGG"; 2,192 rendered files are bundled in free-sfx-library) and foleykit ("335 synthesized CC0 sounds"). [plinkfx](https://github.com/maximilianfeix/plinkfx), [foleykit](https://github.com/rudqlsdla/foleykit)
- For music, the MuseScore repo bundles **`share/sound/MS Basic.sf3` (51 MB) and `FluidR3Mono_GM.sf3` (24 MB)** under the **MIT license** ("shared under the MIT license … as was FluidR3Mono and FluidR3 before it"). Both download via raw.githubusercontent with HTTP 200 (verified). A procedurally written MIDI oompah march (tuba, trombones, trumpets, clarinet, bass drum and cymbal) rendered offline with FluidSynth gives a royalty-free "distant Bierzelt brass band". [MS Basic_License.md](https://raw.githubusercontent.com/musescore/MuseScore/HEAD/share/sound/MS%20Basic_License.md)

### Inferences
These are the researcher's engineering recipes, not sourced measurements: starting parameters to tune by ear.

- **Fart (real-time or baked variants):**
  - Source: pulse train at f0 = 60–140 Hz, with pitch tracking pressure (f0 ∝ √pressure) and ±3–8% per-cycle jitter. 5–15% of cycles skipped; alternate-cycle amplitude ±20% for growl.
  - Filter: two band-pass resonators at ~260 Hz (Q≈4) and ~800 Hz (Q≈3), then a low-pass at 1.5–3 kHz (clothes on) or 5 kHz (bare).
  - Envelope: 10–30 ms attack, 0.2–2.5 s sustain with random-walk pressure, 100–300 ms sagging release.
  - "Wet" variant: add bubble pops, i.e. sines at 150–600 Hz with exponential pitch rise ×1.5 over 20–60 ms and 30 ms decay, Poisson rate 5–20/s.
  - Finish with `tanh` drive, then the plastic-cabin reverb (section 6). These follow the fartgen/CompuFart structure.
- **Pee stream into the tank:**
  - Base: pink/white noise → band-pass 1.5–4 kHz with the center slowly modulated (±15%, 0.3–1 Hz).
  - Bubble/droplet layer: random short sines at 800–3,000 Hz, 5–15 ms decay, 40–150 events/s, with pitch rising during each event (Farnell-style "Bubbles"/"Pouring").
  - Stream-strength envelope: 0.3 s ramp-up, a plateau with 2–4 Hz amplitude wobble, and a stutter-off at the end (3–6 decreasing bursts).
  - Hitting liquid versus hitting plastic: liquid shifts the band-pass to 600–1,500 Hz and raises the bubble density; dry plastic shifts it to 3–6 kHz with less bubble.
- **Housefly buzz:**
  - Sawtooth or pulse at a wingbeat of roughly 150–220 Hz (unverified species figure; tune by ear), with frequency LFO ±10–20% at 0.5–3 Hz plus random dives.
  - Amplitude follows 3D distance and doppler. Add a narrow band-pass formant around 400–800 Hz and a little noise.
  - Use Godot 3D positioning with `doppler_tracking` enabled. 3–8 flies around a dirty toilet, each a separate `AudioStreamPlayer3D` following a Perlin path, sells it.
- **Pressure washer:**
  - Motor: a 2-stroke/4-stroke-style pulse train at 25–50 Hz firing rate, harmonics shaped by a 120–400 Hz resonance, plus a "pump knock" at 2× the rate.
  - Jet: white noise → high-pass 2 kHz, with a peak at 4–6 kHz.
  - When the trigger is pulled, the motor pitch drops 5–10% under load while the jet layer fades in over 80 ms. Hitting a surface adds a band-limited splatter-noise layer whose brightness depends on surface material and distance.
- **Crowd murmur / festival bed:**
  - Do not synthesize the voices. Layer 3–4 long loops: Meta `CRWDConv_Restaurant_LOOP_01`, FSD50K CC0 "Crowd"/"Chatter" clips, and the cheering clips.
  - Randomize gain ±3 dB slowly. Low-pass the distant layers at 1–2 kHz and add occasional one-shots (laughs, whistles, cheers) from FSD50K at random 3D positions.
  - Speech that is intelligible is not needed. Avoid recognizable language unless it fits the German setting.
- **Footsteps:** follow Farnell's "Footsteps" practical (heel strike plus a ball-of-foot roll, then a surface texture). In practice, use sample banks per surface through AudioStreamRandomizer: Kenney grass/concrete/wood, Meta grass/dirt/concrete/wood, FSD50K CC0 gravel. Trigger on head-bob phase, cross-fade the surface by ground material, and use 3–6 variants per surface.
- **Plastic door slam:**
  - Short broadband noise burst (5 ms) → resonant band-pass bank at 180, 420, 950 and 2,100 Hz (Q 8–20, decay 60–200 ms) for the thin plastic panel ring.
  - A metal latch click on top (Kenney `metal_latch`), plus the cabin reverb.
  - Randomize resonator frequencies ±5% per door so each toilet sounds slightly different.
- **Foot-pump flush:**
  - Per stroke: pedal creak/thump, then a "glug" of 2–3 low bubble pops at 120–300 Hz, then a water gush (band-pass noise at 400–1,200 Hz, 400–800 ms) with a fading trickle tail.
  - Lavender `pump_01/02` and FSD50K "Pour"/"Gurgling" CC0 clips are good layers.
- **Comic foam explosion:** riser (noise sweep 300 Hz → 3 kHz, 0.4 s), then a pop (wyzowl `appear-poof`/`celebration-popper`), then a hiss-and-fizz tail (high-passed noise with random crackle impulses, 1–2 s).
- **Brass band:** offline MIDI plus the MIT soundfonts (MS Basic / FluidR3Mono). For the "distant" treatment: low-pass at 1.5–2.5 kHz, roll off below 120 Hz, 300–600 ms pre-delay reverb with a wet-heavy mix, and slow 0.1 Hz gain wander. Alternatively use the FSD50K CC0 "Marching band approaching during parade" clip.

### Gaps
- None of the Farnell practical patches were opened, so exact parameters from the book were not extracted. The Max/Pd/Faust ports are available on GitHub for that.
- A primary source for housefly wingbeat frequency was not found in this session.
- No fart or pee DSP recipe from a peer-reviewed source was found. The fartgen README is the most detailed public description.

## 6. Godot 4.5 audio realism techniques

### Takeaway
Use these engine features:
- `AudioStreamRandomizer` for every repeated one-shot (pitch, volume, no-repeat).
- `AudioStreamPlayer3D` with tuned `unit_size`/`max_distance` and the built-in distance low-pass.
- `Area3D` reverb-bus routing to a short, damped "plastic cabin" reverb when the player is inside a toilet.
- Layered ambience loops on separate buses, crossfaded by location.

### Cited Findings
- **AudioStreamRandomizer** (4.5): [AudioStreamRandomizer.xml](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/AudioStreamRandomizer.xml); mode details also in the [Godot docs](https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html)
  - `random_pitch`: default 1.0, "A value of 1 means no variation". Docs: pitch is chosen within `1/random_pitch … random_pitch`.
  - `random_volume_offset_db`: default 0.0. 3.0 gives ±3 dB.
  - `playback_mode`: default 0 = `PLAYBACK_RANDOM_NO_REPEATS`, which avoids playing the same stream twice in a row. Other values: `PLAYBACK_RANDOM`, `PLAYBACK_SEQUENTIAL`.
  - The 4.0 docs listed defaults of 1.1 and 5.0, which differ from 4.2+.
- **AudioStreamPlayer3D** (4.5 defaults): [AudioStreamPlayer3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/AudioStreamPlayer3D.xml)
  - `attenuation_model` = 0 (inverse distance; options are linear/quadratic/logarithmic/disabled).
  - `unit_size` = 10.0: "Higher values make the sound audible over a larger distance".
  - `max_distance` = 0.0: no cut-off unless > 0.
  - `max_db` = 3.0.
  - `attenuation_filter_cutoff_hz` = 5000 with `attenuation_filter_db` = -24 (distance low-pass; set 20500 to disable).
  - `panning_strength` = 1.0.
  - `emission_angle_enabled` = false, `emission_angle_degrees` = 45.
  - `area_mask` = 1: which Area3D layers affect reverb and bus routing; "e.g. a 'water' area".
  - `doppler_tracking` = disabled.
  - `max_polyphony` = 1: "Playing additional sounds after this value is reached will cut off the oldest sounds".
- **Area3D reverb routing** (4.5): [Area3D.xml](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/Area3D.xml)
  - `reverb_bus_enabled` = false; `reverb_bus_name` = "Master".
  - `reverb_bus_amount` = 0.0 (0–1, 0.1 steps): "degree to which this area applies reverb to its associated audio".
  - `reverb_bus_uniformity` = 0.0.
  - `audio_bus_override` / `audio_bus_name` reroute sounds inside the area.
- **AudioEffectReverb** (4.5): [AudioEffectReverb.xml](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/doc/classes/AudioEffectReverb.xml)
  - `room_size` = 0.8: "Dimensions of simulated room. Bigger means more echoes".
  - `damping` = 0.5: "how reflective the imaginary room's walls are".
  - `spread` = 1.0: stereo width of the tail.
  - `hipass` = 0.0.
  - `predelay_msec` = 150.
  - `predelay_feedback` = 0.4.
  - `dry` = 1.0, `wet` = 0.5.
  - One web-search summary wrongly described `room_size` as a stereo-width control; the class XML confirms that `spread` is the width control.

### Inferences
- **Plastic cabin bus ("DixiInterior"):** `AudioEffectReverb` with these settings:
  - `room_size` 0.08–0.15, `damping` 0.2–0.35 (hard plastic is reflective).
  - `predelay_msec` 3–8 (a cabin of about 1.2 m × 1.2 m × 2.3 m has first reflections within ~4–7 ms).
  - `predelay_feedback` 0.1, `spread` 0.3, `hipass` 0.1, `wet` 0.35–0.5, `dry` 1.0.
  - Optionally precede it with an `AudioEffectEQ` peak (+3–4 dB around 400–900 Hz) for the boxy plastic coloration.
  - Put an `Area3D` with `reverb_bus_enabled=true`, `reverb_bus_name="DixiInterior"`, `reverb_bus_amount` 0.6–0.8, `reverb_bus_uniformity` 0.5 around each cabin interior. Set the player's own one-shots (footsteps, pee, grunts, farts) to the matching `area_mask`.
- **Outside → inside occlusion:** when the door closes, tween a `AudioEffectLowPassFilter` on the "Exterior" ambience bus from 20 kHz to 600–900 Hz and drop it by 8–12 dB. Reverse it when the door opens (0.15–0.3 s tween). This muffled-festival effect is the single most convincing cue.
- **AudioStreamRandomizer settings per category:**

  | Category | random_pitch | random_volume_offset_db | Notes |
  |---|---|---|---|
  | Footsteps | 1.06–1.1 | 2–3 | 4–10 variants |
  | Farts | 1.15–1.25 | 3 | the comedy benefits from big pitch spread |
  | Door slams | 1.05 | 2 | |
  | UI clicks | 1.03 | 1 | |

  Keep `PLAYBACK_RANDOM_NO_REPEATS` throughout.
- **3D tuning:**
  - Flies: `unit_size` 1–2, `max_distance` 6–10 m, `max_polyphony` 1 each, doppler on.
  - Toilet door slams: `unit_size` 6–10, `max_distance` 60 m.
  - Pressure washer: `unit_size` 15–20.
  - Distant stage/brass: a non-positional `AudioStreamPlayer` on an "Ambience" bus, or an `AudioStreamPlayer3D` far away with `attenuation_model` logarithmic, `unit_size` 50+, and `attenuation_filter_cutoff_hz` ~2,000.
  - Raise `max_polyphony` to 3–4 on players that fire rapidly, such as footsteps and splashes.
- **Ambience layering:** use 3–5 looping layers on an "Ambience" bus:
  1. Base bed: wind and birds (Meta `WINDVege_*`).
  2. Mid: crowd murmur (Meta `CRWDConv_*` and FSD50K crowd).
  3. Distant music/brass (low-passed).
  4. Sparse random one-shots: cheers, laughs, a car horn, a bottle clink, a cough. Spawn them at random 3D positions every 3–20 s from an AudioStreamRandomizer pool.
  5. Proximity layers: a fly swarm and a gurgling tank near dirty toilets.

  Crossfade by zone (festival field, backstage, parking lot with the van) with Area3D bus overrides or a script reading player position. `AudioStreamInteractive`/`AudioStreamSynchronized` (4.3+) can handle adaptive music stems.
- Mix buses: Master ← {SFX, Player, Ambience, Music, UI, DixiInterior(reverb send)}. Add a gentle `AudioEffectLimiter`/`HardLimiter` on Master, because many overlapping farts and splashes will clip.

### Gaps
- The 4.5 class reference for `AudioStreamInteractive`, `AudioStreamPlaylist` and `AudioStreamSynchronized` was not fetched. They live in `modules/interactive_music/doc_classes`, and the raw path used returned 14 bytes (a 404 body).
- docs.godotengine.org tutorials ("Audio buses", "Audio streams") were unreachable from this session, and no third-party "small-room reverb preset" source was found. The cabin reverb values above are engineering estimates to tune by ear.
