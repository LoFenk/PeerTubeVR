# Pepper Tube VR command-line contract

**Proposed interface** · [Architecture](ARCHITECTURE.md) · [MVP](MVP.md)

The commands below describe the target interface. See the [current CLI guide](https://github.com/LoFenk/ptvr-node) for runnable commands and the [workspace guide](README.md) for local builds.

## Leave a machine relaying

Create a wallet once using the local secure prompt, or pair the machine to an existing wallet with relay-only authority. Then run the node in the foreground.

~~~sh
ptvr wallet create
peppertubevr-node --upload-limit 50Mbps --monthly-limit 500GB
~~~

The second line is a packaged alias for the following command.

~~~sh
ptvr node run --relay --upload-limit 50Mbps --monthly-limit 500GB
~~~

Use an unprivileged service account on a headless box. The foreground process works with a service manager and handles graceful termination. It needs a provisioned relay key and payout address. It requires no display, microphone, camera, player, spending key or validator. Refuse startup with a clear provisioning error if the wallet is missing. Never generate a second wallet silently.

From another shell under the same user, inspect the running node or adjust it.

~~~sh
ptvr status --json
ptvr relay stats
ptvr relay limits --upload 25Mbps --download 40Mbps --monthly 500GB
ptvr relay schedule --from 23:00 --until 07:00
ptvr relay pause
ptvr relay resume
ptvr doctor
~~~

Rates are decimal bits per second. Monthly GB are decimal bytes. Apply the data budget across metered node traffic in **both directions**, including retries, control traffic and optional ledger traffic. Explain how OS counters differ from ISP billing. Persist counters across restarts, display the local reset date and suspend networking at the cap. Warn validators before enabling a cap that could interrupt voting. Pausing relay work leaves the local controls available.

Report actual upload, incoming traffic, useful credited bytes, idle reason, current jobs, reachable peers, quorum status and remaining data. Distinguish a lack of demand from an unreachable node. Keep diagnostic output local and redact secrets.

## Browse, publish and watch

With a local node running, the following examples use device and stream IDs returned by the preceding discovery commands. The publisher and viewer examples are independent.

~~~sh
ptvr wallet nickname set "HarbourCam"
ptvr devices list
ptvr preview --camera cam0 --projection 180 --layout sbs-lr
ptvr stream start --camera cam0 --mic mic0 --projection 180 --layout sbs-lr \
  --title "Ferry crossing" --description "Sunset on Lake Ontario" \
  --tag ferry --tag toronto --confirm-live
ptvr stream update --title "Toronto at dusk" --tag skyline --tag toronto
ptvr stream stop
~~~

All streams are public. Confirm going live in the terminal or pass `--confirm-live` for automation. Preview stays on the machine. Use `--projection 360 --layout mono` for a full sphere or `--projection 180 --layout mono` for a single front view. Publishing needs the capture worker. Streaming continues after the start command returns and ends on Stop, node shutdown or capture failure.

~~~sh
ptvr stream list
ptvr search "ferry" --tag toronto --projection 180 --json
ptvr stream info "$STREAM_ID"
ptvr watch "$STREAM_ID" --max-spend 1GB
~~~

`watch` opens the native player on a graphical host. A minimal relay-only installation reports the missing player before reserving any credit. The spend limit is per viewing session, including buffered windows. Show the estimate and ask for local confirmation. Unattended use requires an explicit cap and `--yes`. Closing the player or interrupting the command stops new purchases and reconciles pending work.

## Wallet and network operations

~~~sh
ptvr wallet balance
ptvr wallet pair --role relay
ptvr wallet pair --role viewer --max-spend 5GB --expires 7d
ptvr wallet devices
ptvr wallet revoke "$DEVICE_ID"
ptvr wallet backup
ptvr wallet restore
ptvr peers list
ptvr peers add "$MULTIADDR"
ptvr ledger status
ptvr node stop
~~~

Start pairing on the wallet owner’s machine. On the new relay use `ptvr wallet join` or on Quest select Pair. Confirm the code on both devices. Backup and restore use protected prompts and encrypted files. Restore is a separate recovery workflow and must never overwrite an active wallet silently. Keep private keys, passphrases and pairing secrets out of arguments, JSON and logs. A peer address supplies a contact only.

The default ledger mode is `light`. A full installation supports `ptvr node run --ledger full` and explicitly provisioned `--ledger validator`. Setting a flag cannot grant a vote. A full replica adds disk and bandwidth costs that the relay-only budget excludes.

## Automation contract

- Support `--help`, `--version`, versioned `--json` output on stdout and diagnostics on stderr. Return stable machine-readable reason codes. Amounts are integer bytes.
- Use exit status 0 for success, 2 for invalid input, 3 for an unavailable local capability, 4 for network or quorum failure, 5 for wallet or budget denial and 1 for other failures.
- Support caller-supplied `--request-id` on mutations. Retrying the same operation returns its previous result. Reject reuse with different parameters. A retry must never start a second camera or charge twice.
- Release test the full broadcast, relay, earn, search, watch and stop sequence through the CLI before connecting the desktop UI. Verify that the UI can inspect a CLI-started session and stop it safely.
