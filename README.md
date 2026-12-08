# Beholder Mobile

Flutter client for the **Beholder** Linux monitoring agent
([beholder-core](https://github.com/JohnMazino/beholder-core)).

The app connects to an agent over HTTPS/WebSocket, shows live server metrics and
stores its own history locally. The initial scaffold is in place; pairing and
dashboard screens are next.

## Status (M2)

- Flutter project created (`android`, `ios`, `linux`).
- Pairing screen:
  - camera QR scanning on Android/iOS (`mobile_scanner`);
  - manual payload/link paste with clipboard button;
  - `bh1:` payload v1/v2 decoder with mDNS host derivation;
  - server confirmation sheet.
- Connection core:
  - TLS certificate pinning (`sha256(cert.der)[0..16]`);
  - REST client for `/api/v1/info`, `/api/v1/metrics` and Docker logs;
  - mDNS discovery (`_beholder._tcp`);
  - server/token storage with Drift + secure storage.
- Multi-server:
  - saved server list with selection, deletion and reconnect;
  - mDNS/public-host/saved-host resolution.
- Live dashboard:
  - WebSocket `/api/v1/stream` with reconnect/backoff;
  - pause/resume on app lifecycle;
  - CPU/RAM/disk/network/GPU/Docker cards, progress bars and alerts.
- History (M3):
  - samples persisted every 10 seconds, kept for 30 days;
  - on-read SQLite aggregation into chart buckets;
  - 1h / 6h / 24h / 7d / 30d ranges;
  - custom CPU/RAM/disk line chart without extra chart dependencies.
- Next: Docker details, alerts polish and onboarding (M4/M5).
- Target protocol: pairing payload v2 + snapshot schema v2 from
  [`PROTOCOL.md`](https://github.com/JohnMazino/beholder-core/blob/main/PROTOCOL.md).

## Requirements

- Flutter 3.50.2 or newer.
- Android SDK + JDK 17+ for Android builds.
- macOS + Xcode for iOS builds.

The Linux desktop target is useful for quick UI development.

## Run

```bash
flutter pub get
flutter run -d linux      # local UI development
flutter run -d android    # after Android SDK setup
```

## Test and analyze

```bash
flutter analyze
flutter test
```

## Roadmap

1. Pairing: camera QR scan, payload v2 decoder, certificate pinning.
2. mDNS discovery (`_beholder._tcp`) and fallback to the public/DDNS host.
3. WebSocket client with reconnect/backoff.
4. Dashboard: CPU, memory, disks, network, GPU, Docker.
5. Local history cache and charts.
6. Alerts and push notifications (requires a relay/FCM/APNs backend).

## License

MIT. See [LICENSE](LICENSE).
