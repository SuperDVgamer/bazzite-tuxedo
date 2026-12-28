#!/bin/bash
set -ouex pipefail
cp -avf "/ctx/system_files"/. /

# 1. /opt für RPM-Pakete (tuxedo-control-center) vorbereiten
rm -rf /opt
mkdir -p /var/opt
ln -s /var/opt /opt

# 2. TUXEDO-Schlüssel importieren und Repo anlegen
TUX_BASE="https://tuxedocomputers.com"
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

# 3. Kernelmodul (akmod) & Control Center installieren
dnf5 -y copr enable darrencocco/tuxedo-drivers-kmod
KVER=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)
dnf5 install -y "kernel-devel-${KVER}" akmods akmod-tuxedo-drivers tuxedo-control-center

# 4. Kernelmodul sauber als Nutzer 'akmods' bauen
akmods --force --kernels "${KVER}"
systemctl enable tccd.service

# 5. Optional: CodeMeter-Paket einbinden
if [ -f /ctx/rpms/codemeter.rpm ]; then
    dnf5 install -y /ctx/rpms/codemeter.rpm
    systemctl enable codemeter.service
fi
