import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _fields = {
    'Name': TextEditingController(),
    'Email': TextEditingController(),
    'Phone': TextEditingController(),
    'City': TextEditingController(),
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _fields.forEach((k, c) => c.text = prefs.getString('profile_$k') ?? '');
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    for (final e in _fields.entries) {
      await prefs.setString('profile_${e.key}', e.value.text.trim());
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const CircleAvatar(
                    radius: 40, child: Icon(Icons.person, size: 44)),
                const SizedBox(height: 24),
                for (final e in _fields.entries) ...[
                  TextField(
                    controller: e.value,
                    decoration: InputDecoration(labelText: e.key),
                  ),
                  const SizedBox(height: 12),
                ],
                ElevatedButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
    );
  }
}