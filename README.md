# Beholder Mobile

Flutter client for the **Beholder** Linux monitoring agent
([beholder-core](https://github.com/JohnMazino/beholder-core)).

The app connects to an agent over HTTPS/WebSocket, shows live server metrics and
stores its own history locally. The initial scaffold is in place; pairing and
dashboard screens are next.

## Status (M1)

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
  - server/token storage with Drift + secure storage;
  - first connected screen with CPU/RAM/disk/network/GPU/Docker summary.
- Next: WebSocket live dashboard, reconnect/backoff, history charts.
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
