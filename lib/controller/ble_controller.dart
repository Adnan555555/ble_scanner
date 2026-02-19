import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/ble_model.dart';



class BleController extends GetxController {
  // Observable variables
  final RxList<BleDevice> scannedDevices = <BleDevice>[].obs;
  final RxBool isScanning = false.obs;
  final RxBool bluetoothEnabled = false.obs;
  final RxString statusMessage = 'Ready to scan'.obs;

  StreamSubscription? _scanSubscription;
  StreamSubscription? _bluetoothStateSubscription;

  // Scan tracking
  DateTime? _scanStartTime;
  DateTime? _lastScanTime;
  int _scanCount = 0;

  // SharedPreferences key
  static const String _devicesKey = 'scanned_devices';

  @override
  void onInit() {
    super.onInit();
    print('📱 BLE Controller initialized at ${DateTime.now()}');
    _initBluetooth();
    _loadSavedDevices();
  }

  Future<void> _initBluetooth() async {
    print('🔵 Initializing Bluetooth...');

    // Listen to Bluetooth state changes
    _bluetoothStateSubscription = FlutterBluePlus.adapterState.listen((state) {
      bluetoothEnabled.value = state == BluetoothAdapterState.on;
      if (state == BluetoothAdapterState.on) {
        statusMessage.value = 'Bluetooth is ON';
        print('✅ Bluetooth is ON');
      } else {
        statusMessage.value = 'Bluetooth is OFF';
        print('❌ Bluetooth is OFF');
        stopScan();
      }
    });

    // Check initial Bluetooth state
    final state = await FlutterBluePlus.adapterState.first;
    bluetoothEnabled.value = state == BluetoothAdapterState.on;
    print('🔵 Initial Bluetooth state: ${state == BluetoothAdapterState.on ? "ON" : "OFF"}');
  }

  // Load saved devices from SharedPreferences
  Future<void> _loadSavedDevices() async {
    try {
      print('💾 Loading saved devices...');
      final prefs = await SharedPreferences.getInstance();
      final devicesJson = prefs.getString(_devicesKey);

      if (devicesJson != null && devicesJson.isNotEmpty) {
        final List<dynamic> decoded = json.decode(devicesJson);
        final devices = decoded
            .map((item) => BleDevice.fromJson(item as Map<String, dynamic>))
            .toList();

        scannedDevices.assignAll(devices);
        statusMessage.value = 'Loaded ${devices.length} saved devices';

        print('✅ Loaded ${devices.length} devices from storage');
        for (var device in devices) {
          print('   📱 ${device.name} (${device.id}) - ${device.rssi} dBm');
        }
      } else {
        print('ℹ️ No saved devices found');
      }
    } catch (e) {
      print('❌ Error loading saved devices: $e');
      statusMessage.value = 'Error loading saved devices';
    }
  }

  // Save devices to SharedPreferences
  Future<void> _saveDevices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final devicesJson = json.encode(
        scannedDevices.map((device) => device.toJson()).toList(),
      );
      await prefs.setString(_devicesKey, devicesJson);
      print('💾 Saved ${scannedDevices.length} devices to storage');
    } catch (e) {
      print('❌ Error saving devices: $e');
    }
  }

  Future<bool> checkAndRequestPermissions() async {
    print('🔐 Checking permissions...');

    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
      Permission.notification,
    ].request();

    bool allGranted = statuses.values.every((status) => status.isGranted);

    if (!allGranted) {
      statusMessage.value = 'Permissions required';
      print('❌ Permissions denied');
      Get.snackbar(
        'Permissions Required',
        'Please grant all permissions to use BLE scanning',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
      return false;
    }

    print('✅ All permissions granted');
    return true;
  }

  Future<void> startScan() async {
    if (isScanning.value) {
      print('⚠️ Scan already in progress');
      return;
    }

    if (!bluetoothEnabled.value) {
      statusMessage.value = 'Please enable Bluetooth';
      print('❌ Bluetooth is disabled');
      Get.snackbar(
        'Bluetooth Disabled',
        'Please enable Bluetooth to scan for devices',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final hasPermissions = await checkAndRequestPermissions();
    if (!hasPermissions) return;

    try {
      // Track scan timing
      _scanStartTime = DateTime.now();
      _lastScanTime = _scanStartTime;
      _scanCount++;

      print('═══════════════════════════════════════════════════════');
      print('🔍 SCAN #$_scanCount STARTED');
      print('⏰ Start Time: ${_formatTime(_scanStartTime!)}');
      print('═══════════════════════════════════════════════════════');

      isScanning.value = true;
      statusMessage.value = 'Scanning for devices...';

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        androidUsesFineLocation: true,
      );

      print('📡 BLE scan initiated (15 second timeout)');

      // Listen to scan results
      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) {
          print('📊 Scan results received: ${results.length} devices in range');
          for (var result in results) {
            _addOrUpdateDevice(result);
          }
        },
        onError: (error) {
          print('❌ Scan error: $error');
          statusMessage.value = 'Scan error: $error';
          isScanning.value = false;
        },
      );

      // Listen for scan completion
      FlutterBluePlus.isScanning.listen((scanning) {
        if (!scanning && isScanning.value) {
          final duration = DateTime.now().difference(_scanStartTime!);
          print('═══════════════════════════════════════════════════════');
          print('✅ SCAN #$_scanCount COMPLETED');
          print('⏱️  Duration: ${duration.inSeconds} seconds');
          print('📱 Total Devices Found: ${scannedDevices.length}');
          print('⏰ End Time: ${_formatTime(DateTime.now())}');
          print('═══════════════════════════════════════════════════════');

          isScanning.value = false;
          statusMessage.value = 'Scan completed. Found ${scannedDevices.length} devices';
        }
      });
    } catch (e) {
      print('❌ Error starting scan: $e');
      statusMessage.value = 'Error: $e';
      isScanning.value = false;
      Get.snackbar(
        'Scan Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _addOrUpdateDevice(ScanResult result) {
    final deviceName = result.device.platformName.isEmpty
        ? 'Unknown Device'
        : result.device.platformName;

    final newDevice = BleDevice(
      id: result.device.remoteId.str,
      name: deviceName,
      rssi: result.rssi,
      lastSeen: DateTime.now(),
    );

    final existingIndex = scannedDevices.indexWhere(
          (device) => device.id == newDevice.id,
    );

    if (existingIndex != -1) {
      print('🔄 Updated: ${newDevice.name} (${newDevice.id}) - ${newDevice.rssi} dBm');
      scannedDevices[existingIndex] = newDevice;
    } else {
      print('🆕 Discovered: ${newDevice.name} (${newDevice.id}) - ${newDevice.rssi} dBm');
      scannedDevices.add(newDevice);
    }

    // Update last scan time
    _lastScanTime = DateTime.now();

    // Save devices after each update
    _saveDevices();
  }

  Future<void> stopScan() async {
    try {
      print('🛑 Stopping scan...');
      await FlutterBluePlus.stopScan();
      isScanning.value = false;
      statusMessage.value = 'Scan stopped';

      if (_scanStartTime != null) {
        final duration = DateTime.now().difference(_scanStartTime!);
        print('⏱️  Scan duration: ${duration.inSeconds} seconds');
      }

      print('✅ Scan stopped successfully');

      // Save devices when scan stops
      await _saveDevices();
    } catch (e) {
      print('❌ Error stopping scan: $e');
      statusMessage.value = 'Error stopping scan: $e';
    }
  }

  Future<void> clearDevices() async {
    print('🗑️  Clearing all devices...');
    scannedDevices.clear();
    statusMessage.value = 'Device list cleared';

    // Clear saved devices
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_devicesKey);
      print('✅ Cleared ${scannedDevices.length} saved devices from storage');
    } catch (e) {
      print('❌ Error clearing saved devices: $e');
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    print('👋 BLE Controller closing...');
    _scanSubscription?.cancel();
    _bluetoothStateSubscription?.cancel();
    stopScan();
    super.onClose();
  }
}