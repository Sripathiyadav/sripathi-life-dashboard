/// Reads a typed number, with a point or a comma. Null when it is not one.
num? parseNumber(String text) => num.tryParse(text.trim().replaceAll(',', '.'));
