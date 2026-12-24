import 'package:flutter/material.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';

bool _isOpen = false;

/// Opens the "Add a creator" screen. Returns the platform the creator was
/// added to (so the caller can jump to it in Explore), or null if cancelled.
Future<PlatformType?> showAddCreatorSheet(
  BuildContext context,
  HomeController controller, {
  PlatformType? initial,
  String? business,
}) async {
  // Tapping "Add" again must not stack a second copy of the screen.
  if (_isOpen) return null;
  _isOpen = true;
  try {
    return await Navigator.push<PlatformType>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddCreatorSheet(
                controller: controller,
                initial: initial,
                business: business),
      ),
    );
  } finally {
    _isOpen = false;
  }
}

class AddCreatorSheet extends StatefulWidget {
  const AddCreatorSheet(
      {super.key, required this.controller, this.initial, this.business});

  final String? business;

  final HomeController controller;
  final PlatformType? initial;

  @override
  State<AddCreatorSheet> createState() => _AddCreatorSheetState();
}

class _AddCreatorSheetState extends State<AddCreatorSheet> {
  final _link = TextEditingController();
  final _title = TextEditingController();
  PlatformType? _platform;
  String? _business;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _platform = widget.initial;
    _business = widget.business;
  }

  @override
  void dispose() {
    _link.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_platform == null) {
      setState(() => _error = 'Choose a platform first.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.controller
.addChannel(
      platform: _platform!,
      link: _link.text,
      title: _title.text,
      business: _business,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    if (_business != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Account added to $_business')));
      // No result, so the caller does not jump to Explore.
      Navigator.pop(context);
      return;
    }
    Navigator.pop(context, _platform);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_business == null
              ? 'Add a creator'
              : 'Add to $_business')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Which platform is this account on?',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in PlatformData.all)
                  ChoiceChip(
                    selected: _platform == p.type,
                    avatar: PlatformIcon(p, size: 16),
                    label: Text(p.name),
                    onSelected: _saving
                        ? null
                        : (_) => setState(() {
                              _platform = p.type;
                              _error = null;
                            }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              enabled: !_saving,
              decoration: const InputDecoration(
                  hintText: 'Display name (optional)'),
            ),
            const SizedBox(height: 12),

            const Text('Link to their account',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _link,
              enabled: !_saving,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
              hintText: const {
                  PlatformType.instagram,
                  PlatformType.facebook,
                  PlatformType.linkedin,
                }.contains(_platform)
                ? 'Paste the profile link or username'
                : 'Paste the profile link',
                prefixIcon: const Icon(Icons.link),
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.onPrimary))
                      : Text(_business == null ? 'Add creator' : 'Add account'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}