import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../model/ble_model.dart';
import 'dart:math' as math;

class DeviceDetailScreen extends StatelessWidget {
  final BleDevice device;

  const DeviceDetailScreen({
    super.key,
    required this.device,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.star_border),
            onPressed: () {
              Get.snackbar(
                'Favorites',
                'Add to favorites feature coming soon!',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            tooltip: 'Add to favorites',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card with Signal Strength
            _buildHeaderCard(),

            // Device Information
            _buildInfoSection(),

            // Technical Details
            _buildTechnicalSection(),

            // Signal Strength Details
            _buildSignalSection(),

            // Actions
            _buildActionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final signalInfo = _getSignalInfo(device.rssi);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [signalInfo.color.withOpacity(0.7), signalInfo.color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: signalInfo.color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.bluetooth,
            size: 64,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            device.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  signalInfo.icon,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${device.rssi} dBm',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            signalInfo.quality,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return _buildSection(
      title: 'Device Information',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('Device Name', device.name, canCopy: true),
        _buildInfoRow('MAC Address', device.id, canCopy: true),
        _buildInfoRow('Device Type', 'Generic BLE Device'),
        _buildInfoRow('Manufacturer', _getManufacturer()),
        _buildInfoRow('Company ID', _getCompanyId()),
        _buildInfoRow(
          'Last Seen',
          _formatDateTime(device.lastSeen),
          subtitle: _getTimeAgo(device.lastSeen),
        ),
      ],
    );
  }

  Widget _buildTechnicalSection() {
    return _buildSection(
      title: 'Technical Details',
      icon: Icons.settings_outlined,
      children: [
        _buildInfoRow('Current RSSI', '${device.rssi} dBm'),
        _buildInfoRow('RSSI at 1m', '${device.rssi} dBm'),
        _buildInfoRow('Estimated Distance', _estimateDistance(device.rssi)),
        _buildInfoRow('Distance Category', _getDistanceCategory(device.rssi)),
        _buildInfoRow('Services', '1 service(s)'),
        _buildInfoRow('Service UUID', 'fef3'),
        _buildInfoRow('Advertisement Type', 'Connectable'),
      ],
    );
  }

  Widget _buildSignalSection() {
    final signalInfo = _getSignalInfo(device.rssi);

    return _buildSection(
      title: 'Signal Strength Analysis',
      icon: Icons.signal_cellular_alt,
      children: [
        _buildInfoRow('Signal Strength', signalInfo.quality),
        _buildInfoRow('Signal Level', '${_getSignalLevel(device.rssi)}%'),
        _buildInfoRow('Connection Quality', signalInfo.connectionQuality),
        _buildInfoRow('Range Classification', signalInfo.rangeClass),
        const SizedBox(height: 8),
        _buildSignalStrengthBar(device.rssi),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Get.snackbar(
                  'Connect',
                  'Connection feature coming soon!',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              icon: const Icon(Icons.link),
              label: const Text('Connect to Device'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Expanded(
              //   child: OutlinedButton.icon(
              //     onPressed: () => _shareDeviceInfo(),
              //     icon: const Icon(Icons.share),
              //     label: const Text('Share'),
              //     style: OutlinedButton.styleFrom(
              //       padding: const EdgeInsets.symmetric(vertical: 16),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(12),
              //       ),
              //     ),
              //   ),
              // ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyDeviceId(),
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy ID'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      String label,
      String value, {
        String? subtitle,
        bool canCopy = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    if (canCopy) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _copyToClipboard(value, label),
                        child: Icon(
                          Icons.copy,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignalStrengthBar(int rssi) {
    final level = _getSignalLevel(rssi);
    final color = _getSignalInfo(rssi).color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Signal Level',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              '$level%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: level / 100,
            minHeight: 12,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  // Helper Methods

  ({IconData icon, Color color, String quality, String connectionQuality, String rangeClass}) _getSignalInfo(int rssi) {
    if (rssi >= -50) {
      return (
      icon: Icons.signal_cellular_alt,
      color: Colors.green,
      quality: 'Excellent',
      connectionQuality: 'Very Strong',
      rangeClass: 'Very Close',
      );
    } else if (rssi >= -60) {
      return (
      icon: Icons.signal_cellular_alt,
      color: Colors.lightGreen,
      quality: 'Good',
      connectionQuality: 'Strong',
      rangeClass: 'Close',
      );
    } else if (rssi >= -70) {
      return (
      icon: Icons.signal_cellular_alt_2_bar,
      color: Colors.orange,
      quality: 'Fair',
      connectionQuality: 'Moderate',
      rangeClass: 'Medium',
      );
    } else if (rssi >= -80) {
      return (
      icon: Icons.signal_cellular_alt_1_bar,
      color: Colors.deepOrange,
      quality: 'Weak',
      connectionQuality: 'Poor',
      rangeClass: 'Far',
      );
    } else {
      return (
      icon: Icons.signal_cellular_alt_1_bar,
      color: Colors.red,
      quality: 'Very Weak',
      connectionQuality: 'Very Poor',
      rangeClass: 'Very Far',
      );
    }
  }

  int _getSignalLevel(int rssi) {
    // Convert RSSI to percentage (0-100)
    // RSSI ranges from -100 (worst) to -30 (best)
    final level = ((rssi + 100) * 100 / 70).clamp(0, 100).toInt();
    return level;
  }

  String _estimateDistance(int rssi) {
    // Simple distance estimation based on RSSI
    // This is approximate and can vary based on environment
    // Formula: distance = 10 ^ ((txPower - rssi) / (10 * n))
    // txPower = -59 dBm (assumed), n = 2.0 (path loss exponent)

    const txPower = -59; // Assumed transmission power at 1 meter
    const pathLossExponent = 2.0;

    final exponent = (txPower - rssi) / (10 * pathLossExponent);
    final distance = math.pow(10, exponent).toDouble();

    if (distance < 0.01) {
      return '< 1 cm';
    } else if (distance < 1) {
      return '~${(distance * 100).toStringAsFixed(0)} cm';
    } else if (distance < 10) {
      return '~${distance.toStringAsFixed(1)} m';
    } else if (distance < 100) {
      return '~${distance.toStringAsFixed(0)} m';
    } else {
      return '> 100 m';
    }
  }


  String _getDistanceCategory(int rssi) {
    if (rssi >= -50) return 'Very Close';
    if (rssi >= -60) return 'Close';
    if (rssi >= -70) return 'Medium';
    if (rssi >= -80) return 'Far';
    return 'Very Far';
  }

  String _getManufacturer() {
    // In a real app, you would decode this from advertisement data
    // For now, return based on common patterns
    if (device.name.toLowerCase().contains('ericsson')) {
      return 'Ericsson Technology Licensing';
    }
    return 'Unknown';
  }

  String _getCompanyId() {
    // This would come from manufacturer data in real implementation
    return '0x0000';
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy HH:mm:ss').format(dateTime);
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(
      'Copied',
      '$label copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void _copyDeviceId() {
    Clipboard.setData(ClipboardData(text: device.id));
    Get.snackbar(
      'Copied',
      'Device ID copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void _shareDeviceInfo() {
    final info = '''
Device: ${device.name}
MAC Address: ${device.id}
RSSI: ${device.rssi} dBm
Last Seen: ${_formatDateTime(device.lastSeen)}
Signal Strength: ${_getSignalInfo(device.rssi).quality}
Estimated Distance: ${_estimateDistance(device.rssi)}
''';

    Clipboard.setData(ClipboardData(text: info));
    Get.snackbar(
      'Device Info Copied',
      'Device information copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}