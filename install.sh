#!/bin/bash

set -ex

VERSION=$(<VERSION)
DEB_FILE=protonmail-bridge_${VERSION}_amd64.deb

# Install dependencies
apt update
apt install -y --no-install-recommends pass ca-certificates

# Build time dependencies
apt install -y wget binutils xz-utils

# Repack deb (remove unnecessary dependencies)
mkdir deb
cd deb
wget -q "https://github.com/ProtonMail/proton-bridge/releases/download/v${VERSION%-*}/${DEB_FILE}"
ar x -v "${DEB_FILE}"
mkdir control
tar zxvf control.tar.gz -C control
sed -i "s/^Depends: .*$/Depends: libgl1, libc6, libsecret-1-0, libstdc++6, libgcc1, libfido2-1/" control/control
cd control
tar zcvf ../control.tar.gz .
cd ../
ar rcs -v "${DEB_FILE}" debian-binary control.tar.gz data.tar.gz
cd ../

# Install protonmail bridge
apt install -y --no-install-recommends "./deb/${DEB_FILE}"

# Cleanup
apt purge -y wget binutils xz-utils
apt autoremove -y
rm -rf /var/lib/apt/lists/*
rm -rf deb
