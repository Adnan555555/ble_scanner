import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class BatteryOptimizationScreen extends StatelessWidget {
  const BatteryOptimizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enable Lock Screen Scanning'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Action Required!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Service only works when screen is ON',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Problem Explanation
            _buildSection(
              icon: Icons.error_outline,
              title: 'The Problem',
              color: Colors.red,
              children: [
                _buildPoint('Scanning stops when screen is locked'),
                _buildPoint('Notification shows old update time'),
                _buildPoint('Example: "Updated 129s ago" after unlock'),
              ],
            ),

            const SizedBox(height: 24),

            // Solution
            _buildSection(
              icon: Icons.lightbulb_outline,
              title: 'The Solution',
              color: Colors.green,
              children: [
                _buildPoint(
                  'You MUST disable battery optimization',
                  bold: true,
                ),
                _buildPoint('This allows scanning on lock screen'),
                _buildPoint('Without this, Android kills the service'),
              ],
            ),

            const SizedBox(height: 24),

            // Steps Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.settings, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Follow These Steps',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStep(1, 'Open Settings app'),
                  _buildStep(2, 'Go to Apps or Applications'),
                  _buildStep(3, 'Find "BLE Scanner"'),
                  _buildStep(4, 'Tap on Battery'),
                  _buildStep(5, 'Select "Unrestricted" or "Don\'t Optimize"'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Auto-open button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openBatterySettings,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Battery Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Alternative button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openAppSettings,
                icon: const Icon(Icons.settings_applications),
                label: const Text('Open App Settings'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Device-specific instructions
            _buildSection(
              icon: Icons.phone_android,
              title: 'Device-Specific Instructions',
              color: Colors.blue,
              children: [
                _buildDeviceInstructions('Xiaomi / MIUI', [
                  'Settings → Apps → Manage Apps → BLE Scanner',
                  'Battery Saver → No Restrictions',
                  'Autostart → Enable',
                ]),
                const Divider(),
                _buildDeviceInstructions('Samsung / One UI', [
                  'Settings → Apps → BLE Scanner',
                  'Battery → Optimize battery usage → Disable',
                  'Device Care → Battery → Never Sleeping Apps → Add',
                ]),
                const Divider(),
                _buildDeviceInstructions('Huawei / EMUI', [
                  'Settings → Apps → BLE Scanner',
                  'Battery → App Launch → Manual',
                  'Enable: Auto-launch, Secondary launch, Run in background',
                ]),
                const Divider(),
                _buildDeviceInstructions('Oppo / Realme', [
                  'Settings → Battery → High Background Power',
                  'Find BLE Scanner → Allow',
                ]),
              ],
            ),

            const SizedBox(height: 24),

            // Test instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'How to Test',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTestStep('1', 'Start the foreground service'),
                  _buildTestStep('2', 'Lock your screen'),
                  _buildTestStep('3', 'Wait 30 seconds'),
                  _buildTestStep('4', 'Unlock and check notification'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check, color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Good: "Updated: 20:33:37 (3s ago)"',
                              style: TextStyle(
                                color: Colors.green.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.close, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Bad: "Updated: 20:33:37 (129s ago)"',
                              style: TextStyle(
                                color: Colors.red.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Back button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Get.back(),
                child: const Text('I\'ve Done This, Go Back'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildPoint(String text, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 36, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceInstructions(String device, List<String> steps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          device,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...steps.map((step) => Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 4),
          child: Text(
            '• $step',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildTestStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.green.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBatterySettings() async {
    try {
      // Try to open battery optimization settings
      await Permission.ignoreBatteryOptimizations.request();

      Get.snackbar(
        'Opening Settings',
        'Please select "Don\'t Optimize" or "Unrestricted"',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error opening battery settings: $e');
      _openAppSettings();
    }
  }

  void _openAppSettings() async {
    await openAppSettings();

    Get.snackbar(
      'App Settings Opened',
      'Go to Battery → Select "Unrestricted"',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }
}