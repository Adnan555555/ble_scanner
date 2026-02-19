import 'dart:async';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';

class ForegroundServiceController extends GetxController {
  final RxBool isServiceRunning = false.obs;
  final RxString serviceStatus = ''.obs;
  final RxInt runningTime = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initForegroundTask();
  }

  void _initForegroundTask() {
    print('🔧 Initializing Foreground Task...');
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'ble_scanner_channel',
        channelName: 'BLE Scanner Service',
        channelDescription: 'This notification appears when BLE scanning is running in the background',
        channelImportance: NotificationChannelImportance.HIGH,
        priority: NotificationPriority.HIGH,
        showWhen: true,
        visibility: NotificationVisibility.VISIBILITY_PUBLIC,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(3000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  Future<bool> startForegroundService() async {
    if (isServiceRunning.value) {
      print('⚠️ Foreground service already running');
      return true;
    }

    if (await FlutterForegroundTask.isRunningService) {
      isServiceRunning.value = true;
      print('ℹ️ Foreground service was already running');
      return true;
    }

    print('═══════════════════════════════════════════════════════');
    print('🚀 STARTING FOREGROUND SERVICE');
    print('⏰ Start Time: ${_formatTime(DateTime.now())}');
    print('🔒 Wake Lock: ENABLED');
    print('📱 Screen Lock: WILL CONTINUE SCANNING');
    print('⚠️  IMPORTANT: Battery optimization must be disabled!');
    print('═══════════════════════════════════════════════════════');

    await FlutterForegroundTask.startService(
      serviceId: 100,
      notificationTitle: 'BLE Scanner Active',
      notificationText: 'Starting background scanning...',
      callback: startCallback,
    );

    isServiceRunning.value = true;
    runningTime.value = 0;

    // Show warning about battery optimization
    Get.snackbar(
      '⚠️ Battery Optimization Required',
      'For lock screen scanning, disable battery optimization. Tap the help icon (?) for instructions.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      icon: const Icon(Icons.warning_amber, color: Colors.white),
      shouldIconPulse: true,
    );

    print('✅ Foreground service started successfully');
    print('ℹ️ Service will update every 3 seconds');
    print('ℹ️ Scanning will continue on lock screen ONLY if battery optimization is disabled');
    return true;
  }

  Future<bool> stopForegroundService() async {
    if (!isServiceRunning.value) {
      print('⚠️ Foreground service not running');
      return true;
    }

    print('═══════════════════════════════════════════════════════');
    print('🛑 STOPPING FOREGROUND SERVICE');
    print('⏱️  Total Runtime: ${_formatDuration(runningTime.value)}');
    print('⏰ Stop Time: ${_formatTime(DateTime.now())}');
    print('═══════════════════════════════════════════════════════');

    await FlutterForegroundTask.stopService();

    isServiceRunning.value = false;
    runningTime.value = 0;

    Get.snackbar(
      'Service Stopped',
      'Background BLE scanning stopped',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );

    print('✅ Foreground service stopped successfully');
    return true;
  }

  Future<void> updateNotification({
    required String title,
    required String text,
  }) async {
    await FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: text,
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }
}

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(BleTaskHandler());
}

class BleTaskHandler extends TaskHandler {
  StreamSubscription? _scanSubscription;
  int deviceCount = 0;
  DateTime? startTime;
  DateTime? lastUpdateTime;
  DateTime? lastScanResultTime;
  int elapsedSeconds = 0;
  int updateCounter = 0;
  bool scanActive = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    startTime = timestamp;
    lastUpdateTime = timestamp;
    lastScanResultTime = timestamp;

    print('═══════════════════════════════════════════════════════');
    print('🎯 BLE FOREGROUND SERVICE STARTED');
    print('⏰ Start Time: ${_formatTime(timestamp)}');
    print('🔒 Wake Lock Active: YES');
    print('📱 Will scan on lock screen: YES');
    print('═══════════════════════════════════════════════════════');

    await _startBleScanning();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    updateCounter++;

    if (startTime != null) {
      elapsedSeconds = timestamp.difference(startTime!).inSeconds;
    }

    final timeSinceScanResult = lastScanResultTime != null
        ? timestamp.difference(lastScanResultTime!).inSeconds
        : 0;

    final timeSinceUpdate = lastUpdateTime != null
        ? timestamp.difference(lastUpdateTime!).inSeconds
        : 0;

    final currentTime = _formatTime(timestamp);
    final runtime = _formatDuration(elapsedSeconds);
    final updateAgo = timeSinceUpdate > 0 ? '${timeSinceUpdate}s ago' : 'now';

    lastUpdateTime = timestamp;

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📊 SERVICE UPDATE #$updateCounter');
    print('⏰ Current Time: $currentTime');
    print('⏱️  Runtime: $runtime');
    print('📱 Devices Found: $deviceCount');
    print('🔄 Last Scan Result: ${timeSinceScanResult}s ago');
    print('📲 Notification Updated: $updateAgo');
    print('🔒 Screen Status: ${timeSinceScanResult > 10 ? "LIKELY LOCKED" : "ACTIVE"}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    FlutterForegroundTask.updateService(
      notificationTitle: 'BLE Scanner Active • $runtime',
      notificationText: '$deviceCount devices | Updated: $currentTime (${timeSinceScanResult}s ago)',
    );

    if (timeSinceScanResult > 10 && scanActive) {
      print('⚠️ No scan results for ${timeSinceScanResult}s - restarting scan...');
      _restartBleScanning();
    }

    FlutterForegroundTask.sendDataToMain({
      'timestamp': timestamp.toIso8601String(),
      'deviceCount': deviceCount,
      'elapsedSeconds': elapsedSeconds,
      'lastUpdate': currentTime,
      'updateCounter': updateCounter,
      'timeSinceScanResult': timeSinceScanResult,
    });
  }

  Future<void> _startBleScanning() async {
    try {
      print('📡 Initiating BLE scan in background service...');

      await _scanSubscription?.cancel();

      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        print('ℹ️ No previous scan to stop');
      }

      await FlutterBluePlus.startScan(
        androidUsesFineLocation: true,
      );

      scanActive = true;
      print('✅ BLE scan started successfully');
      print('🔄 Scan is CONTINUOUS (no timeout)');

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        final previousCount = deviceCount;
        deviceCount = results.length;
        final now = DateTime.now();
        lastScanResultTime = now;
        lastUpdateTime = now;

        if (deviceCount != previousCount) {
          print('🔄 Device count changed: $previousCount → $deviceCount');
        }

        final currentTime = _formatTime(now);
        final runtime = _formatDuration(elapsedSeconds);

        FlutterForegroundTask.updateService(
          notificationTitle: 'BLE Scanner Active • $runtime',
          notificationText: '$deviceCount devices | Updated: $currentTime (now)',
        );

        if (updateCounter % 10 == 0) {
          print('📱 Current Devices:');
          for (var result in results) {
            final name = result.device.platformName.isEmpty
                ? 'Unknown'
                : result.device.platformName;
            print('   • $name (${result.device.remoteId.str}) - ${result.rssi} dBm');
          }
        }
      }, onError: (error) {
        print('❌ Scan stream error: $error');
        print('🔄 Attempting to restart scan...');
        _restartBleScanning();
      });

    } catch (e) {
      print('❌ Error starting BLE scan: $e');
      scanActive = false;

      Future.delayed(const Duration(seconds: 5), () {
        print('🔄 Retrying BLE scan after error...');
        _startBleScanning();
      });
    }
  }

  Future<void> _restartBleScanning() async {
    print('🔄 Restarting BLE scan...');
    scanActive = false;

    try {
      await _scanSubscription?.cancel();
      await FlutterBluePlus.stopScan();
      await Future.delayed(const Duration(milliseconds: 500));
      await _startBleScanning();
      print('✅ BLE scan restarted successfully');
    } catch (e) {
      print('❌ Error restarting scan: $e');
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    final totalRuntime = startTime != null
        ? timestamp.difference(startTime!).inSeconds
        : 0;

    print('═══════════════════════════════════════════════════════');
    print('🏁 BLE FOREGROUND SERVICE STOPPED');
    print('⏰ Stop Time: ${_formatTime(timestamp)}');
    print('⏱️  Total Runtime: ${_formatDuration(totalRuntime)}');
    print('📱 Final Device Count: $deviceCount');
    print('🔢 Total Updates: $updateCounter');
    print('═══════════════════════════════════════════════════════');

    scanActive = false;
    await _scanSubscription?.cancel();

    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print('ℹ️ Scan already stopped');
    }

    print('✅ BLE scan stopped and resources cleaned up');
  }

  @override
  void onNotificationButtonPressed(String id) {
    print('🔘 Notification button pressed: $id');
  }

  @override
  void onNotificationPressed() {
    print('👆 Notification tapped - launching app');
    FlutterForegroundTask.launchApp('/');
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }
}