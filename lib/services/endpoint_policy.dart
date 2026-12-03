import 'dart:convert';

import 'package:chengpian/models/app_settings.dart';
import 'package:chengpian/services/composition_service.dart';
import 'package:http/http.dart' as http;

/// DeepSeek 优先的傻瓜式接入：用户只需密钥，地址和模型自动补齐。
abstract final class EndpointPolicy {
  static const officialBaseUrl = 'https://api.deepseek.com';
  static const chatModel = 'deepseek-chat';
  static const reasonerModel = 'deepseek-reasoner';

  static String effectiveBaseUrl(String? baseUrl) {
    final u = (baseUrl ?? '').trim();
    return u.isEmpty ? officialBaseUrl : u;
  }

  static bool isReasonerId(String id) {
    final n = id.toLowerCase();
    return n.contains('reasoner') ||
        n.contains('think') ||
        n.contains('r1') ||
        n.endsWith('-reason');
  }

  static String pickChatModel(List<String> available, {String? saved}) {
    if (available.contains(chatModel)) return chatModel;
    final savedName = (saved ?? '').trim();
    if (savedName.isNotEmpty && available.contains(savedName) && !isReasonerId(savedName)) {
      return savedName;
    }
    for (final id in available) {
      if (!isReasonerId(id)) return id;
    }
    return savedName.isNotEmpty ? savedName : chatModel;
  }

  static String pickReasonerModel(List<String> available, {String? saved}) {
    if (available.contains(reasonerModel)) return reasonerModel;
    for (final id in available) {
      if (isReasonerId(id)) return id;
    }
    final savedName = (saved ?? '').trim();
    if (savedName.isNotEmpty && isReasonerId(savedName)) return savedName;
    return reasonerModel;
  }

  static String resolveModel({
    required bool deepThinking,
    required List<String> available,
    String? savedModel,
  }) {
    if (deepThinking) {
      return pickReasonerModel(available, saved: savedModel);
    }
    return pickChatModel(available, saved: savedModel);
  }

  static String resolveModelForSettings(AppSettings settings, {required bool deepThinking}) {
    return resolveModel(
      deepThinking: deepThinking,
      available: settings.availableModels,
      savedModel: settings.compositionModel,
    );
  }
}

Uri modelsUri(String baseUrl) {
  var u = baseUrl.trim();
  if (u.endsWith('/')) u = u.substring(0, u.length - 1);
  if (u.endsWith('/models')) return Uri.parse(u);
  if (u.endsWith('/v1')) return Uri.parse('$u/models');
  return Uri.parse('$u/v1/models');
}

class ModelListResult {
  const ModelListResult({required this.ok, required this.models, required this.message});

  final bool ok;
  final List<String> models;
  final String message;
}

class EndpointClient {
  EndpointClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ModelListResult> listModels({
    required String baseUrl,
    required String apiKey,
    int timeoutSeconds = 20,
  }) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      return const ModelListResult(ok: false, models: [], message: '还没有填写密钥。');
    }
    try {
      final res = await _client
          .get(
            modelsUri(baseUrl),
            headers: {'Authorization': 'Bearer $key'},
          )
          .timeout(Duration(seconds: timeoutSeconds.clamp(5, 60)));
      if (res.statusCode == 401 || res.statusCode == 403) {
        return const ModelListResult(ok: false, models: [], message: '密钥好像不对，请检查后再贴一次。');
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return ModelListResult(
          ok: false,
          models: const [],
          message: humanHttpStatus(res.statusCode, fallback: '暂时没能取到模型列表。'),
        );
      }
      final ids = parseModelIds(res.body);
      if (ids.isEmpty) {
        return const ModelListResult(
          ok: true,
          models: [],
          message: '已经连通，但列表是空的，先用常用模型。',
        );
      }
      return ModelListResult(ok: true, models: ids, message: '已经连通。');
    } catch (_) {
      return const ModelListResult(ok: false, models: [], message: '没能取到模型列表，先用常用模型。');
    }
  }

  Future<ConnectionTestResult> verify({
    required String baseUrl,
    required String apiKey,
    required String model,
    int timeoutSeconds = 30,
  }) async {
    final listed = await listModels(
      baseUrl: baseUrl,
      apiKey: apiKey,
      timeoutSeconds: timeoutSeconds < 20 ? timeoutSeconds : 20,
    );
    if (listed.ok) {
      final used = model.trim().isEmpty ? EndpointPolicy.chatModel : model.trim();
      return ConnectionTestResult(
        ok: true,
        message: listed.models.isEmpty
            ? '已经接通，将使用 $used。'
            : '已经接通，当前可用 ${listed.models.length} 个模型，将使用 $used。',
      );
    }
    // 列表失败时仍尝试一次极短对话，避免把用户卡住。
    final ping = await DefaultCompositionService(client: _client).testConnection(
      baseUrl: baseUrl,
      apiKey: apiKey,
      model: model.trim().isEmpty ? EndpointPolicy.chatModel : model.trim(),
      timeoutSeconds: timeoutSeconds,
    );
    if (ping.ok) {
      return ConnectionTestResult(ok: true, message: '已经接通，将使用 ${model.trim().isEmpty ? EndpointPolicy.chatModel : model.trim()}。');
    }
    return ping;
  }
}

List<String> parseModelIds(String body) {
  try {
    final data = jsonDecode(body);
    final raw = data is Map ? data['data'] : (data is List ? data : null);
    if (raw is! List) return const [];
    final ids = <String>[];
    for (final item in raw) {
      if (item is Map && item['id'] is String) {
        final id = (item['id'] as String).trim();
        if (id.isNotEmpty && !ids.contains(id)) ids.add(id);
      } else if (item is String && item.trim().isNotEmpty && !ids.contains(item.trim())) {
        ids.add(item.trim());
      }
    }
    return ids;
  } catch (_) {
    return const [];
  }
}

String humanHttpStatus(int code, {required String fallback}) {
  return switch (code) {
    401 || 403 => '密钥好像不对，请检查后再贴一次。',
    402 => '账户余额不足，暂时接不上。',
    404 => '这个地址没有响应，请看看高级设置里的接口地址。',
    429 => '这会儿请求太多，稍后再试。',
    >= 500 => '服务暂时有些忙，稍后再试。',
    _ => fallback,
  };
}
