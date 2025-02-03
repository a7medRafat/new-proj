import 'package:flutter/services.dart';

class CarPlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Step 1: Remove all spaces and non-allowed characters
    String newText = newValue.text.replaceAll(' ', '');
    newText = newText.replaceAll(
        RegExp(r'[^a-zA-Z ا-ي]'), ''); // Filter allowed chars

    // Step 2: Limit to 6 characters (adjust as needed)
    if (newText.length > 6) {
      newText = newText.substring(0, 6);
    }

    // Step 3: Add spaces between characters
    final formattedText = newText.split('').join(' ');

    // Step 4: Calculate cursor position
    int offset = newValue.selection.baseOffset;
    if (offset > newText.length) offset = newText.length;

    // Adjust for added spaces (offset * 2 - 1)
    int formattedOffset = offset * 2 - 1;
    if (formattedOffset < 0) formattedOffset = 0;
    if (formattedOffset > formattedText.length) {
      formattedOffset = formattedText.length;
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedOffset),
    );
  }
}
