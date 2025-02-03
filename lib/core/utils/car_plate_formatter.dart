import 'package:flutter/services.dart';

class CarPlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(' ', '');
    newText = newText.replaceAll(RegExp(r'[^a-zA-Z ا-ي]'), '');

    if (newText.length > 6) {
      newText = newText.substring(0, 6);
    }

    final formattedText = newText.split('').join(' ');

    int offset = newValue.selection.baseOffset;
    if (offset > newText.length) offset = newText.length;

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
