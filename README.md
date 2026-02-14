# Pixel Kiosk

Pixel Kiosk is a lightweight, automated pixel art animated frame solution designed for Raspberry Pi, featuring a full-screen video slideshow with simple navigation.

## Features

- **Automatic Installation**: Single-script setup for Raspberry Pi
- **Wayland-based Kiosk Mode**: Uses Labwc window manager
- **Vertical Screen Support**: Automatic screen rotation
- **Video Slideshow**: 
  - Supports GIF to MP4 conversion
  - Full-screen video playback
  - Up/Down navigation<br>
    (The template.html state Left/Right, but the Touchscreen won't be rotated)
  - Autoplay and loop functionality

## Prerequisites

- **Hardware**: 
  * Raspberry Pi (recommended 3B or newer)
  * Raspberry Pi Touch Display 2 (7-inch)
- **Operating System**: Raspberry Pi OS Lite (Trixie or newer) (64-bit recommended)

## Project Structure

```
pixel-kiosk/
│
├── gifs/                # Source GIF files
├── build/               # Temporary build directory
├── build.sh             # Build script for processing videos
├── install.sh           # Installation script
├── template.html        # HTML template for video slideshow
└── README.md            # Project documentation
```

## Build Process

The `build.sh` script performs the following tasks:

1. Convert GIFs to 720x1280 MP4 videos
2. Generate an HTML slideshow template
3. Create installation archives

You need to put your gifs into the gif folder to build an `pixel-kiosk.tar.gz` package.

### Video Conversion Details

- **Resolution**: 720x1280 pixels
- **Codec**: H.264
- **Profile**: Main
- **Preset**: Slow
- **CRF**: 23

### Dependencies

Following packages are required for preparing the pixel art animations for the Pi:
* `coreutils`
* `findutils`
* `ffmpeg`
* `gzip`
* `sed`
* `tar`

```bash
sudo apt install --yes ffmpeg tar findutils sed coreutils gzip
```

## Installation

1. Download or scp the `pixel-kiosk.tar.gz` archive to a Raspberry Pi.
2. Extract and run the `install.sh` script:
   ```bash
   tar -xvf pixel-kiosk.tar.gz
   bash install.sh
   ```

### Dependencies

OS: Rasberry Pi OS Lite (Trixie)

Packages:
- `labwc`
- `wlr-randr`
- `chromium`
- `rpi-chromium-mods`
- `seatd`
- `xdg-user-dirs`

Note: The `install.sh` will automatically install those packages.

## System Configuration

- Automatic B2 login
- 376MB GPU memory allocation
- Wayland display rotation
- Kiosk mode chromium

## Troubleshooting

- Ensure all dependencies are installed
- Check you are running up-to-date Raspberry Pi OS Kernel
- Verify GIF/MP4 file formats
