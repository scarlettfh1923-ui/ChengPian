/// Notion 同步预留接口。第一版只做状态回写，不真正请求 Notion API。
abstract class NotionService {
  Future<NotionSyncResult> syncDraft({
    required String title,
    required String markdown,
    required String databaseOrPageId,
    required String token,
  });
}

class NotionSyncResult {
  const NotionSyncResult({required this.ok, required this.message});
  final bool ok;
  final String message;
}

class MockNotionService implements NotionService {
  const MockNotionService();

  @override
  Future<NotionSyncResult> syncDraft({
    required String title,
    required String markdown,
    required String databaseOrPageId,
    required String token,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (token.trim().isEmpty) {
      return const NotionSyncResult(ok: false, message: '还没有填写 Notion Token。');
    }
    if (databaseOrPageId.trim().isEmpty) {
      return const NotionSyncResult(ok: false, message: '还没有填写 Database ID 或 Page ID。');
    }
    return const NotionSyncResult(
      ok: true,
      message: '同步接口已预留。这一版不会真正写入 Notion。',
    );
  }
}
