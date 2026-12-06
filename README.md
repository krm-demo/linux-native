# krm-demo/linux-native

[th-tool docs](https://github.com/krm-demo/core-utils/tree/main/th-tool#readme) · [core-utils](https://github.com/krm-demo/core-utils) · [th-tool-native](https://github.com/krm-demo/th-tool-native) · [homebrew-native](https://github.com/krm-demo/homebrew-native) · [scoop-native](https://github.com/krm-demo/scoop-native) · **linux-native**

Signed **apt** and **dnf** repositories with native command-line tools of [krm-demo](https://github.com/krm-demo):
single binaries made by [GraalVM native-image](https://www.graalvm.org/latest/reference-manual/native-image/),
no Java needed. They are served by GitHub Pages at https://krm-demo.github.io/linux-native.

| Tool | What it is |
| --- | --- |
| [th-tool](th-tool/README.md) | renders Thymeleaf templates (Markdown, HTML, any text) with JSON and properties as variables |

## Ubuntu, Debian (amd64, arm64)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://krm-demo.github.io/linux-native/key.gpg | sudo gpg --dearmor -o /etc/apt/keyrings/krm-demo-native.gpg
sudo curl -fsSL -o /etc/apt/sources.list.d/krm-demo-native.list https://krm-demo.github.io/linux-native/krm-demo-native.list
sudo apt update && sudo apt install th-tool
```

## RHEL 9, Rocky/Alma 9, Amazon Linux 2023 (x86_64, aarch64)

```sh
sudo curl -fsSL -o /etc/yum.repos.d/krm-demo-native.repo https://krm-demo.github.io/linux-native/krm-demo-native.repo
sudo dnf install th-tool     # or: sudo yum install th-tool
```

`yum` works the same: on RHEL 9 it is `dnf` under its old name, and reads the same `.repo` file. The tests install
with `yum` on Red Hat UBI 9 and with `dnf` on Amazon Linux 2023.

The binaries need glibc 2.34 or newer: Ubuntu 22.04+, Debian 12+, RHEL 9+, Amazon Linux 2023. There are no
packages for Amazon Linux 2 or RHEL 8.

## The signing key

[`key.gpg`](key.gpg) is the key that also signs the jars of krm-demo on Maven Central
(fingerprint `10D6 1A25 CC41 F8A2 532A  4E29 0436 EE14 6A37 2544`). It signs the apt `Release` file, the dnf
`repomd.xml` and every `.rpm`.

## How the repositories are made

Nobody edits the `gh-pages` branch by hand. Every 30 minutes the workflow in [`.github/workflows`](.github/workflows)
looks at the latest release of [krm-demo/th-tool-native](https://github.com/krm-demo/th-tool-native) (the native
binaries). When it is newer than the last line of [`versions.txt`](versions.txt), it:

1. builds `.deb` and `.rpm` packages ([nfpm](https://nfpm.goreleaser.com)) from the Linux archives of the release,
   after checking their SHA-256, for the new version and the last ones in `versions.txt` (3 in all);
2. builds and signs the apt and dnf repositories ([`scripts/site.sh`](scripts/site.sh));
3. installs the tool with `apt` (Ubuntu 22.04, 24.04) and `dnf` (UBI 9, Amazon Linux 2023), on x64 and arm64, from
   the new site served locally;
4. only then force-pushes `gh-pages` (no history of old packages) and commits `versions.txt`.

After publishing, the workflow creates a release `th-tool-<version>` here, with what was tested and the run:
**Watch → Custom → Releases** on this repository to get an e-mail for every version that reaches this channel.

Secrets of this repository: `GPG_SIGNING_KEY` (base64 of the exported secret key) and `GPG_PASSPHRASE`.

## Other channels

- every system, and how the binaries are built and checked: [krm-demo/th-tool-native](https://github.com/krm-demo/th-tool-native) (`install.sh`, archives)
- macOS and Linux: [krm-demo/homebrew-native](https://github.com/krm-demo/homebrew-native) (`brew install`)
- Windows: [krm-demo/scoop-native](https://github.com/krm-demo/scoop-native) (`scoop install`)

## th-tool itself

What th-tool does, its commands, templates and examples, and the JVM version through JBang:
[krm-demo/core-utils → th-tool](https://github.com/krm-demo/core-utils/tree/main/th-tool#readme). Its sources and
issues are there too.
