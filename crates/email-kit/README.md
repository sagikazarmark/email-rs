# email-kit

[![crates.io](https://img.shields.io/crates/v/email-kit?style=flat-square)](https://crates.io/crates/email-kit)
[![docs.rs](https://img.shields.io/docsrs/email-kit?style=flat-square)](https://docs.rs/email-kit)
[![Rust version](https://img.shields.io/crates/msrv/email-kit?style=flat-square)](https://crates.io/crates/email-kit)

**Build messages, resolve attachments and choose a delivery provider with one dependency.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

`email-kit` re-exports `email-attachment` as `email_kit::attachment`, `email-message` as `email_kit::message`, and `email-transport` as `email_kit::transport`.

## Quick start

```bash
cargo add email-kit
```

```rust
use email_kit::prelude::*;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mailbox: Mailbox = "Mary Smith <mary@example.com>".parse()?;
    assert_eq!(mailbox.email().as_str(), "mary@example.com");

    Ok(())
}
```

Use `email_kit::prelude::*` for common message types and transport traits. When the `wire` feature is enabled, the prelude also includes wire helpers.

## Feature flags

| Feature | Default | Description |
|---|:---:|---|
| `default` | ✅ | Forward enabled components' defaults, including serialization via `email-transport`. No provider is selected. |
| `arbitrary` | | Generate message values for fuzzing. |
| `attachment-opendal` | | Resolve paths with `email_kit::attachment::opendal`. |
| `schemars` | | Derive JSON Schema for message and transport types. |
| `serde` | | Enable serialization explicitly, including Resend options when selected. |
| `tracing` | | Instrument sends with `TracingTransport`. |
| `transport-all` | | Enable Lettre and Resend. |
| `transport-all-wasm` | | Enable Cloudflare and Resend. |
| `transport-cloudflare` | | Use Workers bindings via `email_kit::transport::cloudflare`. |
| `transport-lettre` | | Submit to SMTP via `email_kit::transport::lettre`. |
| `transport-resend` | | Send via `email_kit::transport::resend`. |
| `wire` | | Parse and render RFC 822 and MIME with `email_kit::wire`. |

## Platform support

The Lettre adapter, and therefore `transport-all`, does not support `wasm32-unknown-unknown`. Use `transport-all-wasm` (or `transport-resend` / `transport-cloudflare` directly) when targeting Wasm. The Cloudflare adapter only sends from inside a Cloudflare Worker and is excluded from `transport-all` so native binaries do not compile the `worker` dependency tree.

See the [crate documentation](https://docs.rs/email-kit/latest/email_kit/) for API and feature semantics and the [generated feature graph](https://docs.rs/crate/email-kit/latest/features) for activation details.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
