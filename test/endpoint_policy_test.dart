import 'package:chengpian/services/endpoint_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('未开深度思考时优先 deepseek-chat，开启时改用 reasoner', () {
    const models = ['deepseek-chat', 'deepseek-reasoner', 'other-model'];
    expect(
      EndpointPolicy.resolveModel(deepThinking: false, available: models),
      'deepseek-chat',
    );
    expect(
      EndpointPolicy.resolveModel(deepThinking: true, available: models),
      'deepseek-reasoner',
    );
  });

  test('列表失败或没有对应项时，仍回落到常用模型，不卡住', () {
    expect(
      EndpointPolicy.resolveModel(deepThinking: false, available: const []),
      EndpointPolicy.chatModel,
    );
    expect(
      EndpointPolicy.resolveModel(deepThinking: true, available: const []),
      EndpointPolicy.reasonerModel,
    );
    expect(
      EndpointPolicy.pickReasonerModel(['foo-think', 'bar']),
      'foo-think',
    );
    expect(
      EndpointPolicy.pickChatModel(['only-reasoner']),
      EndpointPolicy.chatModel,
    );
  });

  test('地址为空时使用 DeepSeek 官方接口，并可解析模型列表', () {
    expect(EndpointPolicy.effectiveBaseUrl(''), 'https://api.deepseek.com');
    expect(EndpointPolicy.effectiveBaseUrl('  '), 'https://api.deepseek.com');
    expect(modelsUri('https://api.deepseek.com').toString(), 'https://api.deepseek.com/v1/models');
    expect(
      parseModelIds('{"data":[{"id":"deepseek-chat"},{"id":"deepseek-reasoner"}]}'),
      ['deepseek-chat', 'deepseek-reasoner'],
    );
  });
}
