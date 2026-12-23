import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBarWidget({super.key, required this.title, required this.userName});
  final String title;
  final String userName;
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 22,
            fontWeight: FontWeight.bold),
      ),
      leadingWidth: 100,
      // leading: Padding(
      //   padding: const EdgeInsets.only(left: 20),
      //   child: CustomImageView(
      //     imagePath: ImageConstant.equipoLogo,
      //     fit: BoxFit.fitWidth,
      //     width: 50,
      //     height: 40,
      //   ),
      // ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      actions: [
        const SizedBox(
          width: 24,
        )
      ],
    );
  }

  @override
  Size get preferredSize => const Size(double.infinity, 64);
}
