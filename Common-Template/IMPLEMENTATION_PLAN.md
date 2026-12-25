# Implementation Plan — RhymesAndRhythms

## 1. Goal & Audience
**App Name**: `RhymesAndRhythms` (`com.rhymesandrhythms.rhymes_and_rhythms`)
**Statement**: A playful, calm, offline-first nursery rhyme and music exploration app for toddlers (ages 2–5) featuring bilingual Tamil and English rhymes, interactive animated characters, instrument play, karaoke lyric highlighting, and gentle rhythm games.
**Outcome**: Toddlers can independently explore songs, tap characters to make music alongside melodies without interruptions, and play forgiving rhythm games — while parents control language, audio mix, reduced motion, session reminders, and local progress behind a simple adult gate.

## 2. Measurable Acceptance Criteria by Milestone

| Milestone | Scope | Measurable Acceptance Criteria |
|---|---|---|
| **M1 — Foundation & Home** (Tasks 1–5) | Audit, plan, scaffold in `Source-Code/`, data models with asset/timing validation, Material 3 toddler Home screen | `flutter create` succeeds; models pass validation tests; Home displays large (≥ 64 dp) illustrated buttons for Sing Along, Play Instruments, Rhythm Games, plus separate Parent Settings entry; `flutter analyze` has 0 errors. |
| **M2 — Bilingual Library & Playback** (Tasks 6–10) | 3 English + 3 Tamil rhymes with original melody WAVs, bundled cover illustrations, attribution JSON, Tamil font, language selector, library filters, sing-along UI, offline audio lifecycle | All 6 rhymes have non-empty verified audio, cover art, lyrics, and independent timing metadata; switching EN/TA persists across restart and renders Tamil Unicode with bundled `NotoSansTamil`; play/pause/seek/replay work offline; missing asset shows friendly fallback without crash. |
| **M3 — Karaoke & Instruments** (Tasks 11–15) | Line- & word-level timestamps per rhyme, synced karaoke highlight (colour + marker), animated character-instruments, multi-channel sound mixer, free-play instrument playground | Karaoke index updates accurately after seek/pause/resume (unit tested with synthetic timings); rapid taps cap polyphony at 4 voices with no clipping and never restart rhyme playback; independent Music & Instrument sliders; playground works muted with reduced motion enabled. |
| **M4 — Rhythm Games & Progress** (Tasks 16–20) | Repeat-the-Rhythm game, Beat-Following game, graded difficulty + untimed Practice mode, local progress tracker, favourites, optional gentle session reminder | Unlimited pattern replay before child responds; no penalties/streaks/pressure; beat window ≥ ±350 ms; difficulty scales pattern length (2→5) or BPM (60→95); parent-facing progress summary tracks explored songs, attempted patterns, and completed activities locally. |
| **M5 — Privacy, Accessibility & Testing** (Tasks 21–25) | Parent gate (simple adult math prompt), zero dangerous permissions, asset optimization, comprehensive unit + widget tests, `flutter analyze` & `flutter test` audit | `AndroidManifest.xml` requests no camera/mic/location/contacts/internet permissions for core experience; parent gate protects settings/reset/links; all unit & widget tests pass; `flutter analyze` reports 0 errors. |
| **M6 — Device Verification & Release** (Tasks 26–30) | Physical device checklist, asset license audit, `README.md`, `CHANGELOG.md`, release APK copied to `apk/RhymesAndRhythms.apk`, staged-file review & proposed commits | Release APK builds cleanly and exists at `apk/RhymesAndRhythms.apk` (not committed by default unless requested); docs accurately list real test results, demonstration/synthesis labels, and remaining user actions. |

## 3. Screens & Navigation
- **Home Screen** (`home_screen.dart`): Warm pastel Material 3 hub with giant friendly cards for **Sing Along**, **Play Instruments**, and **Rhythm Games**, language toggle pill (EN / தமிழ்), and a discreet top-right **Parents** button (with adult gate).
- **Rhyme Library Screen** (`rhyme_library_screen.dart`): Illustrated rhyme cards, language filter chips (All / English / தமிழ் / Favourites), song title, duration, favourite toggle, graceful badge for missing audio.
- **Sing-Along Screen** (`sing_along_screen.dart`): Illustrated stage with 4 tap-responsive animated instrument characters layered over the song, karaoke lyric ribbon (colour + active marker icon), large Play/Pause, Seek slider, Replay, and obvious Exit button. No autoplay on launch.
- **Instrument Playground Screen** (`instrument_playground_screen.dart`): Free-play 2×2 stage for Drum, Bell, Xylophone, and Shaker with optional bilingual labels, independent volume & mute controls, reduced-motion mode, and gentle tap ripples.
- **Rhythm Games Screen** (`rhythm_games_screen.dart`): Hub + two games:
  1. **Repeat the Rhythm**: Listen & watch visual beat cues (unlimited Replay), tap the matching characters in sequence.
  2. **Follow the Beat**: Slow adjustable tempo (60–95 BPM), pulsing visual cue ring, forgiving timing window, zero penalties for missed taps, Practice mode (untimed).
- **Parent Settings Screen** (`parent_settings_screen.dart`): Adult-gated controls for Language, Music & Instrument volume defaults, Mute, Reduced Motion, Bilingual Labels, Gentle Session Reminder (off / 10 / 15 / 20 min), Progress Summary, Reset Progress, and Attribution / Privacy Policy viewer.

## 4. Data Models & Offline-First Persistence
- `Rhyme`, `RhymeLanguageVariant`, `LyricSegment`, `WordTiming`, `AudioTrackMetadata`, `RhymeCharacter`, `InstrumentItem`, `RhythmPattern`, `RhythmStep`, `AppProgress`, `ParentPreferences`, `AttributionRecord`.
- Validation helper (`AssetAndTimingValidator`) verifies non-empty IDs, valid asset paths, strictly monotonic timestamps inside track duration, and independent language timing arrays.
- Persistence: `shared_preferences` (pure local key-value JSON) — no backend, no accounts, no analytics, no ads.

## 5. Visual Design & Accessibility
- Material 3 light & dark themes with warm, low-glare toddler palette (soft cream `#FFF8EE`, gentle teal `#2E8B8A`, warm coral `#E87A5D`, sunshine amber `#F2B84B`, lavender `#7B6FA8`), high contrast text (WCAG AA+).
- Bundled offline **Noto Sans Tamil** (SIL OFL 1.1) for clean Tamil Unicode glyph shaping across Android devices and web.
- Touch targets ≥ 56–72 dp on all child-facing buttons.
- Calm eased animations only (no flashing, no strobing, full reduced-motion override).
- Works completely muted with clear visual cues.

## 6. Folder Structure (`Source-Code/lib/`)
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/        # App constants, timing defaults, limits
│   ├── l10n/             # Reviewed EN/TA UI strings & helper
│   ├── theme/            # Material 3 light & dark themes
│   └── utils/            # Validators, formatters
├── data/
│   ├── models/           # Immutable data models (rhyme, lyric, instrument, rhythm, progress, settings)
│   ├── repositories/     # RhymeCatalogRepository, SettingsRepository, ProgressRepository
│   └── seed/             # Default bilingual rhyme catalogue & rhythm patterns
├── services/
│   ├── audio/            # AudioEngine abstraction, AudioPlayersEngine, Silent/TestAudioEngine, SoundMixerService
│   └── session/          # Gentle optional session-length reminder controller
├── screens/
│   ├── home/
│   ├── library/
│   ├── sing_along/
│   ├── instruments/
│   ├── rhythm_games/
│   └── parent/
└── widgets/
    ├── common/           # BigToddlerButton, ParentGateDialog, SessionBanner, SafeExitButton
    ├── characters/       # AnimatedInstrumentCharacter + CustomPainter artwork
    └── karaoke/          # KaraokeLyricsView with colour + marker indicator
```

## 7. Risks & Items Needing User Follow-Up
- **Audio vocals**: This build ships original synthesized gentle instrumental melodies (`tool/generate_assets.mjs`) so all audio is 100% original and properly licensed with exact millisecond karaoke timings. Real sung vocals (especially native Tamil voice recordings) are recommended for a production release.
- **Tamil review**: Tamil translations and original rhyme text (`Chinna Paravai Paadudhu`) should be reviewed by a native Tamil speaker before publishing.
- **Physical Android device**: No device is connected via `adb` during this build; a physical-device test checklist is included for post-build verification.
- **GitHub submission**: `origin` currently points to `SOCS-Elite-WR-2027/Common-Template.git`. Confirm your student repository URL and branch before pushing.
- **Release signing**: Release APK uses Flutter debug signing config per template note; configure a production keystore for store distribution.
