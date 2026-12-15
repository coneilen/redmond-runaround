#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

mkdir -p build/raw build/cards

GODOT_BIN="${GODOT_BIN:-/opt/homebrew/bin/godot}"
FPS=60
MUSIC="assets/audio/intro_theme.wav"
OUTPUT="trailer_build/redmond_trailer_final.mp4"

echo "========================================"
echo "REDMOND RUNAROUND TRAILER BUILD (44.14s)"
echo "========================================"

if [[ ! -f "$MUSIC" ]]; then
    echo "ERROR: Music file not found: $MUSIC"
    exit 1
fi

echo "=== 1. Rendering cartoon title/name/callout cards ==="
"$GODOT_BIN" --path . --script res://trailer_capture/render_cards.gd 2>&1 | tail -5

echo "=== 2. Capturing 60fps 3D gameplay shots ==="
SHOTS=(
    "01_cold_open"
    "02_world_intro"
    "03_character_rollcall"
    "04_gameplay_montage"
    "05_title_and_stinger"
)

for shot in "${SHOTS[@]}"; do
    echo "  -> Recording $shot..."
    rm -f "build/raw/${shot}.avi" "build/raw/${shot}.mp4"
    "$GODOT_BIN" --path . --write-movie "build/raw/${shot}.avi" --fixed-fps "$FPS" \
        --script res://trailer_capture/trailer_capture.gd -- --shot="$shot" 2>&1 | grep -E "Done recording|SCRIPT ERROR|ERROR:" || true

    if [[ ! -f "build/raw/${shot}.avi" ]]; then
        echo "ERROR: Failed to record $shot"
        exit 1
    fi

    # Scale to 1920x1080, encode H.264 + AAC SFX, keep clean raw MP4
    ffmpeg -y -i "build/raw/${shot}.avi" \
        -vf "scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,setsar=1" \
        -c:v libx264 -crf 18 -pix_fmt yuv420p -r 60 \
        -c:a aac -b:a 192k -ar 44100 -ac 2 \
        "build/raw/${shot}.mp4" 2>/dev/null
    rm -f "build/raw/${shot}.avi"
    echo "     converted $(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "build/raw/${shot}.mp4")s"
done

echo "=== 3. Compositing cartoon name cards & mechanic callouts ==="
ffmpeg -y -i build/raw/03_character_rollcall.mp4 \
    -i build/cards/card_colin.png \
    -i build/cards/card_hansel.png \
    -i build/cards/card_andrew.png \
    -i build/cards/card_zeke.png \
    -filter_complex "\
[0:v][1:v]overlay=0:0:enable='between(t,0.15,2.95)'[v1];\
[v1][2:v]overlay=0:0:enable='between(t,3.25,6.05)'[v2];\
[v2][3:v]overlay=0:0:enable='between(t,6.35,9.15)'[v3];\
[v3][4:v]overlay=0:0:enable='between(t,9.45,12.25)'[vout]" \
    -map "[vout]" -map 0:a \
    -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a copy \
    build/raw/03_character_rollcall_titled.mp4 2>/dev/null

ffmpeg -y -i build/raw/04_gameplay_montage.mp4 \
    -i build/cards/call_drive.png \
    -i build/cards/call_bus.png \
    -i build/cards/call_escalator.png \
    -i build/cards/call_chase.png \
    -filter_complex "\
[0:v][1:v]overlay=0:0:enable='between(t,0.15,2.95)'[v1];\
[v1][2:v]overlay=0:0:enable='between(t,3.25,6.05)'[v2];\
[v2][3:v]overlay=0:0:enable='between(t,6.35,9.15)'[v3];\
[v3][4:v]overlay=0:0:enable='between(t,9.45,12.25)'[vout]" \
    -map "[vout]" -map 0:a \
    -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a copy \
    build/raw/04_gameplay_montage_titled.mp4 2>/dev/null

ffmpeg -y -i build/raw/05_title_and_stinger.mp4 \
    -i build/cards/title_main.png \
    -filter_complex "[0:v][1:v]overlay=0:0:enable='between(t,0.20,3.60)'[vout]" \
    -map "[vout]" -map 0:a \
    -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a copy \
    build/raw/05_title_and_stinger_titled.mp4 2>/dev/null

echo "=== 4. Beat-synced final assembly + Quirky Cartoon Romp score ==="
RAW_DIR="$(cd build/raw && pwd)"
cat > trailer_build/input_list.txt << EOF
file '${RAW_DIR}/01_cold_open.mp4'
file '${RAW_DIR}/02_world_intro.mp4'
file '${RAW_DIR}/03_character_rollcall_titled.mp4'
file '${RAW_DIR}/04_gameplay_montage_titled.mp4'
file '${RAW_DIR}/05_title_and_stinger_titled.mp4'
EOF

ffmpeg -y -f concat -safe 0 -i trailer_build/input_list.txt \
    -i "$MUSIC" \
    -filter_complex "\
[0:a]volume=0.35[sfx];\
[1:a]volume=0.95[mus];\
[sfx][mus]amix=inputs=2:duration=first:dropout_transition=2[aout]" \
    -map 0:v -map "[aout]" \
    -c:v libx264 -crf 22 -pix_fmt yuv420p -movflags +faststart \
    -c:a aac -b:a 256k \
    "$OUTPUT" 2>&1 | tail -10

rm -f trailer_build/input_list.txt

echo "=== Final Output ==="
ls -lh "$OUTPUT"
ffprobe -v error -show_format -show_streams "$OUTPUT" | grep -E "codec_name|width|height|r_frame_rate|duration|bit_rate"
