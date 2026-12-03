part of 'account_tools.dart';

class _MarkdownField extends StatefulWidget {
  const _MarkdownField({
    super.key,
    required this.label,
    required this.value,
    required this.formatted,
    required this.onChanged,
  });
  final String label, value;
  final bool formatted;
  final ValueChanged<String> onChanged;
  @override
  State<_MarkdownField> createState() => _MarkdownFieldState();
}

class _MarkdownFieldState extends State<_MarkdownField> {
  late final controller = TextEditingController(text: widget.value);
  final undo = UndoHistoryController();
  static const wrappers = <String, (String, String)>{
    'Bold': ('**', '**'),
    'Italic': ('*', '*'),
    'Strikethrough': ('~~', '~~'),
    'Inline code': ('`', '`'),
    'Code block': ('```\n', '\n```'),
    'Link': ('[', '](https://example.com)'),
  };
  static const prefixes = {
    'Heading 2': '## ',
    'Heading 3': '### ',
    'Bulleted list': '- ',
    'Numbered list': '1. ',
    'Quote': '> ',
    'Indent': '  ',
  };

  @override
  void dispose() {
    controller.dispose();
    undo.dispose();
    super.dispose();
  }

  void format(String action) {
    if (action == 'Undo') {
      undo.undo();
      return;
    }
    if (action == 'Redo') {
      undo.redo();
      return;
    }
    final text = controller.text;
    final selection = controller.selection;
    var start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    var fragment = text.substring(start, end);
    final wrapper = wrappers[action];
    if (wrapper != null) {
      final (opening, closing) = wrapper;
      if (fragment.isEmpty) fragment = action == 'Link' ? 'link text' : 'text';
      final offset = opening.length;
      final result = text.replaceRange(
        start,
        end,
        opening + fragment + closing,
      );
      controller.value = TextEditingValue(
        text: result,
        selection: TextSelection(
          baseOffset: start + offset,
          extentOffset: start + offset + fragment.length,
        ),
      );
    } else {
      start = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
      fragment = text.substring(start, end);
      final replacement = switch (action) {
        'Divider' => fragment + '\n\n---\n',
        'Table' =>
          fragment + '\n\n| Column 1 | Column 2 |\n| --- | --- |\n|  |  |\n',
        'Outdent' =>
          fragment
              .split('\n')
              .map((line) => line.replaceFirst(RegExp(r'^ {1,2}'), ''))
              .join('\n'),
        'Paragraph' =>
          fragment
              .split('\n')
              .map(
                (line) =>
                    line.replaceFirst(RegExp(r'^(#{1,6}|>|[-*]|\d+\.)\s+'), ''),
              )
              .join('\n'),
        'Clear formatting' => fragment.replaceAll(RegExp(r'\*\*|~~|`|\*'), ''),
        _ =>
          fragment
              .split('\n')
              .map((line) => (prefixes[action] ?? '') + line)
              .join('\n'),
      };
      controller.value = TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection.collapsed(offset: start + replacement.length),
      );
    }
    widget.onChanged(controller.text);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.formatted)
        Align(
          alignment: Alignment.centerLeft,
          child: PopupMenuButton<String>(
            tooltip: 'Format text',
            onSelected: format,
            itemBuilder: (_) => [
              for (final action in [
                'Paragraph',
                ...prefixes.keys,
                ...wrappers.keys,
                'Outdent',
                'Divider',
                'Table',
                'Clear formatting',
                'Undo',
                'Redo',
              ])
                PopupMenuItem(value: action, child: Text(action)),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.text_format),
                  SizedBox(width: 6),
                  Text('Format text'),
                  Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
      TextField(
        controller: controller,
        undoController: undo,
        minLines: 4,
        maxLines: 12,
        decoration: InputDecoration(labelText: widget.label),
        onChanged: widget.onChanged,
      ),
    ],
  );
}
