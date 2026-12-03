/// 中文写作习惯的「字数」：去掉空白后的字符数。
int countWords(String text) {
  if (text.isEmpty) return 0;
  return text.replaceAll(RegExp(r'\s+'), '').length;
}
