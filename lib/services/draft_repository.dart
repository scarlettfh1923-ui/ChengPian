import 'dart:convert';

import 'package:chengpian/models/draft.dart';
import 'package:chengpian/services/seed_drafts.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// 文稿仓库接口，便于测试时替换为内存实现。
abstract class DraftRepository {
  Future<List<Draft>> loadAll();
  Future<void> save(Draft draft);
  Future<void> delete(String id);
}

/// 选用 Hive：文稿数量不大，筛选可在内存完成；无需 Isar 的原生代码生成，
/// 打包更稳。密钥不进 Hive，走 flutter_secure_storage。
class HiveDraftRepository implements DraftRepository {
  HiveDraftRepository({this._box});

  static const boxName = 'drafts';
  Box<String>? _box;

  Future<Box<String>> _ensureBox() async {
    final existing = _box;
    if (existing != null && existing.isOpen) return existing;
    final opened = await Hive.openBox<String>(boxName);
    _box = opened;
    return opened;
  }

  Future<void> seedIfEmpty() async {
    final box = await _ensureBox();
    if (box.isNotEmpty) return;
    final seeds = buildSeedDrafts(DateTime.now());
    for (final draft in seeds) {
      await box.put(draft.id, jsonEncode(draft.toJson()));
    }
  }

  @override
  Future<List<Draft>> loadAll() async {
    final box = await _ensureBox();
    final list = <Draft>[];
    for (final raw in box.values) {
      try {
        list.add(Draft.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        // 跳过损坏条目，避免一次坏数据拖垮稿库。
      }
    }
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<void> save(Draft draft) async {
    final box = await _ensureBox();
    await box.put(draft.id, jsonEncode(draft.toJson()));
  }

  @override
  Future<void> delete(String id) async {
    final box = await _ensureBox();
    await box.delete(id);
  }
}

class InMemoryDraftRepository implements DraftRepository {
  InMemoryDraftRepository([List<Draft>? initial])
      : _drafts = {for (final d in initial ?? const <Draft>[]) d.id: d};

  final Map<String, Draft> _drafts;

  @override
  Future<List<Draft>> loadAll() async {
    final list = _drafts.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<void> save(Draft draft) async {
    _drafts[draft.id] = draft;
  }

  @override
  Future<void> delete(String id) async {
    _drafts.remove(id);
  }
}
