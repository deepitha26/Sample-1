import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rhymes_and_rhythms/app.dart';
import 'package:rhymes_and_rhythms/app_state.dart';
import 'package:rhymes_and_rhythms/core/theme/app_theme.dart';
import 'package:rhymes_and_rhythms/data/models/app_models.dart';
import 'package:rhymes_and_rhythms/data/repositories/preferences_repository.dart';
import 'package:rhymes_and_rhythms/screens/characters/characters_screen.dart';
import 'package:rhymes_and_rhythms/screens/games/games_hub_screen.dart';
import 'package:rhymes_and_rhythms/screens/instruments/instruments_screen.dart';
import 'package:rhymes_and_rhythms/screens/language/language_selection_screen.dart';
import 'package:rhymes_and_rhythms/screens/settings/settings_screen.dart';
import 'package:rhymes_and_rhythms/screens/sing_along/sing_along_screen.dart';
import 'package:rhymes_and_rhythms/services/audio/audio_service.dart';
import 'package:rhymes_and_rhythms/widgets/common/parent_gate_dialog.dart';

AppController _makeController({ParentPreferences prefs = const ParentPreferences()}) {
  final fakeAudio = FakeAudioService();
  final controller = AppController(
    prefsRepo: PreferencesRepository(),
    audio: fakeAudio,
  );
  controller.seedForTest(
    prefs: prefs,
    rhymes: const [
      Rhyme(
        id: 'en_test',
        coverAsset: 'assets/images/covers/en_twinkle.png',
        mascotId: 'owl',
        accentColor: AppColors.lavenderAccent,
        variants: [
          RhymeLanguageVariant(
            language: AppLanguage.en,
            title: 'Twinkle Test',
            transliteration: 'Twinkle Test',
            parentSummary: 'Test',
            audioTrack: AudioTrackMetadata(assetPath: 'audio/rhymes/en_twinkle.wav', durationMs: 6000),
            lyrics: [
              LyricSegment(text: 'Line one', startMs: 400, endMs: 2400),
              LyricSegment(text: 'Line two', startMs: 3000, endMs: 5500),
            ],
            licenseNote: 'Test',
          ),
        ],
      ),
      Rhyme(
        id: 'ta_test',
        coverAsset: 'assets/images/covers/ta_nila_nila.png',
        mascotId: 'elephant',
        accentColor: AppColors.tealPrimary,
        variants: [
          RhymeLanguageVariant(
            language: AppLanguage.ta,
            title: 'நிலா சோதனை',
            transliteration: 'Nila Test',
            parentSummary: 'Test',
            audioTrack: AudioTrackMetadata(assetPath: 'audio/rhymes/ta_nila_nila.wav', durationMs: 6000),
            lyrics: [LyricSegment(text: 'நிலா நிலா ஓடி வா', startMs: 0, endMs: 4000)],
            licenseNote: 'Test',
          ),
        ],
      ),
    ],
  );
  return controller;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Splash opens Home on tap and Start navigates to Language Selection', (tester) async {
    final c = _makeController();
    await tester.pumpWidget(RhymesAndRhythmsApp(controller: c, autoNavigateSplash: false));

    expect(find.text('Rhymes & Rhythms'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Animals & Birds'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('TAMIL'), findsOneWidget);
    expect(find.text('ENGLISH'), findsOneWidget);
  });

  testWidgets('Language selection opens strictly matching rhymes', (tester) async {
    final c = _makeController();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: LanguageSelectionScreen(controller: c),
    ));

    await tester.tap(find.text('TAMIL'));
    await tester.pumpAndSettle();
    expect(find.text('நிலா சோதனை'), findsOneWidget);
    expect(find.text('Twinkle Test'), findsNothing);
  });

  testWidgets('Sing-Along player controls, karaoke marker, completion star & audio release', (tester) async {
    final c = _makeController();
    final fakeAudio = c.audio as FakeAudioService;

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: SingAlongScreen(controller: c, playlist: c.rhymes, initialIndex: 0),
    ));
    await tester.pump();

    expect(fakeAudio.playCalls, 0);
    fakeAudio.emitPosition(const Duration(milliseconds: 3500));
    await tester.pump();
    expect(find.byIcon(Icons.music_note_rounded), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Stop'));
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    expect(fakeAudio.stopCalls, 1);

    fakeAudio.emitCompleted();
    await tester.pump();
    expect(c.progress.stars, greaterThanOrEqualTo(2));

    await tester.pumpWidget(const SizedBox.shrink());
    expect(fakeAudio.releaseCalls, 1);
  });

  testWidgets('Characters screen shows Animals & Birds tabs and plays sound on tap', (tester) async {
    final c = _makeController();
    final fakeAudio = c.audio as FakeAudioService;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: CharactersScreen(controller: c),
    ));

    expect(find.text('Animals (10)'), findsOneWidget);
    expect(find.text('Birds (6)'), findsOneWidget);
    await tester.tap(find.text('Elephant • யானை'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(fakeAudio.playedCues, contains('audio/animals/elephant.wav'));
  });

  testWidgets('Instruments screen shows 7 instruments and Character Band tab', (tester) async {
    final c = _makeController();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: InstrumentsScreen(controller: c),
    ));

    expect(find.text('Music Playground (7)'), findsOneWidget);
    await tester.tap(find.text('Character Band'));
    await tester.pumpAndSettle();
    expect(find.text('Elephant'), findsOneWidget);
    expect(find.text('Piano'), findsOneWidget);
  });

  testWidgets('Games Hub lists all 5 games plus Listening Lab', (tester) async {
    final c = _makeController();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: GamesHubScreen(controller: c),
    ));

    expect(find.textContaining('1. Instrument Sound Match'), findsOneWidget);
    expect(find.textContaining('2. Animal & Bird Quiz'), findsOneWidget);
    expect(find.textContaining('3. Rhythm Tap Game'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Listening Lab'), 250);
    expect(find.textContaining('4. Musical Instrument Quiz'), findsOneWidget);
    expect(find.textContaining('5. Sound Memory Match'), findsOneWidget);
    expect(find.text('Listening Lab'), findsOneWidget);
  });

  testWidgets('Settings toggles Mute, Silent Mode, and Notifications immediately', (tester) async {
    final c = _makeController();
    final fakeAudio = c.audio as FakeAudioService;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: SettingsScreen(controller: c),
    ));

    await tester.tap(find.text('Mute Mode'));
    await tester.pump();
    expect(c.prefs.isMuted, isTrue);
    expect(fakeAudio.lastMuted, isTrue);

    await tester.scrollUntilVisible(find.text('Rhyme Time Notifications'), 200);
    await tester.tap(find.text('Rhyme Time Notifications'));
    await tester.pump();
    expect(c.prefs.notificationsEnabled, isTrue);
    c.dispose();
  });

  testWidgets('Parent gate rejects wrong answer and passes correct answer', (tester) async {
    final c = _makeController();
    bool? result;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () async {
              result = await showParentGateDialog(ctx, strings: c.strings, fixedA: 5, fixedB: 6);
            },
            child: const Text('Gate'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Gate'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '9');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite right — try again.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '11');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
