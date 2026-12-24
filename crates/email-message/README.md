# email-message

[![crates.io](https://img.shields.io/crates/v/email-message?style=flat-square)](https://crates.io/crates/email-message)
[![docs.rs](https://img.shields.io/docsrs/email-message?style=flat-square)](https://docs.rs/email-message)
[![Rust version](https://img.shields.io/crates/msrv/email-message?style=flat-square)](https://crates.io/crates/email-message)

**Typed, provider-neutral outbound email messages and addresses.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

## Quick start

```bash
cargo add email-message
```

```rust
use email_message::{Address, Body, Message};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let message = Message::builder(Body::text("Hello"))
        .from_mailbox("sender@example.com".parse()?)
        .to(vec![Address::Mailbox("recipient@example.com".parse()?)])
        .subject("Welcome")
        .build_outbound()?;

    assert_eq!(message.as_message().subject(), Some("Welcome"));
    Ok(())
}
```

## Feature flags

No features are enabled by default.

| Feature | Default | Description |
|---|:---:|---|
| `arbitrary` | | Implement `arbitrary::Arbitrary` for fuzzing and property generation. |
| `mime` | | Expose `Body::Mime` and `MimePart`. MIME value types are always available. |
| `rfc5322-string-compat` | | Accept RFC 5322 strings alongside typed address objects in Serde and JSON Schema. |
| `schemars` | | Derive JSON Schema for public model types. |
| `serde` | | Serialize public model types and byte-backed attachments. |

See the [crate documentation](https://docs.rs/email-message/latest/email_message/) for API and feature semantics and the [generated feature graph](https://docs.rs/crate/email-message/latest/features) for activation details.

## Scope

- This crate models outbound email content and addresses.
- RFC822 and MIME wire parsing and rendering are provided by [`email-message-wire`](https://crates.io/crates/email-message-wire).
- Provider-specific limits and operational policies belong to transport crates.
- This crate currently requires `std`; its parsing backends and owned parser components are not `no_std`-ready.

## Stability

- `EmailAddress` values are normalized through `addr-spec` during parsing.
- Address display-name formatting may be canonicalized by `Display` and is not guaranteed to preserve source bytes.
- Address and message parse-render round trips preserve semantic values, not raw wire formatting.
- Public enums marked `#[non_exhaustive]` may gain variants in minor releases.

## Metadata policy

Put provider-agnostic message semantics and outbound headers in `Message`. Provider-specific controls belong in transport crates as typed `TransportOptions`, and new `Message` fields should have stable meaning across structured and raw delivery.

With `serde` enabled, `Message` can be used in queued worker payloads. `AttachmentBody::Reference` represents large attachments that a worker must resolve to bytes before transport delivery; reference resolution intentionally remains outside this crate.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
