# PeerTubeVR

PeerTubeVR is an experimental peer-to-peer live video system for laptop webcams, 180° and 360° cameras, desktops and Meta Quest. On a trusted LAN, participating machines discover public streams, deliver video and track bandwidth without a central streaming server.

**0.1.0 · Developer preview · 12 December 2026**

[Setup guide](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/START-HERE.txt) · [CLI and protocol](https://github.com/LoFenk/ptvr-node) · [Test results](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/VERIFICATION.md) · [Review](REVIEW.md)

## Try the desktop demo

1. Put the [node](https://github.com/LoFenk/ptvr-node) and [desktop](https://github.com/LoFenk/ptvr-desktop) repositories side by side in this workspace. Follow their build instructions, with FFmpeg and libx264 available on your PATH.
2. Launch the desktop app. Choose **Start local node**, then **Watch → Try local demo**. A temporary publisher sends a moving pattern and tone. Camera and microphone stay off.
3. Wait for three fragments, typically about ten seconds. Select **Watch live**. In the browser, drag to look around, scroll to zoom and select **Unmute** for audio.
4. Click **Stop** in the player, then **End local demo**. Choose **Network → Stop node** to shut down the node.

The desktop and command line share the same node. Try `ptvr doctor`, `ptvr status` or `ptvr --help`. Packaged macOS builds include the CLI in `PeerTubeVR.app/Contents/MacOS/`.

## Five independent project repositories

| Folder | Responsibility |
| --- | --- |
| [ptvr-node](https://github.com/LoFenk/ptvr-node) | Shared Rust engine, CLI and Linux-friendly relay, FFmpeg capture, peer protocol, signed receipts, SQLite ledger and browser player |
| [ptvr-desktop](https://github.com/LoFenk/ptvr-desktop) | Native Rust desktop controls shared across macOS, Windows and Linux |
| [ptvr-quest](https://github.com/LoFenk/ptvr-quest) | Standalone Quest 3 and 3S viewer with the Rust node, Kotlin, Media3 and Meta Spatial SDK |
| [ptvr-ledger](https://github.com/LoFenk/ptvr-ledger) | Four-validator CometBFT experiment, reservations, cross-publisher accounting, signed manifest import and offline proof verification |
| [ptvr-distribution](https://github.com/LoFenk/ptvr-distribution) | Local packaging, Mac bundle, checksums, static download page, build instructions and verification |

This repository contains the design documents and workspace guide. Place each component in its own folder under `PeerTubeVR/` using the names above. The packaging scripts generate `dist/index.html` and platform archives locally. The original build machine uses `source ./env.sh` to select a cached toolchain in `.local-tools/`. Git excludes the toolchain, build outputs and component directories.

## Test the built-in cameras on several laptops

1. Put the laptops on the same trusted network. Build the node and desktop for each machine or extract the matching local package. Install FFmpeg on the broadcasters.
2. Choose **Set up LAN webcam** on each laptop. If a node is running, **Network → Stop node** returns to setup. The shortcut starts discovery, listens on all IPv4 interfaces and offers each new viewer 1 GB of test credit at this publisher.
3. Select the built-in camera. **2D flat** defaults to 1280 × 720 at 30 fps and a 3 Mbps target. Keep **Optional mic** blank for silent video. Edit the title if desired, confirm public visibility and choose **Go live**.
4. Open **Watch** on each laptop. After about ten seconds, choose **Watch live** on one of the other computers’ feeds. Each node can publish and play one feed at the same time. **Stop broadcast** ends your camera feed. **Stop** in the browser ends viewing.

A viewer-only laptop can use **Discover and accept peers** and **Start network node** without selecting a camera. The [Quest debug viewer](https://github.com/LoFenk/ptvr-quest) also supports flat feeds on a virtual screen. Use this build on all devices. Earlier versions reject the new 2D format.

If discovery fails, check local network permissions and Wi-Fi client isolation. Copy the broadcaster's reachable Wi-Fi or Ethernet address from **Network** and paste it into **Peer address** on the other machine. Click **Connect**. Loopback addresses only work on the same machine. All broadcasts and metadata are public to connected peers, who can see IP addresses and record.

Use **Test pattern** to test without a camera. For a panoramic broadcast choose an already stitched 180° or 360° source.

Enable **Relay** on a third computer to offer upload bandwidth. The relay can run after its window closes. A paid delivery earns the relay the encoded media bytes received by the viewer. Idle time, initialization data and duplicate requests earn nothing. A relay must be directly connected to the publisher. A viewer can connect through the relay alone.

## What the credit test proves

Each publisher maintains one durable ledger for all its broadcasts. Each paid fragment debits the viewer and credits the seller by the same number of bytes. The publisher releases the decryption key to the viewer after settlement. A new wallet starts at zero by default on the CLI. The desktop offers an optional 1 GB starting grant per identity for testing. The local demo enables it on its temporary publisher.

To watch later on a different device, connect the earning desktop to the original publisher and the destination device. In **Network → Send earnings to another device**, select the publisher and match the full wallet ID displayed in the headset. Raise the cumulative total and confirm. The destination can spend those bytes with that publisher even after the relay goes offline. No secret key needs to move.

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
- Flat 2D, 360° mono, 180° mono and 180° left/right stereo. The desktop browser renders one eye of stereo video. The Quest build selects stereo surfaces but still needs a physical headset test. No camera calibration, automatic stitching or adaptive bitrate.
- The UI uses egui and a loopback browser player. VLC and FFplay are optional external players. This differs from the earlier Slint and embedded-player proposal.
- Use test footage on trusted networks. Keys are local files, FFmpeg is external, and decoders have no added OS sandbox. Security audits, long-running load tests, native Windows and Linux GUI checks, headset testing and production signing remain.
- The next milestone is to bind real device authorizations and proof-checked key release to the ledger. Independent validators, trusted checkpoints, durable reconciliation and witnessed initial issuance remain prerequisites for a public test.

The [MVP](MVP.md), [architecture](ARCHITECTURE.md) and [CLI contract](CLI.md) describe the intended product. The repo guides describe the code you can run now.
