# PeerTubeVR foundation review

12 December 2026 · local source and runtime review of the first four repositories

## Changes before the baseline commit

| Finding | Change and check |
| --- | --- |
| New Unix profiles and ledger files inherited permissive defaults. | Create profiles with mode 0700, protect the database and sidecars with 0600, reject database symlinks and tighten existing ledger files on open. Test new and existing profiles, default macOS temporary directories and a symlink. Keys remain unencrypted on disk. |
| Stream metadata and overlapping fragment descriptors could change during playback. | Validate digests and require a consistent decoder configuration, projection, history and sequence across revisions. Unit tests cover replacement and regression. |
| A stop request could return while FFmpeg and the signing task were still active. | Mark the broadcast stopped under the state lock, clear the key window, prevent late packets from reviving capture, check the session again before settlement and wait for worker cleanup. Test repeated immediate stops as well as a live stop. |
| A delayed pull could repopulate the relay cache after pause. A long list of sellers multiplied retry work. | Recheck pause after the pull and limit media attempts to two, preferring a direct fallback. The limit is per request. Per-peer timeouts can still exceed the live playout deadline. |
| A malformed device field could select an unintended input. | Check capture source exclusivity and reject empty IDs, combined camera and microphone selectors and mic flags on other sources. Real hardware is still required for platform-specific compatibility tests. |
| The desktop could locate a CLI via a path belonging to the build machine. A restarted stream could also be mistaken for the old window’s capture. | Resolve the packaged CLI or a sibling development build relative to the executable, with an explicit override. Match capture IDs during shutdown, including startup. Trial grants are now opt-in for ordinary desktop nodes. The synthetic demo still has an isolated grant. |
| Android lint rejected the Quest loopback policy. A recreated activity could lose its node or display results from a previous search. | Make the exception specific to 127.0.0.1, restart the node on a later active poll if needed, suppress stale activity and search callbacks and disable autofill on peer and search inputs. |
| Packaging traversed the entire existing Mac app directory. | Include only the known executables, property list and code signature files. Reject missing files and symlinks. Add Android lint to the offline rebuild. |

## Risks to resolve before public use

1. **Accounting** — Each publisher can change its local database. Test grants and new identities invalidate a global 1:1 guarantee. Never convert trial balances into a production genesis allocation. A receipt can be paid before the buyer receives the key. Durable reconciliation across client restarts and failed key delivery is unfinished.
2. **Media and network** — A signed feed still requires an isolated, patched decoder. Test malicious or malformed media in an isolated lab. Bound total in-flight memory, discovery processing, history growth, upload pacing and per-peer work under sustained traffic. LAN mode listens on every IPv4 interface. IPs and payment relationships are visible to participants.
3. **Keys and deployment** — Use OS key storage and scoped device keys before valuable balances exist. Review Windows ACLs, Android lifecycle and backup behavior, dependency advisories, codec licensing, release signatures and recovery. The generated downloads are developer builds.
4. **Hardware** — The Mac test pattern, browser tests and Linux console checks leave camera, headset, native Windows and Linux GUI validation open. Confirm the camera indicator, stop controls and OS permissions first.

See [test results](https://github.com/LoFenk/ptvr-distribution/blob/HEAD/VERIFICATION.md) and [rebuild instructions](https://github.com/LoFenk/ptvr-distribution). This review covers first-party code, configuration and packaging. It is not an independent security audit of the native libraries or protocol.
