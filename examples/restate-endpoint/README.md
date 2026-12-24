# Restate email endpoint example

**Send a message through [email-rs](../../) and Restate, then open its attachment in a local Mailpit inbox.**

The [Docker Compose stack](compose.yaml) uses RustFS for S3-compatible storage.
You need Docker with Compose 5.3 or later for the [init containers](https://docs.docker.com/compose/how-tos/init-containers/).
No external provider account is required.

[Project](../../) · [Endpoint configuration](../../crates/restate-email-endpoint/README.md#configuration) · [API reference](https://docs.rs/restate-email)

## Run locally

From `examples/restate-endpoint`, start the stack:

```bash
docker compose up -d --build
```

The first run builds the endpoint image from source, which takes a few minutes. Once everything is
up, the init hooks have seeded `config/restate-email.toml`, created the `attachments` bucket,
uploaded `hello.txt`, and registered the deployment; the `Email` service with its `send` handler
shows up in the Restate UI at <http://localhost:9070>.

### Send an email

Either open the `Email` service in the Restate UI at <http://localhost:9070> and invoke the `send`
handler from the playground, or call the ingress directly. The attachment carries a *reference*
(`docs:hello.txt`) that the endpoint resolves from RustFS before handing the message to Mailpit:

```bash
curl http://localhost:8080/Email/send --json '{
  "transport": "transactional",
  "message": {
    "from": {"type": "mailbox", "email": "sender@example.com"},
    "to": [{"type": "mailbox", "email": "recipient@example.com"}],
    "subject": "Hello from email-rs",
    "body": {"type": "text", "text": "Hello from the Restate email endpoint!"},
    "attachments": [
      {
        "filename": "hello.txt",
        "content_type": "text/plain",
        "body": {"type": "reference", "reference": "docs:hello.txt"}
      }
    ]
  }
}'
```

The response reports the delivery, e.g. `{"report":{"provider":"smtp","accepted":["recipient@example.com"], ...}}`.

### Check delivery in Mailpit

Open <http://localhost:8025> and find **Hello from email-rs**. Open `hello.txt`
and check that it contains `Hello World`. You can also list messages with the [Mailpit API](https://mailpit.axllent.org/docs/api-v1/):

```bash
curl http://localhost:8025/api/v1/messages
```

To stop the example and remove the Restate and RustFS volumes:

```bash
docker compose down -v
```

## Configuration

The endpoint reads `config/restate-email.toml`, seeded from the [example configuration](config/restate-email.example.toml), once at startup. Edit it, then restart
the service:

```bash
docker compose restart restate-email
```

Restate keeps the registered deployment, so nothing else needs to change. To start over from the
template, delete the file and recreate the stack; the seeding hook only runs when the container is
created:

```bash
rm config/restate-email.toml
docker compose down && docker compose up -d
```

### Upload more attachments

Reference uploaded objects as `docs:<key>` in messages. Upload through the RustFS console at
<http://localhost:9001> (local username and password `rustfsadmin`), or from the host with curl's
built-in AWS request signing:

```bash
echo "More content" > more.txt
curl -sSf --aws-sigv4 aws:amz:us-east-1:s3 --user rustfsadmin:rustfsadmin \
  -X PUT --data-binary @more.txt http://localhost:9000/attachments/more.txt
```

## How it works

Restate registers the endpoint at `restate-email:9080` on the Compose network.
The `docs` resolver maps `docs:hello.txt` to `hello.txt` in the `attachments`
bucket. The `transactional` transport sends the resulting message to Mailpit at
`smtp://mailpit:1025`. The endpoint accepts unsigned requests in this local stack.
