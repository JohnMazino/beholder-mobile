# Beholder Mobile

Flutter client for the **Beholder** Linux monitoring agent
([beholder-core](https://github.com/JohnMazino/beholder-core)).

The app connects to an agent over HTTPS/WebSocket, shows live server metrics and
stores its own history locally. Supports Android, iOS and Linux desktop.

## Features

- Flutter app for Android, iOS and Linux.
- Pairing:
  - camera QR scanning on Android/iOS (`mobile_scanner`);
  - manual payload/link paste with clipboard button;
  - `bh1:` payload v1/v2 decoder with mDNS host derivation;
  - server confirmation sheet.
- Connection:
  - TLS certificate pinning (`sha256(cert.der)[0..16]`);
  - REST client for `/api/v1/info`, `/api/v1/metrics`, Docker and systemd;
  - mDNS discovery (`_beholder._tcp`);
  - server/token storage with Drift + secure storage.
- Multi-server:
  - saved server list with selection, deletion and reconnect;
  - mDNS/public-host/saved-host resolution;
  - server rename and address editing.
- Live dashboard:
  - WebSocket `/api/v1/stream` with reconnect/backoff;
  - pause/resume on app lifecycle;
  - CPU/RAM/disk/network/GPU/Docker cards, progress bars and alerts;
  - top processes by CPU or RAM and a full searchable process list;
  - CPU/RAM/network sparklines, pull-to-refresh and skeleton loading.
- History:
  - samples persisted every 10 seconds, kept for 30 days;
  - on-read SQLite aggregation into chart buckets;
  - metric selector: CPU, RAM, swap, disk, network, GPU;
  - 15m / 1h / 6h / 12h / 24h / 7d / 30d ranges;
  - network chart with separate rx/tx series.
- Detail screens:
  - CPU: per-core load, temperature, load average, sparkline;
  - GPU: busy, temperature, VRAM, sparkline;
  - disks: usage, inodes, disk I/O, SMART;
  - network: interfaces, rates, errors, drops;
  - system: host info, RAM/swap, fans, power, RAID/ZFS, systemd.
- Docker and GPU:
  - container summary and full list;
  - detail with health, restarts, PIDs, network/block I/O;
  - on-demand logs with 100/500/1000 lines and auto-refresh;
  - start/stop/restart with confirmation.
- Reliability:
  - offline cache of the last full snapshot with an OFFLINE banner;
  - connection diagnostics (mDNS, TCP, TLS/pin, HTTP, auth, WebSocket);
  - certificate rotation flow with explicit fingerprint confirmation;
  - token expiry shown in the system screen and a re-pair action on 401.
- App lock:
  - 6-digit PIN hashed with salted PBKDF2-HMAC-SHA256 (60k iterations)
    and stored in secure storage;
  - fingerprint / Face ID unlock via native Android and iOS biometric prompts;
  - automatic lock when the app goes to background;
  - 5 failed attempts trigger a 30-second lockout;
  - Android `FLAG_SECURE` blocks screenshots and recent-app previews;
  - PIN is not recoverable: reinstalling the app is required if forgotten.
- Alerts and actions:
  - alert history stored locally with active/resolved states;
  - Telegram notifications from the agent (works when the app is closed);
  - systemd restart and journal logs for failed services;
  - Wake-on-LAN from the offline server banner;
  - audit log on the agent.
- Settings:
  - light/dark/system theme;
  - clear stored history and alert history;
  - app/protocol info.

Target protocol: pairing payload v2 + snapshot schema v2 from
[`PROTOCOL.md`](https://github.com/JohnMazino/beholder-core/blob/main/PROTOCOL.md).

## Roadmap

- Release polish: icon, splash screen, release signing, AAB.
- iOS build (requires macOS + Xcode).
- Optional local notifications.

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

## Troubleshooting: connection timeouts

If the phone cannot connect but the server is reachable, check the address
written in the QR code:

- The agent embeds `server.public_host` (or an auto-detected public IP) in the
  pairing payload. Behind a VPN, CGNAT or a mobile network that address is often
  unreachable and changes frequently.
- For a server on the local network, set the LAN address explicitly in
  `/etc/beholder/beholder.yaml`:

  ```yaml
  server:
    public_host: "192.168.1.10"
  network:
    public_ip:
      enabled: false
  ```

- mDNS (`.local` names, multicast) does not work across most VPNs and some
  Android hotspot topologies. The app requests Android's Wi-Fi multicast lock,
  but if discovery still fails, use the **«Указать адрес»** button on the error
  screen and enter the server LAN IP and port (default `8787`).

## Manual device tests

These need a running agent on the same LAN and a connected phone:

```bash
flutter test integration_test/lan_connection_test.dart -d <device-id> \
  --dart-define=BEHOLDER_HOST=192.168.1.10 \
  --dart-define=BEHOLDER_FP=<first 16 bytes of the certificate SHA-256>
flutter test integration_test/mdns_discovery_test.dart -d <device-id> \
  --dart-define=BEHOLDER_SERVER_ID=srv_xxxxxxxx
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
