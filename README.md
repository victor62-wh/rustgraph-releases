# RustGraph Releases

Binary releases for [RustGraph](https://github.com/victor62-wh/rustgraph-releases) — a high-performance graph database written in Rust.

## Quick Install

```bash
curl -sSL https://raw.githubusercontent.com/victor62-wh/rustgraph-releases/main/install.sh | bash
```

## Features

- Full ISO GQL query language support
- 115+ graph algorithms
- SIMD-accelerated execution (AVX-512/AVX2/SSE4.2/NEON)
- Distributed mode with Raft consensus
- Vector search with HNSW indexing
- Enterprise security (RBAC, 2FA, SSO, encryption)
- Multi-protocol: HTTP, Bolt (Neo4j compatible), gRPC, WebSocket

## Downloads

See [Releases](https://github.com/victor62-wh/rustgraph-releases/releases) for platform-specific binaries.

| Platform | Architecture | Binary |
|----------|-------------|--------|
| Linux | x86_64 | `rustgraph-server-linux-x86_64.tar.gz` |
| Linux | aarch64 | `rustgraph-server-linux-aarch64.tar.gz` |
| macOS | Intel | `rustgraph-server-darwin-x86_64.tar.gz` |
| macOS | Apple Silicon | `rustgraph-server-darwin-aarch64.tar.gz` |
| Windows | x86_64 | `rustgraph-server-windows-x86_64.zip` |

Each archive contains:
- `rustgraph-server` — the database server
- `rgql` — command-line client
- `rustgraph-mcp` — MCP server for AI tool integration
- `rustgraph.toml` — default configuration
- `README.md` — quick start guide

## Client SDKs

- **Python**: `pip install rustgraph`
- **Node.js**: `npm install @rustgraph/client`
- **Java**: Maven Central `com.rustgraph:rustgraph-client`
- **Go**: `go get github.com/rustgraph/rustgraph-go`
- **Spark**: Maven Central `com.rustgraph:rustgraph-spark`

## License

Apache 2.0
