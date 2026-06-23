class AppFormatters {
  /// 總金額：整數不顯示小數，有小數顯示兩位，加千分位符號
  /// 例：1234567 → "1,234,567"；1234567.5 → "1,234,567.50"
  static String amount(double value) {
    final isWhole = value == value.truncateToDouble();
    final raw = isWhole
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    return _addCommas(raw);
  }

  /// 單價：固定一位小數，加千分位符號
  /// 例：30.0 → "30.0"；1234.5 → "1,234.5"
  static String unitPrice(double value) {
    return _addCommas(value.toStringAsFixed(1));
  }

  static String _addCommas(String numStr) {
    final parts = numStr.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    final isNegative = intPart.startsWith('-');
    final digits = isNegative ? intPart.substring(1) : intPart;

    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }

    return '${isNegative ? '-' : ''}$buf$decPart';
  }
}
