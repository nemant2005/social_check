import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/authController.dart';
import '../../core/constants/appColors.dart';

/// Shows the admin profile while an admin is signed in, otherwise the user's.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthController>().isAdmin;
    // The key reloads the form when the admin logs in or out.
    return _ProfileForm(key: ValueKey(isAdmin), isAdmin: isAdmin);
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({super.key, required this.isAdmin});

  final bool isAdmin;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _fields = {
    'Name': TextEditingController(),
    'Email': TextEditingController(),
    'Phone': TextEditingController(),
    'Birthdate': TextEditingController(),
    'Gender': TextEditingController(),
    'Address': TextEditingController(),
    'City': TextEditingController(),
    'State': TextEditingController(),
    'Pincode': TextEditingController(),
  };
  static const _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  bool _loading = true;
  bool _editing = false;

  // The two profiles are saved separately on this device.
  String get _prefix => widget.isAdmin ? 'admin_profile_' : 'profile_';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _fields.forEach((k, c) => c.text = prefs.getString('$_prefix$k') ?? '');
    final email = _fields['Email']!;
    if (widget.isAdmin && email.text.isEmpty) {
      email.text = context.read<AuthController>().email ?? '';
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    // Phone is optional, but if filled it must have exactly 10 digits.
    final phone = _fields['Phone']!.text.trim();
    if (phone.isNotEmpty && !RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Phone number must be 10 digits.')));
      return;
    }
    final pincode = _fields['Pincode']!.text.trim();
    if (pincode.isNotEmpty && pincode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pincode must be 6 digits.')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    for (final e in _fields.entries) {
      await prefs.setString('$_prefix${e.key}', e.value.text.trim());
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _editing = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Future<void> _pickBirthdate() async {
    final field = _fields['Birthdate']!;
    // Saved as dd/mm/yyyy.
    final parts = field.text.split('/').map(int.tryParse).toList();
    final current = parts.length == 3 && !parts.contains(null)
        ? DateTime(parts[2]!, parts[1]!, parts[0]!)
        : DateTime(2000);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    String two(int n) => n.toString().padLeft(2, '0');
    field.text = '${two(picked.day)}/${two(picked.month)}/${picked.year}';
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(_icons[label], color: AppColors.primary),
        fillColor: _editing ? AppColors.surface : AppColors.surfaceVariant,
      );

  Widget _field(String label, TextEditingController controller) {
    if (label == 'Gender') {
      return DropdownButtonFormField<String>(
        initialValue:
            _genders.contains(controller.text) ? controller.text : null,
        decoration: _decoration(label),
        items: [
          for (final g in _genders) DropdownMenuItem(value: g, child: Text(g)),
        ],
        onChanged: _editing ? (v) => controller.text = v ?? '' : null,
      );
    }
    final isDate = label == 'Birthdate';
    final maxDigits = switch (label) { 'Phone' => 10, 'Pincode' => 6, _ => null };
    return TextField(
      controller: controller,
      readOnly: !_editing || isDate,
      onTap: isDate && _editing ? _pickBirthdate : null,
      keyboardType: _keyboards[label],
      minLines: 1,
      maxLines: label == 'Address' ? 3 : 1,
      inputFormatters: maxDigits == null
          ? null
          : [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(maxDigits),
            ],
      decoration: _decoration(label),
    );
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  static const _icons = {
    'Name': Icons.person_outline,
    'Email': Icons.mail_outline,
    'Phone': Icons.phone_outlined,
    'Birthdate': Icons.cake_outlined,
    'Gender': Icons.wc_outlined,
    'Address': Icons.home_outlined,
    'City': Icons.location_city_outlined,
    'State': Icons.map_outlined,
    'Pincode': Icons.pin_drop_outlined,
  };

  static const _keyboards = {
    'Email': TextInputType.emailAddress,
    'Phone': TextInputType.phone,
    'Address': TextInputType.streetAddress,
    'Pincode': TextInputType.number,
  };

  Widget _header() {
    final name = _fields['Name']!.text.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(children: [
        CircleAvatar(
          radius: 46,
          backgroundColor: AppColors.surface,
          child: name.isEmpty
              ? const Icon(Icons.person, size: 48, color: AppColors.primary)
              : Text(name.characters.first.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
        ),
        const SizedBox(height: 12),
        Text(name.isEmpty ? 'Add your name' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.onPrimary)),
        const SizedBox(height: 8),
        Chip(
          backgroundColor: AppColors.accent,
          side: BorderSide.none,
          shape: const StadiumBorder(),
          label: Text(widget.isAdmin ? 'Admin' : 'Member'),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.onPrimary,
          title: Text(widget.isAdmin ? 'Admin Profile' : 'My Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                _header(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [
                            for (final e in _fields.entries)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: _field(e.key, e.value),
                              ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _editing
                                ? null
                                : () => setState(() => _editing = true),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _editing ? _save : null,
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Save'),
                          ),
                        ),
                      ]),
                      if (widget.isAdmin) ...[
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () =>
                              context.read<AuthController>().signOut(),
                          icon: const Icon(Icons.logout),
                          label: const Text('Admin log out'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}