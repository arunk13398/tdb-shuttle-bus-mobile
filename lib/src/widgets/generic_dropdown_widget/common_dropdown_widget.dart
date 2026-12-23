import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';

import '../../localization/app_localization.dart';
import '../../theme/app_text_theme.dart';


class CommonDropdownWidget<T> extends StatefulWidget {
  final T? statusValues;
  final Function(T) onStatusChanged;
  final double? radius;
  final List<T> listOption;
  final Widget? label;
  final TextStyle? labelStyle;
  final String? helperText;
  final bool? errorText;
  final bool? enabled;
  final String? errorHint;
  final String? hintText;
  final String Function(T)? itemAsString;
  final bool? searchEnable;
  final bool? isLoading;
  final double? popupMinWidth;

  const CommonDropdownWidget({
    Key? key,
    required this.statusValues,
    required this.onStatusChanged,
    required this.listOption,
    this.radius,
    this.label,
    this.labelStyle,
    this.enabled,
    this.helperText,
    this.errorText,
    this.errorHint,
    this.itemAsString,
    this.hintText,
    this.searchEnable,
    this.isLoading,
    this.popupMinWidth = 280.0,
  }) : super(key: key);

  @override
  State<CommonDropdownWidget<T>> createState() => _CommonDropdownWidgetState<T>();
}

class _CommonDropdownWidgetState<T> extends State<CommonDropdownWidget<T>> {
  Widget? _buildLabel(BuildContext context, TextStyle greyedOutStyle) {
    if (widget.label == null) return null;

    final TextStyle effectiveStyle = widget.enabled == false
        ? greyedOutStyle
        : (widget.labelStyle ??  TextStyle(color: Theme.of(context).colorScheme.onSurface));

    if (widget.label is Text) {
      final textWidget = widget.label as Text;
      return Text(
        textWidget.data ?? '',
        style: (textWidget.style ?? AppTextTheme().bodySmall).copyWith(
          color: effectiveStyle.color ?? Theme.of(context).colorScheme.onSurface,
        ),
      );
    }

    return DefaultTextStyle(
      style: effectiveStyle,
      child: widget.label!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle greyedOutStyle = TextStyle(
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
    );
    return Expanded(
      child: DropdownSearch<T>(
          enabled: widget.enabled ?? true,
          items: widget.listOption,
        selectedItem: widget.statusValues,
        dropdownBuilder: (context, selectedItem) {
          final String itemText = selectedItem != null
              ? (widget.itemAsString?.call(selectedItem) ?? selectedItem.toString())
              : (widget.hintText ?? 'Select an option');

          final isHint = selectedItem == null ||
              itemText.toLowerCase() == 'select an option' ||
              itemText.toLowerCase() == 'select_option' ||
              itemText.toLowerCase() == 'select_an_option' ||
              itemText.toLowerCase() == 'select option' ||
              itemText.isEmpty;

          TextStyle style;
          if (isHint) {
            style = AppTextTheme().caption.copyWith(
                  color: widget.enabled == false
                      ? Theme.of(context).colorScheme.onSurface.withOpacity(0.38)
                      : Theme.of(context).hintColor,
                );
          } else {
            style = TextStyle(
              color: widget.enabled == false
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.38)
                  : Theme.of(context).colorScheme.onSurface,
            );
          }

          return Text(
            itemText,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        },
        popupProps: PopupProps.menu(
          showSearchBox: widget.searchEnable ?? false,
          constraints: const BoxConstraints(maxHeight: 320),
          menuProps: MenuProps(
            elevation: 8,
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            positionCallback: (popupButtonObject, overlay) {
              final RenderBox box = popupButtonObject;
              final Offset position =
                  box.localToGlobal(Offset.zero, ancestor: overlay);
              final double buttonTop = position.dy;
              final double buttonBottom = position.dy + box.size.height;
              final double overlayHeight = overlay.size.height;

              final double bottomSafeArea =
                  MediaQuery.of(context).padding.bottom + 35.0;
              final double effectiveOverlayHeight =
                  overlayHeight - bottomSafeArea;

              final double spaceBelow = effectiveOverlayHeight - buttonBottom;
              final double spaceAbove = buttonTop - 10.0;

              final int itemCount = widget.listOption.length;
              final double searchBoxHeight =
                  (widget.searchEnable ?? false) ? 60.0 : 0.0;
              final double itemsHeight = itemCount * 60.0;
              const double padding = 20.0;
              final double calculatedHeight =
                  searchBoxHeight + itemsHeight + padding;
              final double targetMenuHeight =
                  calculatedHeight.clamp(120.0, 300.0);

              final bool shouldOpenUpward =
                  (spaceBelow < targetMenuHeight || spaceBelow < 220.0) &&
                      spaceAbove > spaceBelow;

              double top;
              double height;

              if (shouldOpenUpward) {
                height = targetMenuHeight.clamp(0.0, spaceAbove);
                top = buttonTop - height;
                if (top < 10.0) {
                  top = 10.0;
                  height = (buttonTop - 10.0).clamp(0.0, targetMenuHeight);
                }
              } else {
                top = buttonBottom;
                final double maxAvailableBelow =
                    spaceBelow > 50.0 ? spaceBelow : 50.0;
                height = targetMenuHeight.clamp(0.0, maxAvailableBelow);
              }

                final double screenWidth = overlay.size.width;
                const double horizontalPadding = 16.0;
                final double maxAllowedWidth =
                    screenWidth > (horizontalPadding * 2)
                        ? screenWidth - (horizontalPadding * 2)
                        : screenWidth;
                final double minMenuWidth = widget.popupMinWidth ?? 280.0;
                final double targetMenuWidth =
                    box.size.width > minMenuWidth ? box.size.width : minMenuWidth;
                final double menuWidth = targetMenuWidth < maxAllowedWidth
                    ? targetMenuWidth
                    : maxAllowedWidth;

                double left = position.dx;
                if (left + menuWidth > screenWidth - horizontalPadding) {
                  left = position.dx + box.size.width - menuWidth;
                }
                if (left < horizontalPadding) {
                  left = horizontalPadding;
                }
                if (left + menuWidth > screenWidth - horizontalPadding) {
                  left = (screenWidth - horizontalPadding - menuWidth).clamp(
                    horizontalPadding,
                    double.infinity,
                  );
                }

                return RelativeRect.fromRect(
                  Rect.fromLTWH(
                    left,
                    top,
                    menuWidth,
                    height,
                  ),
                  Offset.zero & overlay.size,
                );
              },
          ),
          fit: FlexFit.loose,
          itemBuilder: (context, item, _) {
            final selected = item == widget.statusValues;

            return Ink(
              width: double.infinity,
              decoration: BoxDecoration(
                color: selected
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.itemAsString?.call(item) ?? item.toString(),
                        style: TextStyle(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                        size: 18,
                      ),
                  ],
                ),
              ),
            );
          },
          searchFieldProps: TextFieldProps(
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            cursorColor: Theme.of(context).colorScheme.primary,
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              labelText: 'search'.tr(context),
              labelStyle: AppTextTheme().caption.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              hintText: 'type_to_search...'.tr(context),
              hintStyle: AppTextTheme().caption.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              helperStyle: AppTextTheme().caption,
              prefixStyle: AppTextTheme().caption,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(widget.radius ?? 20)),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius:
                BorderRadius.all(Radius.circular(widget.radius ?? 20)),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius:
                BorderRadius.all(Radius.circular(widget.radius ?? 20)),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1,
                ),
              ),
            ),
          ),
        ),
        dropdownDecoratorProps: DropDownDecoratorProps(
          baseStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              overflow: TextOverflow.ellipsis
          ),
          dropdownSearchDecoration: InputDecoration(
            label: _buildLabel(context, greyedOutStyle),
            labelStyle: widget.enabled == false
                ? greyedOutStyle
                : (widget.labelStyle ?? const TextStyle(color: Colors.red)),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            helperText: widget.helperText,
            helperStyle: AppTextTheme().caption,
            hintStyle: AppTextTheme().caption,
            prefixStyle: AppTextTheme().caption,
            errorText: widget.errorText == true ? widget.errorHint ?? 'Select an option' : null,
            filled: true,
            hintText: widget.hintText,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(widget.radius ?? 20)),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(widget.radius ?? 20)),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary.withAlpha(40),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(widget.radius ?? 20)),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
          ),
        ),
        dropdownButtonProps: DropdownButtonProps(
          constraints: const BoxConstraints(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          icon: widget.isLoading == true
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.arrow_drop_down, size: 24),
        ),
        onChanged: (T? newValue) {
          if(mounted) {
            if (newValue != null && mounted) {
              widget.onStatusChanged(newValue);
            }
          }
        },
        itemAsString: widget.itemAsString ?? (item) => item.toString(),
      ),
    );
  }
}
