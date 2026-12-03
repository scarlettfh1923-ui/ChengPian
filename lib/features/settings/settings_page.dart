import 'dart:async';

import 'package:chengpian/app/actions.dart';
import 'package:chengpian/app/providers.dart';
import 'package:chengpian/core/theme/app_colors.dart';
import 'package:chengpian/core/theme/app_theme.dart';
import 'package:chengpian/core/utils/time_label.dart';
import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/composition_service.dart';
import 'package:chengpian/services/endpoint_policy.dart';
import 'package:chengpian/services/prompts/compose_prompt.dart';
import 'package:chengpian/services/prompts/outline_prompt.dart';
import 'package:chengpian/widgets/hairline.dart';
import 'package:chengpian/widgets/quiet_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _apiKey = TextEditingController();
  final _composePrompt = TextEditingController();
  final _outlinePrompt = TextEditingController();
  final _baseUrl = TextEditingController();
  final _compModel = TextEditingController();
  final _timeout = TextEditingController();
  final _notionToken = TextEditingController();
  final _notionId = TextEditingController();
  final _customWords = TextEditingController();
  bool _bound = false;
  bool _hideKey = true;
  bool _hideNotion = true;
  bool _advanced = false;
  bool _verifying = false;
  String? _status;
  bool _statusOk = false;
  Timer? _keyDebounce;

  @override
  void dispose() {
    _keyDebounce?.cancel();
    _apiKey.dispose();
    _composePrompt.dispose();
    _outlinePrompt.dispose();
    _baseUrl.dispose();
    _compModel.dispose();
    _timeout.dispose();
    _notionToken.dispose();
    _notionId.dispose();
    _customWords.dispose();
    super.dispose();
  }

  void _bind(AppSettings s) {
    if (_bound) return;
    _bound = true;
    _baseUrl.text = s.baseUrl;
    _compModel.text = s.compositionModel;
    _timeout.text = '${s.timeoutSeconds}';
    _notionId.text = s.notionDatabaseId;
    _composePrompt.text = s.hasCustomComposePrompt ? s.customComposePrompt : ComposePrompt.defaultEditable;
    _outlinePrompt.text = s.hasCustomOutlinePrompt ? s.customOutlinePrompt : OutlinePrompt.defaultEditable;
    if (s.defaults.isCustomTarget) {
      _customWords.text = '${s.defaults.targetWordCount}';
    }
    if (s.hasApiKey) {
      _status = '密钥已保存在这台手机里。';
      _statusOk = true;
    }
  }

  Future<void> _save(AppSettings Function(AppSettings) update) async {
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    await ref.read(settingsProvider.notifier).save(update(current));
  }

  bool _looksLikeKey(String raw) {
    final t = raw.trim();
    return t.length >= 16 || t.startsWith('sk-');
  }

  void _onKeyChanged(String raw) {
    _keyDebounce?.cancel();
    if (!_looksLikeKey(raw)) return;
    _keyDebounce = Timer(const Duration(milliseconds: 700), () {
      if (mounted) _connect(auto: true);
    });
  }

  Future<void> _connect({required bool auto}) async {
    final typed = _apiKey.text.trim();
    final settings = ref.read(settingsProvider).value;
    if (settings == null) return;
    setState(() {
      _verifying = true;
      _status = '正在验证连接…';
      _statusOk = false;
    });
    try {
      final repo = ref.read(settingsRepositoryProvider);
      if (typed.isNotEmpty) {
        await ref.read(settingsProvider.notifier).saveSecrets(apiKey: typed);
      }
      final key = typed.isNotEmpty ? typed : (await repo.readApiKey() ?? '');
      if (key.isEmpty) {
        if (mounted) {
          setState(() {
            _verifying = false;
            _status = '请先粘贴 API 密钥。';
            _statusOk = false;
          });
        }
        return;
      }
      final latest = ref.read(settingsProvider).value ?? settings;
      var base = EndpointPolicy.effectiveBaseUrl(_baseUrl.text.isEmpty ? latest.baseUrl : _baseUrl.text);
      // 主路径：若用户没填自定义地址，自动落在 DeepSeek 官方接口。
      if ((_baseUrl.text.trim().isEmpty && latest.baseUrl.trim().isEmpty) ||
          base == EndpointPolicy.officialBaseUrl) {
        base = EndpointPolicy.officialBaseUrl;
        if (_baseUrl.text.trim().isEmpty) {
          _baseUrl.text = EndpointPolicy.officialBaseUrl;
        }
      }
      final client = EndpointClient();
      final listed = await client.listModels(
        baseUrl: base,
        apiKey: key,
        timeoutSeconds: int.tryParse(_timeout.text) ?? latest.timeoutSeconds,
      );
      var models = listed.models;
      final thinking = latest.defaults.deepThinking;
      var model = EndpointPolicy.resolveModel(
        deepThinking: thinking,
        available: models,
        savedModel: _compModel.text.trim().isEmpty ? latest.compositionModel : _compModel.text.trim(),
      );
      if (!listed.ok) {
        models = models.isEmpty
            ? const [EndpointPolicy.chatModel, EndpointPolicy.reasonerModel]
            : models;
        model = EndpointPolicy.resolveModel(
          deepThinking: thinking,
          available: models,
          savedModel: model,
        );
      }
      _compModel.text = model;
      await _save((c) => c.copyWith(
            baseUrl: base == EndpointPolicy.officialBaseUrl && c.baseUrl.trim().isEmpty
                ? ''
                : (_baseUrl.text.trim().isEmpty ? c.baseUrl : _baseUrl.text.trim()),
            compositionModel: model,
            availableModels: models,
          ));
      // 若列表失败，再做一次接通确认；成功则不必额外打对话。
      final result = listed.ok
          ? ConnectionTestResult(
              ok: true,
              message: thinking
                  ? '已经接通，深度思考开启时将使用 $model。'
                  : '已经接通，将使用 $model。开启深度思考时会改用思考模型。',
            )
          : await client.verify(
              baseUrl: base,
              apiKey: key,
              model: model,
              timeoutSeconds: int.tryParse(_timeout.text) ?? latest.timeoutSeconds,
            );
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _status = result.message;
        _statusOk = result.ok;
        if (result.ok && typed.isNotEmpty) {
          _apiKey.clear();
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _status = '验证时出了点问题，请稍后再试。';
        _statusOk = false;
      });
    }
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
            padding: EdgeInsets.fromLTRB(24, top + 16, 24, 40),
            children: [
              const Text('API 密钥', style: TextStyle(fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 8),
              _boxedField(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _apiKey,
                        obscureText: _hideKey,
                        style: const TextStyle(fontSize: 15, color: AppColors.ink, height: 1.4),
                        decoration: InputDecoration(
                          hintText: settings.hasApiKey ? '已保存，输入新值可更换' : '在这里粘贴密钥即可',
                        ),
                        onChanged: _onKeyChanged,
                        onSubmitted: (_) => _connect(auto: false),
                      ),
                    ),
                    TextAction(_hideKey ? '显示' : '隐藏', onTap: () => setState(() => _hideKey = !_hideKey)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '输入密钥后，可用模型将自动出现，并按 DeepSeek 接入。不必先填地址和模型名。',
                style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 10),
              if (_verifying || _status != null)
                Text(
                  _verifying ? '正在验证连接…' : _status!,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.55,
                    color: _statusOk ? AppColors.moss : AppColors.clay,
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextAction(_verifying ? '正在验证…' : '验证连接', onTap: _verifying ? () {} : () => _connect(auto: false)),
              ),
              if (settings.availableModels.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('可用模型', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final id in settings.availableModels)
                      InkChoice(
                        id,
                        EndpointPolicy.resolveModelForSettings(
                              settings,
                              deepThinking: settings.defaults.deepThinking,
                            ) ==
                            id,
                        () async {
                          _compModel.text = id;
                          await _save((c) => c.copyWith(compositionModel: id));
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              const Hairline(),
              _toggle(
                '深度思考',
                settings.defaults.deepThinking,
                (v) async {
                  await _save((c) {
                    final model = EndpointPolicy.resolveModelForSettings(c, deepThinking: v);
                    _compModel.text = model;
                    return c.copyWith(
                      defaults: c.defaults.copyWith(deepThinking: v),
                      compositionModel: model,
                    );
                  });
                },
              ),
              const Text(
                '默认关闭。开启后自动改用思考模型，温度不再调节。',
                style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
              ),
              if (!settings.defaults.deepThinking) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Text(
                    '默认温度  ${settings.defaults.temperature.toStringAsFixed(1)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                  ),
                ),
                Slider(
                  min: 0,
                  max: 2,
                  divisions: 20,
                  value: settings.defaults.temperature.clamp(0, 2),
                  onChanged: (v) => _save((c) => c.copyWith(defaults: c.defaults.copyWith(temperature: v))),
                ),
              ] else
                IgnorePointer(
                  child: Opacity(
                    opacity: 0.4,
                    child: Slider(
                      min: 0,
                      max: 2,
                      divisions: 20,
                      value: settings.defaults.temperature.clamp(0, 2),
                      onChanged: (_) {},
                    ),
                  ),
                ),
              const Hairline(),
              const SizedBox(height: 16),
              _promptBlock(
                title: '成文提示词',
                controller: _composePrompt,
                onRestore: () async {
                  _composePrompt.text = ComposePrompt.defaultEditable;
                  await _save((c) => c.copyWith(customComposePrompt: ''));
                  if (!mounted) return;
      showQuietSnack(context, '已恢复默认成文提示词。');
                },
                onSave: () => _save((c) {
                  final text = _composePrompt.text.trim();
                  final isDefault = text == ComposePrompt.defaultEditable.trim();
                  return c.copyWith(customComposePrompt: isDefault ? '' : text);
                }),
              ),
              const SizedBox(height: 20),
              _promptBlock(
                title: '提纲提示词',
                controller: _outlinePrompt,
                onRestore: () async {
                  _outlinePrompt.text = OutlinePrompt.defaultEditable;
                  await _save((c) => c.copyWith(customOutlinePrompt: ''));
                  if (!mounted) return;
      showQuietSnack(context, '已恢复默认提纲提示词。');
                },
                onSave: () => _save((c) {
                  final text = _outlinePrompt.text.trim();
                  final isDefault = text == OutlinePrompt.defaultEditable.trim();
                  return c.copyWith(customOutlinePrompt: isDefault ? '' : text);
                }),
              ),
              const SizedBox(height: 20),
              const Hairline(),
              InkWell(
                onTap: () => setState(() => _advanced = !_advanced),
                overlayColor: WidgetStateProperty.all(AppColors.ink.withValues(alpha: 0.04)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('高级设置', style: TextStyle(fontSize: 15, color: AppColors.ink)),
                      ),
                      Text(
                        _advanced ? '收起' : '展开',
                        style: const TextStyle(fontSize: 13, color: AppColors.inkFaint),
                      ),
                    ],
                  ),
                ),
              ),
              if (_advanced) ...[
                const Text(
                  '仅在使用非 DeepSeek 的兼容接口，或要手动指定模型时才需要改这里。',
                  style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 10),
                const Text('接口地址', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                const SizedBox(height: 6),
                _boxedField(
                  child: TextField(
                    controller: _baseUrl,
                    style: const TextStyle(fontSize: 15, color: AppColors.ink),
                    decoration: const InputDecoration(hintText: '留空则使用 DeepSeek 官方地址'),
                    onEditingComplete: () => _save((c) => c.copyWith(baseUrl: _baseUrl.text.trim())),
                    onSubmitted: (_) => _save((c) => c.copyWith(baseUrl: _baseUrl.text.trim())),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('成文模型名', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                const SizedBox(height: 6),
                _boxedField(
                  child: TextField(
                    controller: _compModel,
                    style: const TextStyle(fontSize: 15, color: AppColors.ink),
                    decoration: const InputDecoration(hintText: '可留空，由上面自动选择'),
                    onEditingComplete: () => _save((c) => c.copyWith(compositionModel: _compModel.text.trim())),
                    onSubmitted: (_) => _save((c) => c.copyWith(compositionModel: _compModel.text.trim())),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '转写这一版仍是本机占位，不必填写模型名。',
                  style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 12),
                const Text('请求超时（秒）', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                const SizedBox(height: 6),
                _boxedField(
                  child: TextField(
                    controller: _timeout,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 15, color: AppColors.ink),
                    decoration: const InputDecoration(hintText: '60'),
                    onEditingComplete: () {
                      final n = int.tryParse(_timeout.text.trim());
                      if (n != null) _save((c) => c.copyWith(timeoutSeconds: n.clamp(5, 180)));
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Hairline(),
              const SizedBox(height: 18),
              const Text('成文偏好', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              const Text('默认风格', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final s in ArticleStyle.values)
                    InkChoice(
                      s.label,
                      settings.defaults.style == s,
                      () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(style: s))),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('默认语气', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  InkChoice(
                    '保留口语感',
                    settings.defaults.tone == VoiceTone.colloquial,
                    () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(tone: VoiceTone.colloquial))),
                  ),
                  InkChoice(
                    '更书面化',
                    settings.defaults.tone == VoiceTone.formal,
                    () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(tone: VoiceTone.formal))),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('默认目标字数', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  InkChoice(
                    '简洁 800',
                    settings.defaults.targetWordCount == 800,
                    () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(length: ArticleLength.concise))),
                  ),
                  InkChoice(
                    '标准 1500',
                    settings.defaults.targetWordCount == 1500,
                    () => _save((c) => c.copyWith(defaults: c.defaults.copyWith(length: ArticleLength.standard))),
                  ),
                  InkChoice(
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
              const SizedBox(height: 8),
              const Hairline(),
              const SizedBox(height: 18),
              const Text('导出', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              const Text('默认导出格式', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in ExportFormat.values)
                    InkChoice(
                      f.label,
                      settings.defaultExport == f,
                      () => _save((c) => c.copyWith(defaultExport: f)),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Hairline(),
              const SizedBox(height: 18),
              const Text('Notion 同步（预留）', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              const Text(
                '这一版先留下入口，不会真正写入 Notion。',
                style: TextStyle(fontSize: 13, height: 1.55, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 10),
              const Text('Notion Token', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 6),
              _boxedField(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _notionToken,
                        obscureText: _hideNotion,
                        style: const TextStyle(fontSize: 15, color: AppColors.ink),
                        decoration: InputDecoration(
                          hintText: settings.hasNotionToken ? '已保存，输入新值可更换' : '尚未填写',
                        ),
                        onSubmitted: (_) => ref.read(settingsProvider.notifier).saveSecrets(notionToken: _notionToken.text),
                      ),
                    ),
                    TextAction(_hideNotion ? '显示' : '隐藏', onTap: () => setState(() => _hideNotion = !_hideNotion)),
                    const SizedBox(width: 8),
                    TextAction('保存', onTap: () async {
                      await ref.read(settingsProvider.notifier).saveSecrets(notionToken: _notionToken.text);
                      _notionToken.clear();
                      if (!mounted) return;
      showQuietSnack(context, '已保存在本地。');
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text('Database ID 或 Page ID', style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
              const SizedBox(height: 6),
              _boxedField(
                child: TextField(
                  controller: _notionId,
                  style: const TextStyle(fontSize: 15, color: AppColors.ink),
                  onEditingComplete: () => _save((c) => c.copyWith(notionDatabaseId: _notionId.text.trim())),
                ),
              ),
              const SizedBox(height: 10),
              Text('同步状态：${settings.notionLastSyncLabel}', style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              const SizedBox(height: 12),
              QuietButton(label: '同步', onTap: () => _mockNotion(settings)),
              const SizedBox(height: 28),
              const Hairline(),
              const SizedBox(height: 20),
              const Text('成篇', style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 24, color: AppColors.ink)),
              const SizedBox(height: 6),
              const Text('让表达自然成篇', style: TextStyle(fontFamily: AppTheme.wenKai, fontSize: 15, color: AppColors.inkMuted)),
              const SizedBox(height: 12),
              const Text('版本 1.0.1', style: TextStyle(fontSize: 13, color: AppColors.inkMuted)),
              const SizedBox(height: 12),
              const Text(
                '成篇帮助你把说出来的话，整理成一篇留着自己口气的文章。它是写作工作台，不是聊天助手。签名钥匙不在本应用的源码里。',
                style: TextStyle(fontSize: 14, height: 1.7, color: AppColors.ink),
              ),
            ],
          );
        },
      ),
    );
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
    if (!mounted) return;
      showQuietSnack(context, result.message);
  }

  Widget _boxedField({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }

  Widget _promptBlock({
    required String title,
    required TextEditingController controller,
    required VoidCallback onRestore,
    required Future<void> Function() onSave,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: const TextStyle(fontSize: 15, color: AppColors.ink))),
            TextAction('恢复默认', onTap: onRestore),
          ],
        ),
        const SizedBox(height: 8),
        _boxedField(
          child: TextField(
            controller: controller,
            minLines: 6,
            maxLines: 16,
            style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.ink),
            decoration: const InputDecoration(hintText: '在这里改提示词'),
            onEditingComplete: () => onSave(),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextAction('保存', onTap: () async {
            await onSave();
            if (!mounted) return;
      showQuietSnack(context, '已保存在本地。');
          }),
        ),
      ],
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 15, color: AppColors.ink))),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
