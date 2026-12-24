# restate-email

[![crates.io](https://img.shields.io/crates/v/restate-email?style=flat-square)](https://crates.io/crates/restate-email)
[![docs.rs](https://img.shields.io/docsrs/restate-email?style=flat-square)](https://docs.rs/restate-email)
[![Rust version](https://img.shields.io/crates/msrv/restate-email?style=flat-square)](https://crates.io/crates/restate-email)

**Durable Restate service contracts for outbound email delivery.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

## Quick start

To run a worker locally, start an SMTP sink such as Mailpit on port 1025.
Add the service, the SMTP adapter and a Tokio runtime to a Rust binary:

```bash
cargo add restate-email
cargo add email-kit --features transport-lettre
cargo add tokio --features macros,rt-multi-thread
```

Use the matching SDK series when embedding the worker. In `Cargo.toml`,
let `restate-email` select the request identity backend. Enabling both
`rust_crypto` and `aws_lc_rs` prevents `jsonwebtoken` from choosing a default provider.

```toml
[dependencies]
restate-sdk = { version = "0.14", default-features = false, features = ["http_server"] }
```

In `src/main.rs`, register the local relay under the key `transactional`:

```rust
use email_kit::transport::lettre::LettreTransport;
use restate_email::{Service, StaticTransportRegistry};
use restate_sdk::{endpoint::Endpoint, http_server::HttpServer, service::IntoServiceDefinition};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut registry = StaticTransportRegistry::new();
    registry.insert("transactional", LettreTransport::from_url("smtp://127.0.0.1:1025")?);
    let service = Service::new(registry).into_service_definition();
    let endpoint = Endpoint::builder().bind(service).build();
    HttpServer::new(endpoint).listen_and_serve("127.0.0.1:9080".parse()?).await;
    Ok(())
}
```

Run `cargo run` and register `http://127.0.0.1:9080` with a local Restate server.
The service appears as `Email.send`. Invoke it through ingress using the
`transactional` key to see the message in the SMTP sink. For deployments,
[configure request identity](#securing-the-worker).

## Examples

- The [basic worker](examples/restate_email_worker.rs) starts an SDK endpoint with a resolver-decorated example transport: `cargo run -p restate-email --example restate_email_worker`.
- The [Resend-backed worker](examples/restate_resend_worker.rs) requires `RESEND_API_KEY`, `RESEND_FROM`, and `RESEND_TO`: `cargo run -p restate-email --features transport-resend --example restate_resend_worker`.

The worker examples expose raw Restate SDK endpoints for registration with Restate; they are not plain JSON HTTP handlers. Invoke `Email.send` through Restate ingress. Set `RESTATE_IDENTITY_KEY` (one key or a comma-separated list) to require signed requests. Caller-side examples live in [`email-transport-restate`](https://crates.io/crates/email-transport-restate).

## Feature flags

Default features enable the Restate worker service adapter. The SDK-free wire
contract remains available with default features disabled.

| Feature | Default | Description |
|---|:---:|---|
| `service` | ✅ | Enable `Service`, the worker registry and `restate-sdk`. |
| `rfc5322-string-compat` | | Accept RFC 5322 strings alongside typed addresses in queue payloads and generated schemas. |
| `schemars` | | Derive JSON Schema for queue, message and transport types. |
| `transport-resend` | | Enable `service` and deserialize Resend options through `email-kit`. |

See the [crate documentation](https://docs.rs/restate-email/latest/restate_email/) for API and feature semantics and the [generated feature graph](https://docs.rs/crate/restate-email/latest/features) for activation details.

## Scope

- Defines a serializable, registry-decoded `SendRequest` around a validated `email_message::OutboundMessage`.
- Resolves named `email_transport::Transport` registrations and dispatches messages through them.
- Exposes delivery as the Restate `Email.send` service handler.
- Maps worker and transport failures into Restate retry semantics.

## Key types

- `SendRequest`: transport reference, validated outbound message, and typed send-time options.
- `SendRequestSeed`: registry-driven deserializer for queued requests and provider-specific options.
- `TransportResolver`: resolves a transport key to a configured `Transport`.
- `StaticTransportRegistry`: owned registry for fixed-key worker setups.
- `Service`: Restate service wrapper that hydrates transport options and dispatches inside a named, journaled `ctx.run` action.
- `SendResponse`: serializable response containing the transport `SendReport`.
- `InvocationMode` / `RestateSendOptions`: how far a Restate-backed send is followed (`Queued` or `Sent`), as a transport default and as a per-send `"restate"` transport option.

Provider-specific `transport_options` use best-effort union semantics. A caller
may include slices for every provider it supports; the selected transport takes
its own registered provider slice, and unrecognized provider keys are ignored.
This preserves deployment-time transport switching, but switching transports
may drop provider-specific behavior such as tags.

Consequently, `transport_options` may only add or relax behavior. Controls that
constrain delivery, such as sandbox mode, suppression-list toggles, or
"never deliver to real recipients", must be core `SendOptions` that every
transport honors or rejects. See the
[`TransportOption` safety boundary](https://docs.rs/email-transport/latest/email_transport/trait.TransportOption.html).

## Caller-side transport

The caller-side ingress transport lives in
[`email-transport-restate`](https://crates.io/crates/email-transport-restate).
It submits this crate's `SendRequest` contract through Restate ingress
(`/restate/send/Email/send` and `/restate/call/Email/send`) without depending
on `restate-sdk`, follows a send as far as its `InvocationMode` says, and
authenticates to Restate Cloud ingress with a bearer token.

## Attachment preparation

Attachment preparation composes at registry construction rather than in `Service`. Wrap a provider transport in `email_kit::attachment::AttachmentResolvingTransport` to resolve reference-backed attachments inside the existing `send_email` action before provider delivery:

```rust
use email_kit::attachment::{MapResolver, AttachmentResolvingTransport, SchemeRouter};
use restate_email::StaticTransportRegistry;

let resolver = SchemeRouter::new().with_resolver(
    "docs",
    MapResolver::new().with_entry("report.txt", b"report contents".to_vec()),
);
let mut registry = StaticTransportRegistry::new();
registry.insert(
    "transactional",
    AttachmentResolvingTransport::new(provider_transport, resolver),
);
```

A queued attachment reference such as `docs:report.txt` is then materialized at delivery time. Resolved bytes are not journaled, so retries may observe changed content; use immutable or versioned references when retry attempts must deliver identical bytes.

## Securing the worker

Restate signs every request it makes to an SDK endpoint when the runtime is
configured with a request identity key. Register the matching `publickeyv1_...`
public keys on the endpoint builder to reject unsigned requests:

```rust
let endpoint = Endpoint::builder()
    .bind(service)
    .identity_key("publickeyv1_w7YHemBctH5Ck2nQRQ47iBBqhNHy4FV7t2Usbye2A6f")?
    .identity_key("publickeyv1_ChjENKeMvCtRnqG2mrBK1HmPKufgFUc98K8B3ononQvp")?
    .build();
```

Multiple keys stay valid at once, so rotation is a deployment change: register
the old and the new key, switch the runtime to the new private key, then drop
the old one. Identity keys authenticate the Restate runtime to the worker;
callers authenticate to Restate ingress separately (see
`email-transport-restate`).

## Retry behavior

Retryable transport failures remain retryable Restate handler failures. Unknown transport keys, validation failures, and other permanent errors become terminal Restate errors.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
