# Rhymes & Rhythms (v2.0.0)

A colourful, interactive, offline-first bilingual (**Tamil & English**) nursery rhyme, animal/bird sound, musical instrument, karaoke, and rhythm-game app for toddlers aged **2–5 years**, built with **Flutter 3.50.4**, **Dart 3.14.4**, and Material 3.

> **Template layout preserved**: Built in `Common-Template/Source-Code/` with `PROMPT.md`, `opencode.json`, `setup/`, `assets/`, and `apk/` kept intact.

---

## Complete Feature Set

1. **Animated Splash Screen & Unique Branding** — Rainbow arch, floating stars, butterflies, flowers, musical notes, custom vector logo (`RhymesLogoWidget`), cheerful title, and smooth transition to Home.
2. **Attractive Interactive Home Page** — App name & logo at top, prominent **Start** button, rainbow/cloud/tree/flower banner, interactive horizontal carousel of all **10 animated friends** (Elephant, Lion, Rabbit, Monkey, Duck, Parrot, Peacock, Sparrow, Penguin, Butterfly) that bounce and play sound when tapped, star pill, Settings, and gated Parent Dashboard.
3. **Start → Language Selection Screen** — Two giant colourful cards: **TAMIL – தமிழில் பாடல்கள் (10)** and **ENGLISH – English Rhymes (10)**.
4. **10 Tamil Nursery Rhymes** (with thumbnails, animated mascots, lyrics, karaoke highlighting, actual playable WAV audio):
   1. நிலா நிலா ஓடி வா
   2. ஆனை ஆனை அழகர் யானை
   3. கை வீசம்மா கை வீசு
   4. மழையே மழையே வா வா
   5. காக்கா காக்கா
   6. அம்மா இங்கே வா வா
   7. சாய்ந்தாடம்மா சாய்ந்தாடு
   8. தோசையம்மா தோசை
   9. பட்டம் பட்டம்
   10. பூனைக்கு மீசை
5. **10 English Nursery Rhymes** (with thumbnails, animated mascots, lyrics, karaoke highlighting, actual playable WAV audio):
   1. Twinkle Twinkle Little Star
   2. Baa Baa Black Sheep
   3. Humpty Dumpty
   4. Jack and Jill
   5. Mary Had a Little Lamb
   6. Row Row Row Your Boat
   7. Hickory Dickory Dock
   8. Old MacDonald Had a Farm
   9. Rain Rain Go Away
   10. Wheels on the Bus
6. **Interactive Music Player & Synchronised Karaoke** — Play, Pause, Stop, Replay, Next, Previous, Seek, independent Music & Effects Volume, Background Music ON/OFF, dancing mascot synced to playback, word-by-word & line-by-line karaoke highlighting (colour + music-note marker), tap-along instruments, and star reward on completion.
7. **Interactive Animals (10) & Birds (6)** — Dedicated tabbed screen with custom `CustomPainter` art, unique synthesized sounds, bounce/flap animations, bilingual names, and repeated tapping.
   - **Animals**: Elephant, Lion, Rabbit, Monkey, Cow, Cat, Dog, Duck, Penguin, Butterfly
   - **Birds**: Parrot, Peacock, Sparrow, Crow, Owl, Pigeon
8. **Musical Instruments (7), Playground & Character Band**
   - All 7 instruments: **Piano, Drums, Guitar, Flute, Xylophone, Bells, Tambourine**
   - Free-play **Virtual Musical Playground** (4-voice polyphony with anti-clipping headroom)
   - **Character Band** pairing: Elephant → Piano, Rabbit → Drums, Monkey → Guitar, Parrot → Flute, Duck → Xylophone, Owl → Bells, Peacock → Tambourine
9. **5 Fully Playable Games + Listening Lab**
   1. Instrument Sound Matching (Easy / Medium / Fun+)
   2. Animal & Bird Sound Identification (multi-round)
   3. Rhythm Tap Game (drums, bells, claps, progressive 2 → 3 → 4 patterns)
   4. Musical Instrument Quiz (multiple-choice with scores & levels)
   5. Sound Memory Matching (flip-listen card pairs)
   - **Listening Lab**: Same-or-Different sound recognition & gentle ear training
10. **Star Rewards & Achievement Badges** — Stars for completing rhymes, 7 collectible badges, encouraging messages, non-stressful progress tracking.
11. **Favourites & Recently Played** — Dedicated filters on the Rhyme Library + Home quick tile + Parent Dashboard summary.
12. **Working Settings Page** — **Notifications ON/OFF** (gentle in-app rhyme-time reminder intervals), **Sound ON/OFF**, **Mute Mode**, **Silent Mode**, **Background Music ON/OFF**, **Volume sliders**, **Language**, **Bilingual Labels**, **Reduced Motion**, and **Dark Theme**. All immediately affect the app and persist locally.
13. **Adult-Gated Parent Dashboard** — Math verification gate protecting completed rhymes, recently played, favourites, game-by-game completion counts, learning/listening progress, settings shortcut, privacy summary, asset attributions, and Reset Local Progress.
14. **Child Safety, Privacy & Responsive Design** — Offline-first, zero ads/purchases/accounts/external links, **zero** `<uses-permission>` entries in `AndroidManifest.xml`, responsive phone & tablet grids.

---

## Asset Generation & Honest Disclosures

All audio and thumbnail assets are generated locally with zero copyrighted recordings via `Source-Code/tool/generate_assets.mjs`:
- **20 rhyme WAVs** (16 kHz mono 16-bit PCM, original gentle instrumental melodies synthesized from each song's melody score with exact millisecond karaoke timings in `assets/data/rhyme_timings.json`).
- **14 instrument/cue WAVs** + **10 animal WAVs** + **6 bird WAVs** (peak-capped ≤ 0.72 for toddler-safe playback).
- **20 pastel cover PNGs** + **Noto Sans Tamil** font (SIL OFL 1.1).
- Total bundled assets size: **13.29 MB**.

> **Recommendations before public Play Store launch**: Replace synthesized instrumental rhyme tracks with licensed human sung vocals (especially native Tamil voice recordings) and have a native Tamil speaker review all Tamil lyrics & UI labels.

---

## Build & Verification Results (Actual Run Output)

- `flutter analyze`: **No issues found!** (`2.4s`)
- `flutter test`: **16/16 All tests passed!** (`00:03 +16: All tests passed!`)
  - Unit tests (`test/rhythm_and_karaoke_test.dart`): verified all 20 rhymes load with zero validation errors, all 7 instruments + 10 animals + 6 birds WAVs exist, missing-asset fallback, karaoke seek/pause/resume word & line lookup, rhythm scoring & progression, and full `SharedPreferences` persistence.
  - Widget tests (`test/widget_test.dart`): Splash → Home → Start → Language Selection, strict EN/TA filtering, Sing-Along player (no autoplay, karaoke marker, Stop, completion star, release), Characters (Animals 10 + Birds 6 + sound trigger), Instruments (7 + Character Band), Games Hub (all 5 games + Listening Lab), Settings (Mute & Notifications immediately update state), Parent Gate.
- `flutter build apk --release`: **Succeeded** (`189.7s`, icon fonts tree-shaken by 99.4–99.7%).
- Physical Android device testing: **Untested** (no Android device connected via `adb devices`). See [DEVICE_TEST_CHECKLIST.md](DEVICE_TEST_CHECKLIST.md).
- Android release signing: Uses Flutter debug signing config.
