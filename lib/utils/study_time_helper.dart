class StudyTimeHelper {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String formatHoursFromMinutes(int totalMinutes) {
    final double hours = totalMinutes / 60.0;
    return '${hours.toStringAsFixed(1)} hrs';
  }

  static int daysUntil(DateTime targetDate, {DateTime? referenceDate}) {
    final DateTime now = referenceDate ?? DateTime.now();
    final DateTime todayMidnight = DateTime(now.year, now.month, now.day);
    final DateTime targetMidnight =
        DateTime(targetDate.year, targetDate.month, targetDate.day);
    return targetMidnight.difference(todayMidnight).inDays;
  }

  static String countdownLabel(DateTime targetDate, {DateTime? referenceDate}) {
    final int days = daysUntil(targetDate, referenceDate: referenceDate);
    if (days < 0) {
      return '${days.abs()}d overdue';
    } else if (days == 0) {
      return 'Today';
    } else if (days == 1) {
      return 'Tomorrow';
    } else {
      return '$days days remaining';
    }
  }

  static String shortBadgeCountdown(DateTime targetDate,
      {DateTime? referenceDate}) {
    final int days = daysUntil(targetDate, referenceDate: referenceDate);
    if (days < 0) return 'Late';
    if (days == 0) return '0d';
    return '${days}d';
  }
}