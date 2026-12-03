import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

enum RecordPhase { idle, recording, paused }

class RecordingService {
  RecordingService({AudioRecorder? recorder}) : _recorder = recorder ?? AudioRecorder();

  static const _keeper = MethodChannel('com.scarlett.chengpian/recording_keeper');

  final AudioRecorder _recorder;

  Future<String> start({String? existingPath}) async {
    final path = existingPath ?? await _newPath();
    await _keeper.invokeMethod('start');
    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
      return path;
    } catch (e) {
      await _stopKeeper();
      rethrow;
    }
  }

  Future<void> pause() => _recorder.pause();

  Future<void> resume() => _recorder.resume();

  Future<String?> stop() async {
    try {
      return await _recorder.stop();
    } finally {
      await _stopKeeper();
    }
  }

  Future<void> cancel() async {
    try {
      await _recorder.cancel();
    } finally {
      await _stopKeeper();
    }
  }

  Future<bool> isRecording() => _recorder.isRecording();

  Future<void> dispose() async {
    await _stopKeeper();
    await _recorder.dispose();
  }

  Future<void> _stopKeeper() async {
    try {
      await _keeper.invokeMethod('stop');
    } catch (_) {
      // 保活服务停不掉时，不阻断录音结束。
    }
  }

  Future<String> _newPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(dir.path, 'audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final name = 'rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return p.join(audioDir.path, name);
  }
}
