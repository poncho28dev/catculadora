import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../data/history_repository_impl.dart';

/// Resultado del diálogo de edición de nota de una operación.
final class HistoryNoteDialogResult {
  const HistoryNoteDialogResult({required this.note});

  /// Nota normalizada (o `null` si el usuario eligió quitarla o dejarla vacía).
  final String? note;
}

/// Abre un diálogo accesible y rápido para añadir, editar o quitar una nota
/// asociada a una operación (100 % gratuito y offline).
Future<HistoryNoteDialogResult?> showHistoryNoteDialog(
  BuildContext context, {
  required String expression,
  required String formattedResult,
  String? initialNote,
}) {
  return showDialog<HistoryNoteDialogResult>(
    context: context,
    builder: (dialogContext) => _HistoryNoteDialog(
      expression: expression,
      formattedResult: formattedResult,
      initialNote: initialNote,
    ),
  );
}

class _HistoryNoteDialog extends StatefulWidget {
  const _HistoryNoteDialog({
    required this.expression,
    required this.formattedResult,
    this.initialNote,
  });

  final String expression;
  final String formattedResult;
  final String? initialNote;

  @override
  State<_HistoryNoteDialog> createState() => _HistoryNoteDialogState();
}

class _HistoryNoteDialogState extends State<_HistoryNoteDialog> {
  late final TextEditingController _controller;

  bool get _hasInitialNote =>
      widget.initialNote != null && widget.initialNote!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(
      HistoryNoteDialogResult(note: normalizeHistoryNote(_controller.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final cleanedExpr = widget.expression.endsWith('=')
        ? widget.expression.substring(0, widget.expression.length - 1).trim()
        : widget.expression;

    return AlertDialog(
      title: Text(
        _hasInitialNote ? l10n.noteDialogEditTitle : l10n.noteDialogAddTitle,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$cleanedExpr = ${widget.formattedResult}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.numericStyle(
                  fontSize: 13.5,
                  color: colorScheme.onSurfaceVariant,
                  useGoogleFonts: false,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('history_note_text_field'),
              controller: _controller,
              autofocus: true,
              maxLength: kMaxHistoryNoteLength,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.noteFieldHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (_hasInitialNote)
          TextButton(
            key: const ValueKey('history_note_remove_button'),
            onPressed: () => Navigator.of(
              context,
            ).pop(const HistoryNoteDialogResult(note: null)),
            child: Text(l10n.noteRemoveButton),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('history_note_save_button'),
          onPressed: _submit,
          child: Text(l10n.noteSaveButton),
        ),
      ],
    );
  }
}
