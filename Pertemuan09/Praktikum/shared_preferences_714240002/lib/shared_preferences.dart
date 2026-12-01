import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyShared extends StatefulWidget {
  const MyShared({super.key});

  @override
  State<MyShared> createState() {
    return _MySharedState();
  }
}

class _MySharedState extends State<MyShared> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _saveValue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_value', _inputController.text);
  }

  void _getValue() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _outputController.text = prefs.getString('saved_value').toString();
    });
  }

  void _deleteValue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_value');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shared Preferences")),
      body: Container(
        margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _inputController,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            ElevatedButton(
              onPressed: _saveValue,
              child: const Text("Save"),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _outputController,
              readOnly: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _getValue,
              child: const Text("Get Value"),
            ),
            ElevatedButton(
              onPressed: _deleteValue,
              child: const Text("Delete Value"),
            ),
          ],
        ),
      ),
    );
  }
}
