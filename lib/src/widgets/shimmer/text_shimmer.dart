import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class TextShimmerWidget extends StatelessWidget {
  const TextShimmerWidget(
      {super.key, required this.height, required this.width});
  final double height;
  final double width;
  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(10))),
        height: height,
        width: width,
      ),
    );
  }
}

class ShimmerEffect extends StatelessWidget {
  const ShimmerEffect({Key? key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.secondaryFixed.withOpacity(0.5),
          Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.05),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      child: child,
    );
  }
}
