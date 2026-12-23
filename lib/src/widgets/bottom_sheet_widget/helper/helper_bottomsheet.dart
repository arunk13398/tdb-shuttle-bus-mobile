import 'package:flutter/material.dart';
import '../bottomsheet_filter_screen.dart';

void showDraggableBottomSheet(
  BuildContext context,
  Widget content, {
  double initialChildSize = 0.87,
  double minChildSize = 0.3,
  double maxChildSize = 1,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (BuildContext context) {
      return GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: GestureDetector(
            onTap: () {},
            child: BottomsheetFilterScreen(
              content: content,
              initialChildSize: initialChildSize,
              minChildSize: minChildSize,
              maxChildSize: maxChildSize,
            ),
          ),
        ),
      );
    },
  );
}
