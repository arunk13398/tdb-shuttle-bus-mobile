import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

DateTime convertLocalToUtc(DateTime localDateTime) {
  return localDateTime.toUtc();
}

DateTime convertUtcToLocal(DateTime utcDateTime) {
  return utcDateTime.toLocal();
}

String formatDate(String inputDate) {
  try {
    DateTime dateTime = DateTime.parse(inputDate);
    DateFormat formatter = DateFormat('yyyy/MM/dd');
    return formatter.format(dateTime);
  } catch (e) {
    print('Error formatting date: $e');
    return '';
  }
}

Future<DateTime?> selectDate(BuildContext context,
    {DateTime? initialDate,
    DateTime? lastDate,
    DateTime? firstDate,
    bool isTimePicker = false}) async {
  FocusManager.instance.primaryFocus?.unfocus();

  // Show the date picker
  final DateTime? pickedDate = await showDatePicker(
    context: context,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    initialDate: initialDate ?? DateTime.now(),
    firstDate: firstDate ?? DateTime(1900, 8),
    lastDate: lastDate ?? DateTime.now(),
  );

  if (pickedDate == null) {
    // User canceled the date picker
    return null;
  }

  DateTime finalDateTime;

  // Show the time picker if required
  if (isTimePicker) {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate ?? DateTime.now()),
    );

    if (pickedTime == null) {
      // User canceled the time picker
      return null;
    }

    // Combine the picked date and time
    finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  } else {
    // Use the current time if no time picker
    final DateTime currentTime = DateTime.now();
    finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      currentTime.hour,
      currentTime.minute,
      currentTime.second,
    );
  }

  // Return the DateTime object directly
  return finalDateTime;
}

String removeTime(String dateTime) {
  if (dateTime.isEmpty) {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  try {
    if (dateTime.contains('T')) {
      return dateTime.split('T')[0];
    }
    DateTime parsedDate = DateTime.parse(dateTime);
    return DateFormat('yyyy-MM-dd').format(parsedDate);
  } catch (e) {
    print('Failed to parse date: $dateTime. Error: $e');
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }
}
