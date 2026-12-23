import 'package:shuttle_bus/src/widgets/quill_editor/quill_html_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../theme/app_text_theme.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    this.alignment,
    this.width,
    this.scrollPadding,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textStyle,
    this.obscureText = false,
    this.textInputAction = TextInputAction.next,
    this.textInputType = TextInputType.text,
    this.maxLines,
    this.minLines,
    this.hintText,
    this.hintStyle,
    this.labelText,
    this.labelStyle,
    this.prefix,
    this.prefixConstraints,
    this.suffix,
    this.suffixConstraints,
    this.contentPadding,
    this.borderDecoration,
    this.enabledBorder,
    this.focusedBorder,
    this.fillColor,
    this.filled = true,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.errorText,
    this.errorStyle,
    this.initialText,
    this.enabled = true,
    this.autocorrect = false,
    this.enableInteractiveSelection = true,
    this.enableSuggestions = false,
    this.enableFormatting = false,
  });

  final Alignment? alignment;
  final double? width;
  final TextEditingController? scrollPadding;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool? autofocus;
  final TextStyle? textStyle;
  final bool? obscureText;
  final TextInputAction? textInputAction;
  final TextInputType? textInputType;
  final int? maxLines;
  final int? minLines;
  final String? hintText;
  final TextStyle? hintStyle;
  final String? labelText;
  final TextStyle? labelStyle;
  final Widget? prefix;
  final BoxConstraints? prefixConstraints;
  final Widget? suffix;
  final BoxConstraints? suffixConstraints;
  final EdgeInsets? contentPadding;
  final InputBorder? borderDecoration;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final Color? fillColor;
  final bool? filled;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final Function(String)? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextCapitalization textCapitalization;
  final String? errorText;
  final TextStyle? errorStyle;
  final String? initialText;
  final bool enabled;
  final bool? enableInteractiveSelection;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool enableFormatting;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  QuillController? _quillController;
  late FocusNode _quillFocusNode;
  bool _isUpdatingFromQuill = false;
  bool _isUpdatingFromController = false;

  TextEditingController get _effectiveController =>
      (widget.enableFormatting && widget.controller is! FormattingTextEditingController)
          ? _controller
          : (widget.controller ?? _controller);

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _quillFocusNode = widget.focusNode ?? FocusNode();

    if (widget.enableFormatting) {
      final rawInitial = (widget.controller?.text.isNotEmpty == true
          ? widget.controller!.text
          : (widget.initialText ?? '')).trim();
      final sanitizedInitial = (rawInitial == 'null' || rawInitial == 'NULL') ? '' : rawInitial;
      final normalized = _normalizeMarkdownToHtml(sanitizedInitial);
      _quillController = createHtmlWithString(normalized);

      _quillController!.addListener(_onQuillChanged);

      if (widget.controller != null) {
        widget.controller!.addListener(_onExternalControllerChanged);
      }
      _controller = widget.controller ?? TextEditingController(text: normalized);
    } else {
      final textVal = (widget.initialText ?? '').trim();
      final sanitized = (textVal == 'null' || textVal == 'NULL') ? '' : widget.initialText;
      if (widget.controller != null) {
        if (widget.controller!.text.isEmpty && sanitized != null && sanitized.isNotEmpty) {
          widget.controller!.text = sanitized;
        }
        _controller = widget.controller!;
      } else {
        _controller = TextEditingController(text: sanitized ?? '');
      }
    }
  }

  @override
  void didUpdateWidget(covariant CustomTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller && widget.controller != null) {
      _controller = widget.controller!;
    }
    if (widget.focusNode != oldWidget.focusNode && widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    }
  }

  String _normalizeMarkdownToHtml(String text) {
    if (text.isEmpty || text.trim() == 'null' || text.trim() == 'NULL') return '';
    var result = text.replaceAllMapped(
      RegExp(r'\*\*(.*?)\*\*'),
      (match) => '<b>${match.group(1)}</b>',
    );
    result = result.replaceAllMapped(
      RegExp(r'\*(.*?)\*'),
      (match) => '<i>${match.group(1)}</i>',
    );
    return result;
  }

  void _onQuillChanged() {
    if (_quillController == null || _isUpdatingFromController) return;
    _isUpdatingFromQuill = true;
    final html = controllerToHtmlConverter(_quillController!);
    if (widget.controller != null && widget.controller!.text != html) {
      widget.controller!.text = html;
    }
    if (_controller.text != html) {
      _controller.text = html;
    }
    widget.onChanged?.call(html);
    _isUpdatingFromQuill = false;
  }

  void _onExternalControllerChanged() {
    if (_quillController == null || _isUpdatingFromQuill) return;
    _isUpdatingFromController = true;
    final text = widget.controller!.text;
    final currentHtml = controllerToHtmlConverter(_quillController!);
    if (text != currentHtml) {
      final normalized = _normalizeMarkdownToHtml(text);
      _quillController!.document = setHtmlToQuillController(normalized);
    }
    _isUpdatingFromController = false;
  }

  @override
  void dispose() {
    if (widget.enableFormatting && _quillController != null) {
      _quillController!.removeListener(_onQuillChanged);
      if (widget.controller != null) {
        widget.controller!.removeListener(_onExternalControllerChanged);
      }
      _quillController!.dispose();
    }
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _toggleAttribute(Attribute attribute) {
    if (_quillController == null) return;
    final style = _quillController!.getSelectionStyle();
    final isToggled = style.containsKey(attribute.key);
    if (isToggled) {
      _quillController!.formatSelection(Attribute.clone(attribute, null));
    } else {
      _quillController!.formatSelection(attribute);
    }
    setState(() {});
  }

  Widget _buildCustomHeaderBar(BuildContext context, ThemeData theme, bool isDark) {
    final headerColor = isDark
        ? const Color(0xFF232D3F)
        : const Color(0xFFEFEFEF);
    final borderColor = isDark ? Colors.grey.shade700 : const Color(0xFFDCDCDC);
    final iconColor = theme.colorScheme.onSurface;

    final style = _quillController?.getSelectionStyle();
    final isBold = style?.containsKey(Attribute.bold.key) ?? false;
    final isItalic = style?.containsKey(Attribute.italic.key) ?? false;
    final isUnderline = style?.containsKey(Attribute.underline.key) ?? false;
    final isNumbered = style?.containsKey(Attribute.ol.key) ?? false;
    final isBulleted = style?.containsKey(Attribute.ul.key) ?? false;

    Widget buildButton({
      required Widget child,
      required String tooltip,
      required bool isActive,
      required VoidCallback onPressed,
    }) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              color: isActive
                  ? (isDark ? Colors.white12 : Colors.black.withAlpha(20))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: child,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: headerColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: 'Bold',
            child: buildButton(
              tooltip: 'Bold',
              isActive: isBold,
              onPressed: () => _toggleAttribute(Attribute.bold),
              child: Text(
                'B',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: isBold ? theme.colorScheme.primary : iconColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          Tooltip(
            message: 'Italics',
            child: buildButton(
              tooltip: 'Italics',
              isActive: isItalic,
              onPressed: () => _toggleAttribute(Attribute.italic),
              child: Text(
                'I',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isItalic ? theme.colorScheme.primary : iconColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          Tooltip(
            message: 'Underline',
            child: buildButton(
              tooltip: 'Underline',
              isActive: isUnderline,
              onPressed: () => _toggleAttribute(Attribute.underline),
              child: Text(
                'U',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isUnderline ? theme.colorScheme.primary : iconColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            height: 18,
            width: 1,
            color: isDark ? Colors.grey.shade600 : const Color(0xFFD1D5DB),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: 'Numbered List',
            child: buildButton(
              tooltip: 'Numbered List',
              isActive: isNumbered,
              onPressed: () => _toggleAttribute(Attribute.ol),
              child: Icon(
                Icons.format_list_numbered_rounded,
                size: 20,
                color: isNumbered ? theme.colorScheme.primary : iconColor,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Tooltip(
            message: 'Bulleted List',
            child: buildButton(
              tooltip: 'Bulleted List',
              isActive: isBulleted,
              onPressed: () => _toggleAttribute(Attribute.ul),
              child: Icon(
                Icons.format_list_bulleted_rounded,
                size: 20,
                color: isBulleted ? theme.colorScheme.primary : iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormattedField(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? Colors.grey.shade700 : const Color(0xFFDCDCDC);

    if (_quillController == null) {
      return textFormFieldWidget(context);
    }

    final minL = widget.minLines ?? widget.maxLines ?? 4;
    final minH = minL * 24.0;
    final maxH = widget.maxLines != null ? widget.maxLines! * 24.0 : double.infinity;

    final effectiveTextStyle = widget.textStyle ??
        AppTextTheme().caption.copyWith(
          color: theme.colorScheme.onSurface,
        );
    final effectiveHintStyle = widget.hintStyle ??
        effectiveTextStyle.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 6),
      child: SizedBox(
        width: widget.width ?? double.maxFinite,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: widget.fillColor ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCustomHeaderBar(context, theme, isDark),
                Container(
                  constraints: BoxConstraints(
                    minHeight: minH,
                    maxHeight: maxH,
                  ),
                  padding: widget.contentPadding ?? const EdgeInsets.all(12),
                  child: QuillEditor.basic(
                    controller: _quillController!,
                    focusNode: _quillFocusNode,
                    config: QuillEditorConfig(
                      placeholder: widget.hintText ?? '',
                      padding: EdgeInsets.zero,
                      customStyles: DefaultStyles(
                        paragraph: DefaultTextBlockStyle(
                          effectiveTextStyle,
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          null,
                        ),
                        lists: DefaultListBlockStyle(
                          effectiveTextStyle,
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          const VerticalSpacing(0, 6),
                          null,
                          null,
                        ),
                        placeHolder: DefaultTextBlockStyle(
                          effectiveHintStyle,
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          null,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.errorText != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Text(
                      widget.errorText!,
                      style: widget.errorStyle ??
                          TextStyle(
                            color: theme.colorScheme.error,
                            fontSize: 12,

                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldWidget = widget.enableFormatting
        ? _buildFormattedField(context)
        : textFormFieldWidget(context);

    return widget.alignment != null
        ? Align(
            alignment: widget.alignment ?? Alignment.center,
            child: fieldWidget,
          )
        : fieldWidget;
  }

  Widget textFormFieldWidget(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 6),
    child: SizedBox(
      width: widget.width ?? double.maxFinite,
      child: TextFormField(
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onFieldSubmitted,
        textCapitalization: widget.textCapitalization,
        scrollPadding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
          controller: _effectiveController,
        focusNode: _focusNode,
        autofocus: widget.autofocus!,
        readOnly: false,
        style: widget.textStyle ??
            TextStyle(color: Theme.of(context).colorScheme.onSurface),
        contextMenuBuilder: (context, editableTextState) {
          return AdaptiveTextSelectionToolbar.editableText(
            editableTextState: editableTextState,
          );
        },
        obscureText: widget.obscureText!,
        textInputAction: widget.textInputAction,
        keyboardType: widget.textInputType,
        minLines: widget.minLines,
        maxLines: widget.maxLines ?? 1,
        decoration: decoration,
        validator: widget.validator,
        enabled: widget.enabled,
        enableInteractiveSelection: widget.enableInteractiveSelection ?? true,
        autocorrect: widget.autocorrect,
        enableSuggestions: widget.enableSuggestions,
      ),
    ),
  );

  InputDecoration get decoration => InputDecoration(
    labelText: widget.labelText,
    labelStyle: widget.labelStyle,
    hintText: widget.hintText ?? '',
    hintStyle: widget.hintStyle ?? AppTextTheme().bodySmall,
    prefixIcon: widget.prefix,
    prefixIconConstraints: widget.prefixConstraints,
    suffixIcon: widget.suffix,
    suffixIconConstraints: widget.suffixConstraints,
    isDense: true,
    contentPadding:
        widget.contentPadding ??
        const EdgeInsets.only(left: 17, top: 17, bottom: 17),
    fillColor: widget.fillColor ?? Theme.of(context).colorScheme.surface,
    filled: widget.filled,
    border:
        widget.borderDecoration ??
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.surface,
            width: 1,
          ),
        ),
    enabledBorder:
        widget.enabledBorder ??
        widget.borderDecoration ??
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary.withAlpha(40),
            width: 1,
          ),
        ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
        width: 1,
      ),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
        width: 2,
      ),
    ),
    focusedBorder:
        widget.focusedBorder ??
        widget.borderDecoration ??
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 1,
          ),
        ),
    errorText: widget.errorText,
    errorMaxLines: 2,
    errorStyle:
        widget.errorStyle ??
        TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
          height: 1.2,
        ),
  );
}

class FormattingTextEditingController extends TextEditingController {
  FormattingTextEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final TextStyle defaultStyle =
        style ?? TextStyle(color: Theme.of(context).colorScheme.onSurface);
    final String srcText = text;

    if (srcText.isEmpty) {
      return TextSpan(text: srcText, style: defaultStyle);
    }

    final List<TextSpan> children = [];
    int cursor = 0;

    final RegExp regExp = RegExp(
      r'(\*\*(.*?)\*\*|<b>(.*?)<\/b>|\*(.*?)\*|<i>(.*?)<\/i>|<u>(.*?)<\/u>|(^|\n)(•|\*|-|\d+\.)\s+(.*))',
      multiLine: true,
      dotAll: false,
    );

    for (final Match match in regExp.allMatches(srcText)) {
      if (match.start > cursor) {
        children.add(
          TextSpan(
            text: srcText.substring(cursor, match.start),
            style: defaultStyle,
          ),
        );
      }

      final String fullMatch = match.group(0)!;
      if (fullMatch.startsWith('**') && fullMatch.endsWith('**') && fullMatch.length >= 4) {
        final inner = fullMatch.substring(2, fullMatch.length - 2);
        children.add(
          TextSpan(
            text: '**',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
        children.add(
          TextSpan(
            text: inner,
            style: defaultStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        );
        children.add(
          TextSpan(
            text: '**',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
      } else if (fullMatch.startsWith('<b>') && fullMatch.endsWith('</b>') && fullMatch.length >= 7) {
        final inner = fullMatch.substring(3, fullMatch.length - 4);
        children.add(
          TextSpan(
            text: '<b>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
        children.add(
          TextSpan(
            text: inner,
            style: defaultStyle.copyWith(fontWeight: FontWeight.bold),
          ),
        );
        children.add(
          TextSpan(
            text: '</b>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
      } else if (fullMatch.startsWith('*') &&
          fullMatch.endsWith('*') &&
          fullMatch.length >= 2) {
        final inner = fullMatch.substring(1, fullMatch.length - 1);
        children.add(
          TextSpan(
            text: '*',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
        children.add(
          TextSpan(
            text: inner,
            style: defaultStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
        children.add(
          TextSpan(
            text: '*',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
      } else if (fullMatch.startsWith('<i>') && fullMatch.endsWith('</i>') && fullMatch.length >= 7) {
        final inner = fullMatch.substring(3, fullMatch.length - 4);
        children.add(
          TextSpan(
            text: '<i>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
        children.add(
          TextSpan(
            text: inner,
            style: defaultStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
        children.add(
          TextSpan(
            text: '</i>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
      } else if (fullMatch.startsWith('<u>') && fullMatch.endsWith('</u>') && fullMatch.length >= 7) {
        final inner = fullMatch.substring(3, fullMatch.length - 4);
        children.add(
          TextSpan(
            text: '<u>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
        children.add(
          TextSpan(
            text: inner,
            style: defaultStyle.copyWith(decoration: TextDecoration.underline),
          ),
        );
        children.add(
          TextSpan(
            text: '</u>',
            style: defaultStyle.copyWith(
              color: Colors.transparent,
              fontSize: 0.001,
            ),
          ),
        );
      } else if (fullMatch.trimLeft().startsWith('•') ||
          fullMatch.trimLeft().startsWith('-') ||
          RegExp(r'^\d+\.').hasMatch(fullMatch.trimLeft())) {
        children.add(
          TextSpan(
            text: fullMatch,
            style: defaultStyle.copyWith(fontWeight: FontWeight.w600),
          ),
        );
      } else {
        children.add(TextSpan(text: fullMatch, style: defaultStyle));
      }

      cursor = match.end;
    }

    if (cursor < srcText.length) {
      children.add(
        TextSpan(text: srcText.substring(cursor), style: defaultStyle),
      );
    }

    return TextSpan(children: children, style: defaultStyle);
  }
}
