# Source from the PeerTubeVR folder when using its local toolchain.
export PTVR_ROOT="$PWD"
export CARGO_HOME="$PTVR_ROOT/.local-tools/cargo"
export RUSTUP_HOME="$PTVR_ROOT/.local-tools/rustup"
export PATH="$CARGO_HOME/bin:$PTVR_ROOT/ptvr-node/target/release:$PTVR_ROOT/ptvr-desktop/target/release:$PATH"
export GRADLE_USER_HOME="$PTVR_ROOT/.local-tools/gradle"
