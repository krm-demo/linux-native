#!/bin/sh
# Installs th-tool from the apt repository at $1 the way th-tool/README.md tells (as root, in a container):
#   docker run --rm --network host -v "$PWD/scripts:/s:ro" ubuntu:24.04 sh /s/test-apt.sh http://localhost:8000 21.37.1
set -eux
URL=$1
VERSION=$2
# the site was built for its public URL: here it is served at $URL
PUBLIC=https://krm-demo.github.io/linux-native
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl gpg ca-certificates > /dev/null
install -d -m 0755 /etc/apt/keyrings
curl -fsSL "$URL/key.gpg" | gpg --dearmor -o /etc/apt/keyrings/krm-demo-native.gpg
curl -fsSL -o /etc/apt/sources.list.d/krm-demo-native.list "$URL/krm-demo-native.list"
sed -i "s|$PUBLIC|$URL|g" /etc/apt/sources.list.d/krm-demo-native.list
cat /etc/apt/sources.list.d/krm-demo-native.list
apt-get update
apt-get install -y th-tool
test "$(th-tool eval '1 + 2')" = 3
th-tool --version
th-tool --version | head -1 | grep -F "th-tool $VERSION (native binary"
