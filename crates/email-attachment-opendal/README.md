# email-attachment-opendal

[![crates.io](https://img.shields.io/crates/v/email-attachment-opendal?style=flat-square)](https://crates.io/crates/email-attachment-opendal)
[![docs.rs](https://img.shields.io/docsrs/email-attachment-opendal?style=flat-square)](https://docs.rs/email-attachment-opendal)
[![Rust version](https://img.shields.io/crates/msrv/email-attachment-opendal?style=flat-square)](https://crates.io/crates/email-attachment-opendal)

**OpenDAL attachment resolution for email-rs.**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

## Quick start

```bash
cargo add email-attachment-opendal --features services-memory
cargo add email-attachment email-message
cargo add tokio --features macros,rt-multi-thread
```

Try this in `src/main.rs`. Run `cargo run` to read `report.txt` from an
in-memory store and print `Hello` without storage credentials.

```rust
use email_attachment::AttachmentResolver;
use email_attachment_opendal::{OpendalResolver, opendal::{Operator, services::Memory}};
use email_message::AttachmentReference;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let operator = Operator::new(Memory::default())?;
    operator.write("report.txt", b"Hello".to_vec()).await?;
    let resolver = OpendalResolver::new(operator, 25 * 1024 * 1024);
    let attachment = resolver.resolve(&AttachmentReference::new("report.txt")).await?;
    println!("{}", String::from_utf8(attachment.bytes)?);
    Ok(())
}
```

`OpendalResolver` reads attachment paths through an `opendal::Operator` configured at application startup. References cannot select a service, endpoint, bucket, root, or credentials. Each resolver is limited to its operator's configured store and root.

The resolver requires a per-attachment byte limit. When `stat` reports a size over the limit, the read is rejected early; otherwise the content is read through a capped reader that retains at most one byte past the limit, so oversized attachments fail regardless of what `stat` reported.

Register multiple resolvers with `email_attachment::SchemeRouter` to use multiple stores. For a resolver registered as `assets`, both `assets:images/logo.png` and `assets://images/logo.png` are passed to the resolver as `images/logo.png`.

## Feature flags

| Feature | Default | Description |
|---|:---:|---|
| `default` | ✅ | Forward OpenDAL's default runtime, HTTP and layer features. |
| `services-azblob` | | Azure Blob Storage |
| `services-fs` | | Local filesystem |
| `services-gcs` | | Google Cloud Storage |
| `services-http` | | HTTP resources |
| `services-memory` | | In-memory objects |
| `services-s3` | | S3-compatible storage |

For other services, enable the service on a direct `opendal` dependency when constructing the operator.

See the [crate documentation](https://docs.rs/email-attachment-opendal/latest/email_attachment_opendal/) for feature semantics and the [generated feature graph](https://docs.rs/crate/email-attachment-opendal/latest/features) for activation details.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
