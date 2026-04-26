#!/bin/bash

echo "Initiating ScholarVault System Deployment..."

echo "Requesting Storage Permissions. Please accept the prompt on your screen."
termux-setup-storage
sleep 5

echo "Updating Host Repositories and Installing Core Subsystems..."
pkg update -y && pkg upgrade -y
pkg install x11-repo termux-x11-nightly proot-distro pulseaudio wget -y

echo "Deploying Debian Container..."
proot-distro install debian

echo "Injecting ScholarVault Python Suite into Debian Filesystem..."
cat << 'EOF' > $PREFIX/var/lib/proot-distro/installed-rootfs/debian/root/scholar_suite.py
import tkinter as tk
from tkinter import ttk, filedialog, messagebox
import fitz
import os
import subprocess

# ... [INSERT YOUR ENTIRE SCHOLARVAULT PYTHON CODE HERE] ...
# Replace this comment block with the full Python code generated previously.

if __name__ == "__main__":
    app = ScholarVaultSuite()
    app.mainloop()
EOF

echo "Executing Non-Interactive Desktop Installation within Debian..."
proot-distro login debian --shared-tmp -- env DEBIAN_FRONTEND=noninteractive bash -c "apt update && apt upgrade -y && apt install --no-install-recommends lxqt-core pcmanfm-qt picom plank fonts-roboto python3 python3-tk python3-pil python3-numpy python3-matplotlib qterminal python3-fitz -y && echo 'export MOZ_USE_XINPUT2=1' >> /root/.bashrc && echo 'export QT_AUTO_SCREEN_SCALE_FACTOR=1' >> /root/.bashrc"

echo "Constructing Automated Boot Sequence..."
cat << 'EOF' > ~/start_desktop.sh
#!/bin/bash
am start -n com.termux.x11/com.termux.x11.MainActivity
sleep 1
termux-x11 :0 &
sleep 2
proot-distro login debian --shared-tmp -- bash -c "export DISPLAY=:0 && picom -b && plank & startlxqt"
EOF

chmod +x ~/start_desktop.sh
echo "alias joy='~/start_desktop.sh'" >> ~/.bashrc

echo "Deployment Complete. Restart your Termux app, then type 'joy' to launch the environment."
