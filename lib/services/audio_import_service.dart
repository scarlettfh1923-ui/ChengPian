import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 使用系统文件选择器导入音频，不申请宽泛存储权限。
class AudioImportService {
  Future<String?> pickAndCopy() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['m4a', 'aac', 'mp3', 'wav', 'ogg', 'flac', 'amr', '3gp'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final srcPath = file.path;
    if (srcPath == null) return null;
    final docs = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(docs.path, 'audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final ext = p.extension(srcPath).isEmpty ? '.m4a' : p.extension(srcPath);
    final dest = p.join(audioDir.path, 'imp_${DateTime.now().millisecondsSinceEpoch}$ext');
    await File(srcPath).copy(dest);
    return dest;
  }
}
