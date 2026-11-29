/// Formats a score for display: whole numbers lose the trailing `.0`.
///
/// Non-finite values can reach a report from a corrupted database row;
/// rendering them must not crash the page.
String formatScore(double value) {
  if (!value.isFinite) return '—';
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(1);
}
