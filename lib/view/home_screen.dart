import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/ble_controller.dart';
import '../controller/foreground_controller.dart';
import 'battery_optimization_screen.dart';
import 'device_details.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bleController = Get.put(BleController());
    final serviceController = Get.put(ForegroundServiceController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('BLE Scanner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.help_outline),
          //   onPressed: () {
          //     Get.to(() => const BatteryOptimizationScreen());
          //   },
          //   tooltip: 'Fix Lock Screen Scanning',
          // ),
        ],
      ),
      body: Column(
        children: [
          // Status Card
          _buildStatusCard(bleController, serviceController),

          // Control Buttons
          _buildControlButtons(bleController, serviceController),

          // Divider
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(),
          ),

          // Device List Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => Text(
                  'Devices Found: ${bleController.scannedDevices.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                )),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => bleController.clearDevices(),
                  tooltip: 'Clear list',
                ),
              ],
            ),
          ),

          // Device List
          Expanded(
            child: Obx(() {
              if (bleController.scannedDevices.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bluetooth_searching,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No devices found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start scanning to discover BLE devices',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: bleController.scannedDevices.length,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemBuilder: (context, index) {
                  final device = bleController.scannedDevices[index];
                  return _buildDeviceCard(device);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
      BleController bleController,
      ForegroundServiceController serviceController,
      ) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(() => _buildStatusIndicator(
                'Bluetooth',
                bleController.bluetoothEnabled.value,
                Icons.bluetooth,
              )),
              Obx(() => _buildStatusIndicator(
                'Scanning',
                bleController.isScanning.value,
                Icons.radar,
              )),
              Obx(() => _buildStatusIndicator(
                'Service',
                serviceController.isServiceRunning.value,
                Icons.cloud_done,
              )),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() => Text(
            bleController.statusMessage.value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          )),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isActive, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isActive ? Colors.greenAccent : Colors.white60,
            size: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(
      BleController bleController,
      ForegroundServiceController serviceController,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => ElevatedButton.icon(
              onPressed: bleController.isScanning.value
                  ? () => bleController.stopScan()
                  : () => bleController.startScan(),
              icon: Icon(
                bleController.isScanning.value
                    ? Icons.stop
                    : Icons.play_arrow,
              ),
              label: Text(
                bleController.isScanning.value ? 'Stop Scan' : 'Start Scan',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: bleController.isScanning.value
                    ? Colors.red
                    : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            )),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() => ElevatedButton.icon(
              onPressed: serviceController.isServiceRunning.value
                  ? () => serviceController.stopForegroundService()
                  : () => serviceController.startForegroundService(),
              icon: Icon(
                serviceController.isServiceRunning.value
                    ? Icons.stop_circle
                    : Icons.play_circle,
              ),
              label: Text(
                serviceController.isServiceRunning.value
                    ? 'Stop Service'
                    : 'Start Service',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: serviceController.isServiceRunning.value
                    ? Colors.orange
                    : Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(device) {
    final timeAgo = _getTimeAgo(device.lastSeen);
    final signalStrength = _getSignalStrength(device.rssi);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to device detail screen
          Get.to(
                () => DeviceDetailScreen(device: device),
            transition: Transition.rightToLeft,
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: signalStrength.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.bluetooth,
              color: signalStrength.color,
            ),
          ),
          title: Text(
            device.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'ID: ${device.id}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                'Last seen: $timeAgo',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                signalStrength.icon,
                color: signalStrength.color,
              ),
              Text(
                '${device.rssi} dBm',
                style: TextStyle(
                  fontSize: 11,
                  color: signalStrength.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return DateFormat('HH:mm:ss').format(dateTime);
    }
  }

  ({IconData icon, Color color}) _getSignalStrength(int rssi) {
    if (rssi >= -50) {
      return (icon: Icons.signal_cellular_alt, color: Colors.green);
    } else if (rssi >= -70) {
      return (icon: Icons.signal_cellular_alt_2_bar, color: Colors.orange);
    } else {
      return (icon: Icons.signal_cellular_alt_1_bar, color: Colors.red);
    }
  }
}