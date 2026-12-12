#!/bin/bash
set -euo pipefail
export XDG_CACHE_HOME="$PWD/.local/fontcache"
for _ in $(seq 1 170); do
 if grep -q '^AIRFILM bomber_away frames=1536' .local/airfilm_record.log; then break; fi
 if grep -qE 'Parse Error|Failed loading resource' .local/airfilm_record.log; then exit 2; fi
 sleep 3
done
grep -q '^AIRFILM bomber_away frames=1536' .local/airfilm_record.log
[[ $(find .local/airfilm_frames -maxdepth 1 -name '*.jpg' -type f | wc -l) -eq 1536 ]]
python3 .local/finish_airfilm.py
read -r w h < <(python3 -c "from PIL import Image; print(*Image.open('.local/airfilm_frames/000000.jpg').size)")
ch=$((w*9/16/2*2))
f=".local/海空交锋_战斗机缠斗与轰炸机截击.mp4"
ffmpeg -hide_banner -v warning -y -threads 3 -framerate 24 -i .local/airfilm_frames/%06d.jpg -i .local/airfilm_mix.wav \
 -vf "crop=$w:$ch:0:(ih-oh)/2,scale=1024:576:flags=lanczos,setsar=1,eq=saturation=0.9:contrast=1.04:brightness=-0.012,vignette=0.31,drawbox=x=0:y=0:w=iw:h=18:color=0x0a1014:t=fill,drawbox=x=0:y=ih-18:w=iw:h=18:color=0x0a1014:t=fill,ass=.local/airfilm.ass" \
 -c:v libx264 -preset fast -crf 18 -maxrate 2900k -bufsize 5800k -pix_fmt yuv420p -threads 4 -c:a aac -b:a 160k -movflags +faststart -t 64 "$f"
ffprobe -v error -show_entries 'format=duration,size:stream=codec_type,codec_name,width,height,r_frame_rate,nb_frames' -of json "$f"
