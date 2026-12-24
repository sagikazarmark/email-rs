# email-transport-lettre

[![crates.io](https://img.shields.io/crates/v/email-transport-lettre?style=flat-square)](https://crates.io/crates/email-transport-lettre)
[![docs.rs](https://img.shields.io/docsrs/email-transport-lettre?style=flat-square)](https://docs.rs/email-transport-lettre)
[![Rust version](https://img.shields.io/crates/msrv/email-transport-lettre?style=flat-square)](https://crates.io/crates/email-transport-lettre)

**SMTP delivery for email-rs through Lettre.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

`LettreTransport` implements both `email_transport::Transport` for structured messages and `email_transport::RawTransport` for explicit envelopes and RFC822 bytes. Structured messages are rendered with `email-message-wire` before SMTP submission.

## Quick start

Use a Tokio runtime. Set `SMTP_URL` to your SMTP connection URL and replace the example addresses before calling `send`.

```bash
cargo add email-transport-lettre email-message email-transport
```

```rust
use email_message::{Address, Body, Message};
use email_transport::{SendOptions, Transport};
use email_transport_lettre::LettreTransport;

async fn send() -> Result<(), Box<dyn std::error::Error>> {
    let message = Message::builder(Body::text("Hello"))
        .from_mailbox("sender@example.com".parse()?)
        .to(vec![Address::Mailbox("recipient@example.com".parse()?)])
        .subject("Hello")
        .build_outbound()?;

    let transport = LettreTransport::from_url(&std::env::var("SMTP_URL")?)?;
    let report = transport.send(&message, &SendOptions::default()).await?;
    println!("Accepted: {:?}", report.accepted);
    Ok(())
}
```

## Examples

From the workspace, run the [`lettre_send` example](examples/lettre_send.rs) with `SMTP_URL` and `SMTP_TO` set to send one message and print the resulting report:

```bash
cargo run -p email-transport-lettre --example lettre_send
```

## Feature flags

| Feature | Default | Description |
|---|:---:|---|
| `pool` | ✅ | Reuse SMTP connections. |
| `rustls-tls` | ✅ | Use Lettre's Tokio Rustls backend with WebPKI roots. |
| `native-tls` | | Use Lettre's Tokio native TLS backend. |

`LettreTransport::from_url` requires either TLS feature. With both disabled,
use `LettreTransport::from_client` with a plaintext client for a local relay.
The adapter requires a Tokio runtime and does not support `wasm32-unknown-unknown`.

See the [crate documentation](https://docs.rs/email-transport-lettre/latest/email_transport_lettre/) for feature, runtime, and cancellation semantics and the [generated feature graph](https://docs.rs/crate/email-transport-lettre/latest/features) for activation details.

## Timeouts and cancellation

A per-send timeout bounds how long the caller waits; it does not abort an SMTP
transaction already in progress. The transaction continues in the background
so a partially used connection cannot return to Lettre's pool. Delivery may
therefore still succeed after a timeout or caller cancellation. Concurrent
handoffs are bounded so stalled background transactions cannot accumulate
without limit.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
