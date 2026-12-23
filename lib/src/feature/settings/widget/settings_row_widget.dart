import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class SettingsRowWidget extends StatelessWidget {
  const SettingsRowWidget(
      {super.key, this.lead, this.title, this.subject, this.tail, this.onTap});
  final IconData? lead;
  final String? title;
  final String? subject;
  final Widget? tail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashFactory: NoSplash.splashFactory,
      onTap: () {
        if (onTap != null) {
          onTap!();
        }
      },
      child: Padding(
        padding: EdgeInsets.only(top: 12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  if (lead != null)
                    Icon(
                      lead,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  SizedBox(
                    width: 16,
                  ),
                  Expanded(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? "",
                        style:  TextStyle(
                            fontSize: 16, fontWeight: FontWeight.normal,
                        color: Theme.of(context).colorScheme.onSurface),
                      ),
                      if (subject != null)
                        Text(
                          subject ?? "",
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.normal),
                        ),
                    ],
                  )),
                  if (tail != null) tail!,
                ],
              ),
            ),
            const Divider()
          ],
        ),
      ),
    );
  }
}
