#!/bin/bash

set -e

# 1. Update, Upgrade and Install
sudo apt update
sudo apt upgrade -y
sudo apt install -y --no-install-recommends \
  labwc \
  wlr-randr \
  chromium \
  rpi-chromium-mods \
  seatd \
  xdg-user-dirs

# 2. Setup Kiosk Content
mkdir -pv ~/.pixel-kiosk
tar -xavf pixel-kiosk-data.tar.gz -C ~/.pixel-kiosk

# 3. Labwc Autostart – Rotate Screen
mkdir -pv ~/.config/labwc
cat << 'EOF' > ~/.config/labwc/autostart
# Rotate the output (DSI-1 or similar)
wlr-randr --output $(WAYLAND_DISPLAY=wayland-0 wlr-randr | head -n 1 | cut -d" " -f1) --transform 270 &
EOF
chmod +x ~/.config/labwc/autostart

# 4. Enable auto shell login (B2)
sudo raspi-config nonint do_boot_behaviour B2

# 5. Ensure 376MB GPU Memory
if ! grep -q "^gpu_mem=" /boot/firmware/config.txt ; then
  echo "gpu_mem=376" | sudo tee -a /boot/firmware/config.txt
else
  sudo sed -i 's/^gpu_mem=.*/gpu_mem=376/' /boot/firmware/config.txt
fi

# 6. Create .bash_profile – Startin Labwc and later Chromium
if ! grep "exec labwc" ~/.bash_profile &> /dev/null ; then
  cat << 'EOF' >> ~/.bash_profile

# Start Pixel Kiosk
if [ "$(tty)" = "/dev/tty1" ] && [ -z "$WAYLAND_DISPLAY" ]; then
    export XDG_RUNTIME_DIR=/run/user/$(id -u)
    export XDG_SESSION_TYPE=wayland
    export XDG_CURRENT_DESKTOP=labwc

    echo "B2 Login detected. Waiting for hardware..."
    # Wait for devices (touchscreen/display) to settle
    udevadm settle --timeout=15

    exec labwc &

    # Wait for Wayland socket to appear
    TIMEOUT=30
    for i in $(seq 1 $TIMEOUT); do
        if [ -e "$XDG_RUNTIME_DIR/wayland-0" ]; then
            break
        fi
        echo "${i}. Waiting for Wayland socket..."
        sleep 1
    done

    sleep 5

    WAYLAND_DISPLAY=wayland-0 chromium \
        --kiosk \
        --noerrdialogs \
        --disable-infobars \
        --ozone-platform=wayland \
        file://$HOME/.pixel-kiosk/index.html
fi
EOF
fi
