import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

import '../../localization/app_localization.dart';
import '../../theme/app_text_theme.dart';
import '../../theme/gap.dart';



class CommonRadioDropdownWidget<T> extends StatefulWidget {
  final T? statusValues;
  final Function(T) onStatusChanged;
  final BoxDecoration? decoration;
  final List<T> listOption;
  final Widget? label;
  final String? helperText;
  final bool? errorText;
  final bool? enabled;
  final String? errorHint;
  final String? hintText;
  final String Function(T)? itemAsString;
  final bool? searchEnable;
  final bool? isLoading;

  const CommonRadioDropdownWidget({
    Key? key,
    required this.statusValues,
    required this.onStatusChanged,
    required this.listOption,
    this.decoration,
    this.label,
    this.enabled,
    this.helperText,
    this.errorText,
    this.errorHint,
    this.itemAsString,
    this.hintText,
    this.searchEnable,
    this.isLoading
  }) : super(key: key);

  @override
  State<CommonRadioDropdownWidget<T>> createState() => _CommonRadioDropdownWidgetState<T>();
}

class _CommonRadioDropdownWidgetState<T> extends State<CommonRadioDropdownWidget<T>> {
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
        popupProps: PopupProps.menu(
          showSearchBox: widget.searchEnable ?? false,
          menuProps: MenuProps(
            elevation: 8,
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          fit: FlexFit.loose,
          itemBuilder: (context, item, isSelected) {
            final isSelectedItem = item == widget.statusValues;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  Icon(
                    isSelectedItem
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off_outlined,
                    color: isSelectedItem
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                  Gap.a8,
                  Text(
                    widget.itemAsString?.call(item) ?? item.toString(),
                    style: AppTextTheme().bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurface
                    ),
                  ),
                ],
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.0,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.0,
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
            label: widget.label != null
                ? DefaultTextStyle(
              style: widget.enabled == false ? greyedOutStyle : TextStyle(),
              child: widget.label!,
            )
                : null,
            labelStyle: widget.enabled == false ? greyedOutStyle : null,
            helperText: widget.helperText,
            errorText: widget.errorText == true ? widget.errorHint ?? 'Select an option' : null,
            filled: true,
            prefixIconConstraints: BoxConstraints(
                maxHeight: 20,
                maxWidth: 40,
                minHeight: 20,
                minWidth: 40
            ),
            prefixIcon: widget.isLoading==true? Padding(
              padding: const EdgeInsets.only(right: 10,left: 10),
              child: CircularProgressIndicator(
              ),
            ):null,
            hintText: widget.hintText,
            hintStyle: AppTextTheme().bodySmall,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary.withAlpha(40),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
            ),
          ),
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
