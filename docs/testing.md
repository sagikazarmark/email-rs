# Testing email-rs

From the repository root, enter [devenv](https://devenv.sh/) with `devenv shell`.
Run `just` to list recipes, or run one directly with `devenv shell -- just test`.
For examples that use a live provider, copy [`.env.dist`](../.env.dist) to
`.env` if you don't already have one and fill in the relevant variables before entering the shell.

| Command | Coverage |
|---|---|
| `just check` | Formatting, Clippy, default and all-feature tests, native and WebAssembly docs |
| `just features` | Isolated no-default and single-feature builds and tests, plus additive Resend serialization |
| `just msrv` | All native targets under the compiler declared in `Cargo.toml` |
| `just wasm` | Portable packages and the standalone Worker on `wasm32-unknown-unknown` |
| `just bench` | Workspace benchmarks, including address parsing |
| `just links` | Local Markdown links and fragments |
| `just audit deny` | All three Cargo lockfiles and workspace dependency policy |
| `just worker-build` | Bundle the Cloudflare Worker for deployment |
| `just e2e` | Send through Restate and verify delivery in Mailpit |
| `just ci` | All of the above |

The [fuzz harness](../crates/email-message/fuzz/) and [Worker](../examples/cloudflare-worker/)
have separate lockfiles. The release workflow updates both after a version bump.
The Worker lockfile also selects the matching `worker-build` and `wasm-bindgen`
tools in devenv. Re-enter the shell after updating it.

## Integration checks

`just e2e` builds the endpoint, starts Restate and Mailpit with the `e2e`
devenv profile, registers the endpoint and runs the [Hurl scenario](../tests/restate-endpoint/hurl/send.hurl).
It checks the SMTP report and the message stored in Mailpit, then stops the
processes it started. No Docker or provider credentials are needed.

To keep the services running while you debug:

```bash
devenv --profile e2e up -d
just e2e
devenv --profile e2e down
```

The separate [Compose example](../examples/restate-endpoint/) also exercises
attachment resolution through RustFS.

`just worker-build` bundles the [Worker](../examples/cloudflare-worker/) with
`wasm-bindgen`, `wasm-opt` and `esbuild`. It does not send mail or require Cloudflare credentials.
