import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CATALOG = ROOT / "assets" / "routines" / "catalog.json"
VOICE_DIR = ROOT / "assets" / "voice"
SFX_DIR = ROOT / "assets" / "sfx"

VOICE = "Paulina"
WORDS_PER_MINUTE = "172"
SAY_TIMEOUT_SECONDS = 40
SAY_ATTEMPTS = 3
TARGETS = ("voice", "sfx")
TRIM_SILENCE = (
    "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
    "silenceremove=start_periods=1:start_threshold=-45dB,areverse"
)
MP3_OPTIONS = ["-ar", "44100", "-ac", "1", "-codec:a", "libmp3lame", "-b:a", "96k"]

FIXED_PHRASES = {
    "first_exercise": "Primer ejercicio.",
    "next_exercise": "Siguiente ejercicio.",
    "starting_in_three": "Empezamos en tres",
    "two": "dos",
    "one": "uno",
    "switch_side": "Cambio de lado.",
    "routine_complete": "Rutina completa. ¡Buen trabajo!",
}

SOUND_EFFECTS = {
    "tick": [(880, 0.09)],
    "go": [(660, 0.12), (990, 0.30)],
    "finish": [(523, 0.14), (659, 0.14), (784, 0.14), (1047, 0.55)],
}


def phrases_from(catalog):
    phrases = dict(FIXED_PHRASES)
    for exercise in catalog["exercises"]:
        phrases[f"name_{exercise['id']}"] = f"{exercise['name']}."
        phrases[f"hint_{exercise['id']}"] = exercise["voiceHint"]
    for routine in catalog["routines"]:
        rests = {routine["restSeconds"]}
        rests.update(step["restSeconds"] for step in routine["steps"] if "restSeconds" in step)
        for seconds in rests:
            phrases[f"rest_{seconds}"] = f"Descanso de {seconds} segundos."
    return phrases


def run(command, timeout=None):
    result = subprocess.run(command, capture_output=True, text=True, timeout=timeout)
    if result.returncode != 0:
        sys.stderr.write(result.stderr)
        raise SystemExit(f"Command failed: {' '.join(command[:3])}")


def say(text, target):
    command = ["say", "-v", VOICE, "-r", WORDS_PER_MINUTE, "-o", str(target), text]
    for _ in range(SAY_ATTEMPTS):
        try:
            run(command, timeout=SAY_TIMEOUT_SECONDS)
            return
        except subprocess.TimeoutExpired:
            continue
    raise SystemExit(f"say did not answer for: {text}")


def speak(clip_id, text, scratch):
    spoken = scratch / f"{clip_id}.aiff"
    say(text, spoken)
    run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", str(spoken), "-af", TRIM_SILENCE]
        + MP3_OPTIONS
        + [str(VOICE_DIR / f"{clip_id}.mp3")]
    )


def chime(clip_id, notes):
    inputs = []
    shaped = []
    for index, (frequency, seconds) in enumerate(notes):
        inputs += ["-f", "lavfi", "-i", f"sine=frequency={frequency}:duration={seconds}"]
        fade_start = seconds * 0.35
        fade_length = seconds - fade_start
        shaped.append(
            f"[{index}]afade=t=in:d=0.005,afade=t=out:st={fade_start:.3f}:d={fade_length:.3f}[n{index}]"
        )
    joined = "".join(f"[n{index}]" for index in range(len(notes)))
    graph = ";".join(shaped) + f";{joined}concat=n={len(notes)}:v=0:a=1,volume=4.5"
    run(
        ["ffmpeg", "-y", "-loglevel", "error"]
        + inputs
        + ["-filter_complex", graph]
        + MP3_OPTIONS
        + [str(SFX_DIR / f"{clip_id}.mp3")]
    )


def main():
    targets = sys.argv[1:] or list(TARGETS)
    unknown = [target for target in targets if target not in TARGETS]
    if unknown:
        sys.stderr.write(f"Unknown target: {unknown[0]}. Use: {' '.join(TARGETS)}\n")
        raise SystemExit(2)
    if "voice" in targets:
        build_voice()
    if "sfx" in targets:
        build_sound_effects()


def build_voice():
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    VOICE_DIR.mkdir(parents=True, exist_ok=True)
    phrases = phrases_from(catalog)
    with tempfile.TemporaryDirectory() as scratch:
        for clip_id, text in sorted(phrases.items()):
            speak(clip_id, text, Path(scratch))
    for stale in VOICE_DIR.glob("*.mp3"):
        if stale.stem not in phrases:
            stale.unlink()
    print(f"{len(phrases)} voice clips")


def build_sound_effects():
    SFX_DIR.mkdir(parents=True, exist_ok=True)
    for clip_id, notes in SOUND_EFFECTS.items():
        chime(clip_id, notes)
    print(f"{len(SOUND_EFFECTS)} sound effects")


if __name__ == "__main__":
    main()
