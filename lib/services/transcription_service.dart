/// 转写服务接口。MVP 默认走 Mock，后续可替换为 DeepSeek / Gemini / 兼容 Whisper 的实现。
abstract class TranscriptionService {
  Future<TranscriptResult> transcribe(String audioPath);
}

class TranscriptResult {
  const TranscriptResult({required this.text, required this.isSample});

  final String text;
  final bool isSample;
}

class MockTranscriptionService implements TranscriptionService {
  const MockTranscriptionService();

  static const sample = '''（这是示例转写。接入转写服务后，这里会换成你这段录音的原文。你可以先改这些句子，再点成文。）

我跟你说，今天下午路过街口那家旧书店，门还开着，里面没有客人。老板坐在靠窗的位置翻一本旧杂志，翻得很慢。我站在门口看了一会儿，也没进去。街上有人在收摊，塑料布被风掀起来又被按下去。我就站那儿想，有些店能开到现在，不是因为它热闹，是因为它不怕冷清。回来的路上我把这事反复说给自己听，想写成一段，又怕一写成字就假了。''';

  @override
  Future<TranscriptResult> transcribe(String audioPath) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    // 接口已预留 audioPath，真正接入服务时在此上传或送入本地模型。
    return const TranscriptResult(text: sample, isSample: true);
  }
}
