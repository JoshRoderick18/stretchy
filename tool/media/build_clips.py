#!/usr/bin/env python3
import argparse
import json
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
MEDIA_TOOL_DIR = REPO_ROOT / "tool" / "media"
SOURCE_DIR = REPO_ROOT / "media-src"
VIDEO_DIR = REPO_ROOT / "assets" / "videos"
THUMB_DIR = REPO_ROOT / "assets" / "thumbs"
CONTACT_PATH = REPO_ROOT / "build" / "media" / "contact.png"

DECODER_BLOCK = 64
CLIP_WIDTH = 16 * DECODER_BLOCK
CLIP_HEIGHT = 9 * DECODER_BLOCK
THUMB_WIDTH = 480
THUMB_HEIGHT = 270
CONTACT_FRAME_WIDTH = 240
CONTACT_FRAME_HEIGHT = 135
CONTACT_FRAMES_PER_ROW = 8
MAX_KEYFRAME_INTERVAL = 30
DEFAULT_CRF = 23


class StepFailed(Exception):
    pass


def run(command):
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        raise StepFailed(f"{' '.join(command)}\n{result.stderr.strip()}")
    return result.stdout


def load_json(name):
    with open(MEDIA_TOOL_DIR / name, encoding="utf-8") as handle:
        return json.load(handle)


def require_source(clip):
    source = SOURCE_DIR / clip["source"]
    if not source.exists():
        raise StepFailed(f"missing source video {source.relative_to(REPO_ROOT)}")


def segments_filter(segments):
    count = len(segments)
    scale = f"scale={CLIP_WIDTH}:{CLIP_HEIGHT}:flags=lanczos,setsar=1,format=yuv420p"
    if count == 1:
        start, end = segments[0]
        return f"[0:v]trim=start={start}:end={end},setpts=PTS-STARTPTS,{scale}[out]"
    split_labels = "".join(f"[s{index}]" for index in range(count))
    parts = [f"[0:v]split={count}{split_labels}"]
    for index, (start, end) in enumerate(segments):
        parts.append(f"[s{index}]trim=start={start}:end={end},setpts=PTS-STARTPTS[t{index}]")
    joined = "".join(f"[t{index}]" for index in range(count))
    parts.append(f"{joined}concat=n={count}:v=1:a=0,{scale}[out]")
    return ";".join(parts)


def build_clip(exercise_id, clip):
    source = SOURCE_DIR / clip["source"]
    if not source.exists():
        raise StepFailed(f"missing source {source}")
    VIDEO_DIR.mkdir(parents=True, exist_ok=True)
    target = VIDEO_DIR / f"{exercise_id}.mp4"
    run([
        "ffmpeg", "-v", "error", "-y",
        "-i", str(source),
        "-filter_complex", segments_filter(clip["segments"]),
        "-map", "[out]",
        "-an",
        "-c:v", "libx264", "-preset", "slow", "-crf", str(clip.get("crf", DEFAULT_CRF)),
        "-g", str(MAX_KEYFRAME_INTERVAL),
        "-pix_fmt", "yuv420p",
        "-movflags", "+faststart",
        str(target),
    ])


def build_thumbnail(exercise_id, clip):
    source = SOURCE_DIR / clip["source"]
    THUMB_DIR.mkdir(parents=True, exist_ok=True)
    target = THUMB_DIR / f"{exercise_id}.jpg"
    run([
        "ffmpeg", "-v", "error", "-y",
        "-ss", str(clip["thumbnail_time"]),
        "-i", str(source),
        "-frames:v", "1",
        "-vf", f"scale={THUMB_WIDTH}:{THUMB_HEIGHT}:flags=lanczos",
        "-q:v", "3",
        str(target),
    ])


def clip_duration(path):
    output = run([
        "ffprobe", "-v", "error",
        "-show_entries", "format=duration",
        "-of", "default=noprint_wrappers=1:nokey=1",
        str(path),
    ])
    return float(output.strip())


def build_contact_sheet(exercise_ids):
    CONTACT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as scratch:
        rows = []
        for exercise_id in exercise_ids:
            clip_path = VIDEO_DIR / f"{exercise_id}.mp4"
            duration = clip_duration(clip_path)
            step = duration / CONTACT_FRAMES_PER_ROW
            row = Path(scratch) / f"{exercise_id}.png"
            run([
                "ffmpeg", "-v", "error", "-y",
                "-ss", f"{step / 2:.3f}",
                "-i", str(clip_path),
                "-vf", (
                    f"tpad=stop_mode=clone:stop_duration=1,fps={CONTACT_FRAMES_PER_ROW}/{duration:.4f},"
                    f"scale={CONTACT_FRAME_WIDTH}:{CONTACT_FRAME_HEIGHT},"
                    f"tile={CONTACT_FRAMES_PER_ROW}x1"
                ),
                "-frames:v", "1",
                str(row),
            ])
            rows.append(row)
        command = ["ffmpeg", "-v", "error", "-y"]
        for row in rows:
            command += ["-i", str(row)]
        if len(rows) == 1:
            command += [str(CONTACT_PATH)]
        else:
            command += ["-filter_complex", f"vstack=inputs={len(rows)}", str(CONTACT_PATH)]
        run(command)


def main():
    parser = argparse.ArgumentParser(description="Rebuild exercise clips and thumbnails from media-src.")
    parser.add_argument("--contact", action="store_true", help="also write build/media/contact.png")
    parser.add_argument("only", nargs="*", help="limit the build to these exercise ids")
    args = parser.parse_args()

    clips = load_json("clips.json")
    exercise_ids = args.only or list(clips)
    unknown = [exercise_id for exercise_id in exercise_ids if exercise_id not in clips]
    if unknown:
        print(f"unknown exercise ids: {', '.join(unknown)}", file=sys.stderr)
        return 2

    failures = []
    for exercise_id in exercise_ids:
        try:
            require_source(clips[exercise_id])
            print(f"building {exercise_id}")
            build_clip(exercise_id, clips[exercise_id])
            build_thumbnail(exercise_id, clips[exercise_id])
        except StepFailed as error:
            failures.append(exercise_id)
            print(f"FAILED {exercise_id}: {error}", file=sys.stderr)

    if args.contact and not failures:
        try:
            build_contact_sheet(exercise_ids)
        except StepFailed as error:
            failures.append("contact")
            print(f"FAILED contact sheet: {error}", file=sys.stderr)

    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
