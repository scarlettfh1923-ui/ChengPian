import 'package:chengpian/services/draft_repository.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

Future<HiveDraftRepository> bootstrap() async {
  await Hive.initFlutter();
  final repo = HiveDraftRepository();
  await repo.seedIfEmpty();
  return repo;
}
