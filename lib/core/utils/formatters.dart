class Formatters {
  Formatters._();

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// Ejemplo: 09/12/2026 · 14:32
  static String dateTime(DateTime date) {
    return '${_two(date.day)}/${_two(date.month)}/${date.year} · '
        '${_two(date.hour)}:${_two(date.minute)}';
  }

  /// Ejemplo: Hoy · 14:32, Ayer · 09:10 o la fecha completa.
  static String friendly(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final difference = today.difference(day).inDays;
    final hour = '${_two(date.hour)}:${_two(date.minute)}';

    if (difference == 0) return 'Hoy · $hour';
    if (difference == 1) return 'Ayer · $hour';
    return dateTime(date);
  }
}
