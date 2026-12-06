# th-tool from apt and dnf

Set up the repository once (see the [README](../README.md)), then:

| | Ubuntu, Debian | RHEL 9, Amazon Linux 2023 |
| --- | --- | --- |
| Install | `sudo apt install th-tool` | `sudo dnf install th-tool` (or `yum`) |
| Update | `sudo apt update && sudo apt upgrade th-tool` | `sudo dnf upgrade th-tool` |
| An older version | `sudo apt install th-tool=<version>-1` | `sudo dnf install th-tool-<version>` |
| Remove | `sudo apt remove th-tool` | `sudo dnf remove th-tool` |

```sh
th-tool eval '1 + 2'
th-tool --version
```

Since th-tool 21.36, `th-tool --version` names the jars on Maven Central (`io.github.krm-demo:th-tool:<version>`) that
the binary was built from, and the workflow run that built it. The repositories keep the last 3 versions.

The package puts the binary into `/usr/bin/th-tool`, and `LICENSE` and `NOTICE` into `/usr/share/doc/th-tool/`.
It is built from `th-tool-<version>-linux-{x64,arm64}.tar.gz` of the
[GitHub release of krm-demo/th-tool-native](https://github.com/krm-demo/th-tool-native/releases).

How the binaries are made: [krm-demo/th-tool-native](https://github.com/krm-demo/th-tool-native). Documentation of th-tool:
[krm-demo/core-utils/th-tool](https://github.com/krm-demo/core-utils/tree/main/th-tool).
