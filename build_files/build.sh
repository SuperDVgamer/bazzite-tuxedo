#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
dnf5 install -y tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket

# TUXEDO Repository hinzufügen
cat << 'EOF' > /etc/yum.repos.d/tuxedo.repo
[tuxedo]
name=TUXEDO Computers
baseurl=https://tuxedocomputers.com
enabled=1
gpgcheck=1
gpgkey=https://tuxedocomputers.com
EOF

# TUXEDO Treiber & Control Center installieren
dnf5 install -y tuxedo-drivers tuxedo-control-center

# CodeMeter Runtime (64-Bit RPM) herunterladen und installieren
curl -Lo /tmp/codemeter.rpm "https://www.wibu.com/support/user/user-software/file/download/18676.html?tx_wibudownloads_downloadlist%5BdirectDownload%5D=directDownload&tx_wibudownloads_downloadlist%5BuseAwsS3%5D=0&cHash=8dba7ab094dec6267346f04fce2a2bcd"
dnf5 install -y /tmp/codemeter.rpm
rm -f /tmp/codemeter.rpm

# CodeMeter Hintergrunddienst aktivieren
systemctl enable codemeter.service

# TUXEDO Dienst aktivieren
systemctl enable tccd.service
