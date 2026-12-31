/// Lightweight Indian Rupee formatter (e.g. `311300` -> `₹3,11,300`).
String formatInr(double value) {
  final isNegative = value < 0;
  final rounded = value.abs().round();
  final digits = rounded.toString();

  if (digits.length <= 3) {
    return '${isNegative ? '-' : ''}₹$digits';
  }

  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();

  for (var i = 0; i < rest.length; i++) {
    final posFromEnd = rest.length - i;
    buffer.write(rest[i]);
    if (posFromEnd > 1 && posFromEnd.isOdd) {
      buffer.write(',');
    }
  }

  return '${isNegative ? '-' : ''}₹$buffer,$lastThree';
}

/// Formats a [DateTime] into API-friendly `YYYY-MM-DD` without timezone shift.
String formatApiDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Formats a [DateTime] into user-friendly `DD-MM-YYYY`.
String formatDisplayDate(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final y = date.year.toString().padLeft(4, '0');
  return '$d-$m-$y';
}
