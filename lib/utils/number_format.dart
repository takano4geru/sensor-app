String formatOptionalDouble(double? value, {int fractionDigits = 4}) {
  if (value == null || value.isNaN) {
    return '-';
  }
  return value.toStringAsFixed(fractionDigits);
}
