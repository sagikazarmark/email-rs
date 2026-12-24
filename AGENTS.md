# AGENTS.md

## Conventions

- Structure Rust source files with the primary public trait or struct first, then impls, then supporting types, then internal helpers, then tests.
- Prefer `foo.rs` + `foo/` over `foo/mod.rs`.
- Group local dependencies before external ones in each Cargo table, with a blank line between groups. Alphabetize each group.
- Run the shared `just` recipes in `devenv shell`; see [testing](docs/testing.md).
