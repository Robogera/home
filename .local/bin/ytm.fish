#!/bin/fish

yt-dlp --proxy "socks5h://127.0.0.1:10901" -x --audio-format mp3 \
  --embed-metadata --embed-thumbnail --convert-thumbnails jpg \
  --ppa "ThumbnailsConvertor+ffmpeg_o:-c:v mjpeg -vf crop=ih:ih" \
  -o "%(artist,uploader)s - %(track,title)s.%(ext)s" \
  $argv[1]
