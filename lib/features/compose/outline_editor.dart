import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/widgets/app_icons.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:material_ui/material_ui.dart';

class OutlineEditor extends StatefulWidget {
  const OutlineEditor({
    super.key,
    required this.outline,
    required this.revision,
    required this.onChanged,
    required this.onCompose,
    this.onRebuild,
  });

  final ArticleOutline outline;
  final int revision;
  final ValueChanged<ArticleOutline> onChanged;
  final VoidCallback onCompose;
  final VoidCallback? onRebuild;

  @override
  State<OutlineEditor> createState() => _OutlineEditorState();
}

class _OutlineEditorState extends State<OutlineEditor> {
  late TextEditingController _title;
  late TextEditingController _note;
  late List<TextEditingController> _clear;
  late List<TextEditingController> _expand;
  late List<TextEditingController> _structure;
  int _revision = -1;

  @override
  void initState() {
    super.initState();
    _adopt(widget.outline, widget.revision);
  }

  @override
  void didUpdateWidget(covariant OutlineEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) {
      _adopt(widget.outline, widget.revision);
    }
  }

  void _adopt(ArticleOutline outline, int revision) {
    if (_revision != -1) {
      _title.dispose();
      _note.dispose();
      for (final c in [..._clear, ..._expand, ..._structure]) {
        c.dispose();
      }
    }
    _title = TextEditingController(text: outline.proposedTitle);
    _note = TextEditingController(text: outline.note);
    _clear = _ctrls(outline.alreadyClear);
    _expand = _ctrls(outline.canExpand);
    _structure = _ctrls(outline.structure);
    _revision = revision;
  }

  List<TextEditingController> _ctrls(List<String> items) {
    final src = items.isEmpty ? const [''] : items;
    return src.map((e) => TextEditingController(text: e)).toList();
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    for (final c in [..._clear, ..._expand, ..._structure]) {
      c.dispose();
    }
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      widget.outline.copyWith(
        proposedTitle: _title.text,
        alreadyClear: _clear.map((c) => c.text).toList(),
        canExpand: _expand.map((c) => c.text).toList(),
        structure: _structure.map((c) => c.text).toList(),
        note: _note.text,
      ),
    );
  }

  void _add(List<TextEditingController> list) {
    setState(() => list.add(TextEditingController()));
    _emit();
  }

  void _remove(List<TextEditingController> list, int i) {
    setState(() {
      list[i].dispose();
      list.removeAt(i);
      if (list.isEmpty) list.add(TextEditingController());
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '成文提纲',
          style: TextStyle(
            fontFamily: AppTheme.wenKai,
            fontSize: 18,
            height: 1.4,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '先把结构定下来，再成文。可以直接改这些条目。',
          style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.inkMuted),
        ),
        const SizedBox(height: 16),
        const Text('拟标题', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
        TextField(
          controller: _title,
          style: const TextStyle(fontFamily: AppTheme.wenKai, fontSize: 18, color: AppColors.ink),
          decoration: const InputDecoration(hintText: '还没有标题'),
          onChanged: (_) => _emit(),
        ),
        const SizedBox(height: 16),
        _section('已经说清', _clear),
        _section('点到，可以展开', _expand),
        _section('准备怎样写', _structure),
        const Text('说明', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 6,
          style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.ink),
          decoration: const InputDecoration(hintText: '关于字数和素材的说明'),
          onChanged: (_) => _emit(),
        ),
        if (!widget.outline.materialSufficient) ...[
          const SizedBox(height: 10),
          const Text(
            '现有口述看起来撑不到目标字数。可以改提纲，也可以先补录，或把目标字数调低。',
            style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.clay),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            QuietButton(label: '按提纲成文', filled: true, onTap: widget.onCompose),
            const SizedBox(width: 16),
            if (widget.onRebuild != null) TextAction('重新整理提纲', onTap: widget.onRebuild!),
          ],
        ),
      ],
    );
  }

  Widget _section(String title, List<TextEditingController> list) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
          const SizedBox(height: 6),
          for (var i = 0; i < list.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10, right: 8),
                    child: Text('${i + 1}.', style: const TextStyle(fontSize: 13, color: AppColors.inkFaint)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: list[i],
                      minLines: 1,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 14, height: 1.55, color: AppColors.ink),
                      decoration: const InputDecoration(hintText: '写一条'),
                      onChanged: (_) => _emit(),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _remove(list, i),
                    icon: const LineIcon(LineIconKind.close, size: 16, color: AppColors.inkFaint),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          TextAction('加一条', onTap: () => _add(list)),
        ],
      ),
    );
  }
}
