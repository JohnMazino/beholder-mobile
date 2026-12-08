class HistoryPoint {
  const HistoryPoint({
    required this.timestamp,
    required this.cpuPercent,
    required this.memPercent,
    required this.swapPercent,
    required this.diskPercent,
    required this.netRxPerSec,
    required this.netTxPerSec,
    this.gpuPercent,
  });

  final DateTime timestamp;
  final double cpuPercent;
  final double memPercent;
  final double swapPercent;
  final double diskPercent;
  final double netRxPerSec;
  final double netTxPerSec;
  final double? gpuPercent;
}
