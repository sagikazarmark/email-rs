set lazy
set default-list
set ignore-comments
set shell := ["bash", "-euo", "pipefail", "-c"]

worker := "examples/cloudflare-worker/Cargo.toml"
fuzz := "crates/email-message/fuzz/Cargo.toml"
wasm_target := "wasm32-unknown-unknown"

# Run all CI checks.
ci: check features msrv wasm bench audit deny links worker-build e2e

# Check formatting, lint, test and build the documentation.
check: fmt clippy test doc

# Check formatting in all three workspaces.
fmt:
    cargo fmt --all --check
    cargo fmt --manifest-path {{ worker }} --check
    cargo fmt --manifest-path {{ fuzz }} --check

# Lint the workspace and the standalone fuzz harness.
clippy:
    cargo clippy --workspace --all-targets --all-features --locked -- --deny warnings
    cargo clippy --manifest-path {{ fuzz }} --locked -- --deny warnings

# Run the native test suite with default and all features.
test:
    cargo test --workspace --locked
    cargo test --workspace --all-features --locked

# Check each package in isolation, without feature unification across the workspace.
[env("CARGO_PROFILE_TEST_DEBUG", "0")]
features:
    #!/usr/bin/env bash
    set -euo pipefail
    cargo metadata --locked --no-deps --format-version 1 |
        jq -r '.packages[] | select(.name != "restate-email-endpoint") |
            .name as $pkg | ["", (.features | keys[] | select(. != "default"))][] |
            "\($pkg) \(.)"' |
        while read -r package feature; do
            echo "==> $package ${feature:-without defaults}"
            cargo test --locked -p "$package" --no-default-features ${feature:+--features "$feature"}
        done

    # The binary requires a transport even when defaults are disabled.
    cargo test --locked -p restate-email-endpoint --no-default-features --features transport-all
    cargo test --locked -p email-transport-resend --all-targets --no-default-features --features email-transport/serde

# Check all native targets with the workspace's minimum Rust toolchain.
msrv:
    devenv --profile msrv shell -- cargo check --workspace --all-targets --locked

# Check the WebAssembly packages and the independently resolved Worker.
wasm:
    for package in email-message-wire email-transport-cloudflare email-transport-resend email-transport-restate; do \
        cargo check --locked -p "$package" --target {{ wasm_target }}; \
    done
    cargo check --locked -p email-kit --features transport-all-wasm --target {{ wasm_target }}
    cargo clippy --locked -p email-kit --features transport-all-wasm,wire,tracing --target {{ wasm_target }} -- --deny warnings
    cargo clippy --manifest-path {{ worker }} --locked --target {{ wasm_target }} -- --deny warnings

# Bundle the Cloudflare Worker with the tools pinned by its lockfile.
[working-directory('examples/cloudflare-worker')]
worker-build:
    worker-build --release . -- --locked

# Run the benchmarks.
bench:
    cargo bench --workspace --all-features --locked

# Build native docs and the target-specific transport APIs.
[env("RUSTDOCFLAGS", "--deny warnings")]
doc:
    # Check links without optional types before building the full API.
    for package in email-message email-transport restate-email; do \
        cargo doc --locked --no-deps --no-default-features -p "$package"; \
    done
    cargo doc --workspace --all-features --no-deps --locked
    cargo doc -p email-transport -p email-transport-cloudflare -p email-transport-resend --target {{ wasm_target }} --all-features --no-deps --locked

# Check local Markdown links and anchors.
links:
    lychee --offline --no-progress --include-fragments --exclude-path target --exclude-path .devenv --exclude-path node_modules --exclude-path .wrangler --exclude-path build .

# Audit the checked-in lockfiles.
audit:
    cargo audit
    cargo audit --file crates/email-message/fuzz/Cargo.lock
    cargo audit --file examples/cloudflare-worker/Cargo.lock

# Check dependency advisories, bans, licenses and sources.
deny:
    cargo deny --workspace --all-features --locked check

# Send through Restate and verify the message in Mailpit.
e2e:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! devenv --profile e2e processes status email >/dev/null 2>&1; then
        cargo build --locked --bin restate-email
        devenv --profile e2e up -d
        trap 'devenv --profile e2e down' EXIT
    fi
    devenv --profile e2e processes wait
    devenv --profile e2e shell -- just test-delivery

[private]
test-delivery:
    hurl --test --variable restate_url="$RESTATE_INGRESS_URL" \
        --variable mailpit_url="$MAILPIT_URL" --variable run_id="$$-$RANDOM" \
        tests/restate-endpoint/hurl/send.hurl
