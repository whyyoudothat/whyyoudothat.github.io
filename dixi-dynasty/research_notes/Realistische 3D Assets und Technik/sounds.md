# Free, commercially usable SFX, ambience and music for a first-person portable-toilet cleaning game (German village festival)

Research date: 2026-12-09. Method: web search only. Direct fetches to every source host failed from this cloud container (see "Script download" gaps). Each license claim below is sourced. Where only a secondary source was found, that is stated.

> **Important environment finding:** From this cloud container, curl and WebFetch to freesound.org, sonniss.com, kenney.nl, opengameart.org, pixabay.com, bigsoundbank.com, freepd.com, musopen.org, incompetech.com, archive.org, mixkit.co, soundbible.com and zapsplat.com all failed. The agent proxy returned HTTP 403 with "this session's network settings don't allow this host". Before any download script can run here, these hosts have to be added to the environment's network allowlist. Alternatively, download the files elsewhere and commit them to the repo.

## Which sources give the most realistic results with permissive licenses?

### Takeaway
For realistic field and foley recordings, the most useful permissive sources are:
- **Sonniss #GameAudioGDC bundles**: professional libraries, royalty-free, no attribution, but a custom EULA rather than CC0.
- **Freesound.org**: huge catalog, licensed per sound (CC0 / CC BY / CC BY-NC). Filter to CC0, or CC BY with attribution.
- **Pixabay sound effects**: custom Pixabay license, free for commercial use, no attribution.

Kenney and OpenGameArt are reliably CC0 but more "gamey" and limited. They suit UI clicks, footsteps and generic impacts. Zapsplat (attribution on the free tier) and BigSoundBank (custom gift license, credit suggested) are usable secondary sources. For this specific subject, no pre-checked CC0 porta-potty door or pressure-washer recording was found. Expect to search Freesound or Pixabay by hand, or record your own foley.

### Cited Findings

**Sonniss #GameAudioGDC bundles (custom EULA, not CC)**
- Secondary sources describe all bundle samples as "100% royalty-free for personal or commercial use, and no attribution is needed" (Part 3 coverage) — [80.lv](https://80.lv/articles/the-gameaudiogdc-bundle-part-2-released/?amp=1); [BedroomProducersBlog 2020](https://bedroomproducersblog.com/2020/09/22/sonniss-gdc-2020-bundle/)
- GDC 2026 bundle released in March 2026. Coverage says no attribution is required and the files can be used "on an unlimited number of projects for the rest of your lifetime" (secondary, not the EULA text) — [rekkerd.org](https://rekkerd.org/sonniss-releases-gdc-2026-game-audio-bundle/); [BedroomProducersBlog 2026](https://bedroomproducersblog.com/2026/03/16/sonniss-gdc-2026-bundle/)
- For the GDC 2024 bundle, GameFromScratch reported a new restriction: the sounds "cannot be used to train AI models". Otherwise they are usable as you wish, but you should not claim them as your own — [BedroomProducersBlog 2024](https://bedroomproducersblog.com/2024/06/27/sonniss-gdc-2024/) / [gamefromscratch](https://gamefromscratch.com/?p=28664)
- A Freesound forum user says the bundle uses a standard single-user royalty-free license, and that redistributing the files unchanged breaches it. This matters if your repo is public: raw WAVs committed to a public GitHub repo could count as redistribution — [Freesound forum](https://freesound.org/forum/legal-help-and-attribution-questions/42190)
- A mirrored copy of the GDC 2023 license PDF describes a worldwide, non-exclusive, royalty-free license governed by English law. It is hosted on a third-party domain, so verify it against Sonniss's own page — [mirror](https://scrubby.duckdns.org/Sonniss.com%20-%20GDC%202023%20-%20Game%20Audio%20Bundle/License.pdf)
- Download: the official page is https://sonniss.com/gameaudiogdc. It is known to serve large multi-GB zips/torrents, but the delivery method was not verified this session because sonniss.com is blocked here.

**Freesound.org (per-sound Creative Commons)**
- Each sound carries its own license: CC0, CC BY or CC BY-NC. Commercial reuse depends on that per-sound license. CC BY-NC is not usable in a commercial Steam game — [Freesound API terms summary](https://freesound.org/docs/api/terms_of_use.html); [Wikipedia: Freesound](https://en.wikipedia.org/wiki/Freesound)
- Candidate (not license-verified): InspectorJ "public toilet door squeak", described as "raw audio of a terrifyingly loud door squeak from a public toilet door". Check the license on the page — [freesound.org/people/InspectorJ/sounds/342241](https://freesound.org/people/InspectorJ/sounds/342241)
- Search found no Freesound pressure-washer or Kärcher recording with a confirmed CC0 license. Results were mostly paid libraries (Storyblocks, AudioJungle, Motion Array, Soundstripe) — [AudioJungle pressure washer](https://audiojungle.net/item/pressure-washer/39170012); [Motion Array](https://motionarray.com/sound-effects/high-pressure-washer-1008159/)

**Pixabay sound effects (Pixabay Content License, not CC0)**
- Pixabay's FAQ says sound effects (and music) are free for commercial and non-commercial use, with no attribution required — [Pixabay FAQ](https://pixabay.com/service/faq/)
- The license only applies if you avoid the "Prohibited Uses". These include using content as part of a trademark, design mark, trade name, business name or service mark, and misleading or deceptive use — [Pixabay Terms](https://pixabay.com/es/service/terms/)
- Only content with a "Published date" before 9 January 2019 is CC0. Newer uploads fall under the Pixabay Content License — [Pixabay Terms](https://pixabay.com/cs/service/terms/)
- License summary page: [pixabay.com/service/license-summary](https://pixabay.com/sv/service/license/)
- The Pixabay license is known to forbid selling or distributing content as standalone files. Bundling into a game is the normal permitted case. This specific clause was not fetched this session (host blocked); confirm it on the license summary.

**Kenney.nl (CC0)**
- RPG Audio: about 50 files (foley, footsteps), CC0 — [kenney.nl/assets/rpg-audio](https://kenney.nl/assets/rpg-audio)
- UI Audio: 50 files (buttons, switches, clicks), CC0 — [kenney.nl/assets/ui-audio](https://kenney.nl/assets/ui-audio)
- Interface Sounds: 100 files, CC0 — [kenney.nl/assets/interface-sounds](https://kenney.nl/assets/interface-sounds)
- Impact Sounds: a Godot Asset Library port lists it as CC0, credited to kenney.nl — [Godot asset library](https://godotengine.org/asset-library/asset/edit/7688)
- Credit is optional: "Credit 'Kenney.nl' or 'www.kenney.nl', this is not mandatory" — [OpenGameArt Kenney page](https://opengameart.org/content/50-rpg-sound-effects)

**OpenGameArt (per-asset license; filter CC0)**
- TinyWorlds "Different steps on wood, stone, leaves, gravel and mud": CC0, zip download, covers wood/gravel/mud/dirt — [opengameart.org/node/5701](https://opengameart.org/node/5701)
- Fantozzi's Footsteps (Grass/Sand & Stone): CC0, 12 single steps. The page notes that "Sand" also sounds like grass — [opengameart.org](https://opengameart.org/content/fantozzis-footsteps-grasssand-stone)
- "42 Snow and Gravel Footsteps": CC0 — [OGA search result](https://opengameart.org/node/133264) (node mapping per search snippet; verify)
- "25 CC0 mud sfx": listing found, contents unverified — [OGA](https://opengameart.org/node/86792) (verify node)
- Railgun CC0 SFX movement — [opengameart.org/content/railgun-cc0-sfx-movement](https://opengameart.org/content/railgun-cc0-sfx-movement)
- 51 UI sound effects (buttons, switches, clicks) — [opengameart.org](https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks)
- NOT CC0: "Footsteps on different surfaces" is CC-BY 3.0 (attribution required) — [opengameart.org](https://opengameart.org/content/footsteps-on-different-surfaces)

**BigSoundBank (custom "gift" license)**
- The license page frames the sounds as a gift and asks for donations. It suggests the credit "Additional sounds: Joseph SARDIN - BigSoundBank.com" plus a link. It does not state CC0 — [bigsoundbank.com/droit.html](https://bigsoundbank.com/droit.html)
- It has a "Toilet bowl" recording listed as free/royalty-free — [bigsoundbank.com/toilet-bowl-s0664.html](https://bigsoundbank.com/toilet-bowl-s0664.html)

**Zapsplat (Standard License)**
- Free (non-premium) members must give attribution. Games and apps are named as permitted uses — [Zapsplat license](https://www.zapsplat.com/license-agreement); [FAQ](https://www.zapsplat.com/faq-category/license-and-usage/)
- A paid upgrade removes attribution for life for sounds downloaded while upgraded. No standalone redistribution and no AI training on any plan — [Zapsplat Gold terms](https://zapsplat.com/?p=23995); [license](https://www.zapsplat.com/license-agreement)
- Downloads require an account login.

**Mixkit (Mixkit Free SFX License)**
- Mixkit FAQ: the sounds can be used in commercial and personal projects, and attribution is appreciated but not required — [mixkit.co/llm-info](https://mixkit.co/llm-info/); [terms](https://mixkit.co/terms/)
- A 2026 guide says Mixkit explicitly allows commercial use including video games — [cinevva guide](https://app.cinevva.com/guides/free-sound-effects-music)
- Caveat: a Swarmify post reports that some Mixkit downloads (example: a door-slam WAV) carry a notice that excludes commercial use and points to Pro Sound Effects. Check each file's notice — [Swarmify](https://swarmify.com/blog/free-sound-effects-websites/)

**SoundBible**
- Each sound is tagged "Public Domain" or "Attribution 3.0" — [soundbible listing](https://soundbible.com/royalty-free-sounds-93.html)
- Secondary report: commercial use is allowed only for CC BY or public domain sounds. Some SoundBible files are personal-use only — [Pro Tools Expert](https://www.pro-tools-expert.com/production-expert-1/free-sound-effects-2023)

**archive.org**
- USC Optical Sound Effects Library (Red, Gold and Sunset Editorial libraries) is listed as CC0 1.0 Universal — [archive.org item](https://archive.org/details/sound-effect-libraries-red-gold-sunset-editorial); [Internet Archive blog](https://blog.archive.org/2023/05/20/crash-bark-boom-the-usc-sound-effects-library/)
- Sunset Editorial has about 1,022 effects from the 1930s to the early 1980s. These are vintage, mostly film/TV, often mono — [len kawell blog](https://len-kawell-k8vm.squarespace.com/blog/2023/6/20/the-amazing-sunset-editorial-sound-effects-library-from-the-usc-archive)
- Commenters question whether recordings used in films might still carry rights, so treat the CC0 label with some caution — [Freesound blog](https://blog.freesound.org/?p=901); [Metafilter](https://metafilter.com/205310/From-Awooga-to-Whistling-Wind)
- BBC Sound Effects archive: personal, educational and research use only. NOT usable — [Carleton](https://www.carleton.edu/cams-production/resources/sound-effects/)
- "Universal Sound FX": no source found under that name.

### Inferences
Suggested mapping of the needed sounds to the best-bet source. Not individually verified; each file must be license-checked.

| Need | Best-bet source(s) |
|---|---|
| Footsteps grass/dirt/mud/gravel/wood | OGA TinyWorlds (CC0), Fantozzi (CC0), Kenney RPG Audio (CC0); Sonniss GDC foley packs for realism |
| Footsteps on plastic floor, rubber boots squelch | Freesound CC0 search ("plastic floor step", "rubber boots mud"); Sonniss; likely self-recording |
| Pressure washer start/run/spray on plastic | Freesound/Pixabay hand search; Sonniss (machinery libraries); self-record if none |
| Brush scrubbing, sponge, bucket slosh | Freesound CC0, Pixabay, Sonniss foley |
| Vacuum truck / suction hose | Freesound/Pixabay ("vacuum truck", "septic truck", "Saugwagen"); Sonniss vehicles |
| Flies buzzing loop | Freesound CC0, Pixabay, BigSoundBank |
| Plastic toilet door open/close/slam/latch/creak | Freesound (InspectorJ toilet door candidate; check license); self-recording strongly advised for authenticity |
| Flush / chemical toilet pump | BigSoundBank toilet; Freesound "camper toilet" / "chemical toilet" |
| Pee, fart, vomit, cough, gag | Freesound CC0/CC BY (large vocal-SFX catalog), Pixabay |
| Lighter flick, cigarette inhale/exhale | Freesound, Pixabay, Kenney/Sonniss foley |
| Coins, cash register | Kenney RPG Audio (coins), Freesound, Pixabay |
| Festival ambience, crowd murmur, German walla | Freesound (German field recordings such as "Volksfest", "Kirmes", "Biergarten", "Schützenfest"); Sonniss ambience libraries |
| Birds, wind, distant traffic | Freesound CC0, Pixabay, Sonniss ambiences |
| Body fall / slip thud | Kenney Impact Sounds (CC0), Sonniss |
| UI clicks | Kenney UI Audio / Interface Sounds (CC0) |

- For a commercial Steam game, the license risk ranks from lowest to highest: CC0 (Kenney, OGA CC0, Freesound CC0, FreePD) < Pixabay / Mixkit / Sonniss custom licenses (no attribution, but keep a copy of the license text per file and date) < CC BY (attribution in credits) < Zapsplat free (attribution) < anything NC (do not use).
- If the game's repository is public, check whether committing raw Sonniss/Pixabay/Zapsplat files counts as "standalone redistribution". CC0 files are safe to commit. For the others, keep the raw sources out of the public repo, or ship only processed or mixed assets.

### Gaps
- None of the license pages could be fetched directly because all hosts are blocked in this container. Several items rely on search snippets or secondary sources: the Sonniss EULA text (including the AI clause for 2025/2026), the Pixabay standalone-redistribution clause, and the SoundBible FAQ.
- No specific CC0 recording was verified for: pressure washer, porta-potty plastic door, vacuum/septic truck, chemical toilet pump, German crowd walla, rubber boot squelch. These need a manual search on Freesound or Pixabay with the host allowed, or self-recording.
- OGA node IDs 133264 and 86792 are mapped to pack titles from search snippets and need confirmation.

## Is there CC0 German brass / beer-tent music (Blasmusik, Oktoberfest-style) usable commercially?

### Takeaway
No verified CC0 Blasmusik or oompah track was found. FreePD is CC0, but no polka or oompah track was confirmed there. Musopen's own recordings are public domain but are mostly classical. The closest verified options are CC BY 4.0, which needs attribution. Practical options:
- (a) Commission or self-produce: play public-domain folk tunes yourself, and check the composer death date.
- (b) Use CC BY 4.0 tracks with credits.
- (c) Search Pixabay Music by hand for "polka" / "Oktoberfest" (Pixabay license, no attribution).

### Cited Findings
- FreePD: "This music is all licensed CC0 1.0 Universal Public Domain Dedication". Attribution free. The source is a mirror of freepd.com — [FreePD mirror README](https://a.ocv.me/pub/stuff/music/freepd/README.md)
- No FreePD polka or oompah listing was found by search — [same](https://a.ocv.me/pub/stuff/music/freepd/README.md)
- Silverman Sound "Slowpolkia" (accordion, tuba, snare): CC BY 4.0, Shane Ivers — [silvermansound.com](https://www.silvermansound.com/free-music/slowpolkia)
- BudgetPixel "Beer Hall Oompah Polka" and "Comedy Oompah Polka": CC BY 4.0. The listing says they are AI-generated; check provenance and Steam's AI-content disclosure rules — [budgetpixel beer hall](https://budgetpixel.com/background-music/beer-hall-oompah-polka-68254c28); [comedy oompah](https://budgetpixel.com/background-music/comedy-oompah-polka-fa835aa3)
- ende.app lists "Bavarian Brass Music 1/2" as CC BY 4.0, but the composer is unnamed, so provenance is unclear — [ende.app](https://ende.app/en/song/12318-bavarian-brass-music-1)
- Musopen FAQ: in the US, public domain works are free to use without permission. Foreign compositions or recordings may not be public domain. User uploads cannot be guaranteed public domain — [musopen.org/faq](https://musopen.org:443/faq/)
- Wikimedia Commons pages for Musopen's own recordings say they were released into the public domain "worldwide", with commercial use permitted — [Wikipedia/Commons file](https://www.wikipedia.org/wiki/File:Alexander_Glazunov_-_chant_du_menestrel,_op._71.ogg)
- incompetech (Kevin MacLeod, CC BY 4.0): search found no MacLeod polka or Oktoberfest track. incompetech.com could not be fetched — [search outcome; no URL]
- Paid alternatives exist (Motion Array "Oktoberfest Bavarian Polka", TunePocket "German Oompah Fest", AudioJungle "Oktoberfest") — [Motion Array](https://motionarray.com/royalty-free-music/oktoberfest-bavarian-polka-1847893/); [TunePocket](https://www.tunepocket.com/royalty-free-music/german-oompah-fest/)

### Inferences
- Traditional pieces whose composers died more than 70 years ago are public domain as compositions, but any existing recording has its own performer and phonogram rights. A self-made or commissioned recording, or a MIDI/sample-library rendition, is the only way to get "CC0-equivalent" Blasmusik. Examples: many 19th-century polkas and marches. Note that "Rosamunde"/"Škoda lásky" (Vejvoda, died 1988) is still protected.
- For a festival, music from a tent heard in the distance can be low-fi and muffled. That makes a small, self-produced loop (tuba, trumpet, clarinet, snare) cheap and realistic.

### Gaps
- FreePD and incompetech catalogs could not be browsed (hosts blocked). The existence of a polka/oompah track on either is unconfirmed.
- Pixabay Music was not searched for polka/Oktoberfest titles.
- Free Music Archive CC0 polka was not researched (no results surfaced).

## Can the Freesound API be used with an API key (token auth) to download high-quality previews legally?

### Takeaway
Technically yes. Token (API key) auth is enough to search and fetch previews:
- HQ MP3 at about 128 kbps and HQ OGG at about 192 kbps.
- Original WAV/FLAC downloads need OAuth2.

Legally there are two layers:
- The sound's own license. CC0 or CC BY is fine for commercial use; CC BY-NC is not.
- The API terms. The free API is for non-commercial purposes only, and commercial use needs a negotiated license with UPF/MTG.

Using the API as a dev-time fetch tool for a commercial game is a grey area. The safe paths are:
- Download CC0 or CC BY files manually through a logged-in browser account; website downloads are not governed by the API ToS.
- Email mtg@upf.edu for clarification or a license.

### Cited Findings
- Token-based auth only requires requesting an API credential. Retrieving previews does not require OAuth2 — [Freesound API authentication docs](https://freesound.org/docs/api/authentication.html)
- Downloading originals requires OAuth2. A token-auth download returns 401; maintainers confirm OAuth2 is needed — [Freesound docs](https://freesound.org/docs/api/authentication.html); [freesound-api group: 401 with token](https://groups.google.com/g/freesound-api/c/LoT07PZRYrM); [direct download without OAuth](https://groups.google.com/g/freesound-api/c/8qQyjHQ8H4g)
- Freesound generates .ogg and .mp3 previews in several qualities. Sound Instance and list endpoints return the preview URLs — [APIv2 overview](https://www.freesound.org/docs/api/overview.html); [resources](https://freesound.org/docs/api/resources_apiv2.html)
- Preview bitrates: preview-hq-mp3 about 128 kbps, preview-hq-ogg about 192 kbps; LQ is about 64 kbps MP3 and 80 kbps OGG. These figures come from third-party client code, not the official docs — [freesound-rs](https://docs.rs/crate/freesound-rs/latest/source/src/models/sound.rs); [Haskell binding](https://hackage.haskell.org/package/freesound-0.2.0/docs/freesound.txt)
- The freesound-python client defaults to preview-hq-ogg and fetches previews with the API key alone — [mtg/freesound-python](https://github.com/mtg/freesound-python)
- API ToS: the Freesound API is free "only for non-commercial purposes". Commercial use must be licensed and negotiated with UPF (mtg at upf.edu). The license is non-exclusive, non-transferable, temporary and revocable — [API terms of use](https://freesound.org/docs/api/terms_of_use.html); [developers help](https://freesound.org/help/developers)
- A Freesound API maintainer told a developer that a mobile app would count as "commercial use" and require a commercial license. That case was runtime integration in an app — [freesound-api group](https://groups.google.com/g/freesound-api/c/R_shemawHsE)
- Sound licenses are separate from the API terms: each sound is CC0, CC BY or CC BY-NC — [API terms](https://freesound.org/docs/api/terms_of_use.html)
- API key application: freesound.org/apiv2/apply — [developers help](https://freesound.org/help/developers)

### Inferences
- A CC0 sound stays CC0 whatever channel it came from. The API ToS governs use of the service, not the copyright of the audio. A one-off dev-time script that downloads CC0 previews for a commercial game is probably outside the spirit of "commercial application" (the game does not call the API). The ToS wording, however, is "non-commercial purposes", which can be read broadly. To be safe, email MTG or download by hand.
- Previews are lossy (128 kbps MP3 / 192 kbps OGG). That is acceptable for many game SFX that get compressed to Vorbis anyway. For hero sounds (pressure washer, door slam), get the original WAV through a logged-in browser download or OAuth2.
- Keep a manifest (sound ID, URL, author, license, download date) for every Freesound file. CC BY sounds need author and license credits in the game's credits.
- freesound.org has to be allowlisted in this container's network settings before any script can reach it.

### Gaps
- An unanswered forum post asks whether previews really need no OAuth. No authoritative reply was found — [freesound forum](https://freesound.org/forum/freesound-project/3190)
- No published price or standard commercial API license was found. That needs direct contact with UPF/MTG.
- Whether Freesound's ToS forbids scraping preview URLs outside the API was not verified.
