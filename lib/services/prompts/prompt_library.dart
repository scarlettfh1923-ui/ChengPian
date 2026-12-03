import 'package:chengpian/core/utils/expansion_plan.dart';
import 'package:chengpian/core/utils/word_count.dart';
import 'package:chengpian/models/article_outline.dart';
import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/services/prompts/compose_prompt.dart';
import 'package:chengpian/services/prompts/outline_prompt.dart';

/// 成篇提示词的唯一入口。界面不要自己拼接提示词。
class PromptMessages {
  const PromptMessages({required this.system, required this.user});

  final String system;
  final String user;

  List<Map<String, String>> get chatMessages => [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ];
}

abstract final class PromptLibrary {
  static PromptMessages outline({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
  }) {
    final text = stripSamplePrefix(transcript);
    return PromptMessages(
      system: OutlinePrompt.system,
      user: OutlinePrompt.user(
        transcript: text,
        options: options,
        currentTitle: currentTitle,
        transcriptWords: countWords(text),
      ),
    );
  }

  static PromptMessages compose({
    required String transcript,
    required ComposeOptions options,
    String? currentTitle,
    ArticleOutline? outline,
  }) {
    final text = stripSamplePrefix(transcript);
    return PromptMessages(
      system: ComposePrompt.system(options),
      user: ComposePrompt.user(
        transcript: text,
        options: options,
        currentTitle: currentTitle,
        outline: outline,
        transcriptWords: countWords(text),
      ),
    );
  }
}
