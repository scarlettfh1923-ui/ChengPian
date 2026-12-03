import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/core/utils/time_label.dart';
import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/composition_service.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/page_header.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _transModel = TextEditingController();
  final _compModel = TextEditingController();
  final _baseUrl = TextEditingController();
  final _timeout = TextEditingController();
  final _apiKey = TextEditingController();
  final _notionToken = TextEditingController();
  final _notionId = TextEditingController();
  final _customWords = TextEditingController();
  bool _bound = false;
  bool _hideKey = true;
  bool _hideNotion = true;
  bool _testing = false;

  @override
  void dispose() {
    _transModel.dispose();
    _compModel.dispose();
    _baseUrl.dispose();
    _timeout.dispose();
    _apiKey.dispose();
    _notionToken.dispose();
    _notionId.dispose();
    _customWords.dispose();
    super.dispose();
  }

  void _bind(AppSettings s) {
    if (_bound) return;
    _bound = true;
    _transModel.text = s.transcriptionModel;
    _compModel.text = s.compositionModel;
    _baseUrl.text = s.baseUrl;
    _timeout.text = '${s.timeoutSeconds}';
    _notionId.text = s.notionDatabaseId;
    if (s.defaults.isCustomTarget) {
      _customWords.text = '${s.defaults.targetWordCount}';
    }
  }

  Future<void> _save(AppSettings Function(AppSettings) update) async {
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    await ref.read(settingsProvider.notifier).save(update(current));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(settingsProvider);
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: AppColors.paper,
      child: async.when(
        loading: () => Padding(
          padding: EdgeInsets.only(top: top + 24, left: 24),
          child: const Text('正在读取设置…', style: TextStyle(color: AppColors.inkMuted)),
        ),
        error: (e, _) => Padding(
          padding: EdgeInsets.only(top: top + 24, left: 24),
          child: Text('设置读取失败：$e'),
        ),
        data: (settings) {
          _bind(settings);
          return ListView(
            padding: EdgeInsets.only(top: top, bottom: 40),
            children: [
              const PageHeader(title: '设置'),
              _section('成文偏好'),
              _block(
                children: [
                  const _Hint('默认风格、语气和目标字数，会用在新文稿上。'),
                  const SizedBox(height: 12),
                  const _Label('默认风格'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final s in ArticleStyle.values)
                        _Choice(
                          s.label,
                          settings.defaults.style == s,
                          () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(style: s))),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _Label('默认语气'),
                  Wrap(
                    spacing: 8,
                    children: [
                      _Choice(
                        '保留口语感',
                        settings.defaults.tone == VoiceTone.colloquial,
                        () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(tone: VoiceTone.colloquial))),
                      ),
                      _Choice(
                        '更书面化',
                        settings.defaults.tone == VoiceTone.formal,
                        () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(tone: VoiceTone.formal))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _Label('默认目标字数'),
                  Wrap(
                    spacing: 8,
                    children: [
                      _Choice(
                        '简洁 800',
                        settings.defaults.targetWordCount == 800,
                        () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(length: ArticleLength.concise))),
                      ),
                      _Choice(
                        '标准 1500',
                        settings.defaults.targetWordCount == 1500,
                        () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(length: ArticleLength.standard))),
                      ),
                      _Choice(
                        '扩展 2000',
                        settings.defaults.targetWordCount == 2000,
                        () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(length: ArticleLength.expanded))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('自定义', style: TextStyle(fontSize: 14, color: AppColors.ink)),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 88,
                        child: TextField(
                          controller: _customWords,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '字数', isDense: true),
                          onSubmitted: (raw) {
                            final n = int.tryParse(raw.trim());
                            if (n != null) {
                              _save((c) => c.copyWith(defaults: c.defaults.copyWith(targetWordCount: n)));
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('字', style: TextStyle(fontSize: 14, color: AppColors.inkMuted)),
                    ],
                  ),
                  _toggle(
                    '默认保留第一人称',
                    settings.defaults.keepFirstPerson,
                    (v) => _save((c) => c.copyWith(defaults: c.defaults.copyWith(keepFirstPerson: v))),
                  ),
                  _toggle(
                    '默认强调个人语气',
                    settings.defaults.emphasizeVoice,
                    (v) => _save((c) => c.copyWith(defaults: c.defaults.copyWith(emphasizeVoice: v))),
                  ),
                  _toggle(
                    '默认开启深度思考',
                    settings.defaults.deepThinking,
                    (v) => _save((c) => c.copyWith(defaults: c.defaults.copyWith(deepThinking: v))),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      settings.defaults.deepThinking
                          ? '深度思考开启时，温度不再调节。'
                          : '默认温度  ${settings.defaults.temperature.toStringAsFixed(1)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: settings.defaults.deepThinking,
                    child: Opacity(
                      opacity: settings.defaults.deepThinking ? 0.4 : 1,
                      child: Slider(
                        min: 0,
                        max: 2,
                        divisions: 20,
                        value: settings.defaults.temperature.clamp(0, 2),
                        onChanged: (v) => _save((c) => c.copyWith(defaults: c.defaults.copyWith(temperature: v))),
                      ),
                    ),
                  ),
                ],
              ),
              _section('模型与接口'),
              _block(
                children: [
                  const _Hint('密钥只保存在这台手机的加密存储里，不会写进文稿。转写模型这一版先占位，成文可接兼容 OpenAI 的接口。'),
                  _field('默认转写模型', _transModel, onBlur: () => _save((c) => c.copyWith(transcriptionModel: _transModel.text.trim()))),
                  _field('默认成文模型', _compModel, onBlur: () => _save((c) => c.copyWith(compositionModel: _compModel.text.trim()))),
                  _field('Base URL', _baseUrl, hint: '例如 https://api.deepseek.com', onBlur: () => _save((c) => c.copyWith(baseUrl: _baseUrl.text.trim()))),
                  _secretField(
                    'API Key',
                    _apiKey,
                    hidden: _hideKey,
                    onToggle: () => setState(() => _hideKey = !_hideKey),
                    placeholder: settings.hasApiKey ? '已保存，输入新值可更换' : '尚未填写',
                    onSave: () => ref.read(settingsProvider.notifier).saveSecrets(apiKey: _apiKey.text),
                  ),
                  _field('请求超时（秒）', _timeout, onBlur: () {
                    final n = int.tryParse(_timeout.text.trim());
                    if (n != null) _save((c) => c.copyWith(timeoutSeconds: n.clamp(5, 180)));
                  }),
                  const SizedBox(height: 8),
                  QuietButton(
                    label: _testing ? '正在测试…' : '测试连接',
                    onTap: _testing ? null : () => _test(settings),
                    enabled: !_testing,
                  ),
                ],
              ),
              _section('导出'),
              _block(
                children: [
                  const _Label('默认导出格式'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final f in ExportFormat.values)
                        _Choice(
                          f.label,
                          settings.defaultExport == f,
                          () => _save((c) => c.copyWith(defaultExport: f)),
                        ),
                    ],
                  ),
                ],
              ),
              _section('Notion 同步（预留）'),
              _block(
                children: [
                  const _Hint('这一版先留下入口，不会真正写入 Notion。'),
                  _secretField(
                    'Notion Token',
                    _notionToken,
                    hidden: _hideNotion,
                    onToggle: () => setState(() => _hideNotion = !_hideNotion),
                    placeholder: settings.hasNotionToken ? '已保存，输入新值可更换' : '尚未填写',
                    onSave: () => ref.read(settingsProvider.notifier).saveSecrets(notionToken: _notionToken.text),
                  ),
                  _field(
                    'Database ID 或 Page ID',
                    _notionId,
                    onBlur: () => _save((c) => c.copyWith(notionDatabaseId: _notionId.text.trim())),
                  ),
                  const SizedBox(height: 8),
                  Text('同步状态：${settings.notionLastSyncLabel}', style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
                  const SizedBox(height: 12),
                  QuietButton(label: '同步', onTap: () => _mockNotion(settings)),
                ],
              ),
              _section('关于成篇'),
              _block(
                children: [
                  const Text('成篇', style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 24, color: AppColors.ink)),
                  const SizedBox(height: 6),
                  const Text('让表达自然成篇', style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 15, color: AppColors.inkMuted)),
                  const SizedBox(height: 12),
                  const Text('版本 1.0.0', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
                  const SizedBox(height: 12),
                  const Text(
                    '成篇帮助你把说出来的话，整理成一篇留着自己口气的文章。它是写作工作台，不是聊天助手。',
                    style: TextStyle(fontSize: 14, height: 1.7, color: AppColors.ink),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _test(AppSettings settings) async {
    setState(() => _testing = true);
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final typed = _apiKey.text.trim();
      final key = typed.isNotEmpty ? typed : (await repo.readApiKey() ?? '');
      final result = await DefaultCompositionService().testConnection(
        baseUrl: _baseUrl.text.trim().isEmpty ? settings.baseUrl : _baseUrl.text.trim(),
        apiKey: key,
        model: _compModel.text.trim().isEmpty ? settings.compositionModel : _compModel.text.trim(),
        timeoutSeconds: int.tryParse(_timeout.text) ?? settings.timeoutSeconds,
      );
      if (mounted) showQuietSnack(context, result.message);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _mockNotion(AppSettings settings) async {
    final token = _notionToken.text.trim().isNotEmpty
        ? _notionToken.text.trim()
        : (await ref.read(settingsRepositoryProvider).readNotionToken() ?? '');
    final result = await ref.read(notionServiceProvider).syncDraft(
          title: '成篇',
          markdown: '',
          databaseOrPageId: _notionId.text.trim().isEmpty ? settings.notionDatabaseId : _notionId.text.trim(),
          token: token,
        );
    final label = result.ok
        ? '上次尝试：${formatTimeLabel(DateTime.now())}（预留，未真正写入）'
        : result.message;
    await _save((c) => c.copyWith(notionLastSyncLabel: label));
    if (mounted) showQuietSnack(context, result.message);
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
        child: Text(title, style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
      );

  Widget _block({required List<Widget> children}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _field(String label, TextEditingController c, {String? hint, VoidCallback? onBlur}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(label),
          TextField(
            controller: c,
            decoration: InputDecoration(hintText: hint),
            onEditingComplete: onBlur,
            onSubmitted: (_) => onBlur?.call(),
          ),
          const Hairline(),
        ],
      ),
    );
  }

  Widget _secretField(
    String label,
    TextEditingController c, {
    required bool hidden,
    required VoidCallback onToggle,
    required String placeholder,
    required Future<void> Function() onSave,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(label),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: c,
                  obscureText: hidden,
                  decoration: InputDecoration(hintText: placeholder),
                  onSubmitted: (_) => onSave(),
                ),
              ),
              TextAction(hidden ? '显示' : '隐藏', onTap: onToggle),
              const SizedBox(width: 8),
              TextAction('保存', onTap: () async {
                await onSave();
                c.clear();
                if (mounted) showQuietSnack(context, '已保存在本地。');
              }),
            ],
          ),
          const Hairline(),
        ],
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

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted));
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? AppColors.ink : AppColors.hairline),
          color: selected ? AppColors.ink : Colors.transparent,
        ),
        child: Text(label, style: TextStyle(fontSize: 13, color: selected ? AppColors.paper : AppColors.ink)),
      ),
    );
  }
}
