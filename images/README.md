# Images

## To make new images

```
ffmpeg -i $VIDEO_FILE_NAME -vf "fps=10,scale=800:-1:flags=lanczos,palettegen" palette.png
ffmpeg -i $VIDEO_FILE_NAME -i palette.png -filter_complex "fps=10,scale=800:-1:flags=lanczos[x];[x][1:v]paletteuse" output.gif
gifsicle -O3 output.gif -o output.gif
```
