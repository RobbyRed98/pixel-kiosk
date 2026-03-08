#!/bin/bash

GIFS_DIR="gifs"
BUILD_DIR="build"
BUILD_DATA_DIR="$BUILD_DIR/data"

INSTALL_ARCHIVE="pixel-kiosk.tar.gz"
DATA_ARCHIVE="pixel-kiosk-data.tar.gz"

cleanup () {
    rm build -r
    find "$GIFS_DIR" -name "*.mp4" -delete
    rm $DATA_ARCHIVE
}

cleanup

mkdir -p $BUILD_DIR $BUILD_DATA_DIR

echo "Generating 720x1280 mp4s from gifs"
cd gifs 
find . -maxdepth 1 -type f -iname "*.gif" -exec sh -c 'file="{}"; basename="${file%.*}"; ffmpeg -i "$file" -vf "scale='\''if(gt(a,1280/720),-1,1280)'\'':'\''if(gt(a,1280/720),720,-1)'\'',crop=1280:720" -c:v libx264 -profile:v main -level:v 4.0 -preset slow -crf 23 -pix_fmt yuv420p -c:a copy "${basename}.mp4"' \;
cd -
mv gifs/*mp4 "$BUILD_DATA_DIR"
echo "Generated gifs."


TEMPLATE="template.html"
OUTPUT="$BUILD_DIR/index.html"
TMP_VIDEOS="$BUILD_DIR/videos.tmp"

echo "Filling HTML template..."
> $TMP_VIDEOS
INDEX=0

while IFS= read -r file; do
    CLEAN_PATH="${file#$BUILD_DIR/}"
    CLASS=$([ $INDEX -eq 0 ] && echo "" || echo "hidden")
    echo "        <video src=\"$CLEAN_PATH\" data-index=\"$INDEX\" class=\"$CLASS\" autoplay loop muted></video>" >> "$TMP_VIDEOS"
    ((INDEX++))
done < <(find "$BUILD_DATA_DIR" -maxdepth 1 -type f -name "*.mp4" | sort)

sed "/<!-- CLIPS -->/{
  r $TMP_VIDEOS
  d
}" "$TEMPLATE" > $OUTPUT

rm $TMP_VIDEOS
echo "Filled HTML template."

echo "Packing the data archive..."
cd $BUILD_DIR
tar -cavf ../$DATA_ARCHIVE *
cd -
echo "Packed the data archive."

echo "Packing the install archive..."
tar -cavf $INSTALL_ARCHIVE $DATA_ARCHIVE install.sh README.md
echo "Packing the install archived."
