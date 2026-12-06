#!/bin/sh
# Installs th-tool from the dnf repository at $1 the way th-tool/README.md tells (as root, in a container):
#   docker run --rm --network host -v "$PWD/scripts:/s:ro" amazonlinux:2023 sh /s/test-dnf.sh http://localhost:8000 21.37.1
set -eux
URL=$1
VERSION=$2
# the site was built for its public URL: here it is served at $URL
PUBLIC=https://krm-demo.github.io/linux-native
curl -fsSL -o /etc/yum.repos.d/krm-demo-native.repo "$URL/krm-demo-native.repo"
sed -i "s|$PUBLIC|$URL|g" /etc/yum.repos.d/krm-demo-native.repo
cat /etc/yum.repos.d/krm-demo-native.repo
dnf install -y th-tool
rpm -q th-tool
rpm -qi th-tool | grep -i "^Signature"
test "$(th-tool eval '1 + 2')" = 3
th-tool --version
th-tool --version | head -1 | grep -F "th-tool $VERSION (native binary"
