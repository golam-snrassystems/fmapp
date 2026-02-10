import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/clear_hive_storage.dart';

/// Debug screen to check and manipulate Hive storage
class HiveDebugScreen extends StatefulWidget {
  const HiveDebugScreen({super.key});

  @override
  State<HiveDebugScreen> createState() => _HiveDebugScreenState();
}

class _HiveDebugScreenState extends State<HiveDebugScreen> {
  Map<String, dynamic> _hiveData = {};

  @override
  void initState() {
    super.initState();
    _loadHiveData();
  }

  Future<void> _loadHiveData() async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    final authBox = Hive.box(AppConstants.authBox);
    final userBox = Hive.box(AppConstants.userBox);

    setState(() {
      _hiveData = {
        'firstOpen': appSettingsBox.get(AppConstants.firstOpen),
        'authToken': authBox.get(AppConstants.authToken),
        'userData': userBox.get(AppConstants.userData),
        'appSettingsBox_all': appSettingsBox.toMap(),
        'authBox_all': authBox.toMap(),
        'userBox_all': userBox.toMap(),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hive Storage Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHiveData,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Hive Values',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text('firstOpen: ${_hiveData['firstOpen']}'),
                  Text('authToken: ${_hiveData['authToken'] != null ? "Present" : "null"}'),
                  Text('userData: ${_hiveData['userData'] != null ? "Present" : "null"}'),
                  const SizedBox(height: 16),
                  const Text(
                    'All AppSettings:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(_hiveData['appSettingsBox_all'].toString()),
                  const SizedBox(height: 16),
                  const Text(
                    'All Auth:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(_hiveData['authBox_all'].toString()),
                  const SizedBox(height: 16),
                  const Text(
                    'All User:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(_hiveData['userBox_all'].toString()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.cleaning_services),
            label: const Text('Clear All Hive Storage'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await clearHiveStorage();
              await _loadHiveData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Hive storage cleared! Restart the app to see onboarding.'),
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.toggle_off),
            label: const Text('Set firstOpen = false (Fresh Install)'),
            onPressed: () async {
              final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
              await appSettingsBox.put(AppConstants.firstOpen, false);
              await _loadHiveData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Set firstOpen = false. Restart to see onboarding.'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.toggle_on),
            label: const Text('Set firstOpen = true (Seen Onboarding)'),
            onPressed: () async {
              final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
              await appSettingsBox.put(AppConstants.firstOpen, true);
              await _loadHiveData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Set firstOpen = true. App will skip onboarding.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
