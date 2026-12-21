///// start settings.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import './ble.dart';
import './globals.dart';

import 'package:flutter/material.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _Settings();
}

class _Settings extends State<Settings> {
  final Ble ble = Get.put(Ble());
  // Initialize controllers with existing/default settings
  late final TextEditingController _train1Controller;
  late final TextEditingController _train2Controller;
  late final TextEditingController _train3Controller;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _train1Controller = TextEditingController(text: '20');
    _train2Controller = TextEditingController(text: '14');
    _train3Controller = TextEditingController(text: '15');
  }

  @override
  void dispose() {
    // Always dispose controllers to prevent memory leaks
    _train1Controller.dispose();
    _train2Controller.dispose();
    _train3Controller.dispose();
    super.dispose();
  }

  void _saveSettings() {
    // Unfocus keyboard
    FocusScope.of(context).unfocus();

    // Retrieve values
    String train1 = _train1Controller.text.trim();
    String train2 = _train2Controller.text.trim();
    String train3 = _train3Controller.text.trim();

    ble.saveAddresses(train1, train2, train3);

rootScaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('Addresses saved!'),
      ),
    );
  }

@override Widget build(BuildContext context) {

return ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section 1: Standard Full-Width Text Fields
          Text('Train addresses:', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _train1Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train1 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _train2Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train2 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),

          const SizedBox(height: 30),
          TextField(
            controller: _train3Controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Train3 address:',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.train),
            ),
          ),

const SizedBox(height:30),
          OutlinedButton(
            onPressed: _saveSettings,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),

        ],
    );
  }
}

///// end settings.dart

