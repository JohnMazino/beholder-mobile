# Changelog

## Unreleased

- Android Wi-Fi multicast lock for mDNS discovery.
- Manual server address entry when the QR host is unreachable (VPN/CGNAT).
- Single "add server" action on the server list.
- Clearer host-lookup and timeout hints.

## 0.1.0 — M4

- Flutter scaffold for Android, iOS and Linux.
- Pairing screen:
  - camera QR scanning (`mobile_scanner`);
  - manual `bh1:` payload paste;
  - payload v1/v2 decoder with mDNS host derivation.
- Connection:
  - TLS certificate pinning;
  - REST (`/info`, `/metrics`, Docker logs);
  - mDNS discovery and candidate fallback.
- Server management:
  - Drift/SQLite storage;
  - secure per-server tokens;
  - multi-server list, selection and deletion.
- Live dashboard:
  - WebSocket stream with reconnect/backoff;
  - app lifecycle pause/resume;
  - CPU/RAM/disk/network/GPU/Docker cards and alerts.
- History:
  - 10-second sampling, 30-day retention;
  - SQLite aggregation on read;
  - 1h/6h/24h/7d/30d ranges and custom line chart.
- Docker:
  - container summary and full list;
  - detail screen with health/restarts/PIDs/network/block I/O;
  - logs with 100/500/1000 line tail.
- GPU:
  - per-GPU busy/temp/VRAM section.
- Engineering:
  - 37 unit/widget tests;
  - `flutter analyze` clean;
  - Linux and Android debug builds;
  - GitHub Actions CI workflow.
