/// Reads a typed number, with a point or a comma. Null when it is not one.
num? parseNumber(String text) => num.tryParse(text.trim().replaceAll(',', '.'));

/// Reads a typed amount of money. Only one or two digits after the last point
/// or comma are cents, so "1.000", "1,000" and "10,00,000" are whole amounts.
num? parseAmount(String text) {
  final parts = text.trim().split(RegExp('[.,]'));
  final hasCents = parts.length > 1 && parts.last.length <= 2;
  final cents = hasCents ? parts.removeLast() : '';
  return num.tryParse(cents.isEmpty ? parts.join() : '${parts.join()}.$cents');
}
