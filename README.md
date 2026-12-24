# email-rs

[![CI](https://img.shields.io/github/actions/workflow/status/sagikazarmark/email-rs/ci.yaml?style=flat-square&label=CI)](https://github.com/sagikazarmark/email-rs/actions/workflows/ci.yaml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/sagikazarmark/email-rs/badge?style=flat-square)](https://securityscorecards.dev/viewer/?uri=github.com/sagikazarmark/email-rs)
[![crates.io](https://img.shields.io/crates/v/email-kit?style=flat-square)](https://crates.io/crates/email-kit)
[![docs.rs](https://img.shields.io/docsrs/email-kit?style=flat-square)](https://docs.rs/email-kit)
[![Rust version](https://img.shields.io/crates/msrv/email-kit?style=flat-square)](https://crates.io/crates/email-kit)

**Provider-neutral email modeling and delivery for Rust.**

Build a message once and choose how to send it at the edge of your application.
Start with `email-kit` for the common types, or depend directly on the crates you need.
You can validate and render messages locally without a provider account.

[Examples](#examples) · [Documentation](#documentation) · [API reference](https://docs.rs/email-kit)

## Features

- ✉️ **Typed messages** — Parse addresses, combine text and HTML, and validate recipients before sending.
- 🔌 **Interchangeable transports** — Use the same `Transport` interface for SMTP, Resend, Cloudflare Workers or Restate ingress.
- 📎 **Attachment resolution** — Send bytes directly or load references from storage with per-file and total size limits.
- 📨 **Wire format** — Parse and render RFC 822 and MIME, keeping blind recipients out of rendered headers by default.
- 🔁 **Durable delivery** — Queue work with Restate, pass idempotency keys through to providers and distinguish retryable failures.

## Crates

| Crate | Description | Version | Documentation |
|---|---|---|---|
| [`email-kit`](crates/email-kit/) | Use the message, transport and attachment APIs together | [![crates.io](https://img.shields.io/crates/v/email-kit?style=flat-square)](https://crates.io/crates/email-kit) | [![docs.rs](https://img.shields.io/docsrs/email-kit?style=flat-square)](https://docs.rs/email-kit) |
| [`email-message`](crates/email-message/) | Build validated messages and envelopes | [![crates.io](https://img.shields.io/crates/v/email-message?style=flat-square)](https://crates.io/crates/email-message) | [![docs.rs](https://img.shields.io/docsrs/email-message?style=flat-square)](https://docs.rs/email-message) |
| [`email-message-wire`](crates/email-message-wire/) | Parse and render RFC 822 and MIME | [![crates.io](https://img.shields.io/crates/v/email-message-wire?style=flat-square)](https://crates.io/crates/email-message-wire) | [![docs.rs](https://img.shields.io/docsrs/email-message-wire?style=flat-square)](https://docs.rs/email-message-wire) |
| [`email-transport`](crates/email-transport/) | Implement a provider or write generic delivery code | [![crates.io](https://img.shields.io/crates/v/email-transport?style=flat-square)](https://crates.io/crates/email-transport) | [![docs.rs](https://img.shields.io/docsrs/email-transport?style=flat-square)](https://docs.rs/email-transport) |
| [`email-transport-lettre`](crates/email-transport-lettre/) | Submit messages to an SMTP relay | [![crates.io](https://img.shields.io/crates/v/email-transport-lettre?style=flat-square)](https://crates.io/crates/email-transport-lettre) | [![docs.rs](https://img.shields.io/docsrs/email-transport-lettre?style=flat-square)](https://docs.rs/email-transport-lettre) |
| [`email-transport-resend`](crates/email-transport-resend/) | Send through the Resend API | [![crates.io](https://img.shields.io/crates/v/email-transport-resend?style=flat-square)](https://crates.io/crates/email-transport-resend) | [![docs.rs](https://img.shields.io/docsrs/email-transport-resend?style=flat-square)](https://docs.rs/email-transport-resend) |
| [`email-transport-cloudflare`](crates/email-transport-cloudflare/) | Send from a Cloudflare Worker | [![crates.io](https://img.shields.io/crates/v/email-transport-cloudflare?style=flat-square)](https://crates.io/crates/email-transport-cloudflare) | [![docs.rs](https://img.shields.io/docsrs/email-transport-cloudflare?style=flat-square)](https://docs.rs/email-transport-cloudflare) |
| [`email-attachment`](crates/email-attachment/) | Resolve references before delivery | [![crates.io](https://img.shields.io/crates/v/email-attachment?style=flat-square)](https://crates.io/crates/email-attachment) | [![docs.rs](https://img.shields.io/docsrs/email-attachment?style=flat-square)](https://docs.rs/email-attachment) |
| [`email-attachment-opendal`](crates/email-attachment-opendal/) | Read attachments from an OpenDAL store | [![crates.io](https://img.shields.io/crates/v/email-attachment-opendal?style=flat-square)](https://crates.io/crates/email-attachment-opendal) | [![docs.rs](https://img.shields.io/docsrs/email-attachment-opendal?style=flat-square)](https://docs.rs/email-attachment-opendal) |
| [`email-transport-restate`](crates/email-transport-restate/) | Queue messages through Restate ingress | [![crates.io](https://img.shields.io/crates/v/email-transport-restate?style=flat-square)](https://crates.io/crates/email-transport-restate) | [![docs.rs](https://img.shields.io/docsrs/email-transport-restate?style=flat-square)](https://docs.rs/email-transport-restate) |
| [`restate-email`](crates/restate-email/) | Embed the Restate service in a worker | [![crates.io](https://img.shields.io/crates/v/restate-email?style=flat-square)](https://crates.io/crates/restate-email) | [![docs.rs](https://img.shields.io/docsrs/restate-email?style=flat-square)](https://docs.rs/restate-email) |
| [`restate-email-endpoint`](crates/restate-email-endpoint/) | Run the standalone Restate endpoint | [![crates.io](https://img.shields.io/crates/v/restate-email-endpoint?style=flat-square)](https://crates.io/crates/restate-email-endpoint) | [Configuration](crates/restate-email-endpoint/README.md#configuration) |

## Quick start

With Rust 1.98 or newer, create a binary and enable wire rendering:

```bash
cargo new mail-preview
cd mail-preview
cargo add email-kit --features wire
```

In `src/main.rs`, build a message and print the bytes you could submit to an SMTP relay:

```rust
use email_kit::prelude::{Body, Message, render_rfc822};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let message = Message::builder(Body::text("Your order is on its way."))
        .from_mailbox("Shop <orders@example.com>".parse()?)
        .to(vec!["Ada <ada@example.com>".parse()?])
        .subject("Shipping update")
        .build_outbound()?;

    let bytes = render_rfc822(message.as_message())?;
    println!("{}", String::from_utf8(bytes)?);
    Ok(())
}
```

```bash
cargo run
```

Look for `Subject: Shipping update` followed by the message body. This preview
stays on your machine. To test delivery locally, try the [Mailpit walkthrough](examples/restate-endpoint/).

## Examples

| Example | Description |
|---|---|
| [Restate and Mailpit](examples/restate-endpoint/) | Send to a local inbox and resolve a file from S3-compatible storage with Docker Compose. |
| [SMTP](crates/email-transport-lettre/README.md#examples) | Send through a relay using `SMTP_URL` and `SMTP_TO`. |
| [Resend](crates/email-transport-resend/README.md#examples) | Send a tagged message with an API key and an optional template. |
| [Cloudflare Worker](examples/cloudflare-worker/) | Exercise a `send_email` binding with an optional attachment. |
| [Restate workers](crates/restate-email/README.md#examples) | Host a custom transport or a Resend-backed service. |
| [Restate clients](crates/email-transport-restate/README.md#examples) | Invoke the example worker or switch between direct and queued delivery. |

## Documentation

| I want to… | Start here |
|---|---|
| Choose a body type or model a mailbox | [Message API](https://docs.rs/email-message) |
| Implement a delivery adapter | [Transport contracts](https://docs.rs/email-transport) |
| Load attachments just before delivery | [Resolvers](crates/email-attachment/) and [OpenDAL storage](crates/email-attachment-opendal/) |
| Wait for delivery instead of queue acceptance | [Invocation modes](crates/email-transport-restate/README.md#invocation-modes) |
| Configure SMTP, storage or request identity | [Restate endpoint](crates/restate-email-endpoint/) |

## Feature flags

### `email-kit`

| Feature | Default | Description |
|---|:---:|---|
| `default` | ✅ | Forward component defaults, including serialization via `email-transport`. No provider is selected. |
| `arbitrary` | | Generate message values for fuzzing. |
| `attachment-opendal` | | Resolve paths through a configured OpenDAL operator. |
| `schemars` | | Generate JSON Schema for message and transport types. |
| `serde` | | Enable serialization explicitly, including options for Resend when selected. |
| `tracing` | | Instrument sends with `TracingTransport`. |
| `transport-all` | | Enable Lettre and Resend for native applications. |
| `transport-all-wasm` | | Enable Cloudflare and Resend for WebAssembly. |
| `transport-cloudflare` | | Use a Workers `send_email` binding. |
| `transport-lettre` | | Submit to SMTP with Lettre. |
| `transport-resend` | | Send through Resend's HTTP API. |
| `wire` | | Parse and render RFC 822 and MIME. |

With `default-features = false`, choose serialization and backend features explicitly.
For queued delivery, add [`email-transport-restate`](crates/email-transport-restate/) separately.

## Platform support

| Platform | Support | Notes |
|---|---|---|
| Native Rust | Supported | Use Tokio for SMTP and the Restate service. |
| `wasm32-unknown-unknown` | Supported | CI compiles message, wire, Resend and Restate ingress code. SMTP and the Restate server require native targets. |
| Cloudflare Workers | Supported | Sending requires a binding in `workerd`. CI builds the Worker bundle; the [live exercise](examples/cloudflare-worker/) uses a real account. |

## Security considerations

Restrict untrusted callers to authorized recipients, transport keys and attachment stores.
Provider-specific options can be ignored by other transports, so enforce delivery restrictions before dispatch.
For Restate, [authenticate the worker's requests](crates/restate-email-endpoint/README.md#request-identity)
and protect access to ingress separately.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
