const List<String> _byteUnits = ['B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB'];

String formatBytes(num bytes) {
  if (bytes <= 0) return '0 B';

  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < _byteUnits.length - 1) {
    value /= 1024;
    unit++;
  }
  final digits = value >= 100 || unit == 0 ? 0 : 1;
  return '${value.toStringAsFixed(digits)} ${_byteUnits[unit]}';
}

String formatRate(num bytesPerSecond) => '${formatBytes(bytesPerSecond)}/s';

String formatPercent(num value) => '${value.toStringAsFixed(1)}%';

String formatLastSeen(DateTime? value) {
  if (value == null) return 'ещё не подключались';

  final difference = DateTime.now().toUtc().difference(value.toUtc());
  if (difference.isNegative || difference.inSeconds < 60) {
    return 'только что';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} мин назад';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} ч назад';
  }
  return '${difference.inDays} дн назад';
}

String formatUptime(int seconds) {
  final duration = Duration(seconds: seconds);
  final days = duration.inDays;
  final hours = duration.inHours.remainder(24);
  final minutes = duration.inMinutes.remainder(60);

  if (days > 0) return '${days}d ${hours}h';
  if (hours > 0) return '${hours}h ${minutes}m';
  return '${minutes}m';
}
