# Source from the PepperTubeVR folder when using its local toolchain.
export PTVR_ROOT="$PWD"
export CARGO_HOME="$PTVR_ROOT/.local-tools/cargo"
export RUSTUP_HOME="$PTVR_ROOT/.local-tools/rustup"
export PATH="$CARGO_HOME/bin:$PTVR_ROOT/ptvr-node/target/release:$PTVR_ROOT/ptvr-desktop/target/release:$PATH"
export GRADLE_USER_HOME="$PTVR_ROOT/.local-tools/gradle"
export PATH="$PTVR_ROOT/ptvr-ledger/bin:$PATH"
if [ -x "$PTVR_ROOT/.local-tools/go/bin/go" ]; then
    export PATH="$PTVR_ROOT/.local-tools/go/bin:$PATH"
    export GOPATH="$PTVR_ROOT/.local-tools/gopath"
    export GOCACHE="$PTVR_ROOT/.local-tools/go-cache"
fi
