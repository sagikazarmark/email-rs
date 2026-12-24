# Cloudflare Worker email example

**Send a message with an optional attachment through [email-rs](../../) and a Cloudflare `send_email` binding.**

The Worker returns a JSON delivery report or the provider's error code and retry classification.
The remote exercise sends real mail and consumes quota. Choose a recipient you control.

[Project](../../) · [Transport guide](../../crates/email-transport-cloudflare/) · [API reference](https://docs.rs/email-transport-cloudflare)

## Run locally

From the repository root, build the Worker without credentials using
[devenv](https://devenv.sh/):

```bash
devenv shell -- just worker-build
```

The bundle entry point is `examples/cloudflare-worker/build/index.js`.

### Send through Cloudflare

Use a Workers Paid account with a domain [onboarded to Email Service](https://developers.cloudflare.com/email-service/get-started/send-emails/).
Before domain onboarding, Cloudflare restricts delivery to [verified destinations](https://developers.cloudflare.com/email-service/configuration/email-routing-addresses/#destination-addresses).
Install [Wrangler](https://developers.cloudflare.com/workers/wrangler/install-and-update/)
and set `EMAIL_FROM` in [wrangler.toml](wrangler.toml) to an authorized sender.

From the repository root, enter the development shell for the matching
`worker-build` tools and start a remote development session:

```bash
devenv shell
cd examples/cloudflare-worker
wrangler dev --remote
```

In another terminal, replace `you@example.com` with your own address. Use the
URL Wrangler prints if it chooses a different port.

```bash
curl 'http://localhost:8787/?to=you@example.com'
curl 'http://localhost:8787/?to=you@example.com&attachment'
```

Look for `"provider":"cloudflare"` and a `provider_message_id` in the response.
The second message should include `hello.txt` containing `Hello World`.

## Configuration

| Variable | Required | Description |
|---|---|---|
| `EMAIL_FROM` | Yes | Sender mailbox read from `[vars]` for each request. |
| `EMAIL` | Yes | `[[send_email]]` binding used by `CloudflareTransport::from_env`. |

## How it works

In [src/lib.rs](src/lib.rs), `build_message` combines plain text and HTML, sets
`X-Example` and optionally attaches bytes. The transport passes those bytes to
the binding as a typed array. Try moving the recipient to `cc` or `bcc` to
see how empty recipient lists are handled, or remove `.subject(...)` to test
how Cloudflare handles an empty subject.

## Troubleshooting

| Problem | Solution |
|---|---|
| HTTP 400, missing `to` | Supply a mailbox in the `to` query parameter. |
| HTTP 403, `E_RECIPIENT_NOT_ALLOWED` | Check destination verification and the binding's recipient allowlist. |
| `E_SENDER_NOT_VERIFIED` or `E_SENDER_DOMAIN_NOT_AVAILABLE` | Check `EMAIL_FROM` and domain onboarding. |
| Attachments fail with the local simulator | Use the remote session above or a remote binding. Local simulation cannot serialize binary attachment content. |

## Limitations

The example accepts an unauthenticated `GET` with a caller-selected recipient.
Before deploying with `wrangler deploy`, authenticate callers and [restrict the binding](https://developers.cloudflare.com/email-service/configuration/send-bindings/).
