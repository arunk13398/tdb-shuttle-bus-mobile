import 'package:flutter/material.dart';
import 'package:search_autocomplete/search_autocomplete.dart';

import '../../core/utils/debouncer.dart';
import '../../localization/app_localization.dart';
import '../../theme/app_text_theme.dart';

class CommonDropdownSearchWidget<T> extends StatefulWidget {
  final String Function(T) displayStringForOption;
  final void Function(T) onSelected;
  final GlobalKey<FormState>? formKey;
  final bool? enable;
  final InputDecoration? decoration;
  final T? initialValue;
  final String? initialText;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;
  final List<T> listOption;
  final Future<void> Function(String)? onSearch;
  final Widget? loadingWidget;
  final bool showLoadingIndicator;
  final bool selected;
  final bool? error;
  final String? errorText;
  final String? hintText;
  final bool? clearSearchField;
  final bool? validationEnable;
  final bool enableSelectAll;
  final void Function(List<T>)? onSelectAll;

  const CommonDropdownSearchWidget({
    Key? key,
    required this.displayStringForOption,
    required this.onSelected,
    required this.listOption,
    this.formKey,
    this.enable,
    this.decoration,
    this.initialValue,
    this.initialText,
    this.onChanged,
    this.focusNode,
    this.onSearch,
    this.loadingWidget,
    this.showLoadingIndicator = false,
    this.selected=false,
    this.error,
    this.errorText,
    this.hintText,
    this.clearSearchField,
    this.validationEnable,
    this.enableSelectAll = false,
    this.onSelectAll,
  }) : super(key: key);

  @override
  State<CommonDropdownSearchWidget<T>> createState() => _CommonDropdownSearchWidgetState<T>();
}

class _CommonDropdownSearchWidgetState<T> extends State<CommonDropdownSearchWidget<T>> {
  final _debouncer = Debouncer(milliseconds: 100);
  late final TextEditingController _controller;
  bool _isSelecting = false;
  bool _isSelectingAll = false;
  String previousText = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();

    if (widget.initialValue != null) {
      _controller.text = widget.displayStringForOption(widget.initialValue!);
    }
  }

  @override
  void dispose() {
    _debouncer.cancel();
    _controller.dispose();
    super.dispose();
  }
  T? _getInitialValue() {
    if (widget.initialValue != null) {
      return widget.initialValue;
    }

    if (widget.initialText != null) {
      try {
        return widget.listOption.firstWhere(
              (e) => widget.displayStringForOption(e) == widget.initialText,
        );
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Future<void> _handleSearch(String query) async {
    if (!mounted || _isSelecting) return;

    if (query.length <= 2) {
      previousText = '';
      return;
    }

    if (query.length > 2 && previousText != query) {
      _debouncer.run(() {
        if (!mounted) return;

        widget.onSearch?.call(query);
        _controller.text = query;
        previousText = query;
      });
    }
  }


  @override
  void didUpdateWidget(covariant CommonDropdownSearchWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialText != oldWidget.initialText) {
      final newText = widget.initialText ?? '';
      if (_controller.text != newText) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _controller.text = newText;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: SearchAutocomplete<T>(
        options: widget.listOption,
        initValue: _getInitialValue(),
        getString: widget.displayStringForOption,
        onSearch: _handleSearch,
        onSelected: (selectedItem) {
          if (!mounted) return;

          if (_isSelectingAll) {
            _isSelectingAll = false;
            _isSelecting = true;
            if (widget.clearSearchField == true) {
              _controller.clear();
              previousText = '';
            }
            Future.delayed(const Duration(milliseconds: 100), () {
              if (!mounted) return;
              _isSelecting = false;
            });
            return;
          }

          _isSelecting = true;
          widget.onSelected(selectedItem);
          if (widget.clearSearchField == true) {
            _controller.clear();
            previousText = '';
          } else {
            _controller.text = widget.displayStringForOption(selectedItem);
            previousText = widget.displayStringForOption(selectedItem);
          }

          Future.delayed(const Duration(milliseconds: 100), () {
            if (!mounted) return;
            _isSelecting = false;
          });
        },

        fieldBuilder: (controller, onFieldTap, showDropdown, onPressed) {
          final targetText = widget.initialText ??
              (widget.initialValue != null
                  ? widget.displayStringForOption(widget.initialValue!)
                  : '');
          if (controller.text.isEmpty && targetText.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && controller.text.isEmpty) {
                controller.text = targetText;
              }
            });
          }
          return TextFormField(
            controller: controller,
            enabled: widget.enable ?? true,
            focusNode: widget.focusNode,
            onTap: onFieldTap,
            autovalidateMode: AutovalidateMode.disabled,
            autofocus: false,
            enableInteractiveSelection: false,
            autocorrect: false,
            enableSuggestions: false,
            style: AppTextTheme().bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            validator: (value) {
              if (widget.validationEnable == false) {
                return null;
              }

              if (value == null || value.trim().isEmpty) {
                return 'please_select_option'.tr(context);
              }

              final isValid = widget.listOption.any(
                    (option) =>
                widget.displayStringForOption(option).trim() == value.trim(),
              );

              if (!isValid) {
                return 'please_select_option'.tr(context);
              }

              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              hintText: widget.hintText ?? 'Search option'.tr(context),
              hintStyle: AppTextTheme().bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              errorText: widget.error ?? false ? widget.errorText ?? 'Select option': null,
              errorBorder: widget.error ?? false? OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.error,
                  width: 1,
                ),
              ):null,
              suffixIcon: widget.showLoadingIndicator
                  ? (widget.loadingWidget ?? const Padding(
                padding: EdgeInsets.all(12.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ))
                  : IconButton(
                icon: Icon(showDropdown ? Icons.arrow_drop_up : Icons.arrow_drop_down),
                onPressed: () => onPressed(showDropdown),
              ),
              border: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary.withAlpha(40),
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
          );
        },
        dropDownBuilder: (options, onSelected, controller) {
          final showSelectAll = widget.enableSelectAll && widget.onSelectAll != null && options.isNotEmpty;
          final totalCount = showSelectAll ? options.length + 1 : options.length;

          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Card(
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListView.builder(
                itemCount: totalCount,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  if (showSelectAll && index == 0) {
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16,vertical: 5),
                      leading: SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: false,
                          activeColor: Theme.of(context).colorScheme.primary,
                          onChanged: (bool? value) {
                            _isSelectingAll = true;
                            widget.onSelectAll?.call(options);
                            onSelected(options.first);
                            if (widget.clearSearchField == true) {
                              Future.microtask(() => controller.clear());
                            }
                          },
                        ),
                      ),
                      title: Text(
                        'select_all'.tr(context),
                        style: AppTextTheme().bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        _isSelectingAll = true;
                        widget.onSelectAll?.call(options);
                        onSelected(options.first);
                        if (widget.clearSearchField == true) {
                          Future.microtask(() => controller.clear());
                        }
                      },
                    );
                  }

                  final optionIndex = showSelectAll ? index - 1 : index;
                  final option = options[optionIndex];
                  final optionText = widget.displayStringForOption(option);
                  final selected = (widget.initialValue != null && widget.initialValue == option) ||
                      (widget.initialText != null && optionText == widget.initialText) ||
                      (_controller.text == optionText);

                  return GestureDetector(
                    onTap: () {
                      onSelected(option);

                      if (widget.clearSearchField == true) {
                        Future.microtask(() => controller.clear());
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? Theme.of(context).colorScheme.primary.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              optionText,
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
              ),
            ),
          );
        },
        emptyDropDown: (controller, close) {
          return Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Theme.of(context).colorScheme.surface,
              ),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No data found'.tr(context),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}