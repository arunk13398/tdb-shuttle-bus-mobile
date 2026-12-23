import 'package:flutter/services.dart';

class TimeTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Disallow any non-digit and non-colon characters
    if (RegExp('[^0-9:]').hasMatch(newValue.text)) {
      return oldValue;
    }

    // Limit the length of the input to 5 characters (HH:mm)
    if (newValue.text.length > 5) {
      return oldValue;
    }

    // Automatically add a colon at the correct position
    if (newValue.text.length == 2 &&
        oldValue.text.length < newValue.text.length) {
      return TextEditingValue(
        text: '${newValue.text}:',
        selection: TextSelection.collapsed(
          offset: newValue.selection.end + 1,
        ),
      );
    }

    return newValue;
  }
}
