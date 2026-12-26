---
name: video-prep
description: Prepare screen-recorded videos for YouTube using ffmpeg. Converts .mov to .mp4, crops the macOS menu bar, and optionally trims to a specific end time. Use when the user wants to publish a screen recording to YouTube.
origin: custom
---

# video-prep

Prepare a screen-recorded `.mov` for YouTube using ffmpeg.

## When to Activate

- User has a `.mov` (or other format) screen recording to publish
- User wants to convert, trim, or crop a video for YouTube
- User mentions "publish to YT", "prepare the video", "process the recording"

## Always Applied

1. **Convert to MP4** — `libx264` video + `aac` audio, `CRF 18`, `preset fast`, `+faststart` (enables YouTube streaming before full upload)
2. **Crop macOS menu bar** — remove top 25px (`crop=1280:695:0:25`) to hide the system menu bar from screen recordings

## Optional (ask the user)

3. **Trim** — if the user provides an end time (e.g. `9:10`), apply `-t HH:MM:SS`. Ask if not provided: *"Do you want to trim to a specific end time?"*

## Workflow

### Step 1 — Probe the input

```bash
ffprobe -v quiet -show_entries format=duration,size -show_entries stream=width,height -of json "<input>"
```

Report: duration, resolution, file size.

### Step 2 — Ask about trimming

If the user hasn't specified an end time, ask:
> "Do you want to trim the video? If yes, provide the end time (e.g. `9:10`)."

### Step 3 — Preview the crop

Extract a single frame with the crop applied and show it to the user before processing the full video:

```bash
ffmpeg -i "<input>" -vf "crop=1280:695:0:25" -frames:v 1 -update 1 "/tmp/crop-preview.jpg"
```

Confirm the crop looks right before proceeding.

### Step 4 — Process

Build the ffmpeg command from the applicable steps:

```bash
ffmpeg -i "<input>" \
  [-t HH:MM:SS] \                          # only if trimming
  -vf "crop=1280:695:0:25" \               # always: remove macOS menu bar
  -c:v libx264 -crf 18 -preset fast \      # always: h264 encode
  -c:a aac -b:a 128k \                     # always: aac audio
  -movflags +faststart \                   # always: YouTube streaming
  "<output>.mp4"
```

Name the output file descriptively (e.g. `divvy-forge-mcp-demo.mp4`) — ask the user if unclear.

### Step 5 — Verify

```bash
ffprobe -v quiet -show_entries format=duration,size -show_entries stream=width,height -of json "<output>"
```

Report final: duration, resolution, file size. Confirm trim and crop are correct.

### Step 6 — Thumbnail candidates

Extract 6 frames spread across the video duration and display them all to the user:

```bash
# Compute timestamps at ~7%, 20%, 40%, 60%, 77%, 93% of total duration
# e.g. for a 465s video: 30, 90, 180, 270, 360, 430
for t in <t1> <t2> <t3> <t4> <t5> <t6>; do
  ffmpeg -ss $t -i "<output>.mp4" -frames:v 1 "/tmp/thumb_${t}s.jpg" -y 2>/dev/null
done
```

Show all 6 frames using the Read tool (display as images). For each frame note the timestamp and briefly describe what's on screen.

Then recommend the single best thumbnail for YouTube based on:
- **Visual clarity** — text/content is legible at small size
- **Action/result visible** — shows something happening (terminal output, results, a key moment) rather than a static page
- **No sensitive info** — no passwords, tokens, personal data visible

Ask the user: *"Want me to export the thumbnail as a full-res PNG to `~/Downloads/`?"*

If yes:
```bash
ffmpeg -ss <chosen_t> -i "<output>.mp4" -frames:v 1 -q:v 1 \
  "~/Downloads/thumbnail-<output-stem>.png" -y
```

## Notes

- If input resolution is not 1280×720, adjust the crop height accordingly: `crop=W:H-25:0:25`
- CRF 18 is high quality; use CRF 23 if file size matters more than quality
- The output is 1280×694 (not standard 16:9). YouTube accepts this and letterboxes automatically. Offer to pad back to 1280×720 if the user wants clean 16:9.
