#!/bin/bash
set -euo pipefail
export XDG_CACHE_HOME="$PWD/.local/fontcache"
for _ in $(seq 1 220); do
    if grep -q '^FILM leave 2400' .local/film_full.log; then break; fi
    sleep 3
done
grep -q '^FILM leave 2400' .local/film_full.log
[[ $(find .local/movie_frames -maxdepth 1 -name '*.jpg' -type f | wc -l) -eq 2400 ]]
python3 .local/finish_raid.py
ffmpeg -hide_banner -v warning -y -threads 3 -framerate 20 -i .local/movie_frames/%06d.jpg -i .local/raid_mix.wav \
  -vf 'crop=806:452:0:26,scale=960:540:flags=lanczos,setsar=1,eq=saturation=0.87:contrast=1.06:brightness=-0.012,vignette=0.34,drawbox=x=0:y=0:w=iw:h=22:color=0x0a1014:t=fill,drawbox=x=0:y=ih-22:w=iw:h=22:color=0x0a1014:t=fill,ass=.local/raid.ass' \
  -c:v libx264 -preset fast -crf 18 -maxrate 2350k -bufsize 4700k -pix_fmt yuv420p -threads 4 \
  -c:a aac -b:a 160k -movflags +faststart -t 120 ".local/青岬空袭_两分钟实机战斗电影.mp4"
ffprobe -v error -show_entries 'format=duration,size:stream=codec_type,codec_name,width,height,r_frame_rate,nb_frames' -of json ".local/青岬空袭_两分钟实机战斗电影.mp4"
