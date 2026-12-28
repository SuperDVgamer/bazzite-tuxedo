#!/bin/bash
set -ouex pipefail
cp -avf "/ctx/system_files"/. /

# TUXEDO-Schlüssel importieren und Repo anlegen
TUX_BASE="https://rpm.tuxedocomputers.com/fedora/45"
rpm --import "${TUX_BASE}/0x54840598.pub.asc"
cat << EOF > /etc/yum.repos.d/tuxedo.repo
[tuxedo]
name=TUXEDO
baseurl=${TUX_BASE}/x86_64/base
enabled=1
gpgcheck=1
gpgkey=${TUX_BASE}/0x54840598.pub.asc
excludepkgs=tuxedo-drivers
EOF

# Kernelmodul (akmod) und Control Center installieren
dnf5 -y copr enable darrencocco/tuxedo-drivers-kmod
KVER=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)
dnf5 install -y "kernel-devel-${KVER}" akmods akmod-tuxedo-drivers tuxedo-control-center
akmods --force --kernels "${KVER}"
systemctl enable tccd.service

# Optional: CodeMeter-Paket einbinden
if [ -f /ctx/rpms/codemeter.rpm ]; then
    dnf5 install -y /ctx/rpms/codemeter.rpm
    systemctl enable codemeter.service
fi
