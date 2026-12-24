# email-transport

[![crates.io](https://img.shields.io/crates/v/email-transport?style=flat-square)](https://crates.io/crates/email-transport)
[![docs.rs](https://img.shields.io/docsrs/email-transport?style=flat-square)](https://docs.rs/email-transport)
[![Rust version](https://img.shields.io/crates/msrv/email-transport?style=flat-square)](https://crates.io/crates/email-transport)

**Provider-neutral transport contracts for outbound email delivery.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

`Transport` accepts validated structured messages, while `RawTransport` accepts an explicit envelope and pre-rendered RFC822 bytes. `SendOptions` carries per-send metadata such as envelope overrides, timeouts, idempotency keys, correlation IDs, and typed transport options without coupling the core API to a provider.

The crate also defines transport capabilities, send reports, structured error kinds, adapter helpers, and `TracingTransport` when tracing support is enabled.

## Quick start

```bash
cargo add email-transport
```

Use this helper in async application code to send a validated message through
any configured transport. On success, the report identifies the provider and
the recipients it accepted.

```rust
use email_transport::email_message::OutboundMessage;
use email_transport::{SendOptions, SendReport, Transport, TransportError};

async fn deliver<T: Transport>(
    transport: &T,
    message: &OutboundMessage,
) -> Result<SendReport, TransportError> {
    transport.send(message, &SendOptions::default()).await
}
```

## Feature flags

| Feature | Default | Description |
|---|:---:|---|
| `serde` | ✅ | Serialize transport and message values and enable the provider-option registry. |
| `schemars` | | Derive JSON Schema for transport and message types. |
| `tracing` | | Instrument sends, using `web-time` on `wasm32-unknown-unknown`. |

See the [crate documentation](https://docs.rs/email-transport/latest/email_transport/) for transport contracts and feature semantics and the [generated feature graph](https://docs.rs/crate/email-transport/latest/features) for activation details.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
