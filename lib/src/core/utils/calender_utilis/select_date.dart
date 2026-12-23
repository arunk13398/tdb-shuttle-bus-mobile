import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<DateTime?> selectDate(BuildContext context,
    {DateTime? initialDate, DateTime? lastDate}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final DateTime? pickedDate = await showDatePicker(
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(1900, 8),
      lastDate: lastDate ?? DateTime.now());
  if (pickedDate == null) {
    // User canceled the date picker
    return null;
  }

  // Show the time picker
  final TimeOfDay? pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialDate!),
  );

  if (pickedTime == null) {
    // User canceled the time picker
    return null;
  }

  // Combine the picked date and time into a DateTime object
  final DateTime pickedDateTime = DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );

  return pickedDateTime;
}

Future<DateTime?> selectDateTime(
    BuildContext context, DateTime initialDate) async {
  final TimeOfDay? pickedTime = await showTimePicker(
    context: context,
    builder: (BuildContext context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      );
    },
    initialEntryMode: TimePickerEntryMode.dial,
    initialTime: TimeOfDay.fromDateTime(initialDate),
  );

  if (pickedTime == null) {
    // User canceled the time picker
    return null;
  }
  final DateTime pickedDateTime = DateTime(
    initialDate.year,
    initialDate.month,
    initialDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );

  return pickedDateTime;
}
