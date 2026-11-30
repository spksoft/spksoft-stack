---
name: explain
description: Explain finished work to the person who asked for it, the way a developer demos a feature to a CEO. Covers what users can do now, a demo of the real app, how it was tested, and what was not verified, in plain words and in any language. Produces a single-page HTML report, or a narrated demo video with local text-to-speech and subtitles, built only from evidence, namely the diff, approved scenarios, and a fresh verify run. Use when the user runs /explain, or asks for a report, demo, walkthrough, or video of what was implemented and how it was tested, for example "/explain what you implemented in a video" or "/explain it in a report in Thai". Not for explaining code or concepts in chat.
---

# explain

The user is the CEO, and you are the developer showing them finished work. They want four answers: what can users do now, can I see it working, how do we know it works, and what is left or risky. They don't want the code.

Only explain what you can show. Every claim comes from evidence gathered in this run: the diff, approved scenarios, fresh verify output, and screenshots and recordings of the real app. Say what you did not verify in the same plain words as what you did. Apply `engineering-mindset` belief 1 (evidence over explanation) and, for the report and video, `design-mindset`, if they are installed.

## 1. Read the request

- **What to explain.** Default: the work done in this session. If that's unclear, use the current branch against its base, or the last commit. If it's still ambiguous, ask once with those options.
- **Format.** A report by default. "Video", "demo", or "walkthrough" means a narrated video; a video always comes with its report.
- **Language.** The one requested, otherwise the language the user writes in. Write natively in it; don't translate word by word. Keep code names, commands, and product names as they are.
- **Audience.** Non-technical by default. If they ask for engineers, keep more detail.

## 2. Gather evidence

- **What changed.** Read `git log` and the diff for the scope. Turn each change into behavior a user can notice.
- **What should happen.** Find the approved scenarios that cover it, in the file `docs/agents/verification.md` points to.
- **Proof.** Run the project's full verify now, even if it ran earlier, so the evidence matches the code you explain; `docs/agents/verification.md` says how. Record the commit and whether there were uncommitted changes. Read `.verification/summary.json`, the JUnit XML, and the end-to-end screenshots and videos.
- **No verify setup?** Run whatever checks and tests exist, mark the weaker evidence clearly, and suggest `/init-verification`.
- **Verify failed?** Never hide or soften it. The report's status and headline say what failed. Ask whether to fix it first or explain it as it is.

## 3. Write the story first

Write the story before you build anything. It follows the order a good demo does:

1. **Headline.** One sentence: what users can do now, or what was fixed.
2. **Why.** The problem it solves, in one or two sentences.
3. **Demo.** Three to seven steps as a user experiences them, each with a screenshot or clip of the real app.
4. **How we know it works.** Each scenario in plain words with its result, then the automatic checks as counts, such as "48 of 48 tests passed".
5. **Not verified.** What wasn't tested, what ran against fakes, and known limits. Never leave this out; if you verified everything in scope, say what the scope was.
6. **Decisions.** Anything the user needs to decide, if there is anything.

Use short sentences and everyday words. Explain a necessary term in a few words the first time. Prefer numbers to adjectives. Never write "should work": either a check verified it, or it is not verified.

## 4. Capture the demo

Footage comes from the real app, built from the current code. Never mock a screen or edit a result. If fakes stand in for outside services, say so in the story.

Put everything in `.verification/explain/<YYYY-MM-DD>-<slug>/`, with media in `media/`. If git doesn't already ignore `.verification/`, create `.verification/.gitignore` containing `*`.

- **Web UI.** Write a short Playwright script in that folder, separate from the test suite, that walks the demo steps at a human pace in a 1280×720 viewport. It takes a screenshot at each step, records video, and logs when each step starts, in seconds from the start of the recording, so the video can be cut by step. Reuse the locators from the end-to-end tests.
- **HTTP API, CLI, or library.** Record the real commands and their output with VHS, one `.tape` file per step. If VHS isn't installed, ask before installing it. Without it, screenshot the real terminal output; still images work in the video too.

## 5. Build the report

- Copy `assets/report.html` from this skill's directory into the folder as `report.html`. Replace the JSON in its `<script type="application/json" id="report">` block; the comment above it documents every field. Media paths are relative to the report.
- Set `lang`. English and Thai labels are built in; for other languages, translate the keys in `labels`.
- Run `scripts/verify.sh report <folder>/report.html` from this skill's directory and fix every error.
- Look at the page before you show it. Take a screenshot if you can, and fix anything broken or cramped.
- Open it for the user (`open` on macOS, `xdg-open` on Linux) and give them the path.

## 6. Make the video, when asked

- **Stills for the story beats.** Open the report with `#card=summary`, `#card=proof`, or `#card=limits` at the end of its URL. Each shows one section on its own, framed for a 1280×720 video. Screenshot each one, for example with `npx playwright screenshot --viewport-size=1280,720 "file://<path>/report.html#card=proof" media/proof.png`.
- **Scenes.** Write `scenes.json` with one scene per story beat: the summary card, one per demo step, the proof card, and the limits card. Each scene has one to three sentences of narration and one visual: an image, or a video clip with optional `start` and `end` in seconds. The docstring of `scripts/make-video.py` documents every field. If the voice mispronounces a term, spell it out phonetically in `text` and keep the real spelling in `subtitle`.
- **Voice.** Run `scripts/make-video.py --voices <lang>` to see the local voices for the language. Local speech comes first: macOS `say`, otherwise Piper or espeak-ng. If none speaks the language, tell the user and offer three choices: install a voice, use subtitles without a voice, or use a cloud voice they choose. A cloud voice needs their API key, and the narration leaves the machine, so ask first. Put its recordings in each scene's `audio` field.
- **Render.** Run `scripts/make-video.py <folder>/scenes.json -o <folder>/demo.mp4`, after a `--check` run to catch mistakes cheaply. It speaks each narration, holds each visual for as long as its narration, adds subtitles as a track and as `.srt` and `.vtt` files, and joins the scenes. Aim for one to three minutes. Add `--burn-subtitles` to draw them into the picture, for players that hide subtitle tracks; a font without the language's characters shows boxes or broken marks, so set `subtitleFont` if needed and look at a frame.
- **Check.** Run `scripts/verify.sh video <folder>/demo.mp4`. If you can view images, look at a few frames (`ffmpeg -ss <seconds> -i demo.mp4 -frames:v 1 frame.png`).
- **Link it.** Set `video` in the report data to the video and its `.vtt` file, rerun the report check, and open both for the user.

## 7. Hand it over

Tell the user, in their language, where the report and video are, how long the video runs, and the headline result: the status, the scenario and test counts, and the most important thing not verified. Keep the message short; the report holds the detail.
