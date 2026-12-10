import 'package:flutter/services.dart';

///All validation function used in the app must be declared here and here only

class Validators {
  //check is the given string is empty or not
  static String? isEmpty({required String? value, String? errorText}) {
    if ((value ?? "").isEmpty) {
      return errorText ?? "This field is required";
    } else {
      return null;
    }
  }

  static String? isEMail({required String? value}) {
    if ((value ?? "").isEmpty) {
      return "This field is required";
    } else if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch((value ?? ""))) {
      return "Please enter a valid email";
    } else {
      return null;
    }
  }

  /// Validates an email field the user may leave blank.
  ///
  /// Returns `null` for an empty or whitespace-only value; otherwise applies
  /// the same format check as [isEMail].
  static String? isOptionalEmail({required String? value}) {
    final trimmed = (value ?? "").trim();
    if (trimmed.isEmpty) return null;
    return isEMail(value: trimmed);
  }

  static String? isMobile({required String? value, int? minLength, int? maxLength}) {
    if ((value ?? "").isEmpty) {
      return "This field is required";
    } else if ((value ?? "").length > (maxLength ?? 10)) {
      return "Please enter a valid mobile number";
    } else if ((value ?? "").length < (minLength ?? 10)) {
      return "Please enter a valid mobile number";
    } else {
      return null;
    }
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) return 'Please enter a new password';
    if (!value.contains(RegExp(r'[a-z]'))) {
      return "Password should contain at least 1 lower case letter";
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return "Password should contain at least 1 upper case letter";
    }
    if (!value.contains(RegExp(r'[!@#\$&*~]'))) {
      return "Password should contain at least 1 special character";
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return "Password should contain at least 1 number";
    }
    if (value.length <= 8) {
      return "Password should contain at least 8 character";
    }
    return null;
  }
}

class MaskedTextInputFormatter extends TextInputFormatter {
  final String mask;
  final String separator;
  MaskedTextInputFormatter({
    required this.mask,
    required this.separator,
  });
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isNotEmpty) {
      if (newValue.text.length > oldValue.text.length) {
        if (newValue.text.length > mask.length) return oldValue;
        if (newValue.text.length < mask.length && mask[newValue.text.length - 1] == separator) {
          return TextEditingValue(
            text: '${oldValue.text}$separator${newValue.text.substring(newValue.text.length - 1)}',
            selection: TextSelection.collapsed(
              offset: newValue.selection.end + 1,
            ),
          );
        }
      }
    }
    return newValue;
  }
}
