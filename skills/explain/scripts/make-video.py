#!/usr/bin/env python3
"""Turn a list of scenes into a narrated demo video, with local text-to-speech and subtitles.

Usage:
  make-video.py SCENES.json [-o demo.mp4] [--check] [--burn-subtitles]
  make-video.py --voices [LANG]

SCENES.json (paths are relative to this file):
  {
    "lang": "th",                 language of the narration, such as "en", "en-GB", or "th"
    "engine": "say",              optional: say | piper | espeak-ng. Default: the first one installed
    "voice": "Kanya",             optional: a say voice, a Piper model (.onnx), or an espeak-ng voice.
                                  Default: the first installed voice for "lang"
    "rate": 175,                  optional: words per minute (say, espeak-ng)
    "size": "1280x720",           optional: the output frame size
    "subtitleFont": "Noto Sans",   optional: the font for --burn-subtitles. Thai defaults to a Thai font
    "scenes": [
      {"text": "...", "image": "media/summary.png"},
      {"text": "...", "video": "media/demo.webm", "start": 2.5, "end": 9},
      {"text": "...", "subtitle": "...", "image": "media/proof.png"},
      {"text": "...", "image": "media/limits.png", "audio": "voice/04.mp3"}
    ]
  }

Each scene shows its image, or its video clip, for as long as its narration lasts. A clip shorter than
its narration holds its last frame; a longer clip plays to its end. "subtitle" replaces the text shown
on screen, for when "text" is spelled phonetically for the voice. "audio" uses a recording made
elsewhere, such as a cloud voice, instead of local speech. Newlines in "text" or "subtitle" split
subtitle cues; otherwise cues split at sentence ends and long lines split near the middle.

The output gets a soft subtitle track, plus .srt and .vtt files beside it. --burn-subtitles also draws
them into the picture; look at a frame afterwards, because a font without the script's characters
shows boxes or broken marks. Requires ffmpeg and ffprobe.
"""

import argparse
import json
import platform
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import NoReturn

LEAD_IN = 0.4  # seconds of silence before each narration
LEAD_OUT = 0.7  # seconds of silence after it
FPS = 30
MAX_CUE = 84  # characters per subtitle cue before it is split
ISO639_2 = {
    "ar": "ara",
    "de": "deu",
    "en": "eng",
    "es": "spa",
    "fr": "fra",
    "hi": "hin",
    "id": "ind",
    "it": "ita",
    "ja": "jpn",
    "ko": "kor",
    "ms": "msa",
    "nl": "nld",
    "pl": "pol",
    "pt": "por",
    "ru": "rus",
    "sv": "swe",
    "th": "tha",
    "tr": "tur",
    "uk": "ukr",
    "vi": "vie",
    "zh": "zho",
}


def die(message) -> NoReturn:
    print(f"✗ {message}", file=sys.stderr)
    sys.exit(1)


def run(cmd, **kwargs):
    result = subprocess.run([str(c) for c in cmd], capture_output=True, text=True, check=False, **kwargs)
    if result.returncode != 0:
        tail = "\n".join((result.stderr or result.stdout).strip().splitlines()[-12:])
        die(f"{Path(str(cmd[0])).name} failed (exit {result.returncode}):\n{tail}")
    return result


def media_duration(path):
    out = run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=nw=1:nk=1", path])
    try:
        return float(out.stdout.strip())
    except ValueError:
        die(f"could not read the duration of {path}")


def norm_lang(code):
    return str(code or "").replace("_", "-").lower()


def lang_matches(locale, lang):
    locale, lang = norm_lang(locale), norm_lang(lang)
    return locale == lang or locale.split("-")[0] == lang.split("-")[0]


# ---------- voices ----------


def espeak_exe():
    return shutil.which("espeak-ng") or shutil.which("espeak")


def piper_cmd():
    if shutil.which("piper"):
        return ["piper"]
    probe = subprocess.run([sys.executable, "-c", "import piper"], capture_output=True, check=False)
    return [sys.executable, "-m", "piper"] if probe.returncode == 0 else None


def say_voices():
    if not shutil.which("say"):
        return []
    out = subprocess.run(["say", "-v", "?"], capture_output=True, text=True, check=False).stdout
    voices, seen = [], set()
    for line in out.splitlines():
        match = re.match(r"^(.+?)\s+([a-z]{2,3}_[A-Za-z0-9]+)\s+#", line)
        if match and match.group(1) not in seen:
            seen.add(match.group(1))
            voices.append((match.group(1).strip(), match.group(2)))
    return voices


def espeak_voices():
    exe = espeak_exe()
    if not exe:
        return []
    out = subprocess.run([exe, "--voices"], capture_output=True, text=True, check=False).stdout
    voices = []
    for line in out.splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 4:
            voices.append((parts[1], parts[1]))
    return voices


def list_voices(lang):
    found = False
    for engine, voices in (("say", say_voices()), ("espeak-ng", espeak_voices())):
        matching = [v for v in voices if not lang or lang_matches(v[1], lang)]
        for name, locale in matching:
            print(f"{engine}\t{locale}\t{name}")
            found = True
    if piper_cmd():
        print('piper\t(any)\tpass a downloaded model as "voice"; list them with: python3 -m piper.download_voices')
        found = True
    if not found:
        print(f"no local voice found{' for ' + lang if lang else ''}.", file=sys.stderr)
        if platform.system() == "Darwin":
            print(
                "Add one in System Settings > Accessibility > Spoken Content > System voice > Manage Voices.",
                file=sys.stderr,
            )
        else:
            print("Install espeak-ng, or Piper (pip install piper-tts) with a voice for the language.", file=sys.stderr)
        sys.exit(1)


# macOS joke voices, and old voices that sound robotic. Never picked automatically.
SAY_NOVELTY = {
    "Albert",
    "Bad News",
    "Bahh",
    "Bells",
    "Boing",
    "Bubbles",
    "Cellos",
    "Good News",
    "Jester",
    "Organ",
    "Superstar",
    "Trinoids",
    "Whisper",
    "Wobble",
    "Zarvox",
}
SAY_ROBOTIC = {
    "Fred",
    "Junior",
    "Kathy",
    "Ralph",
    "Eddy",
    "Flo",
    "Grandma",
    "Grandpa",
    "Reed",
    "Rocko",
    "Sandy",
    "Shelley",
}
DEFAULT_REGION = {"en": "us", "zh": "cn", "pt": "br", "ar": "sa"}


def best_say_voice(voices, lang):
    """The most natural installed voice for the language: its main region first, then voice quality."""
    primary = norm_lang(lang).split("-")[0]
    wanted = norm_lang(lang) if "-" in norm_lang(lang) else f"{primary}-{DEFAULT_REGION.get(primary, primary)}"

    def rank(voice):
        name, locale = voice
        quality = 0 if "Premium" in name else 1 if "Enhanced" in name else 2
        robotic = name.split(" (")[0] in SAY_ROBOTIC
        return (norm_lang(locale) != wanted, robotic, quality, name)

    candidates = [v for v in voices if lang_matches(v[1], lang) and v[0].split(" (")[0] not in SAY_NOVELTY]
    return min(candidates, key=rank)[0] if candidates else None


def pick_voice(config, need_speech):
    """Return (engine, voice), or (None, None) when every scene brings its own audio."""
    if not need_speech:
        return None, None
    lang = config.get("lang") or "en"
    engine = config.get("engine")
    voice = config.get("voice")
    if engine is None:
        if shutil.which("say"):
            engine = "say"
        elif piper_cmd() and voice:
            engine = "piper"
        elif espeak_exe():
            engine = "espeak-ng"
        else:
            die('no local text-to-speech engine found. Install espeak-ng or Piper, or give each scene an "audio" file.')
    if engine == "say":
        if not shutil.which("say"):
            die('engine "say" is only available on macOS')
        voices = say_voices()
        if voice and not any(name == voice or name.split(" (")[0] == voice for name, _ in voices):
            die(f"say has no voice named {voice!r}. See: make-video.py --voices {lang}")
        if not voice:
            voice = best_say_voice(voices, lang)
            if not voice:
                die(
                    f"no macOS voice speaks {lang!r}. Add one in System Settings > Accessibility > Spoken Content, "
                    'or use another engine, subtitles only, or recorded "audio".'
                )
    elif engine == "piper":
        if not piper_cmd():
            die("Piper is not installed (pip install piper-tts)")
        if not voice:
            die('Piper needs "voice": a downloaded model, such as en_US-lessac-medium.onnx')
    elif engine == "espeak-ng":
        if not espeak_exe():
            die("espeak-ng is not installed")
        if not voice:
            matches = [code for code, locale in espeak_voices() if lang_matches(locale, lang)]
            if not matches:
                die(f"espeak-ng has no voice for {lang!r}")
            voice = matches[0]
    else:
        die(f"unknown engine {engine!r}; use say, piper, or espeak-ng")
    return engine, voice


def speak(engine, voice, rate, text, out_wav, workdir):
    text_file = out_wav.with_suffix(".txt")
    text_file.write_text(text, encoding="utf-8")
    raw = out_wav.with_suffix(".raw.aiff" if engine == "say" else ".raw.wav")
    if engine == "say":
        cmd = ["say", "-v", voice, "-f", text_file, "-o", raw]
        if rate:
            cmd += ["-r", str(rate)]
        run(cmd)
    elif engine == "espeak-ng":
        cmd = [espeak_exe(), "-v", voice, "-f", text_file, "-w", raw]
        if rate:
            cmd += ["-s", str(rate)]
        run(cmd)
    else:
        piper = piper_cmd()
        if not piper:
            die("Piper is not installed (pip install piper-tts)")
        try:
            with open(text_file, encoding="utf-8") as stdin:
                run([*piper, "-m", voice, "-f", raw], stdin=stdin, cwd=workdir)
        except OSError as e:
            die(f"cannot run Piper: {e}")
    run(["ffmpeg", "-y", "-v", "error", "-i", raw, "-ar", "48000", "-ac", "2", out_wav])


# ---------- subtitles ----------


def split_long(text):
    if len(text) <= MAX_CUE:
        return [text]
    middle = len(text) // 2
    breaks = [m.end() for m in re.finditer(r"[,;:、，]\s*|\s+", text)]
    breaks = [b for b in breaks if 0 < b < len(text)]
    if not breaks:
        return [text]
    cut = min(breaks, key=lambda b: abs(b - middle))
    return split_long(text[:cut].strip()) + split_long(text[cut:].strip())


def cue_texts(text):
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    if len(lines) <= 1:
        lines = [s for s in re.split(r"(?<=[.!?。！？])\s+", text.strip()) if s]
    return [piece for line in lines for piece in split_long(line)]


def stamp(seconds, sep):
    ms = round(seconds * 1000)
    h, rest = divmod(ms, 3_600_000)
    m, rest = divmod(rest, 60_000)
    s, ms = divmod(rest, 1000)
    return f"{h:02}:{m:02}:{s:02}{sep}{ms:03}"


def write_subtitles(cues, srt_path, vtt_path):
    srt = [f"{i}\n{stamp(a, ',')} --> {stamp(b, ',')}\n{text}\n" for i, (a, b, text) in enumerate(cues, 1)]
    vtt = ["WEBVTT\n"] + [f"{stamp(a, '.')} --> {stamp(b, '.')}\n{text}\n" for a, b, text in cues]
    srt_path.write_text("\n".join(srt), encoding="utf-8")
    vtt_path.write_text("\n".join(vtt), encoding="utf-8")


# ---------- video ----------


def video_codec():
    encoders = run(["ffmpeg", "-hide_banner", "-encoders"]).stdout
    if re.search(r"\blibx264\b", encoders):
        return ["-c:v", "libx264", "-preset", "medium", "-crf", "20"]
    if re.search(r"\blibopenh264\b", encoders):
        return ["-c:v", "libopenh264", "-b:v", "4M"]
    print(
        "! ffmpeg has no H.264 encoder; falling back to MPEG-4 Part 2, which some players won't open", file=sys.stderr
    )
    return ["-c:v", "mpeg4", "-q:v", "3"]


def render_scene(scene, base, audio, out, width, height, codec):
    speech = media_duration(audio) if audio else 0.0
    total = LEAD_IN + speech + LEAD_OUT
    frame = (
        f"scale={width}:{height}:force_original_aspect_ratio=decrease,"
        f"pad={width}:{height}:(ow-iw)/2:(oh-ih)/2:color=white,setsar=1,fps={FPS}"
    )
    if scene.get("image"):
        visual = ["-loop", "1", "-t", f"{total:.3f}", "-i", base / scene["image"]]
    else:
        clip = base / scene["video"]
        start = float(scene.get("start", 0))
        end = float(scene["end"]) if scene.get("end") is not None else media_duration(clip)
        length = end - start
        if length <= 0:
            die(f'scene {scene["_n"]}: "end" must be after "start"')
        if length > total:
            total = length
        else:
            frame += f",tpad=stop_mode=clone:stop_duration={total - length:.3f}"
        visual = ["-ss", f"{start:.3f}", "-t", f"{length:.3f}", "-i", clip]
    if audio:
        sound = ["-i", audio]
        sound_filter = f"[1:a]adelay={int(LEAD_IN * 1000)}:all=1,apad[a]"
    else:
        sound = ["-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo"]
        sound_filter = "[1:a]anull[a]"
    run(
        [
            "ffmpeg",
            "-y",
            "-v",
            "error",
            *visual,
            *sound,
            "-filter_complex",
            f"[0:v]{frame},format=yuv420p[v];{sound_filter}",
            "-map",
            "[v]",
            "-map",
            "[a]",
            "-t",
            f"{total:.3f}",
            *codec,
            "-pix_fmt",
            "yuv420p",
            "-r",
            str(FPS),
            "-c:a",
            "aac",
            "-b:a",
            "160k",
            "-ar",
            "48000",
            "-ac",
            "2",
            out,
        ]
    )
    return media_duration(out), speech


def load(path):
    try:
        config = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        die(f"cannot read {path}: {e}")
    scenes = config.get("scenes")
    if not isinstance(scenes, list) or not scenes:
        die('"scenes" must be a non-empty list')
    base = path.parent
    for n, scene in enumerate(scenes, 1):
        scene["_n"] = n
        if not str(scene.get("text") or "").strip() and not scene.get("audio"):
            die(f'scene {n} has no "text" or "audio"')
        if bool(scene.get("image")) == bool(scene.get("video")):
            die(f'scene {n} needs exactly one of "image" or "video"')
        for key in ("image", "video", "audio"):
            if scene.get(key) and not (base / scene[key]).is_file():
                die(f"scene {n}: {key} {scene[key]} does not exist (paths are relative to {path.name})")
        for key in ("start", "end"):
            if scene.get(key) is not None and not isinstance(scene[key], (int, float)):
                die(f'scene {n}: "{key}" must be a number of seconds')
    size = str(config.get("size") or "1280x720")
    if not re.fullmatch(r"\d{3,4}x\d{3,4}", size):
        die(f'"size" must look like 1280x720, not {size!r}')
    return config, scenes, base, [int(v) for v in size.split("x")]


def main():
    parser = argparse.ArgumentParser(description=(__doc__ or "").split("\n\n")[0])
    parser.add_argument("scenes", nargs="?", type=Path)
    parser.add_argument("-o", "--output", type=Path)
    parser.add_argument("--check", action="store_true", help="validate the scenes and the voice, render nothing")
    parser.add_argument("--burn-subtitles", action="store_true", help="also draw the subtitles into the picture")
    parser.add_argument(
        "--voices", nargs="?", const="", metavar="LANG", help="list local voices, optionally for one language"
    )
    args = parser.parse_args()

    if args.voices is not None:
        list_voices(args.voices)
        return
    if not args.scenes:
        parser.error("give a scenes file, or --voices")
    for tool in ("ffmpeg", "ffprobe"):
        if not shutil.which(tool):
            die(f"{tool} is not installed")

    config, scenes, base, (width, height) = load(args.scenes)
    need_speech = any(not s.get("audio") for s in scenes)
    engine, voice = pick_voice(config, need_speech)
    voice_note = f"{voice} ({engine})" if engine else "recorded audio"
    if args.check:
        print(f"✓ {len(scenes)} scenes, voice {voice_note}, {width}x{height}")
        return

    out = (args.output or base / "demo.mp4").resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    codec = video_codec()
    srt, vtt = out.with_suffix(".srt"), out.with_suffix(".vtt")
    with tempfile.TemporaryDirectory(prefix="make-video-") as tmp_name:
        tmp = Path(tmp_name)
        parts, cues = render_scenes(config, scenes, base, (engine, voice), (width, height), codec, tmp)
        joined = join_scenes(parts, tmp)
        if cues:
            write_subtitles(cues, srt, vtt)
            if args.burn_subtitles:
                joined = burn_subtitles(joined, srt, subtitle_font(config), codec, tmp)
            language = ISO639_2.get(norm_lang(config.get("lang")).split("-")[0])
            tag = ["-metadata:s:s:0", f"language={language}"] if language else []
            subs = ["-i", srt, "-map", "0:v", "-map", "0:a", "-map", "1:s", "-c:s", "mov_text", *tag]
        else:
            subs = []
        run(
            [
                "ffmpeg",
                "-y",
                "-v",
                "error",
                "-i",
                joined,
                *subs,
                "-c:v",
                "copy",
                "-c:a",
                "copy",
                "-movflags",
                "+faststart",
                out,
            ]
        )

    total = media_duration(out)
    print(f"✓ {out} ({int(total // 60)}:{int(total % 60):02}, {len(scenes)} scenes, voice {voice_note})")
    print(f"  subtitles: {srt.name}, {vtt.name}" if cues else "! no subtitles: no scene has text")


def render_scenes(config, scenes, base, speech_voice, size, codec, tmp):
    """Render every scene to its own clip; return the clips and the subtitle cues."""
    engine, voice = speech_voice
    parts, cues, clock = [], [], 0.0
    for scene in scenes:
        n = scene["_n"]
        if scene.get("audio"):
            audio = base / scene["audio"]
        elif str(scene.get("text") or "").strip():
            audio = tmp / f"voice-{n:02}.wav"
            speak(engine, voice, config.get("rate"), scene["text"].strip(), audio, base)
        else:
            audio = None
        part = tmp / f"scene-{n:02}.mp4"
        length, speech = render_scene(scene, base, audio, part, size[0], size[1], codec)
        shown = str(scene.get("subtitle") or scene.get("text") or "").strip()
        if shown and speech > 0:
            pieces = cue_texts(shown)
            letters = sum(max(len(p), 1) for p in pieces)
            at = clock + LEAD_IN
            for piece in pieces:
                span = speech * max(len(piece), 1) / letters
                cues.append((at, at + span, piece))
                at += span
        parts.append(part)
        clock += length
        print(f"  scene {n}: {length:.1f}s")
    return parts, cues


def join_scenes(parts, tmp):
    listing = tmp / "scenes.txt"
    listing.write_text("".join(f"file '{p.as_posix()}'\n" for p in parts), encoding="utf-8")
    joined = tmp / "joined.mp4"
    run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", listing, "-c", "copy", joined])
    return joined


def subtitle_font(config):
    """The font for burned subtitles. Scripts such as Thai break in fonts that lack them."""
    if config.get("subtitleFont"):
        return str(config["subtitleFont"])
    if norm_lang(config.get("lang")).split("-")[0] == "th":
        return "Sukhumvit Set" if platform.system() == "Darwin" else "Noto Sans Thai"
    return None


def burn_subtitles(video, srt, font, codec, tmp):
    shutil.copyfile(srt, tmp / "subs.srt")
    style = f":force_style='FontName={font}'" if font else ""
    burned = tmp / "burned.mp4"
    run(
        [
            "ffmpeg",
            "-y",
            "-v",
            "error",
            "-i",
            video,
            "-vf",
            f"subtitles=subs.srt{style}",
            *codec,
            "-pix_fmt",
            "yuv420p",
            "-c:a",
            "copy",
            burned,
        ],
        cwd=tmp,
    )
    return burned


if __name__ == "__main__":
    main()
