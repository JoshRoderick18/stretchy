# Stretchy

Guided stretching and mobility routines for an Android TV, driven only with the remote. Pick a program and a routine, follow the looping video of each exercise, and let the voice count the time: "siguiente ejercicio", "empezamos en tres, dos, uno", "descanso de 15 segundos".

![Session screen](docs/session.png)

*Rendered without media: the grey boxes are where your exercise videos go.*

| | |
|---|---|
| **Status** | Personal project, built for one 32-bit Android TV 11 and used daily there |
| **Language** | Spanish, on screen and in the voice |
| **Stack** | Flutter, `video_player`, `audioplayers`, `shared_preferences` |
| **Not included** | The exercise videos and the voice clips. You add them once before building: see [Media you provide](#media-you-provide) |

> **Not medical advice.** Stretchy is a timer with guidance. The author picked the exercises for personal use from general published guidance. They do not replace an assessment by a health professional. Stop when an exercise causes sharp pain.

## Quick path

1. Install what the build needs: see [Before you start](#before-you-start).
2. Get the code and its packages:
   ```bash
   git clone https://github.com/JoshRoderick18/stretchy.git
   cd stretchy
   flutter pub get
   ```
3. Add your media: one video per exercise and the voice clips. This is the only long step: see [Media you provide](#media-you-provide).
4. Build the APK. The target below is for a 32-bit TV; use `android-arm64` for a 64-bit device:
   ```bash
   flutter build apk --release --target-platform android-arm
   ```
5. Install it over the network (ADB debugging must be on in the TV settings):
   ```bash
   adb connect <tv-ip>:5555
   adb -s <tv-ip>:5555 install -r build/app/outputs/flutter-apk/app-release.apk
   ```
6. Open **Stretchy** from the TV launcher. Expected result: the home screen with two programs, "Espalda y ciática" and "Pies y pisada"; opening one lists its three routines.

## Before you start

| You need | For | Notes |
|----------|-----|-------|
| Flutter 3.38 or newer (Dart 3.10.7+) | Building the app | Developed with Flutter 3.38.7 |
| Android SDK with `adb` | Building and installing | |
| Python 3 and `ffmpeg` with `libmp3lame` | The media and voice tools | |
| macOS with the Spanish voice "Paulina" | The voice tool as written | Any text-to-speech works if you produce the same files: see below |
| An Android TV with ADB debugging on | Running it | Developed on Android TV 11, 32-bit |

## Media you provide

The app expects three kinds of files that are not in this repository. The tools below produce them into folders that git ignores.

| What | Where it ends up | Tool |
|------|------------------|------|
| One looping clip per exercise | `assets/videos/<exercise_id>.mp4` | `tool/media/build_clips.py` |
| One thumbnail per exercise | `assets/thumbs/<exercise_id>.jpg` | `tool/media/build_clips.py` |
| The Spanish voice cues | `assets/voice/*.mp3` | `tool/voice/build_voice.py` |

### Videos

1. Record or obtain one video per exercise that you have the right to use, and save each as `media-src/<name>.mp4`. The 23 exercise ids are the keys of `tool/media/clips.json`.
2. Describe the part of each video to loop in `tool/media/clips.json`:
   ```json
   "heel_raise_towel": {"source": "heel_raise_towel.mp4", "segments": [[7, 19]], "thumbnail_time": 12}
   ```
   `segments` are `[start, end]` pairs in seconds; several pairs are joined in order. `thumbnail_time` is the frame used as the thumbnail. The values in the file match the source videos the author used, so replace them with the ones for yours.
3. Build the clips and check the cuts:
   ```bash
   python3 tool/media/build_clips.py --contact
   ```
   `build/media/contact.png` shows eight frames per clip. Pass exercise ids to rebuild only those.

Clips come out as H.264, 1024x576, without audio. Both sides are multiples of 64 because the hardware decoder of the target TV shows a strip under the picture otherwise.

### Voice

```bash
python3 tool/voice/build_voice.py voice
```

This reads the exercise names and hints from `assets/routines/catalog.json` and writes one clip per cue with the macOS `say` command. Apple licenses its system voices for personal, non-commercial projects only, which is why the clips are not published here: keep the ones you generate on your machine.

On another system, produce the same file names with any text-to-speech: `name_<exercise_id>.mp3`, `hint_<exercise_id>.mp3`, `rest_15.mp3`, `rest_20.mp3`, and the fixed phrases listed in `tool/voice/build_voice.py`.

### Already included

The chimes in `assets/sfx/` (synthesized by `build_voice.py sfx`), the Nunito font, and the launcher icon and TV banner (rendered by `tool/brand`).

## Remote

| Key | Home, program and routine | Session |
|-----|---------------------------|---------|
| OK | Open or start | Pause |
| Left / Right | Move the focus | Previous / next exercise |
| Up / Down | Reach the equipment switch of a program, when it has one | — |
| Back | Go back one screen | Pause, and again to continue |

Holding OK never triggers a second action, so a long press cannot start a routine by accident.

## Programs

![Program menu](docs/home.png)

The home screen is a menu of programs. Each program in `assets/routines/catalog.json` has a name, a summary, a color tone, a cover exercise, a care note shown on its routine details, and the ordered list of its routines:

| Program | Routines | Needs |
|---------|----------|-------|
| Espalda y ciática | Rutina diaria, Pausa corta, Día suave | A mat |
| Pies y pisada | Sesión completa, Fascia plantar, Pisada y caderas | A wall, a bottle or ball to roll, a rolled towel, a small ball, a step. Optional: an elastic band |

Every routine must be listed by one program; the catalog refuses to load otherwise.

"Pies y pisada" follows the stretching and strengthening advice of the [2023 heel pain guideline of the JOSPT](https://pubmed.ncbi.nlm.nih.gov/38037331/), the towel heel raise of [Rathleff et al. 2015](https://pubmed.ncbi.nlm.nih.gov/25145882/), and the resisted inversion of [Kulig et al. 2004](https://pubmed.ncbi.nlm.nih.gov/15126722/).

### Optional equipment

An exercise can name equipment that not everyone has with `"equipment": "band"` (the only value today). A program with such exercises shows a switch on its screen, off at first:

- **Off:** its routines leave those exercises out, in the list, in the session and in the durations.
- **On:** the exercises appear where the routine lists them.

The choice is stored on the device and survives closing the app. Every routine needs at least one exercise without equipment; the catalog refuses to load otherwise.

"Pies y pisada" has one band exercise, "Inversión con banda", in "Sesión completa" and "Pisada y caderas". With the switch on they run 13 and 10 exercises instead of 12 and 9.

## Changing a routine

1. Edit `assets/routines/catalog.json`. A new routine also goes in the `routines` list of its program.
2. If an exercise name, hint or rest length changed, rebuild the voice:
   ```bash
   python3 tool/voice/build_voice.py voice
   ```
3. If an exercise is new, save its video in `media-src/`, add its cut to `tool/media/clips.json`, then build that clip:
   ```bash
   python3 tool/media/build_clips.py <exercise_id> --contact
   ```
4. Keep `restSeconds` at 15 or more and `prepareSeconds` at 12 or more. The voice takes up to 10 seconds to announce the next exercise and must end before the countdown, which starts with 4 seconds left. A long hint needs a shorter text, a rest of 20 seconds, or a longer `prepareSeconds` when it opens the routine.
5. Run `flutter test`. Once the media is built, it fails when a routine needs a voice clip or a video that does not exist.

## Where things live

| Path | What it holds |
|------|---------------|
| `assets/routines/catalog.json` | Exercises, cues, routines and the programs that group them |
| `lib/routines` | Catalog loading, programs and routine facts |
| `lib/home`, `lib/program` | The program menu and the routine list of a program |
| `lib/equipment` | The equipment switch and where its choice is stored |
| `lib/session/domain` | The session plan and the time-driven engine, pure Dart |
| `lib/session/application` | The controller that feeds the clock and plays cues |
| `lib/session/presentation` | Session screen, timer ring, pause overlay, finish view |
| `lib/voice` | Which clip plays for each session event, and the audio player |
| `lib/design` | Palette, typography, buttons, focus halo, 960x540 canvas |
| `tool/media` | Cuts the video loops and thumbnails |
| `tool/voice` | Generates the Spanish voice clips and the chimes |
| `tool/brand` | Renders the launcher icon and the TV banner |
| `tool/screenshots` | Renders every screen to `build/screenshots` |

## Checks

```bash
flutter analyze
flutter test
flutter test tool/screenshots/screens_test.dart
```

- [ ] `flutter analyze` reports no issues
- [ ] `flutter test` passes
- [ ] The screenshots in `build/screenshots` look right

The tests that check that every exercise has its clip, thumbnail and voice cues are skipped while there is no media, and run once you have built it. The screenshot tool needs the thumbnails.

## Good to know

- The release build is signed with the Flutter debug key. That is enough to install it on your own TV with `adb`; publishing it to a store needs your own signing configuration in `android/app/build.gradle.kts`.
- The layout is a fixed 960x540 canvas scaled to the screen, and every action is reachable with the D-pad.

## License

The code is under the [MIT License](LICENSE). The Nunito font is under the SIL Open Font License, in `assets/fonts/OFL.txt`. Exercise videos and voice clips are not part of this repository and keep the terms of whoever made them.

## Next step

Out of the first version on purpose: a day counter and a weekly schedule.
