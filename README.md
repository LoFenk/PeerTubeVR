# Pepper Tube VR

Pepper Tube VR is an experimental peer-to-peer live video system for laptop webcams, 180° and 360° cameras, desktops and Meta Quest. On a trusted LAN, participating machines discover public streams, deliver video and track bandwidth without a central streaming server.

**0.1.0 · Developer preview · 13 December 2026**

[Setup guide](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/START-HERE.txt) · [CLI and protocol](https://github.com/LoFenk/ptvr-node) · [Test results](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/VERIFICATION.md) · [Review](REVIEW.md)

## Watch a live broadcast

1. Put the [node](https://github.com/LoFenk/ptvr-node) and [desktop](https://github.com/LoFenk/ptvr-desktop) repositories side by side in this workspace. Follow their build instructions, with FFmpeg and libx264 available on your PATH.
2. Open the app on each laptop. It starts on **Watch** and discovers nearby peers automatically. On one laptop, open **Broadcast**, choose a camera or **Test pattern**, confirm public visibility and click **Go live**.
3. On another laptop, click the title or preview in **Watch**. Search by title, description, nickname or tag. Click **Unmute** for audio. Drag panoramas to look around and scroll to zoom.
4. Click **Stop watching** to return to the grid. The bottom bar shows media rates and the **Relay** switch. **Details** shows transfer totals and bandwidth controls. **Network → More options → Disconnect** stops watching, broadcasting and relaying on this computer.

The desktop and command line share the same node. Try `ptvr doctor`, `ptvr status` or `ptvr --help`. Packaged macOS builds include the CLI in `Pepper Tube VR.app/Contents/MacOS/`.

**Upgrading an existing installation** keeps your wallet, credit balance and saved devices in their current profile. The `ptvr` command and `PTVR_HOME` setting are unchanged. Update scripts that launch the standalone relay to use `peppertubevr-node`.

## Five independent project repositories

| Folder | Responsibility |
| --- | --- |
| [ptvr-node](https://github.com/LoFenk/ptvr-node) | Shared Rust engine, CLI and Linux-friendly relay, FFmpeg capture, peer protocol, signed receipts, SQLite ledger and local media delivery |
| [ptvr-desktop](https://github.com/LoFenk/ptvr-desktop) | Native Rust controls and in-app video playback on macOS, Windows and Linux |
| [ptvr-quest](https://github.com/LoFenk/ptvr-quest) | Standalone Quest 3 and 3S viewer with the Rust node, Kotlin, Media3 and Meta Spatial SDK |
| [ptvr-ledger](https://github.com/LoFenk/ptvr-ledger) | Four-validator CometBFT experiment, reservations, cross-publisher accounting, signed manifest import and offline proof verification |
| [ptvr-distribution](https://github.com/LoFenk/ptvr-distribution) | Local packaging, Mac bundle, checksums, static download page, build instructions and verification |

This repository contains the design documents and workspace guide. Place each component in its own folder under `PepperTubeVR/` using the names above. The packaging scripts generate `dist/index.html` and platform archives locally. The original build machine uses `source ./env.sh` to select a cached toolchain in `.local-tools/`. Git excludes the toolchain, build outputs and component directories.

## Test the built-in cameras on several laptops

1. Put the laptops on the same trusted network. Build the node and desktop for each machine or extract the matching local package. Install FFmpeg on every laptop that broadcasts or watches video.
2. Close any older nodes. Open the current desktop app on every laptop. The app listens on all IPv4 interfaces. Allow local network access if prompted and open **Network** to check how many other devices are connected.
3. Open **Broadcast** and select the built-in camera. The app detects the video format automatically on **Go live**. The webcam preset targets 1280 × 720 at 30 fps and 3 Mbps. Keep **Optional mic** blank for silent video. Edit the title if desired, confirm public visibility and choose **Go live**.
4. Open **Watch** on each laptop. Click a title or preview from another computer once the first fragments arrive. Each node can publish and play one feed at the same time. **Stop broadcast** ends your camera feed. **Stop watching** returns to the stream list.

A viewer can stay on **Watch** without selecting a camera. The [Quest debug viewer](https://github.com/LoFenk/ptvr-quest) also supports flat feeds on a virtual screen. Use this build on all devices. Older builds lack support for free LAN sessions and previews.

**Network → Run speed test** checks one connected device, preferring a local connection. It estimates download, upload and response time. Both devices need a current build. No stream, video credit or external service is required. An internet test uses 500 KB of the monthly data allowance on each device.

If discovery fails, check local network permissions and Wi-Fi client isolation. Open **Network → Connect manually** on both machines. Copy a reachable address from one computer, paste it on the other and click **Connect**. Joining an internet swarm requires at least one reachable peer. The app remembers manually added non-loopback addresses. All broadcasts and metadata are public to connected peers, who can see IP addresses and record.

Use **Test pattern** to test without a camera. For a panoramic broadcast choose an already stitched 180° or 360° source. The Broadcast tab shows the detected format once live. Unidentified cameras use 2D.

Enable **Relay** in the bottom bar on a third computer to offer upload bandwidth. The relay can run after its window closes. A paid delivery earns the relay the encoded media bytes received by the viewer. Idle time, initialization data and duplicate requests earn nothing. A relay must be directly connected to the publisher. A viewer can connect through the relay alone.

## What the credit test proves

Each publisher maintains one durable ledger for all its broadcasts. Each paid fragment debits the viewer and credits the seller by the same number of bytes. The publisher releases the decryption key to the viewer after settlement. Each profile starts with 1 GB (1,000,000,000 bytes). The viewer records spending across publishers and restarts. Relay earnings are tied to the issuing publisher.

Direct LAN playback and all-LAN relay paths cost nothing and earn nothing. LAN media is excluded from monthly internet usage. The node prefers a verified local route, then estimates delivery time from response times and recent transfers. If a free session loses all free routes, it stops. Reopen the stream to use internet credit. A remote publisher reached through a local relay still consumes credit, and the LAN hop earns nothing.

The device transfer experiment is hidden in desktop builds. Each device keeps its own profile.

**The production 1:1 requirement is still open.** Test grants can be obtained with a new identity. A publisher controls its own database and can change it. The live player cannot spend a balance with a different publisher. The blockchain runs in a separate experiment. Wallet recovery and verified device pairing remain open. The byte transfer is an explicit allocation to another ID. It cannot prove the two devices have the same owner.

## Run the blockchain experiment

With Go 1.26 or newer, run the demo from the [ledger repository](https://github.com/LoFenk/ptvr-ledger).

~~~sh
go run ./cmd/ptvr-ledger demo
~~~

This starts four temporary loopback validators. It moves 480,000 test bytes to a relay for a first feed, then spends 200,000 of those bytes on a second publisher. It checks that two validators cannot finalize new spending and that a third returning validator can restore progress. All validators run in one process with separate state and keys. Nothing is deployed.

From the workspace root, after building the ledger and node binaries, run `python3 -B ptvr-ledger/tests/stream.py`. The test measures local FFmpeg deliveries and replays their signed metadata through a separate temporary chain. The chain uses synthetic wallet authorizations and has no authority over the player's keys. See [ledger guide and offline proof](https://github.com/LoFenk/ptvr-ledger).

## Current limits and next decisions

- Public live streams only. No hosted account, search service, tracker or video server. Nodes find directly reachable peers via mDNS or explicit addresses. NAT traversal, a global directory and multi-hop routing remain open.
- Flat 2D, 360° mono, 180° mono and 180° left/right stereo. The desktop app renders the left eye of stereo video. The Quest build selects stereo surfaces but still needs a physical headset test. No camera calibration, automatic stitching or adaptive bitrate.
- The Watch tab uses FFmpeg to decode video and audio, OpenGL to display it and miniaudio for sound. Playback starts muted. Double-click video for fullscreen and press Escape to return.
- Use test footage on trusted networks. Keys are local files, FFmpeg is external, and decoders have no added OS sandbox. Security audits, long-running load tests, native Windows and Linux GUI checks, headset testing and production signing remain.
- The next milestone is to bind real device authorizations and proof-checked key release to the ledger. Independent validators, trusted checkpoints, durable reconciliation and witnessed initial issuance remain prerequisites for a public test.

The [MVP](MVP.md), [architecture](ARCHITECTURE.md) and [CLI contract](CLI.md) describe the intended product. The repo guides describe the code you can run now.
