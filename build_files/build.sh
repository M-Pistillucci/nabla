#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# Repo Terra
dnf5 install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

# VS Code
rpm --import https://packages.microsoft.com/keys/microsoft.asc
cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

# GNOME minimale e base desktop
dnf install -y gdm gnome-shell gnome-session-wayland-session \
  gnome-control-center nautilus ptyxis gnome-keyring \
  xdg-desktop-portal-gnome xdg-desktop-portal-gtk \
  NetworkManager-wifi bluez pipewire-pulseaudio wireplumber \
  mesa-dri-drivers xorg-x11-server-Xwayland flatpak

# Umbriel, Noctalia e app
dnf install -y umbriel-nightly noctalia code zed \
  zathura zathura-pdf-mupdf freerdp

# Desktop
dnf5 install -y noctalia umbriel-nightly luciole-nightly noctalia-greeter greetd

# RDP
dnf5 install -y freerdp

# Componenti che servono a un desktop
dnf5 install -y mesa-dri-drivers mesa-vulkan-drivers \
    pipewire pipewire-pulseaudio wireplumber \
    xwayland-satellite \
    NetworkManager-wifi NetworkManager-openvpn google-noto-sans-fonts kitty ghostty tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket
systemctl enable gdm
systemctl set-default graphical.target
