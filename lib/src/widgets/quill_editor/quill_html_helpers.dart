import 'package:delta_to_html/delta_to_html.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_quill_delta_from_html/parser/html_to_delta.dart';
import 'package:html/dom.dart' as dom hide Document;
import 'package:html/parser.dart' as html_parser;

/// Check if a Quill document is empty or contains only whitespace
bool isQuillDocumentEmpty(QuillController controller) {
  return controller.document.toPlainText().trim().isEmpty;
}

/// Clean HTML content by removing unnecessary elements
String _cleanHtml(String html) {
  String cleaned = html;

  // Remove empty paragraphs
  cleaned = cleaned.replaceAll(RegExp(r'<p>\s*</p>'), '');

  // Remove consecutive BRs (replace with single BR)
  cleaned = cleaned.replaceAll(RegExp(r'<br>\s*<br>'), '<br>');

  // Limit consecutive newlines to 2
  cleaned = cleaned.replaceAll(RegExp(r'\n{3,}'), '\n\n');

  // Wrap orphan <li> elements not inside <ul> or <ol>
  if (cleaned.contains('<li')) {
    final fragment = html_parser.parseFragment(cleaned);
    bool hasOrphanLi = false;
    for (final node in fragment.nodes) {
      if (node is dom.Element && node.localName == 'li') {
        hasOrphanLi = true;
        break;
      }
    }
    if (hasOrphanLi) {
      final buffer = StringBuffer();
      bool inUl = false;
      for (final node in fragment.nodes) {
        if (node is dom.Element && node.localName == 'li') {
          if (!inUl) {
            buffer.write('<ul>');
            inUl = true;
          }
          buffer.write(node.outerHtml);
        } else {
          if (inUl) {
            buffer.write('</ul>');
            inUl = false;
          }
          if (node is dom.Element) {
            buffer.write(node.outerHtml);
          } else {
            buffer.write(node.text ?? '');
          }
        }
      }
      if (inUl) {
        buffer.write('</ul>');
      }
      cleaned = buffer.toString();
    }
  }

  return cleaned.trim();
}

/// Normalize delta newlines to ensure proper document formatting
/// FIXED REGEX: Uses r'\n+$' to match trailing newlines (not broken version)
Delta _normalizeDeltaNewlines(Delta delta) {
  try {
    if (delta.isEmpty) {
      return delta;
    }

    final operations = delta.toList();
    if (operations.isEmpty) {
      return delta;
    }

    // Get the last operation
    final lastOp = operations.last;

    // Only process if it's a text insert operation
    if (lastOp.data is String) {
      final lastText = lastOp.data as String;

      // Replace multiple trailing newlines with single newline
      // FIXED: Use proper regex pattern instead of broken one with embedded comments
      final normalizedText = lastText.replaceAll(RegExp(r'\n+$'), '\n');

      if (normalizedText != lastText) {
        // Create new operations list with normalized last operation
        final newOps = operations.sublist(0, operations.length - 1);
        newOps.add(Operation.insert(normalizedText));
        return Delta.fromOperations(newOps);
      }
    }

    return delta;
  } catch (e) {
    debugPrint('Error normalizing delta newlines: $e');
    return delta;
  }
}

/// Convert HTML to Quill Document
/// Returns empty document on error
Document setHtmlToQuillController(String html) {
  try {
    // Clean the HTML first
    final cleanedHtml = _cleanHtml(html);

    if (cleanedHtml.isEmpty) {
      return Document();
    }

    // Convert HTML to Delta
    final delta = HtmlToDelta().convert(cleanedHtml);

    // Normalize newlines
    final normalizedDelta = _normalizeDeltaNewlines(delta);

    // Return document
    return Document.fromDelta(normalizedDelta);
  } catch (e) {
    debugPrint('Error converting HTML to Quill: $e');
    return Document();
  }
}

/// Convert Quill controller content to HTML string
String controllerToHtmlConverter(QuillController controller) {
  try {
    final delta = controller.document.toDelta();
    final html = DeltaToHTML.encodeJson(delta.toJson());
    return html;
  } catch (e) {
    debugPrint('Error converting Quill to HTML: $e');
    // Fallback to plain text wrapped in paragraph
    final plainText = controller.document.toPlainText();
    return '<p>${plainText.replaceAll('\n', '<br>')}</p>';
  }
}

/// Check if Quill document is empty using HTML content validation
/// FIXED REGEX: Uses r'^(\s|<br>)*$' to match whitespace/BR-only HTML (not broken version)
bool isQuillDocumentEmptyHtml(QuillController controller) {
  try {
    // Get plain text first (fastest check)
    final textContent = controller.document.toPlainText().trim();
    if (textContent.isEmpty) {
      return true;
    }

    // Get HTML content
    final htmlContent = controllerToHtmlConverter(controller);

    // FIXED: Use proper regex pattern instead of broken one with embedded comments
    // Check if HTML contains only whitespace or BR tags
    return RegExp(r'^(\s|<br>)*$').hasMatch(htmlContent);
  } catch (e) {
    debugPrint('Error checking if document is empty: $e');
    // Fallback to plain text check
    return controller.document.toPlainText().trim().isEmpty;
  }
}

/// Create a new QuillController from HTML string
QuillController createHtmlWithString(String value) {
  final document = setHtmlToQuillController(value);
  return QuillController(
    document: document,
    selection: const TextSelection.collapsed(offset: 0),
  );
}

/// Get plain text string from QuillController
String getHtmlStringFromQuillController(QuillController controller) {
  return controller.document.toPlainText().trim();
}
