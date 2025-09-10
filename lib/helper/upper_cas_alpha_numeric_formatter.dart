import 'package:flutter/services.dart';

class UpperCaseAlphaNumericFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

    return newValue.copyWith(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}
