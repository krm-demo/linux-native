#!/usr/bin/env bash
# Builds the GitHub Pages site (the apt and dnf repositories) from the packages of scripts/th-tool-packages.sh:
#   scripts/site.sh build/packages site https://krm-demo.github.io/linux-native
# The apt Release and the dnf repomd.xml are signed by the default key of gpg (GPG_PASSPHRASE in the environment).
set -euo pipefail
PKGS=$1
SITE=$2
URL=$3
rm -rf "$SITE"
mkdir -p "$SITE/apt/pool/main/t/th-tool" "$SITE/rpm/x86_64" "$SITE/rpm/aarch64"
# up to 3 tries: a fresh gpg-agent now and then refuses the loopback passphrase once
sign() {
  local attempt
  for attempt in 1 2 3; do
    gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASSPHRASE" "$@" && return 0
    echo "try $attempt: gpg failed, restarting gpg-agent" >&2; gpgconf --kill gpg-agent; sleep 5
  done
  return 1
}

cp key.gpg "$SITE/key.gpg"
touch "$SITE/.nojekyll"

# apt: one suite "stable", component "main", for amd64 and arm64
cp "$PKGS"/*.deb "$SITE/apt/pool/main/t/th-tool/"
(
  cd "$SITE/apt"
  for arch in amd64 arm64; do
    dir="dists/stable/main/binary-$arch"
    mkdir -p "$dir"
    apt-ftparchive --arch "$arch" packages pool > "$dir/Packages"
    gzip -9kn "$dir/Packages"
  done
  apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=krm-demo \
    -o APT::FTPArchive::Release::Label=krm-demo-native \
    -o APT::FTPArchive::Release::Suite=stable \
    -o APT::FTPArchive::Release::Codename=stable \
    -o APT::FTPArchive::Release::Architectures="amd64 arm64" \
    -o APT::FTPArchive::Release::Components=main \
    -o APT::FTPArchive::Release::Description="Native command-line tools of krm-demo" \
    release dists/stable > dists/stable/Release
  sign --clearsign -o dists/stable/InRelease dists/stable/Release
  sign --armor --detach-sign -o dists/stable/Release.gpg dists/stable/Release
)
cat > "$SITE/krm-demo-native.list" <<LIST
deb [signed-by=/etc/apt/keyrings/krm-demo-native.gpg] $URL/apt stable main
LIST

# dnf: one repository for x86_64 and aarch64
for f in "$PKGS"/*.rpm; do
  case $f in *.x86_64.rpm) cp "$f" "$SITE/rpm/x86_64/" ;; *.aarch64.rpm) cp "$f" "$SITE/rpm/aarch64/" ;; esac
done
createrepo_c --quiet "$SITE/rpm"
sign --armor --detach-sign -o "$SITE/rpm/repodata/repomd.xml.asc" "$SITE/rpm/repodata/repomd.xml"
cat > "$SITE/krm-demo-native.repo" <<REPO
[krm-demo-native]
name=Native command-line tools of krm-demo
baseurl=$URL/rpm
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=$URL/key.gpg
REPO

# a page for people who open the URL
versions=$(ls "$SITE/apt/pool/main/t/th-tool" | sed -n 's/^th-tool_\(.*\)-1_amd64.deb$/\1/p' | sort -Vr | paste -sd, - | sed 's/,/, /g')
cat > "$SITE/index.html" <<HTML
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>krm-demo/linux-native</title>
<style>body{font:16px/1.5 system-ui,sans-serif;max-width:52rem;margin:2rem auto;padding:0 1rem}pre{background:#f4f4f4;padding:.75rem;overflow-x:auto}</style>
</head>
<body>
<h1>krm-demo/linux-native</h1>
<p>apt and dnf repositories with native command-line tools of
<a href="https://github.com/krm-demo">krm-demo</a>. Sources and instructions:
<a href="https://github.com/krm-demo/linux-native">github.com/krm-demo/linux-native</a>.</p>
<p>th-tool versions here: $versions</p>
<h2>Ubuntu, Debian (amd64, arm64)</h2>
<pre>sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL $URL/key.gpg | sudo gpg --dearmor -o /etc/apt/keyrings/krm-demo-native.gpg
sudo curl -fsSL -o /etc/apt/sources.list.d/krm-demo-native.list $URL/krm-demo-native.list
sudo apt update &amp;&amp; sudo apt install th-tool</pre>
<h2>RHEL 9, Rocky/Alma 9, Fedora, Amazon Linux 2023 (x86_64, aarch64)</h2>
<pre>sudo curl -fsSL -o /etc/yum.repos.d/krm-demo-native.repo $URL/krm-demo-native.repo
sudo dnf install th-tool</pre>
</body>
</html>
HTML
find "$SITE" -type f | sort
