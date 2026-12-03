import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class InAppUpdateService {
  static final InAppUpdateService _instance = InAppUpdateService._internal();
  factory InAppUpdateService() => _instance;
  InAppUpdateService._internal();

  AppUpdateInfo? _updateInfo;
  AppUpdateInfo? get updateInfo => _updateInfo;

  bool _isChecking = false;

  /// Checks for Google Play Store in-app updates.
  /// 
  /// - [forceImmediate]: If true, requests full-screen immediate update when available.
  /// - [context]: BuildContext to display restart snackbar when flexible update completes downloading.
  Future<void> checkForUpdate({
    BuildContext? context,
    bool forceImmediate = false,
  }) async {
    // In-app updates are exclusive to Android Google Play Store
    if (kIsWeb || !Platform.isAndroid) {
      debugPrint('ℹ️ [InAppUpdateService] Platform is not Android, skipping Play Store update check.');
      return;
    }

    if (_isChecking) return;
    _isChecking = true;

    try {
      debugPrint('🔄 [InAppUpdateService] Checking for Play Store updates...');
      _updateInfo = await InAppUpdate.checkForUpdate();
      debugPrint('ℹ️ [InAppUpdateService] Result: '
          'availability=${_updateInfo?.updateAvailability}, '
          'immediateAllowed=${_updateInfo?.immediateUpdateAllowed}, '
          'flexibleAllowed=${_updateInfo?.flexibleUpdateAllowed}, '
          'availableVersionCode=${_updateInfo?.availableVersionCode}, '
          'installStatus=${_updateInfo?.installStatus}');

      // If an update was previously downloaded in background and is ready to install
      if (_updateInfo?.installStatus == InstallStatus.downloaded) {
        debugPrint('✅ [InAppUpdateService] Flexible update downloaded, prompt to install.');
        if (context != null && context.mounted) {
          _showFlexibleUpdateCompleteUI(context);
        }
        return;
      }

      if (_updateInfo?.updateAvailability == UpdateAvailability.updateAvailable) {
        // High priority (>=4) or forced immediate
        if (forceImmediate ||
            ((_updateInfo?.updatePriority ?? 0) >= 4 &&
                (_updateInfo?.immediateUpdateAllowed ?? false))) {
          if (_updateInfo?.immediateUpdateAllowed ?? false) {
            debugPrint('🚀 [InAppUpdateService] Starting immediate update flow...');
            final result = await InAppUpdate.performImmediateUpdate();
            debugPrint('ℹ️ [InAppUpdateService] Immediate update result: $result');
          } else if (_updateInfo?.flexibleUpdateAllowed ?? false) {
            if (context != null && context.mounted) {
              await _startFlexibleUpdate(context);
            }
          }
        } else if (_updateInfo?.flexibleUpdateAllowed ?? false) {
          // Flexible background update
          if (context != null && context.mounted) {
            await _startFlexibleUpdate(context);
          }
        } else if (_updateInfo?.immediateUpdateAllowed ?? false) {
          debugPrint('🚀 [InAppUpdateService] Starting immediate update flow...');
          final result = await InAppUpdate.performImmediateUpdate();
          debugPrint('ℹ️ [InAppUpdateService] Immediate update result: $result');
        }
      }
    } catch (e) {
      // In development / debug / non-Play Store builds, this safely fails with code ERROR_APP_NOT_OWNED
      debugPrint('⚠️ [InAppUpdateService] Check for update failed (normal on dev/debug builds): $e');
    } finally {
      _isChecking = false;
    }
  }

  Future<void> _startFlexibleUpdate(BuildContext? context) async {
    try {
      debugPrint('⬇️ [InAppUpdateService] Starting flexible update download in background...');
      final result = await InAppUpdate.startFlexibleUpdate();
      debugPrint('ℹ️ [InAppUpdateService] Flexible update download result: $result');

      // Check if finished downloading
      final newInfo = await InAppUpdate.checkForUpdate();
      if (newInfo.installStatus == InstallStatus.downloaded) {
        if (context != null && context.mounted) {
          _showFlexibleUpdateCompleteUI(context);
        }
      }
    } catch (e) {
      debugPrint('⚠️ [InAppUpdateService] Flexible update error: $e');
    }
  }

  void _showFlexibleUpdateCompleteUI(BuildContext? context) {
    if (context == null || !context.mounted) {
      InAppUpdate.completeFlexibleUpdate().catchError((e) {
        debugPrint('⚠️ [InAppUpdateService] completeFlexibleUpdate error: $e');
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.system_update_rounded, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'An update has been downloaded. Restart to install.',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(days: 1),
        action: SnackBarAction(
          label: 'RESTART',
          textColor: Colors.amber,
          onPressed: () {
            InAppUpdate.completeFlexibleUpdate().catchError((e) {
              debugPrint('⚠️ [InAppUpdateService] completeFlexibleUpdate error: $e');
            });
          },
        ),
      ),
    );
  }
}
