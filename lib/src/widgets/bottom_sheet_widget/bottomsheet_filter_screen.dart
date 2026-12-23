import 'package:flutter/material.dart';

class BottomsheetFilterScreen extends StatelessWidget {
  final Widget content;
  final double? initialChildSize;
  final double? minChildSize;
  final double? maxChildSize;
  final ScrollController? scrollController;

  const BottomsheetFilterScreen({
    Key? key,
    required this.content,
    this.initialChildSize,
    this.minChildSize,
    this.maxChildSize,
    this.scrollController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double maxH = MediaQuery.of(context).size.height * (maxChildSize ?? 0.85);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: maxH,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
        ),
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const ClampingScrollPhysics(),
          child: content,
        ),
      ),
    );
  }
}
