# Changelog

## v1.0.0 (2026-05-19)

### Highlights

RustGraph v1.0.0 — a high-performance graph database written in Rust with full ISO GQL support, 115+ graph algorithms, and enterprise-grade features.

### Query Language (GQL)
- Full ISO GQL support: MATCH/INSERT/SET/DELETE/MERGE, OPTIONAL/MANDATORY MATCH
- MATCH DIFFERENT EDGES, CALL/OPTIONAL CALL subqueries
- CALL IN TRANSACTIONS OF N ROWS (ON ERROR CONTINUE/BREAK/FAIL)
- WITH RECURSIVE, Window Functions, UPSERT (node + edge)
- QPP {m,n} quantified path patterns (bare QPP, group variable validation)
- SHORTEST/ANY/ALL/CHEAPEST PATH with Selector+PathMode combinations
- UNION/EXCEPT/EXISTS, LOAD CSV/JSON/EXCEL/XML/SQL, EXPORT CSV
- PATH()/PATH[] constructors, TYPEOF() parameterized lists
- VECTOR_DISTANCE() with 6 metrics, NaN/Infinity literals
- Nested SET paths, MERGE ON INSERT SET, INSERT OVERWRITE

### DDL & Schema
- CREATE/ALTER/DROP GRAPH/SCHEMA/INDEX/UNIQUE/FULLTEXT/EXPRESSION INDEX
- Schema-free mode (CREATE GRAPH SCHEMALESS) and closed graph mode
- NOT NULL/UNIQUE/CHECK/Property Type Constraints, TTL
- ISO GQL CONSTRAINT syntax, ALTER GRAPH RENAME TO, FLUSH
- Triggers (BEFORE/AFTER on INSERT/DELETE/SET)

### Performance
- SIMD acceleration (AVX-512/AVX2/SSE4.2/NEON)
- Arrow Flight for high-throughput data transfer
- Cranelift JIT compilation, Push-mode execution
- PropertyCacheLayer with ArcSwap O(1) reads + 5-level memory budget
- GraphCache + CSR topology, parallel sorting, streaming SIMD filter
- RocksDB auto-tuning, BulkImportEngine + SST Ingest
- CountPushdown O(1) optimization

### Graph Algorithms
- 115+ algorithms covering centrality, community detection, path finding, network flow, similarity, link prediction, embeddings, GNN, clustering, and more
- Incremental algorithms (PageRank, WCC, Degree, LabelPropagation, TriangleCount)
- ML Pipeline (train/test split, node classification, link prediction)

### Distributed
- Percolator 2PC, Raft failover, multi-datacenter support
- Online scaling, read replicas, cross-shard path traversal
- Pregel Bridge (10 algorithms), adaptive routing, rolling upgrades

### Security
- 2FA TOTP, Keycloak SSO (OIDC), SAML, LDAP, OAuth2/OIDC
- RBAC with 39 fine-grained permissions
- Static encryption (AES-256-GCM + SM4-GCM)
- Audit logging, IP whitelist/blacklist, password policies

### Protocols & Connectivity
- HTTP REST, Bolt (Neo4j compatible), gRPC, WebSocket
- TLS across all protocols
- MCP Server (stdio JSONRPC 2.0)
- SDKs: Node.js, Python, Java, Go, Spark Connector

### Vector & AI
- HNSW vector index with PQ compression
- Vector ANN queries with ORDER BY ai.distance() LIMIT k
- 16 AI vector functions
- Multi-provider embedding (OpenAI/Anthropic/Gemini/xAI/Ollama/DeepSeek/Qwen/MiniMax/LMStudio)

### Installation

```bash
# One-line install (Linux/macOS)
curl -sSL https://raw.githubusercontent.com/victor62-wh/rustgraph-releases/main/install.sh | bash

# Install specific version
curl -sSL ... | bash -s -- --version v1.0.0
```

### Platform Support

| Platform | Architecture | Format |
|----------|-------------|--------|
| Linux | x86_64 | tar.gz |
| Linux | aarch64 | tar.gz |
| macOS | x86_64 (Intel) | tar.gz |
| macOS | aarch64 (Apple Silicon) | tar.gz |
| Windows | x86_64 | zip |
