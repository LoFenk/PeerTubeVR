# Pepper Tube VR MVP plan

> See the [developer preview](README.md) for what is built. The [ledger experiment](https://github.com/LoFenk/ptvr-ledger) tests cross-publisher credits. Live key release using those credits and verified headset pairing remain goals.

**Public live VR · 12 December 2026** · [Architecture and decisions](ARCHITECTURE.md) · [Command-line interface](CLI.md)

**The test that matters** — Leave a Linux PC relaying someone else's live VR stream until it earns 2.7 GB. Turn it off. The next day, use a paired Quest to watch a different broadcaster for ten minutes at 12 Mbps. Roughly 1.8 GB should remain, visible on Windows or macOS. Repeat with the download site offline.

## What ships

All broadcasts are public for their full live session. Anyone can publish, find a stream, or offer bandwidth. Everyone uses earned credits to watch. No invitations, private rooms, groups, social graph or replay catalogue. There is no separate broadcaster approval step.

| Surface | First release |
| --- | --- |
| Windows, macOS and Linux | One Rust desktop app, packaged three ways. Broadcast a compatible camera and microphone, browse and watch in a flat window with mouse look-around, or relay quietly in the background. |
| CLI | The same controls from a terminal. Run a Linux machine as a relay with a data cap, schedule and upload limit. No GUI, camera, player or spending key required for relay service. |
| Quest 3 and 3S | Pair a wallet, browse live streams, see estimated watch time, set a spending limit, watch with head tracking and recenter. No PC tether or relay duty. |
| Public discovery | Titles, descriptions, tags and optional wallet nicknames. Search locally, filter by tag and projection, and show a short wallet fingerprint. No central search service. |
| Static site | Installers, signed checksums, setup and compatibility notes. Installed peers can operate while the website is down. |

**MVP video** includes stitched 360° mono, 180° mono and side-by-side stereo 180°. Start with one quality per broadcast. The headset shows the correct view for each eye. Desktop viewers can pan without seeing two pictures. Prioritize clean motion and orientation over shaving the last seconds off a proposed 12–20 second live delay.

**A useful first command** on a provisioned machine is `peppertubevr-node --upload-limit 50Mbps --monthly-limit 500GB`. The CLI and desktop client use the same node. Closing the window leaves a relay running only when the user has enabled it.

**Quest installation needs a choice.** For a strictly static distribution site, supply a signed APK and [developer-mode installation guide](https://developers.meta.com/vr/documentation/android-apps/enable-developer-mode/). For nontechnical testers, a [private Meta release link](https://developers.meta.com/vr/essentials/metavr-share-builds/) simplifies installation but adds a Meta-hosted distribution step. Neither method requires routing live video or credits through Meta.

## What must stay online

We can target **zero project-operated runtime services**. Participating computers still perform three jobs.

| Job | Who does it | When unavailable |
| --- | --- | --- |
| Introductions | Reachable peers bundled with the app, remembered contacts or local network discovery | A new device needs a reachable contact address or a nearby peer. A static installer cannot discover a completely unknown network by itself. |
| Delivery | A live broadcaster and volunteers with enough upload capacity and compatible routes | Choose another volunteer, use a direct paid connection to the broadcaster if it has spare upload, or show that the stream is full. |
| Global spending | Four independent volunteers enable validator mode in their desktop apps. Three must be online and able to communicate to approve credit changes. | Finish already unlocked video, pause new spending and show why. No offline overdrafts. |

Only voting is restricted to the four validators. Stream discovery, publishing and wallet creation are open. Continuous viewing requires at least three connected validators. Each broadcaster has to stay online for the duration of its own stream.

If even designated volunteer validators are unacceptable, the simplest smaller pilot uses **credits local to each broadcaster**. Each publisher keeps its own signed record of service and redemptions. This removes the shared quorum but loses the ability to earn on one channel and spend on another. I would preserve that ability in the MVP and measure the cost of keeping a quorum online.

## Starting the credit economy

One GB of useful delivery earns one GB of viewing on any public stream. The viewer spends the exact number of encoded media bytes for a complete verified window. The final sender receives that credit, including a broadcaster that delivers directly. No money changes hands. There is no payout for idle time, filling a cache, retransmission or delivery to the same wallet.

If everyone starts at zero and only existing viewers can pay, no one can ever start. For the pilot, commission one capped round of **measured network testing**. Founding participants relay unique encrypted test segments to independent measurement clients on other connections. Those clients verify, acknowledge and discard the payload without receiving viewing keys. Publish a signed summary of the measured work and initialize each founding balance with exactly those verified bytes. Require two independent witnesses and a fixed total cap. Close this procedure before accepting normal transactions.

For example, eight people delivering 2.7 GB each put 21.6 GB into circulation, enough for four aggregate viewer-hours at 12 Mbps before any recipient spends their earnings again. New accounts start at zero. Schedule the first broadcasts and reserve some real work for new relays that can meet delivery deadlines. Without demand, an idle computer earns nothing.

After initialization, each debit funds an equal credit. This prevents fake traffic from expanding the supply, but credits can accumulate in inactive wallets. Measure the wait for a first job, the fraction of credits still circulating and how many members manage to watch. If people cannot earn their first ten minutes, solve that before growing the network. The witnessed opening round depends on trusted measurement. It ends at launch and gives the witnesses no power to approve viewers or streams.

**Limit of the guarantee.** The ledger enforces a nonnegative accounting balance. Signatures alone cannot establish that independent people received useful service. Colluding members can redirect existing credit through fake receipts. A paying viewer can share keys or rebroadcast. The initial trials measure unusual traffic and collusion using test credits with no cash value. No trial participant gains private access to a broadcast. A permissionless, fraud-resistant 1:1 guarantee is still a research problem for this design. See [FairStream](https://arxiv.org/abs/2102.04685) and [FairRelay](https://arxiv.org/abs/2405.02973) for related delivery and payment protocols.

## Does leaving a computer on actually help?

At a steady bitrate, one Mbps sustained for one hour carries 0.45 decimal GB. The numbers below count media only. Network overhead, failed transfers and the relay's **incoming** traffic also use the household connection.

| Total stream bitrate | Two-second segment | One hour of viewing | Relay upload for four viewers, with 25% headroom |
| ---: | ---: | ---: | ---: |
| 8 Mbps | 2 MB | 3.6 GB | 40 Mbps |
| 12 Mbps | 3 MB | 5.4 GB | 60 Mbps |
| 20 Mbps | 5 MB | 9 GB | 100 Mbps |

With four viewers at 12 Mbps, two balanced relays each need about 30 Mbps of upload capacity including headroom. They each download roughly 6 Mbps of alternating segments. The broadcaster needs about 15 Mbps with the same headroom, plus whatever is needed for recovery. If one relay fails, the other would need the full 60 Mbps or help from another peer to maintain service for all four. Credits cannot create missing bandwidth.

For one household, multiply hours online by **average paid upload Mbps** and divide by the bitrate they want to watch. A 20 Mbps upload cap with 15% paid utilization averages 3 Mbps. Eight hours earns 10.8 GB, enough for two hours at 12 Mbps. At 5% utilization that becomes 40 minutes. At zero demand it earns nothing. A sustained 3 Mbps of useful upload for a 30-day month also means 972 GB outbound before overhead or downloads. Show the monthly projection before someone enables unattended relaying.

**The hardest pilot metric is time to first earned viewing.** As more volunteers join a fixed audience, each gets less work. Give new relays a fair share of eligible assignments, then rotate among peers meeting deadlines. Test slow uplinks with occasional whole segments. Measure actual demand across different time zones and NAT types. A technical success with hours of waiting for the first minute of viewing would be a product failure.

## Build in this order

Use a known clip with a clock and orientation markers to debug projection. Then require one real camera before investing in the rest. A candidate is the [RICOH THETA X](https://support.ricoh360.com/manual/x-add-info-01), which specifies USB live modes at 3840 × 1920 and 1920 × 960. Verify the projection, driver, heat and [continuous runtime with the actual cable and port](https://support.ricoh360.com/faq/x-specification-012) on the target OS. The camera's 4K USB stream is specified at 100 Mbps, so plan to re-encode it. Accept already stitched virtual inputs such as [OBS Virtual Camera](https://obsproject.com/kb/virtual-camera-guide) with audio selected separately. Raw dual-fisheye stitching and per-lens calibration can wait.

The previous **14–20 week** estimate assumed two experienced full-time engineers and a narrower trial. Re-estimate after the first two stages. The extra projection formats, cross-platform native player and public discovery need measurements before committing to a delivery date.

| Stage | Deliverable | Continue when |
| --- | --- | --- |
| 1. Camera to headset | CLI-driven capture, FFmpeg packaging, a real Quest and a desktop playback comparison | A real feed runs for 30 minutes. All three test layouts show correct projection and eye order. Pick one desktop backend by testing libVLC first and GStreamer if needed. |
| 2. Household relay | Two volunteers, two viewers and a broadcaster on different networks, using disposable test keys | The source sends about one copy. An alternate route survives a dropped relay with capacity to spare. The CLI makes traffic and failures visible. |
| 3. Public discovery and credit | Signed listings, local search, device pairing, measured initial balances and four validators | A fresh wallet can broadcast and earn without permission. A Quest can spend with the earning PC off. Concurrent devices, stale metadata, missing keys and lost quorum have tested failure behavior. |
| 4. Four installable builds | Native controls, CLI parity, background operation and signed packages | Clean installs work on Windows, macOS, Linux and Quest. Test sleep, headset removal, revocation, network changes and data caps. No capture starts automatically. |
| 5. Public trial | Recruit 10–20 households for measurements. Every stream remains public. | Repeat the first test with no project-operated services. Include unscheduled viewing, measure actual time to earn, and publish only opt-in aggregate results. |

## Trial acceptance targets

- **Media quality** — In 30-minute sessions, median glass-to-glass delay at most 20 seconds, 95th percentile below 30 seconds, startup within 15 seconds for 90% of successful joins, and under 1% of playback time stalled. Measure actual performance on a headset.
- **Reachability** — At least 18 successful joins in 20 preselected cross-household attempts covering ordinary home Wi-Fi, double NAT, a mobile hotspot and a restricted network. Include cold starts using the bundled public peer list with no cached peers. Log failures by network type. Treat the result as specific to the pilot households.
- **Scale and recovery** — Four viewers, two relays and normal publisher media egress under 1.3 times the stream bitrate on a healthy network. In a separate test with spare capacity, disconnect a relay and recover within two segments without a double charge.
- **Credit integrity** — No negative balances, duplicate rewards or changes to aggregate supply after initialization. Two devices racing to spend the last bytes cannot both succeed. One offline validator permits progress, two halt new unlocks, and all nodes agree after recovery. A relay with only cached data cannot play it.
- **Usefulness** — At least 8 of 10 new relays earn ten minutes of 12 Mbps viewing during their first hour online with sufficient paying demand. That requires 0.9 GB each. Also measure the same outcome during normal unscheduled use, including people who receive zero jobs.
- **User control** — The node respects both traffic limits and the monthly cap, counts all network traffic it generates toward that cap, and stops relaying on request. Stopping a broadcast ends capture and key issuance immediately. A short amount of already unlocked video may still play.

## Before distributing a public build

Keep the live indicator, local block controls and immediate Stop in the first build. Disclose public metadata, IP exposure, possible recording and two-way bandwidth use. Verify that a volunteer machine cannot be used as a general proxy. Review [FFmpeg build licenses](https://www.ffmpeg.org/legal.html), native player distribution, supply-chain checks, process isolation, wallet safety and credit accounting.

**First investment decision** — Start with the camera, native playback and household relay. The product is worth expanding if people enjoy watching the video and ordinary home connections can support it.
