import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:material_ui/material_ui.dart';

class GenerateSettingsPanel extends StatefulWidget {
  const GenerateSettingsPanel({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final ComposeOptions options;
  final ValueChanged<ComposeOptions> onChanged;

  @override
  State<GenerateSettingsPanel> createState() => _GenerateSettingsPanelState();
}

class _GenerateSettingsPanelState extends State<GenerateSettingsPanel> {
  late final TextEditingController _custom;

  @override
  void initState() {
    super.initState();
    _custom = TextEditingController(
      text: widget.options.isCustomTarget ? '${widget.options.targetWordCount}' : '',
    );
  }

  @override
  void didUpdateWidget(covariant GenerateSettingsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.options.isCustomTarget) {
      final t = '${widget.options.targetWordCount}';
      if (_custom.text != t) _custom.text = t;
    }
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.options;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('语气'),
        _row([
          _choice('保留口语感', o.tone == VoiceTone.colloquial, () => _emit(o.copyWith(tone: VoiceTone.colloquial))),
          _choice('更书面化', o.tone == VoiceTone.formal, () => _emit(o.copyWith(tone: VoiceTone.formal))),
        ]),
        const SizedBox(height: 16),
        _label('目标字数'),
        _row([
          _choice('简洁 800', o.targetWordCount == 800, () => _emit(o.copyWith(length: ArticleLength.concise))),
          _choice('标准 1500', o.targetWordCount == 1500, () => _emit(o.copyWith(length: ArticleLength.standard))),
          _choice('扩展 2000', o.targetWordCount == 2000, () => _emit(o.copyWith(length: ArticleLength.expanded))),
        ]),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('自定义', style: TextStyle(fontSize: 14, color: AppColors.ink)),
            const SizedBox(width: 12),
            SizedBox(
              width: 88,
              child: TextField(
                controller: _custom,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 15, color: AppColors.ink),
                decoration: const InputDecoration(
                  hintText: '字数',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onSubmitted: _onCustom,
                onEditingComplete: () => _onCustom(_custom.text),
              ),
            ),
            const SizedBox(width: 6),
            const Text('字', style: TextStyle(fontSize: 14, color: AppColors.inkMuted)),
          ],
        ),
        const SizedBox(height: 16),
        _label('风格'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final s in ArticleStyle.values)
              _choice(s.label, o.style == s, () => _emit(o.copyWith(style: s))),
          ],
        ),
        const SizedBox(height: 12),
        _toggle('保留第一人称', o.keepFirstPerson, (v) => _emit(o.copyWith(keepFirstPerson: v))),
        _toggle('强调个人语气', o.emphasizeVoice, (v) => _emit(o.copyWith(emphasizeVoice: v))),
        _toggle('深度思考', o.deepThinking, (v) => _emit(o.copyWith(deepThinking: v))),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            o.deepThinking ? '深度思考开启时，温度不再调节，把功夫用在理清层次上。' : '温度  ${o.temperature.toStringAsFixed(1)}',
            style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
        ),
        IgnorePointer(
          ignoring: o.deepThinking,
          child: Opacity(
            opacity: o.deepThinking ? 0.4 : 1,
            child: Slider(
              min: 0,
              max: 2,
              divisions: 20,
              value: o.temperature.clamp(0, 2),
              onChanged: (v) => _emit(o.copyWith(temperature: v)),
            ),
          ),
        ),
      ],
    );
  }

  void _onCustom(String raw) {
    final n = int.tryParse(raw.trim());
    if (n == null) return;
    _emit(widget.options.copyWith(targetWordCount: n));
  }

  void _emit(ComposeOptions next) => widget.onChanged(next);

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
      );

  Widget _row(List<Widget> children) => Wrap(spacing: 8, runSpacing: 6, children: children);

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? AppColors.ink : AppColors.hairline),
          color: selected ? AppColors.ink : Colors.transparent,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? AppColors.paper : AppColors.ink,
          ),
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.ink))),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
