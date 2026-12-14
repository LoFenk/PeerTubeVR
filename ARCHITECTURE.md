# Pepper Tube VR architecture

> This is the target design. The [developer preview](README.md) uses a publisher-local test ledger, egui and an embedded FFmpeg player. The separate [ledger lab](https://github.com/LoFenk/ptvr-ledger) exercises four local CometBFT validators. See [the verification report](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/VERIFICATION.md) for tested behavior.

**Proposed MVP · 12 December 2026** · [Product and rollout](MVP.md) · [CLI contract](CLI.md)

The first complete demonstration is a live camera in one home, two ordinary computers distributing its video, and a desktop and Quest watching from other networks. One relay earns enough to watch another broadcast later. Turn that computer off, spend the balance from its paired Quest, and repeat with the download site offline.

## 1. What users can do

Every live stream is public from the moment the broadcaster goes live. Anyone can publish, browse, search or relay at zero balance. Every viewer follows the same 1:1 bandwidth rule, regardless of who publishes. There are no invitations, audience lists, rooms, group keys, subscriptions or unlisted links. A stream ID identifies the broadcast and carries no special permission.

“Live” lasts while the broadcaster is transmitting. Stop removes the listing and ends future key releases. A crash ages out automatically. A short playback buffer handles network delay. There is no replay library. Peers can only list broadcasts they have learned about, and a listing cannot guarantee an available route or enough upload capacity.

**One Rust core, four app builds and a CLI.** An ordinary relay runs without a graphical session, camera permission, player, decoder or full blockchain. The site holds binaries, release signatures and instructions. No project-hosted login, tracker, API, search index, video origin or wallet service is on the live path.

## 2. What runs where

~~~text
                   Windows / macOS / Linux
    Desktop controls (Slint)       ptvr CLI / headless service
                    └──────────────┬──────────────┘
                          local commands + events
                                   │
 Camera → FFmpeg worker ───→ Rust node ───→ native player worker → display
           encoded fMP4        │    │         unlocked fMP4
                               │    └───── credit requests and proofs
               public P2P      │                      │
                 network       │            volunteer ledger nodes
          ┌────────────────────┼──────────┐     CometBFT + rules
          │                    │          │
   relay-only PC       other publishers   Quest app
   ciphertext cache    and viewers        Rust client → Media3 → XR surface
~~~

| Component | Owns | Boundary |
| --- | --- | --- |
| Node | Tokio tasks, peer connections, scheduling, signed announcements, bandwidth counters, wallet policy and proof verification | One per local user. Runs after the window closes only with consent. Camera, publication, viewing and relay are separately controlled. |
| Native desktop and CLI | The same commands, search results, progress events and errors | Rust with [Slint](https://slint.dev/desktop) for controls. No video pixels in the UI event queue. A player window may own its own rendering surface. |
| Capture worker | Device selection, preview, hardware encoding, audio sync, fragmentation | Start only for preview or explicit publishing. Pass fixed options to FFmpeg. No wallet secrets, network destinations or peer-supplied command lines. |
| Player worker | Decode, clock, projection, look-around, audio, fullscreen and recenter | Receives the selected format and unlocked compressed stream over a bounded pipe. No authority to spend. Playback exit cancels further purchases. |
| Quest 3 / 3S | Kotlin UI, Meta Spatial SDK, Media3 and the same Rust protocol, search and wallet code | Embed as a library via [UniFFI](https://mozilla.github.io/uniffi-rs/) for control. Read compressed bytes in chunks via a local data source. No desktop dependency after pairing, relay duty or validator. |
| Optional ledger process | Validating the shared balance history and serving verifiable state | Ordinary clients verify proofs. A desktop or CLI can also run a full replica. Only the initial four designated validator keys vote. |

Keep the control and video interfaces separate. Version local requests as `{version, id, method, params}` with bounded responses and events. Mutations use idempotency IDs. Use a per-user Unix socket in a protected directory or a local-only [Windows named pipe with an explicit user ACL](https://learn.microsoft.com/en-us/windows/win32/ipc/named-pipe-security-and-access-rights). Check the caller, reject remote connections and keep privileged operations behind local wallet unlock. Same-user malware remains a risk. Do not expose a localhost wallet server.

### Repository boundaries

One Cargo workspace keeps protocol changes, test fixtures and releases together. Start with modules inside these boundaries. Extract additional crates only where separate builds or privileges require them.

~~~text
apps/desktop/      Slint UI and platform integration
apps/cli/          ptvr commands, service entry point and JSON output
apps/quest/        Kotlin, Media3, Spatial SDK and Rust bindings
crates/protocol/   Bounded wire types, signatures and compatibility fixtures
crates/core/       Discovery, live index, scheduler, cache and counters
crates/wallet/     Delegation, spending limits, ledger client and verification
workers/media/     FFmpeg capture and one selected desktop playback backend
ledger/            Deterministic credit rules and optional CometBFT integration
tests/             Media fixtures, network faults, accounting and resource tests
site/              Static downloads and installation instructions
~~~

## 3. Find a public broadcast

Use [rust-libp2p](https://github.com/libp2p/rust-libp2p) with authenticated QUIC connections and encrypted TCP fallback. Start with cached contacts, local discovery and a small set of independently run public peer addresses bundled with releases. Accept a manual peer address for recovery. Peer addresses convey no publishing or viewing rights. A new installation with no reachable contact must report that condition. An empty network and an empty catalogue are different states.

Try direct paths first. Use [AutoNAT, circuit introductions and hole punching](https://docs.libp2p.io/concepts/hole-punching) where useful. Restrict circuit services to bounded setup traffic. If both endpoints can dial a reachable media volunteer, that volunteer can carry encrypted segments and sealed control messages. If no path works, show a connection error. Do not depend on public IPFS infrastructure or silently use a hosted relay.

### One live directory

On join, request bounded pages of fresh signed records from several peers. Merge later changes over one versioned GossipSub topic. Keep media out of gossip. Start with a 20-second heartbeat and a 60-second signed lease. Relaying a record cannot extend it. Sign each revision, including a final stop. Retain the highest revision and stop marker past the maximum old lease plus clock tolerance. Reject stale, conflicting, far-future or overlong leases. Restart a broadcast under a new random session ID.

| Record | Minimum fields | Rule |
| --- | --- | --- |
| Wallet profile | Wallet public key, optional nickname, revision, signature | A wallet signs its display name. Attach it to announcements. Nicknames are mutable, non-unique and off-chain. Always show a short wallet fingerprint with the name. |
| Live announcement | Network and version, stream ID, publisher wallet, authorized session key, peer ID, revision, issued time, expiry, title, description, tags, format and nominal bitrate | Verify wallet delegation and publisher signature before indexing. Bind the stream ID to the wallet and a fresh session nonce. Text edits keep the stream ID. Format changes start a new session. |
| Segment manifest | Stream ID, sequence, window number, time, duration, initialization hash, exact media byte count, ciphertext digest, key commitment, publisher signature | Delivered only to participating peers. Bind to the signed format. Never follow a URL or path supplied by a publisher. |

Proposed wire limits are **4 KiB per announcement**, 160 UTF-8 bytes for title, 1,024 for description, 48 for nickname and eight tags of 32 bytes each. Require a nonempty title and treat all text as inert. Reject unsafe controls, escape terminal output, normalize searchable text consistently and deduplicate tags. Verify signatures over the original deterministic encoding before normalization.

**Search stays on each device.** Use in-memory [SQLite FTS5](https://www.sqlite.org/fts5.html) over title, description, tags and nickname, with an exact tag table and projection/layout filters. Intersect bounded, quoted literal terms. Bind parameters and keep query operators out of user input. Sort by relevance then stream ID for stable ties. Filter expiry on read, update both indexes atomically, and evict expired rows. Search terms never leave the device. No global nickname registry or indexing service.

Start with 50 results per page, a 1,000-record local ceiling and explicit partial-results status. Rate-limit per peer and publisher with a global verification budget. Reserve capacity for established live sessions. Multiple fake wallets can still crowd the index. Measure that pressure before adding more complex discovery.

### How a spare computer gets work

1. A volunteer sends a short-lived capacity offer to connected peers. It includes the relay peer ID, authenticated contact route, available upload and download rates, remaining slots and expiry. Renew while enabled and withdraw on pause, sleep or reaching a cap. Keep these offers separate from the public stream index.
2. The publisher requests a bounded candidate list from its neighbors. It checks a few routes and gives a small first assignment to a new volunteer. Prefer observed delivery rates over advertised speeds. Rotate eligible peers with similar performance so new wallets have a chance to earn.
3. Selecting a listing opens an authenticated connection to the publisher using its peer ID and discovered routes. The viewer checks format support, available capacity and expected cost before reserving credit. The publisher sends a short-lived signed assignment binding the stream, segment range, approved relay, viewer, reservation and byte ceiling. The viewer verifies the same assignment.
4. Start with one segment per request on independent transport streams. Cancel slow requests at their deadlines. Reassign work when a volunteer leaves and stop accepting new viewers before the existing audience starts stalling. Without viewers the node exchanges only control traffic.

## 4. Get the picture right

Separate **coverage** from **eye layout**. Both a mono sphere and a stereo hemisphere can arrive as 3840 × 1920. Choosing from dimensions alone would show half the world to each eye in one of those cases.

| Required input | Example encoded size | Desktop | Quest |
| --- | --- | --- | --- |
| 360° equirectangular, mono | 3840 × 1920 | Pan around the sphere, wrap at the seam | Full sphere, same image in both eyes |
| 180° half-equirectangular, mono | 1920 × 1920 | Look within the front hemisphere | Front hemisphere, neutral background behind |
| 180° half-equirectangular, stereo left/right | 3840 × 1920, two square eyes | Render the left eye with look-around | Split left first, map one image per eye, no rear wrap |

Require stitched or already projected video from a camera, vendor software or virtual camera. Select the microphone separately. Preview orientation and eye order locally. Reject unsupported input with a clear message before advertising it. Raw lens calibration, spatial stitching, stereo 360°, positional video and multiple renditions can wait.

### Capture once

Use [FFmpeg device inputs](https://ffmpeg.org/ffmpeg-devices.html) for AVFoundation, DirectShow and V4L2, with platform audio. Try hardware H.264 and a bounded software fallback. Accept passthrough only for a verified compatible stream with suitable keyframes and timestamps. Start at 30 fps, 8-bit 4:2:0, AAC-LC stereo at 48 kHz and approximately 12 Mbps total. Compare 8 and 20 Mbps in motion. Reject an unsustainable preset before going live.

Use FFmpeg's [fragmented MP4 packaging](https://ffmpeg.org/ffmpeg-formats.html) with an initialization segment, a closed GOP and a keyframe every two seconds. Keep audio and video together. Make a new session on a codec or initialization change. Produce a local playlist only for players that require HLS. Never ask a player to interpret a peer's playlist.

### Desktop playback decision

**Test libVLC first. Ship one backend.** Pass ordered, unlocked compressed bytes through [media input callbacks](https://videolan.videolan.me/vlc-3.0/group__libvlc__media.html) to a native video window. Test [viewpoint control](https://videolan.videolan.me/vlc-3.0/group__libvlc__video.html), late join, live discontinuities and hardware decode on all three platforms. [VideoLAN warns](https://videolan.videolan.me/vlc-3.0/group__libvlc__media__player.html) that pulling every decoded frame into application memory can disable acceleration or introduce expensive copies.

The [libVLC 3 projection API](https://videolan.videolan.me/vlc-3.0/libvlc__media_8h_source.html) exposes equirectangular 360°. Treat half-sphere bounds, selecting one eye and projection recognition on live input as unproven. If the native path cannot meet all three format tests, select GStreamer for **all** desktop playback. Feed [appsrc](https://gstreamer.freedesktop.org/documentation/app/appsrc.html) with bounded compressed buffers, reuse demux, [hardware decoding](https://gstreamer.freedesktop.org/documentation/tutorials/playback/hardware-accelerated-video-decoding.html) and audio sync, and limit custom rendering to a [GPU projection shader](https://gstreamer.freedesktop.org/documentation/opengl/glshader.html) if needed. A per-frame CPU readback is a failed test.

### Quest playback decision

Use [Media3 ExoPlayer](https://developer.android.com/media/media3/exoplayer/hls) with a local rolling HLS data source backed by unlocked fragments. Use Meta's [180° and 360° video surfaces](https://developers.meta.com/vr/documentation/android-apps/spatial-sdk/spatial-sdk-media-playback/) and explicit stereo mode. Head motion updates the local view independently of the incoming 30 fps video. On headset sleep, cancel orders and release unused reservations. Resume at the live edge with fresh authorization.

## 5. Move each segment through the swarm

1. **Publish.** Sign the public announcement. Generate a fresh content key per fixed four-second window of two segments. Encrypt each encoded fragment once using [authenticated encryption](https://www.rfc-editor.org/rfc/rfc8439.html), unique nonces under each key and associated data binding the stream, format, window, sequence and size. Sign the ciphertext manifest. Publish nothing from camera preview.
2. **Assign.** A viewer presents a valid, capped reservation. The publisher chooses reachable volunteers from measured delivery times, available upload and user caps. Start by alternating complete segments between two similar relays. Relay A receives 1, 3, 5 and B receives 2, 4, 6. Each can serve its segment to many viewers. With no viewers, send no media to volunteers.
3. **Deliver.** Viewers fetch directly over bounded streams, ordered by playback deadline. Relays validate signatures, lengths and digests, then share immutable ciphertext buffers. Never decrypt, transcode or fetch arbitrary URLs. Separate congestion and queue budgets protect control traffic. Slow viewers lose old segments instead of pinning memory.
4. **Repair.** A timeout or bad hash triggers one alternate request to a spare relay or the publisher. Reseed from the publisher's rolling cache. Stop after the playback deadline, skip an incomplete window and resync. The first valid sender wins that segment. Retries cannot generate a second charge.
5. **Unlock.** Settle the completed window as described below. Verify the sealed key and payload before giving compressed bytes to the player. Keep the relay process out of the decoder path. On stop, end capture and key issuance, sign the stop, discard keys and let already unlocked playback drain.

At **12 Mbps**, four viewers need 48 Mbps of combined useful delivery. Two balanced relays need roughly 30 Mbps upload each with 25% headroom. Each downloads about 6 Mbps. Normal publisher upload is near 12 Mbps plus overhead and repairs. A single surviving 30 Mbps relay cannot carry all four. Test spare capacity and an honest “stream full” result separately.

## 6. Keep the 1:1 rule across devices

**Public describes who may watch. Credits determine how much.** Every wallet gets identical access. Media encryption prevents a zero-balance relay from getting free playback simply by running the protocol. An authorized viewer can still copy or share video. There is no DRM guarantee.

Use separate transport, wallet, signing and key-delivery keys. Generate the wallet locally. Pair a Quest by confirming a matching code on both devices over an authenticated channel. Authorize its own key with a spending cap and expiry. Never export the root secret to the headset. Support revocation, encrypted backup and recovery. Enable headless relaying with only a scoped delivery key and a fixed payout wallet.

### One viewing window

| Step | State change and failure rule |
| --- | --- |
| Reserve | Lock up to 30 seconds of estimated bytes from the available balance, limited by the user's remaining cap. Bind to network, wallet, device, stream, reservation ID and expiry. Two devices cannot reserve the same credit. A reservation alone pays nobody. |
| Verify | Check the publisher manifest, ciphertext and each sender's signed delivery record. The viewer signs one batch for the exact two distinct segments in that key window. Skip incomplete windows. Limit unacknowledged work to two windows per viewer. |
| Settle | Validate signatures, device rights, sequence, exact lengths, balance, deadline and deduplication in a deterministic transaction. Debit the viewer and credit each final sender atomically. Keep one result per wallet, stream and window through expiry plus replay tolerance. Reject expired receipts forever. No transfer to self. |
| Release | The publisher verifies a successful committed state transition, then [seals the window key](https://www.rfc-editor.org/rfc/rfc9180.html) to the paying device, binding its identity and window. Authenticate the response and check the key against the signed commitment. Retry a lost key for the same payment. Allow only one paid window awaiting decryption, so a disappearing publisher can cost the viewer at most one window. |
| Close | Refill only within the approved budget. On cancel, revocation or expiry, reconcile committed batches and unlock unused reservations. Persist pending transaction IDs across a crash and query their outcome before retrying. |

Count integer encoded payload bytes from the signed manifest, excluding encryption and transport overhead. A direct publisher delivery can earn on the same terms. No credit for cache fills, idling, retries or validation work. At all times, lifetime settled viewing plus outstanding reservations must fit within lifetime credited delivery. The [launch plan](MVP.md#starting-the-credit-economy) handles the first balances and the risk of collusion.

### What must reach consensus

Run [CometBFT](https://github.com/cometbft/cometbft) as an optional process with a deterministic credit application over a local ABCI connection. Keep its networking and resource limits independent of the media node. Four equal volunteer validators require [three votes to commit](https://github.com/cometbft/cometbft/blob/main/spec/README.md). This limits voting authority only. Anyone can use the network. One unavailable validator is tolerable. Two halt new spending. Listings and remaining unlocked video still work.

Bundle the network identity and trusted checkpoint. A [light client](https://github.com/cometbft/cometbft/blob/main/spec/light-client/README.md) verifies signed headers and proofs of application state against the committed root. Test the [header and state height relationship](https://github.com/cometbft/cometbft/blob/main/spec/core/data_structures.md) explicitly. A peer's success message or transaction inclusion alone cannot release a key. Fail closed on stale trust or conflicting proofs. Exclude titles, nicknames, IP addresses, viewing keys and media from transactions. Pseudonymous payment relationships remain observable.

**The main latency risk is consensus.** Ten continuous viewers generate about 2.5 settlement batches per second, plus reservations. Benchmark the full path through proofs and key return. Start with four-second settlement for simple accounting. If the 95th percentile reaches three seconds or disk growth is excessive, evaluate longer locked sessions with signed cumulative receipts, expiry and unilateral claims. Require independent review of replay, refunds and partitions before changing the payment model.

## 7. Performance and security checks for every build

Use the following budgets as acceptance targets. Record OS, hardware, power mode, build flags, network conditions and active roles with each result. Compare release builds on a modest Linux machine, Windows with integrated graphics, Apple Silicon and a physical Quest. Review regressions before merging changes that affect playback or the idle node.

| Workload | Starting budget | What to instrument |
| --- | --- | --- |
| Headless relay, no jobs | Under 30 MiB resident and 0.5% of one CPU core over 15 minutes | Wakeups, open handles, memory, network chatter. No UI, full ledger, encoder or decoder loaded. |
| Active relay | Under 150 MiB resident for one stream. Target under 10% of one core at 100 Mbps outbound on specified reference hardware. | Include transport encryption, hashing and resends. Measure upload, download and useful bytes independently. Run a seven-day soak with peer churn. |
| Cache and queues | Relay cache at most 24 s or 64 MiB total, publisher at most 60 s or 128 MiB, whichever comes first. Separate capped viewer buffer. | Limit all queued and referenced bytes, including buffers pinned by slow readers. Refuse new jobs before running out of memory. |
| Interaction | Local search under 100 ms at p95 with 1,000 records. Desktop usable in about one second on a warm start. | Measure during relay load, metadata churn and a stalled peer. Start media libraries only when requested. |
| Video | Target 12–20 s behind live, p95 below 30 s, first picture within 15 s at p90, stalls below 1% of play time | Clock in source, timestamps for encode, hop, settlement, decode and display. Track drops, A/V drift, CPU, GPU, temperature and battery over 30 minutes. Head motion must remain smooth at headset refresh. |
| Ledger | Payment to usable key below 3 s at p95 with 10 viewers | Measure block and proof latency, CPU, bytes per viewer-hour, disk growth, and resync after restart separately from the relay. |

At 3840 × 1920 and 30 fps, copying RGBA pixels once per frame moves about **885 MB/s**. The encoded 12 Mbps stream uses **1.5 MB/s**. Keep pixels on the GPU wherever supported. Measure actual memory transfers and driver fallbacks.

### Trust boundaries

| Failure to plan for | Required protection and evidence |
| --- | --- |
| Hostile discovery traffic | Use versioned, domain-separated signatures over [deterministic CBOR](https://www.rfc-editor.org/rfc/rfc8949.html). Reject duplicate fields, invalid lengths, unknown critical versions and excessive nesting before allocating. Apply [connection and work limits](https://libp2p.io/docs/dos-mitigation/). Flood tests must leave established playback and local Stop responsive. |
| Misuse of a volunteer computer | Accept only signed assignments for active broadcasts and valid reservations. Limit each segment to 8 MiB and initialization to 256 KiB initially. Constrain relays to authenticated peers and specific content IDs. No general proxy, arbitrary URLs, shell commands or LAN access from public announcements. An encrypted payload can still be misrepresented by colluding peers. |
| Malicious media | A valid signature identifies its source. It cannot make a file safe. Restrict formats, dimensions, frame rates and track counts. Keep decoders patched, isolate desktop workers with OS restrictions and minimal handle access, and keep secrets out of decoder processes. Use fixed [argument lists and validation](https://cheatsheetseries.owasp.org/cheatsheets/OS_Command_Injection_Defense_Cheat_Sheet.html). Test malformed input and worker crashes. |
| Theft or duplicate spending | OS-backed key storage where supported, least-privilege device keys, explicit budgets, revocation, checked integer arithmetic and idempotent settlement. Test simultaneous devices, replay across sessions, forged proofs, failed recovery, ledger partitions and rollback. Never sign based solely on an RPC reply. |
| Privacy and consent | Warn that streams and text are public, peers see IP addresses, and viewers can record. Require an explicit publish action with a visible live indicator. Never resume a camera after restart. Logs exclude secrets, raw announcements, search queries and viewing history by default. Diagnostics stay local. |
| Compromised dependency or update | Pin dependencies and native builds, minimize unsafe Rust at library boundaries, audit changes and licenses, track security releases, sign packages and manifests, and reject unsigned or rolled-back updates. Maintain a headless build without multimedia dependencies. |

Run parser fuzzing, signed cross-platform fixtures, wallet invariant tests, CLI/GUI parity checks and bounded-load tests continuously. Gate public release on a review of the wallet, protocol, native process isolation and update mechanism. A public directory needs abuse controls even with no social features.

## 8. Decisions to make with evidence

| When | Decide | Evidence that changes the choice |
| --- | --- | --- |
| First media prototype | libVLC or GStreamer, capture preset and camera support | Require all three formats, correct hemisphere and eye mapping, hardware decode and live recovery on each OS. Reduce the preset if motion, heat or uplink fails. |
| First cross-household test | Direct delivery rate and volunteer capacity | Measure cold starts, restricted routers, reachable volunteers, join success and recovery after losing a relay. Add volunteer capacity before introducing another discovery system. |
| First paid playback | Four-second settlement and validator availability | Measure p95 proof latency, idle and active ledger costs, one and two validators offline, withheld keys and time to earn. Do not rely on an unverified balance to hide delays. |
| First 1,000 listings | Global announcements and in-memory search | Measure index churn, traffic and partial results. Add partitioned discovery only if the simple approach misses its budget. |
| Before wider use | Whether the public credit model is viable | Independent testing must quantify circulation, collusion, spam and first-time earnings. A ledger cannot establish the truth of a fictional delivery. |

### Local feasibility checks, 12 December 2026

- **Packaging passed on synthetic inputs.** FFmpeg 8.1 encoded eight seconds per layout using software H.264, AAC, 30 fps, 60-frame closed GOPs and two-second fMP4 HLS segments. All 12 fragments began with a keyframe and each decoded with its initialization segment and audio. Each had 60 video frames. No spherical or stereo box markers were found in these initialization segments. Preserve projection and layout in the signed protocol. The side-by-side fixture used two test patterns, so it cannot validate depth.
- **Local search passed.** SQLite 3.53.4 FTS5 handled duplicate nicknames, literal terms, description hits, exact tags, projection filters, expiry and updated rows. On this arm64 Mac, 1,000 synthetic listings and 1,000 timed queries gave a median of 0.23 ms and p95 of 0.59 ms. The test used an in-memory index, 100 warmups, five repeating query shapes, a 50-row limit and an edit between every ten queries. Timings cover the Python and SQLite lookup only. Repeat with signed discovery traffic, the actual UI and a busy relay.
- **Still untested** — A live camera, hardware encode or decode, libVLC and GStreamer projection, an actual Quest, cross-network delivery, ledger settlement and all runtime budgets. These checks establish feasibility of the packaging and query choices only.
