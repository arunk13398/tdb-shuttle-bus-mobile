import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../localization/app_localization.dart';
import '../../theme/app_text_theme.dart';


class CommonMultiSelectDropdown<T> extends StatefulWidget {
  const CommonMultiSelectDropdown({
    super.key,
    required this.items,
    required this.itemAsString,
    required this.onChanged,
    this.selectedItems,
    this.enabled = true,
    this.hintText = 'Select option',
    this.showSelectAll = true,
    this.errorText,
    this.radius,
    this.label,
    this.isLoading,
    this.helperText,
    this.errorHint,
    this.searchEnable,
    this.compareFn,
    this.isExpanded = true,
    this.popupMinWidth = 280.0,
  });

  final List<T> items;
  final List<T>? selectedItems;
  final String Function(T item) itemAsString;
  final ValueChanged<List<T>> onChanged;

  final bool enabled;
  final bool showSelectAll;
  final String? hintText;
  final String? errorText;
  final double? radius;
  final Widget? label;
  final bool? isLoading;
  final String? helperText;
  final String? errorHint;
  final bool? searchEnable;

  /// Compare two custom objects
  final bool Function(T, T)? compareFn;

  final bool isExpanded;
  final double? popupMinWidth;

  @override
  State<CommonMultiSelectDropdown<T>> createState() =>
      _CommonMultiSelectDropdownState<T>();
}

class _CommonMultiSelectDropdownState<T>
    extends State<CommonMultiSelectDropdown<T>> {
  final GlobalKey<DropdownSearchState<T>> _dropdownKey = GlobalKey();

  List<T> selected = [];

  @override
  void initState() {
    super.initState();
    selected = [...?widget.selectedItems];
  }

  @override
  void didUpdateWidget(covariant CommonMultiSelectDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!listEquals(oldWidget.selectedItems, widget.selectedItems)) {
      selected = [...?widget.selectedItems];
      _dropdownKey.currentState?.changeSelectedItems(selected);
    }
  }

  bool get isAllSelected =>
      selected.length == widget.items.length && widget.items.isNotEmpty;

  bool isSelectedItem(T item) {
    return selected.any(
          (e) => widget.compareFn?.call(e, item) ?? e == item,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle greyedOutStyle = TextStyle(
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
    );

    final dropdownWidget = Theme(
        data: Theme.of(context).copyWith(
          checkboxTheme: CheckboxThemeData(
            side: BorderSide(
              color: Colors.grey.shade400,
              width: 0.5,
            ),
          ),
        ),
        child: DropdownSearch<T>.multiSelection(
          key: _dropdownKey,
          enabled: widget.enabled,
          items: widget.items,
          selectedItems: selected,
          itemAsString: widget.itemAsString,
          compareFn: widget.compareFn,

          dropdownBuilder: (context, values) {
            final currentSelected = selected.isNotEmpty ? selected : values;
            final isHint = currentSelected.isEmpty;
            final String itemText = isHint
                ? (widget.hintText ?? 'Select an option')
                : "${currentSelected.length} Item${currentSelected.length > 1 ? 's' : ''} selected";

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

          popupProps: PopupPropsMultiSelection.menu(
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

                final int itemCount = widget.items.length;
                final double searchBoxHeight =
                    (widget.searchEnable ?? false) ? 60.0 : 0.0;
                final double selectAllHeight = widget.showSelectAll ? 48.0 : 0.0;
                final double itemsHeight = itemCount * 60.0;
                const double padding = 20.0;
                final double calculatedHeight =
                    searchBoxHeight + selectAllHeight + itemsHeight + padding;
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
            title: widget.showSelectAll
                ? CheckboxListTile(
              title: Text(
                "Select All",
                style: AppTextTheme().caption,
              ),
              value: isAllSelected,
              side: BorderSide(
                color: Colors.grey.shade400,
                width: 0.5,
              ),
              activeColor: Theme.of(context).colorScheme.primary,
              checkboxShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (value) {
                setState(() {
                  selected =
                  value == true ? List.from(widget.items) : [];
                });

                _dropdownKey.currentState?.changeSelectedItems(selected);
                widget.onChanged(selected);
                _dropdownKey.currentState?.closeDropDownSearch();
              },
            )
                : null,

            itemBuilder: (context, item, isSelected) {
              final bool selectedItem = isSelectedItem(item);

              return Container(
                margin:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Material(
                  color: selectedItem
                      ? Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    title: Text(
                      widget.itemAsString(item),
                      style: AppTextTheme().caption.copyWith(
                        color: selectedItem
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context)
                            .colorScheme
                            .onSurface,
                        fontWeight: selectedItem
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        if (selectedItem) {
                          selected.removeWhere((e) =>
                          widget.compareFn?.call(e, item) ?? e == item);
                        } else {
                          selected.add(item);
                        }
                      });

                      _dropdownKey.currentState?.changeSelectedItems(selected);
                      widget.onChanged(List.from(selected));
                    },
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
                borderRadius:
                BorderRadius.all(Radius.circular(widget.radius ?? 20)),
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
            overflow: TextOverflow.ellipsis,
          ),
          dropdownSearchDecoration: InputDecoration(
            label: widget.label != null
                ? DefaultTextStyle(
              style: widget.enabled == false ? greyedOutStyle : const TextStyle(),
              child: widget.label!,
            )
                : null,
            labelStyle: widget.enabled == false ? greyedOutStyle : null,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            isDense: true,
            contentPadding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            helperText: widget.helperText,
            helperStyle: AppTextTheme().caption,
            hintStyle: AppTextTheme().caption,
            prefixStyle: AppTextTheme().caption,
            errorText: widget.errorText != null && widget.errorText!.isNotEmpty
                ? widget.errorHint ?? widget.errorText
                : null,
            filled: true,
            prefixIconConstraints: const BoxConstraints(
              maxHeight: 20,
              maxWidth: 40,
              minHeight: 20,
              minWidth: 40,
            ),
            prefixIcon: widget.isLoading == true
                ? const Padding(
                    padding: EdgeInsets.only(right: 10, left: 10),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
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

        onChanged: (values) {
          setState(() {
            selected = values;
          });

          widget.onChanged(values);
        },
      ),
    );

    return widget.isExpanded ? Expanded(child: dropdownWidget) : dropdownWidget;
  }
}