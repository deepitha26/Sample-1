# Physical Android Device Test Checklist — RhymesAndRhythms

> **Status**: Not yet run on a physical Android device (`adb devices` reported 0 connected devices during this build). Complete every row on at least one physical device (ideally including a budget/low-end Android device with ≤ 3 GB RAM) before public release.

**Test Device Info**
- Device model / Android version: `____________________________`
- Screen size / font scale: `____________________________`
- Build tested: `apk/RhymesAndRhythms.apk` (`v1.0.0+1`)
- Tester / Date: `____________________________`

| # | Area | Test Step | Expected Result | Pass / Fail | Notes |
|---|---|---|---|---|---|
| 1 | Install & Launch | Install `apk/RhymesAndRhythms.apk` via `adb install -r` and launch offline (Airplane mode ON). | Installs cleanly; Home opens with zero network errors and no autoplay audio. | Pending | |
| 2 | Privacy & Permissions | Open Android App Info → Permissions. | Zero camera, microphone, location, contacts, or storage permissions requested. | Pending | |
| 3 | Home & Touch Targets | Tap **Sing Along**, **Play Instruments**, **Rhythm Games**, **Parents** (test with toddler-sized taps & TalkBack/font scale 1.3×). | All buttons ≥ 56–72 dp, clearly legible, zero overflow/clipping. | Pending | |
| 4 | Language Switch & Tamil Font | Toggle `EN` ↔ `தமிழ்` on Home, restart the app. | Language persists across restart; Tamil glyphs (vowel signs & ligatures) render cleanly with bundled `NotoSansTamil` offline. | Pending | |
| 5 | Library & Favourites | Filter All / English / தமிழ் / Favourites; tap ♥ on a rhyme and restart app. | Filters accurately; shows durations; favourite persists offline. | Pending | |
| 6 | Sing-Along Audio Lifecycle | Open a rhyme → confirm NO autoplay → tap Play → Pause → Resume → Seek forward/back → Replay → press Android Home / switch app → return → press Exit. | Smooth offline playback; pauses on background/app switch; releases audio on Exit (no ghost sound). | Pending | |
| 7 | Audio Focus & Interruptions | Play a rhyme, then trigger a phone call / alarm / notification sound or plug/unplug headphones. | Handles audio focus cleanly without crash or blasting volume. | Pending | |
| 8 | Karaoke Synchronization | Play at least 1 English rhyme (`Twinkle`) and 1 Tamil rhyme (`நிலா நிலா ஓடி வா`). Seek to mid-song and back to start. | Active lyric line & word highlight match melody timing with both colour change AND music-note marker icon. | Pending | |
| 9 | Rapid Character Taps & Mixer | While a rhyme plays, rapidly tap Drum, Bell, Xylophone, and Shaker 15+ times. Adjust Music and Instrument sliders independently. | Rhyme keeps playing without restarting; taps sound clean with no clipping or distortion; UI remains responsive. | Pending | |
| 10 | Instrument Playground (Muted & Reduced Motion) | Turn on **Muted** and **Reduced Motion**, tap all 4 instruments, toggle **Bilingual Labels**. | Zero audio emitted; calm border/text feedback still clearly visible; zero harsh animation. | Pending | |
| 11 | Repeat the Rhythm Game | Tap **Replay Pattern** multiple times before responding; complete Gentle (2), Steady (3), Playful (4); try **Practice Mode** and **Skip**. | Unlimited replays work; positive gentle feedback only; zero failure penalties or stress timers. | Pending | |
| 12 | Follow the Beat Game | Test slow BPM (60) and faster BPM (95); tap on-beat and off-beat; toggle **Practice Mode**. | Forgiving timing window gives warm feedback; zero penalties for missed taps. | Pending | |
| 13 | Parent Gate & Settings | Tap **Parents** → enter wrong answer → enter right answer → inspect Progress Summary, Attributions, Session Reminder (10 min), and Reset Local Progress. | Wrong answer stays blocked; right answer opens settings; reset clears favourites & counters only after confirmation. | Pending | |
| 14 | Low-End Performance & Audio Level | Play song + tap characters for 5 continuous minutes on a low-end device. | No frame drops/ANR, safe peak loudness (no sudden loud spikes), battery & thermal normal. | Pending | |
