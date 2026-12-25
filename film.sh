#!/bin/sh
# film.sh -- makes a video of one of these programs, to play on a TV.
#
#     ./film.sh reef             video/reef.mp4, the usual length
#     ./film.sh reef 60          a minute of it
#     ./film.sh reef 60 a.mp4    the same, by another name
#
# 1920 by 1080, 60 pictures a second, H.264 in an .mp4, at the best
# quality whatever the card's speed. It needs ffmpeg. The sound track is
# silent: some players will not take a video that has none.
set -e
cd "$(dirname "$0")"
name=$1
case $name in
    xmastree)  length=168 ;;    # every way of lighting the lamps, twice
    fireworks) length=179 ;;    # the whole show
    discoball) length=180 ;;    # every place of the camera, twice
    reef)      length=220 ;;    # every mood, twice
    balloons)  length=182 ;;    # a whole day, and the next sunrise
    *) echo "usage: ./film.sh xmastree|fireworks|discoball|reef|balloons [SECONDS [FILE.mp4]]" >&2; exit 1 ;;
esac
length=${2:-$length}
case $length in ''|*[!0-9]*) echo "film.sh: a whole number of seconds, not '$length'" >&2; exit 1 ;; esac
[ "$length" -ge 5 ] || { echo "film.sh: five seconds or more" >&2; exit 1; }
[ -x "./$name" ] || { echo "film.sh: build it first: cobc -o $name $name.cb" >&2; exit 1; }
file=${3:-video/$name.mp4}
mkdir -p "$(dirname "$file")"
"./$name" film "$length" | ffmpeg -hide_banner -loglevel error -y \
    -f rawvideo -pix_fmt rgba -s 1920x1080 -r 60 -i - \
    -f lavfi -i anullsrc=r=48000:cl=stereo -t "$length" \
    -vf "vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p,fade=t=in:d=1,fade=t=out:st=$((length - 3)):d=3" \
    -c:v libx264 -preset "${PRESET:-veryfast}" -crf 18 -maxrate 24M -bufsize 30M -profile:v high -level 4.2 -g 60 \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
    -c:a aac -b:a 128k -movflags +faststart "$file"
ls -lh "$file" | awk '{ print $9 ": " $5 }'
