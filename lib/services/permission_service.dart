import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum PermissionAsk { granted, denied, permanentlyDenied, needSettings }

class PermissionService {
  /// 录音前的三态权限：先麦克风，Android 13+ 再请求通知（前台服务提示用）。
  /// 不缓存授权结果，每次都重新查询。
  Future<PermissionAsk> ensureRecordingPermissions({
    required Future<bool> Function(String message) showRationale,
  }) async {
    final mic = await _requestOne(Permission.microphone, showRationale, '开始录音需要使用麦克风。录音只保存在这台手机上。');
    if (mic != PermissionAsk.granted) return mic;

    if (Platform.isAndroid) {
      final notifStatus = await Permission.notification.status;
      if (!notifStatus.isGranted && !notifStatus.isLimited) {
        final notif = await _requestOne(
          Permission.notification,
          showRationale,
          '录音时需要显示一条正在录音的提示，避免系统把录音打断。',
        );
        // 通知被拒仍允许在前台录音，只是保活提示可能不出现。
        if (notif == PermissionAsk.permanentlyDenied || notif == PermissionAsk.needSettings) {
          return PermissionAsk.granted;
        }
      }
    }
    return PermissionAsk.granted;
  }

  Future<PermissionAsk> _requestOne(
    Permission permission,
    Future<bool> Function(String message) showRationale,
    String rationale,
  ) async {
    var status = await permission.status;
    if (status.isGranted || status.isLimited) return PermissionAsk.granted;

    if (await permission.shouldShowRequestRationale) {
      final go = await showRationale(rationale);
      if (!go) return PermissionAsk.denied;
    }

    status = await permission.request();
    if (status.isGranted || status.isLimited) return PermissionAsk.granted;

    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionAsk.needSettings;
    }
    return PermissionAsk.denied;
  }
}
