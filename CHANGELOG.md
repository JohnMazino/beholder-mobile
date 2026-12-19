# Changelog

## 0.3.2 — 2026-12-19

- App icon from `assets/icon/logo.png`: adaptive Android icon (foreground,
  background and monochrome layers), legacy Android mipmaps and the iOS icon
  set; reproducible with `tool/generate_icons.py`.

## 0.3.1 — 2026-12-19

- Fix certificate-trust dialog crash: the fingerprint TextEditingController
  is now owned by the dialog State and disposed after the route unmounts.

## 0.3.0 — 2026-12-19

- App lock with a 6-digit PIN (salted PBKDF2-HMAC-SHA256 in secure storage).
- Fingerprint / Face ID unlock through native Android and iOS prompts.
- Auto-lock on background, 5-attempt lockout (30 seconds), and Android
  `FLAG_SECURE` screenshot protection.
- Lock screen keypad: biometric and backspace buttons styled like the digit
  keys; removed tooltips that required an absent Overlay ancestor.

## 0.2.0 — 2026-12-09

- Android Wi-Fi multicast lock for mDNS discovery.
- Manual server address entry when the QR host is unreachable (VPN/CGNAT).
- Single "add server" action on the server list.
- Clearer host-lookup and timeout hints.
- Dashboard: top processes by CPU/RAM and sparklines for CPU, RAM and network.
- Full process list with search, CPU/RAM sorting and command-line details.
- CPU detail screen: per-core load, temperature, load average and sparkline.
- GPU detail screen: busy/temperature/VRAM and per-GPU sparkline.
- Fix history Y-axis showing values like 5000% instead of 50%.
- System screen: host details, per-core CPU, RAM/swap, fans, power, RAID/ZFS
  and systemd services.
- Storage screen: disks, inodes, disk I/O and SMART.
- Network screen: per-interface rates, totals, errors and drops.
- History: CPU/RAM/swap/disk/network/GPU selector and 15m/12h ranges.
- Settings: light/dark/system theme, server rename/address editing and history
  cleanup.
- Pull-to-refresh and skeleton loading.
- Database schema v3: custom server names, swap samples and app settings.
- Offline mode: the last full snapshot is cached and shown with an OFFLINE
  banner; cached data appears on cold start and after reconnect failures.
- Connection diagnostics screen with mDNS/TCP/TLS/HTTP/auth/WebSocket steps,
  hints and a copyable report.
- Certificate rotation: old/new fingerprint comparison and explicit trust
  confirmation; re-pair shortcut for unauthorized tokens.
- Token expiry shown in the system screen; 401 offers a re-pair action.
- Alert history in SQLite with active/resolved states and a dedicated screen.
- Docker container actions (start/stop/restart) with confirmation.
- Systemd service restart and journal logs for failed units.
- Wake-on-LAN from the offline banner using the cached network MAC.
- Container and service logs can auto-refresh every 3 seconds.
- Database schema v4/v5: snapshot cache and alert history.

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
