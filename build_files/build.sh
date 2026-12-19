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


# Noctalia Stack
dnf5 install -y umbriel-nightly luciole-nightly noctalia noctalia-greeter greetd

# GNOME
dnf5 install -y gnome-calculator gnome-keyring gnome-keyring-pam

# Desktop
dnf5 install -y xdg-desktop-portal xdg-desktop-portal-gtk \
  NetworkManager-wifi NetworkManager-openvpn \
  bluez pipewire pipewire-pulseaudio wireplumber \
  mesa-dri-drivers mesa-vulkan-drivers \
  xorg-x11-server-Xwayland xwayland-satellite \
  glibc-langpack-en

# APPS
dnf5 install -y flatpak code zed zathura zathura-pdf-mupdf freerdp \
  google-noto-sans-fonts ghostty tmux fastfetch



# Firewall
dnf5 install -y firewalld

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket
systemctl disable gdm
systemctl enable greetd
systemctl set-default graphical.target
systemctl enable firewalld
firewall-offline-cmd --set-default-zone=public || true


# Installazione Driver NVIDIA (se previsti dalla build)
if [ -f /tmp/akmods-rpms/ublue-os/nvidia-install.sh ]; then
    IMAGE_NAME=silverblue /tmp/akmods-rpms/ublue-os/nvidia-install.sh
fi

# Pulizia finale dnf
dnf5 clean all
rm -rf /var/cache/dnf /var/log/dnf* #/tmp/*

# Rigenerazione Initramfs
KERNEL_VERSION="$(rpm -q --queryformat='%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KERNEL_VERSION" --reproducible --add ostree \
    -f "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
