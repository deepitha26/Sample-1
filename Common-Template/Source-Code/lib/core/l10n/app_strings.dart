import '../../data/models/app_models.dart';

class AppStrings {
  final AppLanguage language;
  const AppStrings(this.language);

  bool get isTamil => language == AppLanguage.ta;

  String get appTitle => isTamil ? 'பாடலும் தாளமும்' : 'Rhymes & Rhythms';
  String get appSubtitle => isTamil
      ? 'பாடுங்கள், தட்டுங்கள், மகிழுங்கள்!'
      : 'Sing, tap, and play gentle music!';

  // Splash & Home
  String get startButton => isTamil ? 'தொடங்கு' : 'Start';
  String get chooseLanguage => isTamil ? 'மொழியைத் தேர்ந்தெடுக்கவும்' : 'Choose Your Language';
  String get tamilCardTitle => 'TAMIL';
  String get tamilCardSubtitle => 'தமிழில் பாடல்கள் (10)';
  String get englishCardTitle => 'ENGLISH';
  String get englishCardSubtitle => 'English Rhymes (10)';
  String get tapFriendsHint => isTamil ? 'நண்பர்களைத் தட்டி ஒலி கேளுங்கள்!' : 'Tap any friend to say hello!';

  // Home Feature Tiles
  String get singAlong => isTamil ? 'பாடல்கள்' : 'Rhymes';
  String get animalsAndBirds => isTamil ? 'விலங்கும் பறவையும்' : 'Animals & Birds';
  String get animalsTitle => isTamil ? 'விலங்குகள்' : 'Animals';
  String get birdsTitle => isTamil ? 'பறவைகள்' : 'Birds';
  String get instrumentsTitle => isTamil ? 'இசைக்கருவிகள்' : 'Instruments';
  String get playgroundTitle => isTamil ? 'இசை மைதானம்' : 'Music Playground';
  String get bandTitle => isTamil ? 'நண்பர் இசைக்குழு' : 'Character Band';
  String get gamesTitle => isTamil ? 'விளையாட்டுகள் (5)' : '5 Music Games';
  String get listeningTitle => isTamil ? 'கேட்டல் பயிற்சி' : 'Listening Lab';
  String get rewardsTitle => isTamil ? 'நட்சத்திரப் பரிசு' : 'Stars & Badges';
  String get favoritesTitle => isTamil ? 'பிடித்தவை' : 'Favourites';
  String get recentTitle => isTamil ? 'சமீபத்தியவை' : 'Recently Played';
  String get settingsTitle => isTamil ? 'அமைப்புகள்' : 'Settings';
  String get parents => isTamil ? 'பெற்றோர்' : 'Parents';

  // Common
  String get back => isTamil ? 'திரும்பு' : 'Back';
  String get exit => isTamil ? 'வெளியே' : 'Exit';
  String get play => isTamil ? 'இசை' : 'Play';
  String get pause => isTamil ? 'நிறுத்து' : 'Pause';
  String get stop => isTamil ? 'நிறுத்தம்' : 'Stop';
  String get replay => isTamil ? 'மீண்டும்' : 'Replay';
  String get next => isTamil ? 'அடுத்து' : 'Next';
  String get previous => isTamil ? 'முந்தைய' : 'Prev';
  String get skip => isTamil ? 'தவிர்த்து' : 'Skip';
  String get restart => isTamil ? 'தொடக்கம்' : 'Restart';
  String get cancel => isTamil ? 'ரத்து' : 'Cancel';
  String get confirm => isTamil ? 'சரி' : 'Confirm';
  String get listenSound => isTamil ? 'ஒலி கேள்' : 'Listen';
  String get roundLabel => isTamil ? 'சுற்று' : 'Round';
  String get starEarned => isTamil ? 'நட்சத்திரம் கிடைத்தது!' : 'You earned a star!';
  String get greatJob => isTamil ? 'அருமை! சூப்பர்!' : 'Yay! Wonderful listening!';
  String get tryAgainGentle => isTamil ? 'மீண்டும் முயற்சி செய்யலாம்!' : 'Nice try! Let’s listen again!';
  String get instrumentalNote => isTamil
      ? 'இனிமையான இசை — குழந்தையோடு சேர்ந்து பாடுங்கள்!'
      : 'Gentle original melodies — sing along together!';

  // Library & Player
  String get libraryTitle => isTamil ? 'பாடல் நூலகம்' : 'Rhyme Library';
  String get tamilLibraryTitle => 'தமிழ் பாடல்கள் (10)';
  String get englishLibraryTitle => 'English Rhymes (10)';
  String get filterAll => isTamil ? 'அனைத்தும்' : 'All';
  String get filterFavorites => isTamil ? 'பிடித்தவை' : 'Favourites';
  String get filterRecent => isTamil ? 'சமீபத்தியவை' : 'Recent';
  String get noFavoritesYet => isTamil ? 'பிடித்த பாடலைச் சேர்க்க ♥ அழுத்தவும்.' : 'Tap ♥ on a rhyme to save it here!';
  String get noRecentYet => isTamil ? 'பாடல் கேட்டால் இங்கே தோன்றும்!' : 'Play a rhyme to see it here!';
  String get missingAudioBody => isTamil
      ? 'ஒலி கோப்பு கிடைக்கவில்லை. வரிகளைச் சேர்ந்து படிக்கலாம்.'
      : 'Audio file is unavailable right now. You can still read the lyrics together!';
  String get bgMusicLabel => isTamil ? 'பின்னணி இசை' : 'Background Music';
  String get musicVolume => isTamil ? 'பாடல் ஒலி' : 'Music Volume';
  String get instrumentVolume => isTamil ? 'கருவி & ஒலி அளவு' : 'Effects & Instruments';
  String get soundEnabledLabel => isTamil ? 'ஒலி (ON / OFF)' : 'Sound ON / OFF';
  String get muteLabel => isTamil ? 'மியூட் முறை' : 'Mute Mode';
  String get silentModeLabel => isTamil ? 'அமைதி முறை (ஒலி இல்லை)' : 'Silent Mode';
  String get notificationsLabel => isTamil ? 'நினைவூட்டல் அறிவிப்புகள்' : 'Rhyme Time Notifications';
  String get notificationsDesc => isTamil
      ? 'மென்மையான பாடல் நேர நினைவூட்டல்கள் மட்டுமே. அதிக அறிவிப்புகள் இல்லை.'
      : 'Optional gentle rhyme-time reminders only. Zero excessive alerts.';
  String get reducedMotion => isTamil ? 'குறைந்த அசைவு' : 'Reduced Motion';
  String get bilingualLabels => isTamil ? 'இருமொழிப் பெயர்கள்' : 'Bilingual Labels';
  String get darkThemeLabel => isTamil ? 'இரவுத் திரை' : 'Dark Theme';
  String get reminderOff => isTamil ? 'அணைப்பு' : 'Off';
  String minutesLabel(int m) => isTamil ? '$m நிமிடம்' : '$m min';
  String get sessionBannerTitle => isTamil
      ? 'சிறிய ஓய்வு எடுத்துக்கொள்ளலாமா?'
      : 'Gentle rhyme break — time for a stretch!';
  String get sessionBannerDismiss => isTamil ? 'சரி' : 'Okay';

  // Games
  String get game1Title => isTamil ? '1. இசைக்கருவி பொருத்து' : '1. Instrument Sound Match';
  String get game1Desc => isTamil ? 'ஒலியைக் கேட்டு சரியான கருவியைத் தட்டவும்' : 'Hear a sound and pick the right instrument';
  String get game2Title => isTamil ? '2. விலங்கு & பறவை ஒலி' : '2. Animal & Bird Quiz';
  String get game2Desc => isTamil ? 'குரலைக் கேட்டு நண்பரைக் கண்டுபிடியுங்கள்' : 'Guess which friend made the sound';
  String get game3Title => isTamil ? '3. தாளத் தட்டு விளையாட்டு' : '3. Rhythm Tap Game';
  String get game3Desc => isTamil ? 'மேளம், மணி, கைதட்டு வரிசையைப் பின்பற்றுங்கள்' : 'Repeat drum, bell, and clap patterns';
  String get game4Title => isTamil ? '4. இசை வினாடி வினா' : '4. Musical Instrument Quiz';
  String get game4Desc => isTamil ? 'பல தேர்வுகளுடன் இசையை அறிக' : 'Fun multiple-choice instrument challenge';
  String get game5Title => isTamil ? '5. ஒலி நினைவாற்றல்' : '5. Sound Memory Match';
  String get game5Desc => isTamil ? 'ஒரே ஒலி கொண்ட அட்டைகளை இணையுங்கள்' : 'Flip cards to pair matching instrument sounds';
  String get levelGentle => isTamil ? 'எளிமை' : 'Easy';
  String get levelSteady => isTamil ? 'நடுத்தரம்' : 'Medium';
  String get levelPlayful => isTamil ? 'சவால்' : 'Fun+';
  String get watchPattern => isTamil ? 'கவனித்து கேளுங்கள்...' : 'Watch & listen...';
  String get yourTurn => isTamil ? 'உங்கள் முறை! தட்டுங்கள்!' : 'Your turn! Tap along!';
  String get replayPattern => isTamil ? 'மீண்டும் காட்டு' : 'Replay Pattern';

  // Parent & Rewards
  String get parentGateTitle => isTamil ? 'பெற்றோர் சரிபார்ப்பு' : 'For Grown-Ups';
  String get parentGatePrompt => isTamil
      ? 'தொடர இந்தக் கணக்கைத் தீர்க்கவும்:'
      : 'Please solve this simple question:';
  String get parentGateError => isTamil ? 'மீண்டும் முயற்சிக்கவும்.' : 'Not quite right — try again.';
  String get parentDashboardTitle => isTamil ? 'பெற்றோர் கட்டுப்பாட்டகம்' : 'Parent Dashboard';
  String get completedRhymes => isTamil ? 'முடித்த பாடல்கள்' : 'Completed Rhymes';
  String get completedGames => isTamil ? 'முடித்த விளையாட்டுகள்' : 'Completed Games';
  String get listeningProgress => isTamil ? 'கேட்டல் பயிற்சிகள்' : 'Listening Activities';
  String get resetProgress => isTamil ? 'முன்னேற்றத்தை அழி' : 'Reset Local Progress';
  String get resetConfirmTitle => isTamil ? 'தரவை அழிக்கவா?' : 'Reset all local progress?';
  String get resetConfirmBody => isTamil
      ? 'நட்சத்திரங்கள், பரிசுகள் மற்றும் பிடித்தவை அழிக்கப்படும்.'
      : 'Stars, badges, favourites, and activity counts will be cleared.';
  String get privacyTitle => isTamil ? 'பாதுகாப்பு & தனியுரிமை' : 'Child Safety & Privacy';
  String get privacyBody => isTamil
      ? 'விளம்பரங்கள் இல்லை. இணையம் தேவையில்லை. தனிப்பட்ட தரவு சேகரிக்கப்படாது. கேமரா/மைக்ரோஃபோன் அனுமதி இல்லை.'
      : 'Offline-first for ages 2–5. Zero ads, purchases, accounts, or dangerous permissions.';
  String get attributionsTitle => isTamil ? 'உரிமம் & நன்றி' : 'Asset Credits & Licenses';
  String get progressDisclaimer => isTamil
      ? 'உங்கள் கருவியில் மட்டுமே சேமிக்கப்படுகிறது. இது மருத்துவ மதிப்பீடு அல்ல.'
      : 'Stored locally to celebrate exploration. Not a clinically validated assessment.';
}
