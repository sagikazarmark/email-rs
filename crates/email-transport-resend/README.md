# email-transport-resend

[![crates.io](https://img.shields.io/crates/v/email-transport-resend?style=flat-square)](https://crates.io/crates/email-transport-resend)
[![docs.rs](https://img.shields.io/docsrs/email-transport-resend?style=flat-square)](https://docs.rs/email-transport-resend)
[![Rust version](https://img.shields.io/crates/msrv/email-transport-resend?style=flat-square)](https://crates.io/crates/email-transport-resend)

**Send structured `email-message` values through Resend.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

## Quick start

In a Tokio application, set `RESEND_API_KEY` on the server, use a verified sender
and replace the recipient with an address you control.

```bash
cargo add email-transport-resend email-message email-transport
```

```rust
use email_message::{Address, Body, Message};
use email_transport::{SendOptions, Transport};
use email_transport_resend::ResendTransport;

async fn send() -> Result<(), Box<dyn std::error::Error>> {
    let message = Message::builder(Body::text("Welcome"))
        .from_mailbox("sender@example.com".parse()?)
        .to(vec![Address::Mailbox("recipient@example.com".parse()?)])
        .subject("Hello")
        .build_outbound()?;

    let report = ResendTransport::new(std::env::var("RESEND_API_KEY")?)
        .send(&message, &SendOptions::default())
        .await?;
    println!("Resend message ID: {:?}", report.provider_message_id);
    Ok(())
}
```

## Examples

Run the [`resend_send` example](examples/resend_send.rs) from the workspace with `RESEND_API_KEY` and `RESEND_TO` set. It uses `onboarding@resend.dev`, a fixed idempotency key and an optional `RESEND_TEMPLATE_ID`:

```bash
cargo run -p email-transport-resend --example resend_send
```

## Feature flags

| Feature | Default | Description |
|---|:---:|---|
| `default` | ✅ | Use the default `reqwest` HTTP/TLS stack and enable `serde`. |
| `serde` | ✅ | Deserialize `ResendSendOptions` and forward Serde support to `email-transport`. |

Resend option types always implement `Serialize`. Per-send timeouts are only enforced on native targets.

See the [crate documentation](https://docs.rs/email-transport-resend/latest/email_transport_resend/) for API and feature semantics and the [generated feature graph](https://docs.rs/crate/email-transport-resend/latest/features) for activation details.

## Send options

Use `ResendSendOptions`, `ResendTag`, and `ResendTemplate` for per-send tags and template data. Attach `ResendSendOptions` through `SendOptions::with_transport_option`; with serde enabled, the same type can cross a queued `transport_options.resend` boundary. Add `serde_json` for the template variables below.

```rust
use email_transport::SendOptions;
use email_transport_resend::{ResendSendOptions, ResendTemplate};

let options = SendOptions::new().with_transport_option(
    ResendSendOptions::new()
        .with_tags([("env", "prod"), ("tenant", "blue")])
        .with_template(
            ResendTemplate::new("tmpl_welcome")
                .with_variables([("name", serde_json::json!("Ada"))]),
        ),
);
```

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
