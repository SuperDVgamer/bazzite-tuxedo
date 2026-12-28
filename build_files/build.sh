#!/bin/bash
set -ouex pipefail
cp -avf "/ctx/system_files"/. /



# 1. TUXEDO-Schlüssel importieren und Repo anlegen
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

# 2. Passende Kernel-Header für den Bazzite-Kernel & akmods installieren
dnf5 -y copr enable darrencocco/tuxedo-drivers-kmod
KVER=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core | head -n 1)
dnf5 install -y /var/tmp/kernel-rpms/kernel-devel-*.rpm akmods
rm -rf /var/tmp/kernel-rpms

# 3. Treiber-Pakete installieren & Kernelmodul bauen
dnf5 download tuxedo-drivers akmod-tuxedo-drivers
rpm -ivh --nodeps --noscripts --nosignature tuxedo-drivers-*.rpm akmod-tuxedo-drivers-*.rpm
rm -f tuxedo-drivers-*.rpm akmod-tuxedo-drivers-*.rpm
akmods --force --kernels "${KVER}" || { cat /var/cache/akmods/tuxedo-drivers/*.failed.log; exit 1; }


# 4. DANACH TUXEDO Control Center installieren (Abhängigkeit ist jetzt erfüllt!)
dnf5 install -y tuxedo-control-center
systemctl enable tccd.service

# 5. Optional: CodeMeter-Paket einbinden
if [ -f /ctx/rpms/codemeter.rpm ]; then
    dnf5 install -y /ctx/rpms/codemeter.rpm
    systemctl enable codemeter.service
fi
