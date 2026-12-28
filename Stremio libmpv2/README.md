# Stremio for libmpv2

Stremio's official `.deb` needs `libmpv1`, which newer versions of Linux Mint and Ubuntu no longer have. This compiles Stremio from [its source](https://github.com/Stremio/stremio-shell) against `libmpv2` instead, so nothing has to be patched afterwards.

| System | File to download |
|---|---|
| Linux Mint 27 (Ubuntu 26.04) | `stremio_..._ubuntu26.04_amd64.deb` |
| Linux Mint 22 (Ubuntu 24.04) | `stremio_..._ubuntu24.04_amd64.deb` |

## Install

1. Download the file for your system from [Releases](../../../releases).
2. Run `sudo apt install ./stremio_*_ubuntu26.04_amd64.deb` in the download folder.

You need to be online while installing: Stremio's streaming server (`server.js`) is closed source, so it isn't included here. The package downloads it from Stremio and checks it. If that fails, run `sudo /opt/stremio/get-server` later.

Installing a new version doesn't touch your Stremio login or settings.

## How it is automated

The [workflow](../.github/workflows/stremio-libmpv2.yml) runs on GitHub every Monday. If Stremio or its server has a new version, it compiles both packages, installs each one in a clean system, checks that Stremio starts, and publishes them under Releases. If any check fails, nothing is published.

To run it yourself, open **Actions → Stremio (libmpv2) → Run workflow**. GitHub pauses scheduled workflows after 60 days without activity in the repo; the Actions page then shows a button to turn it back on.

## Build it on your own computer

With Docker installed, from this folder:

```bash
docker run --rm -v "$PWD:/w" -w /w ubuntu:26.04 ./build.sh out
docker run --rm --shm-size=1g -v "$PWD:/w:ro" -w /w ubuntu:26.04 bash -c './test.sh out/*.deb'
```

Unofficial, and not connected to Stremio. Stremio's desktop app is licensed under GPL-3.0.
