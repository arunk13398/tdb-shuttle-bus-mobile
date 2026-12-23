import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../theme/gap.dart';

/// Quill-based rich text editor widget with FormField integration
/// Supports callback-based pattern with onChanged and validation
class TextEditorWidget extends FormField<QuillController> {
  TextEditorWidget({
    super.key,
    required QuillController controller,
    required Function(QuillController?) onChanged,
    String? title,
    bool isRequired = false,
    String? errorText,
    FocusNode? editFocus,
    super.validator,
    super.onSaved,
    double minHeight = 300,
    double maxHeight = 500,
    String placeholder = 'Enter text here...',
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<QuillController> state) {
           return TextEditor(
             controller: controller,
             title: title,
             isRequired: isRequired,
             errorText: errorText ?? state.errorText,
             editFocus: editFocus,
             minHeight: minHeight,
             maxHeight: maxHeight,
             placeholder: placeholder,
             onChanged: (val) {
               // Check if document is empty
               if (val.document.isEmpty()) {
                 state.didChange(null); // Pass null for empty document
               } else {
                 state.didChange(val); // Pass controller for non-empty
               }
               onChanged(val);
             },
           );
         },
       );
}

/// The internal stateful widget for the text editor
class TextEditor extends StatefulWidget {
  final QuillController controller;
  final String? title;
  final bool isRequired;
  final String? errorText;
  final FocusNode? editFocus;
  final double minHeight;
  final double maxHeight;
  final String placeholder;
  final Function(QuillController)? onChanged;

  const TextEditor({
    super.key,
    required this.controller,
    this.title,
    this.isRequired = false,
    this.errorText,
    this.editFocus,
    this.minHeight = 300,
    this.maxHeight = 500,
    this.placeholder = 'Enter text here...',
    this.onChanged,
  });

  @override
  State<TextEditor> createState() => _TextEditorState();
}

class _TextEditorState extends State<TextEditor> {
  late final FocusNode _focusNode;
  late final ValueNotifier<bool> _focusNotifier;
  late final VoidCallback _controllerListener;
  bool _isInternalFocusNode = false;

  @override
  void initState() {
    super.initState();

    // Use provided focus node or create new one
    if (widget.editFocus != null) {
      _focusNode = widget.editFocus!;
      _isInternalFocusNode = false;
    } else {
      _focusNode = FocusNode();
      _isInternalFocusNode = true;
    }

    // Initialize focus notifier
    _focusNotifier = ValueNotifier<bool>(_focusNode.hasFocus);

    // Add focus listener
    _focusNode.addListener(_onFocusChange);

    // Create controller listener for document changes
    _controllerListener = () {
      if (mounted && widget.onChanged != null) {
        widget.onChanged!(widget.controller);
      }
    };

    // Add listener to controller
    widget.controller.addListener(_controllerListener);
  }

  @override
  void dispose() {
    // Remove controller listener
    widget.controller.removeListener(_controllerListener);

    // Remove focus listener
    _focusNode.removeListener(_onFocusChange);

    // Dispose focus notifier
    _focusNotifier.dispose();

    // Only dispose focus node if we created it
    if (_isInternalFocusNode) {
      _focusNode.dispose();
    }

    super.dispose();
  }

  void _onFocusChange() {
    _focusNotifier.value = _focusNode.hasFocus;
  }

  void _handleDone() {
    _focusNode.unfocus();
  }

  /// Show dialog to insert a link
  void _insertLink() {
    final TextEditingController linkController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Insert Link'),
          content: TextField(
            controller: linkController,
            decoration: const InputDecoration(
              hintText: 'Enter URL',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final link = linkController.text.trim();
                if (link.isNotEmpty) {
                  // Get current selection
                  final selection = widget.controller.selection;
                  final index = selection.baseOffset;
                  final length = selection.extentOffset - index;

                  // Format the selected text as a link
                  widget.controller.formatText(
                    index,
                    length,
                    LinkAttribute(link),
                  );
                }
                Navigator.pop(context);
              },
              child: const Text('Insert'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        _focusNode.requestFocus();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap.h8,
          // Toolbar
          QuillSimpleToolbar(
            controller: widget.controller,
            config: QuillSimpleToolbarConfig(
              // Text formatting
              showBoldButton: true,
              showItalicButton: true,
              showUnderLineButton: true,
              showStrikeThrough: true,

              // Headings
              showHeaderStyle: true,

              // Lists
              showListBullets: true,
              showListNumbers: true,
              showListCheck: false,

              // History
              showUndo: true,
              showRedo: true,

              // Disable unused features
              showAlignmentButtons: false,
              showSubscript: false,
              showSuperscript: false,
              showInlineCode: false,
              showCodeBlock: false,
              showQuote: false,
              showIndent: false,
              showLink: false, // Using custom link button instead
              showSearchButton: false,
              showFontFamily: false,
              showFontSize: false,
              showBackgroundColorButton: false,
              showColorButton: false,
              showClearFormat: false,
              showLeftAlignment: false,
              showCenterAlignment: false,
              showRightAlignment: false,
              showJustifyAlignment: false,
              showDirection: false,
              showLineHeightButton: false,
              showSmallButton: false,

              // Toolbar styling
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: widget.title == null
                    ? const BorderRadius.vertical(top: Radius.circular(12))
                    : null,
              ),

              // Layout
              multiRowsDisplay: false, // Single row with scroll
              // Custom buttons: Link insertion
              customButtons: [
                QuillToolbarCustomButtonOptions(
                  icon: const Icon(Icons.link, size: 20),
                  tooltip: 'Insert Link',
                  onPressed: _insertLink,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outline.withAlpha(50)),

          // Editor
          Container(
            constraints: BoxConstraints(
              minHeight: widget.minHeight,
              maxHeight: widget.maxHeight,
            ),
            padding: const EdgeInsets.all(16),
            child: QuillEditor.basic(
              controller: widget.controller,
              focusNode: _focusNode,
              config: QuillEditorConfig(
                placeholder: widget.placeholder,
                padding: EdgeInsets.zero,
              ),
            ),
          ),

          // Error text (if provided)
          if (widget.errorText != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: colorScheme.error, size: 16),
                  Gap.w4,
                  Expanded(
                    child: Text(
                      widget.errorText!,
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
