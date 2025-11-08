import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class PrefsDemoPage extends StatefulWidget {
  const PrefsDemoPage({super.key});

  @override
  State<PrefsDemoPage> createState() => _PrefsDemoPageState();
}

class _PrefsDemoPageState extends State<PrefsDemoPage> {
  final TextEditingController _controller = TextEditingController();
  String _storedText = '';
  bool _darkMode = false;
  String _language = 'id';
  bool _notificationsEnabled = false;
  String _exportedJson = '';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _storedText = prefs.getString('greeting') ?? '';
      _darkMode = prefs.getBool('darkMode') ?? false;
      _language = prefs.getString('language') ?? 'id';
      _notificationsEnabled = prefs.getBool('notifications') ?? false;
    });
  }

  Future<void> _saveText() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('greeting', _controller.text);
    _controller.clear();
    _loadPrefs();
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() => _darkMode = value);
  }

  Future<void> _exportPrefsToJson() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'greeting': prefs.getString('greeting'),
      'darkMode': prefs.getBool('darkMode'),
      'language': prefs.getString('language'),
      'notifications': prefs.getBool('notifications'),
    };

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/prefs.json');
    await file.writeAsString(jsonEncode(data));

    setState(() {
      _exportedJson = jsonEncode(data);
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preferensi diekspor ke ${file.path}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      brightness: _darkMode ? Brightness.dark : Brightness.light,
      useMaterial3: true,
    );

    return MaterialApp(
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Pengaturan Preferensi')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                title: const Text('Mode Gelap'),
                value: _darkMode,
                onChanged: _toggleDarkMode,
              ),
              const SizedBox(height: 12),
              const Text('Pilih Bahasa:', style: TextStyle(fontSize: 16)),
              DropdownButton<String>(
                value: _language,
                items: const [
                  DropdownMenuItem(
                    value: 'id',
                    child: Text('Bahasa Indonesia'),
                  ),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (val) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('language', val!);
                  setState(() => _language = val);
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Aktifkan Notifikasi'),
                value: _notificationsEnabled,
                onChanged: (val) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('notifications', val);
                  setState(() => _notificationsEnabled = val);
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Tulis salam',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _saveText,
                child: const Text('Simpan Salam'),
              ),
              const SizedBox(height: 12),
              Text(
                'Tersimpan: ${_storedText.isEmpty ? "(kosong)" : _storedText}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _exportPrefsToJson,
                icon: const Icon(Icons.file_upload),
                label: const Text('Ekspor ke JSON'),
              ),
              const SizedBox(height: 12),
              if (_exportedJson.isNotEmpty) ...[
                const Text(
                  'Isi JSON:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _exportedJson,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
