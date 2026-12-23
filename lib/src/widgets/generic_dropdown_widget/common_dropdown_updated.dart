import 'package:flutter/material.dart';
import 'package:search_autocomplete/search_autocomplete.dart';
import '../../core/utils/debouncer.dart';
import '../../localization/app_localization.dart';
import '../../theme/app_text_theme.dart';

class CommonDropdownUpdated<T> extends StatefulWidget {
  final String Function(T) displayStringForOption;
  final void Function(T) onSelected;

  /// Search callback
  final ValueChanged<String>? onSearch;

  /// Called when focus is lost
  final VoidCallback? onInitialLoad;

  /// Finds object from selected string
  final T? Function(String value)? findItem;

  final GlobalKey<FormState>? formKey;
  final bool? enable;
  final InputDecoration? decoration;
  final TextEditingValue? initialValue;
  final void Function(String)? onChanged;
  final FocusNode? focusNodePatient;
  final bool? errorText;
  final List<T>? listOption;
  final bool? isLoading;
  final bool? validationEnable;

  const CommonDropdownUpdated({
    super.key,
    required this.displayStringForOption,
    required this.onSelected,
    this.formKey,
    this.enable,
    this.decoration,
    this.initialValue,
    this.onChanged,
    this.focusNodePatient,
    this.errorText,
    this.listOption,
    this.isLoading,
    this.onSearch,
    this.onInitialLoad,
    this.findItem,
    this.validationEnable
  });

  @override
  State<CommonDropdownUpdated<T>> createState() =>
      _CommonDropdownUpdatedState<T>();
}

class _CommonDropdownUpdatedState<T>
    extends State<CommonDropdownUpdated<T>> {
  final _debouncer = Debouncer(milliseconds: 100);

  late final TextEditingController _controller;
  late final VoidCallback _focusListener;

  bool _initialValueSet = false;
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController();

    _focusListener = () {
      if (!mounted) return;

      if (!(widget.focusNodePatient?.hasFocus ?? false)) {
        widget.onInitialLoad?.call();
      }
    };

    widget.focusNodePatient?.addListener(_focusListener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialValueSet &&
        widget.initialValue != null &&
        widget.initialValue!.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _controller.text = widget.initialValue!.text;

        setState(() {
          _initialValueSet = true;
        });
      });
    }
  }

  @override
  void didUpdateWidget(covariant CommonDropdownUpdated<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != null &&
        widget.initialValue!.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (_controller.text != widget.initialValue!.text) {
          _controller.text = widget.initialValue!.text;
        }
      });
    }
  }

  @override
  void dispose() {
    widget.focusNodePatient?.removeListener(_focusListener);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.listOption
        ?.map(widget.displayStringForOption)
        .toList() ??
        [];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: SearchAutocomplete<String>(
        options: options,
        initValue: _controller.text,
        getString: (item) => item,

        onSearch: (query) {
          if (_isSelecting) return;

          _debouncer.run(() {
            if (query.length > 3) {
              widget.onSearch?.call(query);
            }
          });
        },

        onSelected: (value) {
          _isSelecting = true;

          final item = widget.findItem?.call(value);

          if (item != null) {
            widget.onSelected(item);
            _controller.text = widget.displayStringForOption(item);
          }

          Future.delayed(
            const Duration(milliseconds: 100),
                () => _isSelecting = false,
          );
        },

        fieldBuilder: (
            searchingController,
            onFieldTap,
            showDropdown,
            onPressed,
            ) {
          return TextFormField(
            controller: searchingController,
            focusNode: widget.focusNodePatient,
            autofocus: false,
            enableInteractiveSelection: false,
            autocorrect: false,
            enableSuggestions: false,
            onTap: onFieldTap,
            onChanged: widget.onChanged,
            enabled: widget.enable ?? true,
            style: AppTextTheme().bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            validator: (value) {
              if (!(widget.validationEnable ?? false)) {
                return null;
              }

              final text = value?.trim() ?? '';

              if (text.isEmpty) {
                return 'please_select_option'.tr(context);
              }

              final isValid = (widget.listOption ?? []).any(
                    (option) => widget.displayStringForOption(option).trim() == text,
              );

              if (!isValid) {
                return 'please_select_option'.tr(context);
              }

              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              hintText: "Select option".tr(context),
              hintStyle: AppTextTheme().caption.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              errorText:
              widget.errorText == true ? "Select an option" : null,
              errorBorder: widget.errorText == true
                  ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.error,
                ),
              )
                  : null,
              suffixIcon: widget.isLoading == true
                  ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
                  : IconButton(
                icon: Icon(
                  showDropdown
                      ? Icons.arrow_drop_up
                      : Icons.arrow_drop_down,
                ),
                onPressed: () => onPressed(showDropdown),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          );
        },

        dropDownBuilder: (
            dropdownOptions,
            onSelected,
            controller,
            ) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Card(
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: dropdownOptions.length,
                itemBuilder: (context, index) {
                  final value = dropdownOptions[index];

                  final item = widget.findItem?.call(value);

                  if (item == null) {
                    return const SizedBox.shrink();
                  }

                  return ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    title: Text(
                      widget.displayStringForOption(item),
                    ),
                    onTap: () => onSelected(value),
                  );
                },
              ),
            ),
          );
        },

        emptyDropDown: (controller, close) {
          return Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: Text(
                "No data found",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}