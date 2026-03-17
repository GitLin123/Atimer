String formatMmSs(int seconds) {
  final clamped = seconds < 0 ? 0 : seconds;
  final m = clamped ~/ 60;
  final s = clamped % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}
