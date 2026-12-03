import 'package:chengpian/core/utils/word_count.dart';

/// 是否需要先出提纲，以及现有口述能不能撑住目标字数。
enum ExpansionPlan {
  /// 目标不超过转写的约两倍，可以直接成文。
  direct,

  /// 目标明显长于口述，先拟可编辑提纲，确认后再成文。
  outlineFirst,

  /// 素材明显不够，提示补录，仍可先拟提纲，但不要硬凑。
  needMoreMaterial,
}

ExpansionPlan planFor({required int transcriptWords, required int targetWords}) {
  if (transcriptWords <= 0) return ExpansionPlan.needMoreMaterial;
  if (isThinMaterial(transcriptWords: transcriptWords, targetWords: targetWords)) {
    return ExpansionPlan.needMoreMaterial;
  }
  if (needsOutline(transcriptWords: transcriptWords, targetWords: targetWords)) {
    return ExpansionPlan.outlineFirst;
  }
  return ExpansionPlan.direct;
}

/// 目标字数大约超过转写的两倍时，先出提纲。
bool needsOutline({required int transcriptWords, required int targetWords}) {
  if (transcriptWords <= 0) return false;
  return targetWords > transcriptWords * 2;
}

/// 口述过短，或目标达到转写四倍及以上，视为明显不够支撑。
/// 600 字写 2000 字（约 3.3 倍）走提纲展开，不在此列；150 字写 2000 字则提示补录。
bool isThinMaterial({required int transcriptWords, required int targetWords}) {
  if (transcriptWords <= 0) return true;
  if (transcriptWords < 180 && targetWords >= 1200) return true;
  if (targetWords >= transcriptWords * 4) return true;
  return false;
}

int transcriptWordsOf(String transcript) => countWords(stripSamplePrefix(transcript));

String stripSamplePrefix(String transcript) {
  return transcript
      .replaceFirst(
        RegExp(r'^（这是示例转写。接入转写服务后，这里会换成你这段录音的原文。你可以先改这些句子，再点成文。）\s*'),
        '',
      )
      .trim();
}
