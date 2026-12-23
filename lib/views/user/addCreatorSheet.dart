import 'package:flutter/material.dart';

import '../../controllers/homeController.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/platformIcon.dart';

/// Opens the "Add a creator" form. Returns the platform the creator was
/// added to (so the caller can jump to it in Explore), or null if cancelled.
Future<PlatformType?> showAddCreatorSheet(
  BuildContext context,
  HomeController controller, {
  PlatformType? initial,
}) {
  return showModalBottomSheet<PlatformType>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddCreatorSheet(controller: controller, initial: initial),
  );
}

class AddCreatorSheet extends StatefulWidget {
  const AddCreatorSheet({super.key, required this.controller, this.initial});

  final HomeController controller;
  final PlatformType? initial;

  @override
  State<AddCreatorSheet> createState() => _AddCreatorSheetState();
}

class _AddCreatorSheetState extends State<AddCreatorSheet> {
  final _link = TextEditingController();
  final _title = TextEditingController();
  bool _anyLink = false;
  PlatformType? _platform;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _platform = widget.initial;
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
      anyLink: _anyLink,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    Navigator.pop(context, _platform);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add a creator',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            const Text('Which platform is this creator on?',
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('This is a post, video or other link'),
              value: _anyLink,
              onChanged: _saving
                  ? null
                  : (v) => setState(() {
                        _anyLink = v;
                        _error = null;
                      }),
            ),
            TextField(
              controller: _title,
              enabled: !_saving,
              decoration: InputDecoration(
                  hintText: _anyLink ? 'Title' : 'Display name (optional)'),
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
              hintText: _anyLink
                ? 'Paste the link'
                : const {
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
                      : const Text('Add creator'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}