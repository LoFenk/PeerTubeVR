# PeerTubeVR

**0.1.0 · Local developer preview · 12 December 2026**

[Open the download page](dist/index.html) · [Setup guide](dist/START-HERE.txt) · [CLI and protocol](ptvr-node/README.md) · [Test results](ptvr-distribution/VERIFICATION.md) · [Review](REVIEW.md)

## Play a live stream on this Mac

1. Open [PeerTubeVR.app](dist/PeerTubeVR.app) in Finder. FFmpeg with libx264 is already available on this Mac.
2. Choose **Start local node**. Under **Watch**, click **Try local demo**. This launches a separate temporary publisher with a moving pattern and tone. Camera and microphone stay off.
3. Wait for three fragments, typically about ten seconds. Select **Watch live**. In the browser, drag to look around, scroll to zoom and select **Unmute** for audio.
4. Click **Stop** in the player, then **End local demo**. To shut down the node explicitly choose **Network → Stop node**.

The app and command line use the same node. From this folder, `source ./env.sh` enables the local executables for this shell. Try `ptvr doctor`, `ptvr status` or `ptvr --help`. The app also bundles the CLI in `dist/PeerTubeVR.app/Contents/MacOS/`.

## Five independent project repositories

| Folder | Responsibility |
| --- | --- |
| [ptvr-node](ptvr-node/README.md) | Shared Rust engine, CLI and Linux-friendly relay, FFmpeg capture, peer protocol, signed receipts, SQLite ledger and browser player |
| [ptvr-desktop](ptvr-desktop/README.md) | Native Rust desktop controls shared across macOS, Windows and Linux |
| [ptvr-quest](ptvr-quest/README.md) | Standalone Quest 3 and 3S viewer with the Rust node, Kotlin, Media3 and Meta Spatial SDK |
| [ptvr-ledger](ptvr-ledger/README.md) | Four-validator CometBFT experiment, reservations, cross-publisher accounting, signed manifest import and offline proof verification |
| [ptvr-distribution](ptvr-distribution/README.md) | Local packaging, Mac bundle, checksums, static download page, build instructions and verification |

The parent Git repository tracks the guides and shell setup and ignores sibling repositories, build outputs and caches. This directory groups the repos, the design documents, `env.sh`, a local toolchain and caches in `.local-tools/`, and generated files in `dist/`. The app, site and repos have no deployment or Git remote configured here.

## Try a second computer or a Quest

Use a trusted LAN. On the broadcaster, start a **network node** with the trial credit option enabled. Select **Broadcast**, use **Test pattern** first, choose a projection and confirm public visibility. Real inputs must already be stitched for the chosen projection. The app scales the source, it cannot turn a flat webcam into a panorama.

Open a network node on the second computer, or the [Quest debug viewer](dist/PeerTubeVR-Quest-arm64-debug.apk). Wait for discovery. If needed, copy a reachable address from the broadcaster's **Network** tab and add it on the viewer. Avoid loopback addresses between machines. LAN mode listens on all IPv4 interfaces. Every stream, title, description, nickname and tag is public to connected peers. Peers can see IP addresses. Viewers can record.

Enable **Relay** on a third computer to offer upload bandwidth. The relay can run after its window closes. A paid delivery earns the relay the encoded media bytes received by the viewer. Idle time, initialization data and duplicate requests earn nothing. A relay must be directly connected to the publisher. A viewer can connect through the relay alone.

## What the credit test proves

Each publisher maintains one durable ledger for all its broadcasts. Each paid fragment debits the viewer and credits the seller by the same number of bytes. The publisher releases the decryption key to the viewer after settlement. A new wallet starts at zero by default on the CLI. The desktop offers an optional 1 GB starting grant per identity for testing. The local demo enables it on its temporary publisher.

To watch later on a different device, connect the earning desktop to the original publisher and the destination device. In **Network → Send earnings to another device**, select the publisher and match the full wallet ID displayed in the headset. Raise the cumulative total and confirm. The destination can spend those bytes with that publisher even after the relay goes offline. No secret key needs to move.

**The production 1:1 requirement is still open.** Test grants can be obtained with a new identity. A publisher controls its own database and can change it. The live player cannot spend a balance with a different publisher. The blockchain runs in a separate experiment. Wallet recovery and verified device pairing remain open. The byte transfer is an explicit allocation to another ID. It cannot prove the two devices have the same owner.

## Run the blockchain experiment

From this folder on the build Mac, run the following commands.

~~~sh
source ./env.sh
ptvr-ledger demo
~~~

This starts four temporary loopback validators. It moves 480,000 test bytes to a relay for a first feed, then spends 200,000 of those bytes on a second publisher. It checks that two validators cannot finalize new spending and that a third returning validator can restore progress. All validators run in one process with separate state and keys. Nothing is deployed.

For an integration test, run `python3 -B ptvr-ledger/tests/stream.py`. The test measures local FFmpeg deliveries and replays their signed metadata through a separate temporary chain. The chain uses synthetic wallet authorizations and has no authority over the player's keys. See [ledger guide and offline proof](ptvr-ledger/README.md).

## Current limits and next decisions

- Public live streams only. No hosted account, search service, tracker or video server. Nodes find directly reachable peers via mDNS or explicit addresses. NAT traversal, a global directory and multi-hop routing remain open.
- 360° mono, 180° mono and 180° left/right stereo. Desktop Panorama renders one eye of stereo video. The Quest build selects stereo surfaces but still needs a physical headset test. No camera calibration, automatic stitching or adaptive bitrate.
- The UI uses egui and a loopback browser player. VLC and FFplay are optional external players. This differs from the earlier Slint and embedded-player proposal.
- Use test footage on trusted networks. Keys are local files, FFmpeg is external, and decoders have no added OS sandbox. Security audits, long-running load tests, native Windows and Linux GUI checks, headset testing and production signing remain.
- The next milestone is to bind real device authorizations and proof-checked key release to the ledger. Independent validators, trusted checkpoints, durable reconciliation and witnessed initial issuance remain prerequisites for a public test.

The [MVP](MVP.md), [architecture](ARCHITECTURE.md) and [CLI contract](CLI.md) describe the intended product. The repo guides describe the code you can run now.
