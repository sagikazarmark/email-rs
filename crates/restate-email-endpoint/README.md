# restate-email-endpoint

[![crates.io](https://img.shields.io/crates/v/restate-email-endpoint?style=flat-square)](https://crates.io/crates/restate-email-endpoint)
[![Rust version](https://img.shields.io/crates/msrv/restate-email-endpoint?style=flat-square)](https://crates.io/crates/restate-email-endpoint)

**Standalone endpoint hosting the email service for [Restate](https://restate.dev/).**

Part of [email-rs](https://github.com/sagikazarmark/email-rs).

## Quick start

```bash
cargo install restate-email-endpoint
```

For a local test, save this as `restate-email.toml` with an SMTP sink listening on port 1025:

```toml
[transports.transactional]
provider = "smtp"
url = "smtp://127.0.0.1:1025"
```

```bash
restate-email --config restate-email.toml --port 9080
```

Register the endpoint with Restate, then invoke `Email.send` through Restate
ingress using the `transactional` transport. This configuration accepts unsigned
requests; configure [request identity](#request-identity) outside local testing.

## Examples

The [Docker Compose walkthrough](https://github.com/sagikazarmark/email-rs/tree/main/examples/restate-endpoint)
starts Restate, registers the endpoint and sends a message with an attachment to Mailpit.

## Feature flags

The default build enables `minimal` and `transport-all`. For a smaller binary, disable default features and pick `minimal` plus the transports you need.

| Feature | Default | Description |
|---|:---:|---|
| `minimal` | ✅ | Component defaults, queue schemas, RFC 5322 string addresses and tracing. |
| `transport-all` | ✅ | Enable the three features below. |
| `attachment-opendal` | ✅ | Configure OpenDAL resolvers. Without it, limits still apply to byte-backed attachments. |
| `transport-lettre` | ✅ | Use `provider = "smtp"` with a Lettre URL. |
| `transport-resend` | ✅ | Send through Resend and deserialize its provider options. |

The binary target requires at least one transport feature and fails the build with a clear error without one:

```bash
cargo install restate-email-endpoint --no-default-features --features minimal,transport-lettre
```

See the [generated feature graph](https://docs.rs/crate/restate-email-endpoint/latest/features) for activation details.

## Configuration

The `restate-email` binary reads a JSON, YAML, or TOML configuration file and applies `RESTATE_EMAIL_` environment overrides. At least one transport must be configured.

```toml
identity_keys = ["publickeyv1_w7YHemBctH5Ck2nQRQ47iBBqhNHy4FV7t2Usbye2A6f"]

[transports.transactional]
provider = "resend"
api_key = "re_..."

[attachments]
max_attachment_bytes = 26214400
max_total_bytes = 41943040

[attachments.resolvers.docs]
type = "opendal"
service = "s3"
bucket = "example-docs"
root = "/outbound"
```

The Restate service name is `Email`. Invoke its `send` handler with a `restate_email::SendRequest` whose transport key matches a configured entry. In the example above, an attachment reference such as `docs:reports/quarterly.pdf` is resolved as `reports/quarterly.pdf` within the configured S3 bucket and root before Resend receives the message.

The `[attachments]` section is optional. When present, every configured transport is wrapped with attachment preparation. The resolver key is the reference routing prefix, and all fields other than `type` and `service` are passed to the selected OpenDAL service as operator options. Supported services include `azblob`, `fs`, `gcs`, `http`, and `s3`.

With the `transport-lettre` feature (also enabled by `transport-all`), SMTP transports are configured through a Lettre connection URL:

```toml
[transports.notifications]
provider = "smtp"
url = "smtps://user:password@smtp.example.com:465"
```

The URL carries credentials, host, port, EHLO name, and TLS mode (`smtp://`, `smtps://`, and the `?tls=` query parameter) as documented by Lettre's `AsyncSmtpTransport::from_url`.

Without `[attachments]`, byte-backed messages work unchanged and provider transports reject unresolved references terminally. Missing objects, unsupported references, access failures, and size violations are terminal; transient storage failures are retryable. Resolution occurs during the existing `send_email` Restate action, and resolved bytes are not journaled. Use immutable or versioned references when retries must resolve identical content.

## Request identity

Restate signs every request it makes to a service endpoint when the runtime is
configured with a request identity key. `identity_keys` lists the matching
`publickeyv1_...` public keys; with at least one key configured the endpoint
rejects unsigned requests. Multiple keys stay valid at once, so rotation is a
config change: add the new key, switch the runtime to the new private key, then
drop the old one. The environment override accepts a comma-separated list:

```bash
RESTATE_EMAIL_IDENTITY_KEYS="publickeyv1_old,publickeyv1_new" restate-email --config restate-email.toml
```

Without `identity_keys` the endpoint accepts unsigned requests. Identity keys
authenticate the Restate runtime to this endpoint; callers authenticate to
Restate ingress separately (see
[`email-transport-restate`](https://crates.io/crates/email-transport-restate)).

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
