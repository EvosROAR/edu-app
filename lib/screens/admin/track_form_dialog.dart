import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/localized_string.dart';
import '../../services/admin_service.dart';
import '../../services/locale_service.dart';

/// Icon choices for a track — kept separate from the tech badge map since
/// tracks are broader categories (Web, Mobile) not single languages.
const Map<String, IconData> trackIconChoices = {
  'web': Icons.language,
  'mobile': Icons.phone_iphone,
  'code': Icons.code,
  'design': Icons.palette,
};

Future<void> showTrackFormDialog(BuildContext context, AdminService admin) {
  final l10n = context.read<LocaleService>().l10n;
  final idController = TextEditingController();
  final titleIdController = TextEditingController();
  final titleEnController = TextEditingController();
  final descIdController = TextEditingController();
  final descEnController = TextEditingController();
  final orderController = TextEditingController(text: '1');
  String selectedIcon = 'code';

  return showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.adminNewTrack),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: idController,
                decoration: InputDecoration(labelText: l10n.adminTrackIdLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleIdController,
                decoration: InputDecoration(labelText: l10n.adminTrackTitleIdLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleEnController,
                decoration: InputDecoration(labelText: l10n.adminTrackTitleEnLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descIdController,
                decoration: InputDecoration(labelText: l10n.adminTrackDescIdLabel),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descEnController,
                decoration: InputDecoration(labelText: l10n.adminTrackDescEnLabel),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: orderController,
                decoration: InputDecoration(labelText: l10n.adminDisplayOrderLabel),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Text(l10n.adminIconLabel),
              Wrap(
                spacing: 8,
                children: trackIconChoices.entries.map((entry) {
                  final selected = selectedIcon == entry.key;
                  return ChoiceChip(
                    label: Icon(entry.value, size: 20),
                    selected: selected,
                    onSelected: (_) => setState(() => selectedIcon = entry.key),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.adminCancel),
          ),
          FilledButton(
            onPressed: () {
              if (idController.text.trim().isEmpty || titleIdController.text.trim().isEmpty) {
                return;
              }
              admin.createTrack(
                id: idController.text.trim(),
                title: LocalizedString(
                  id: titleIdController.text.trim(),
                  en: titleEnController.text.trim(),
                ),
                description: LocalizedString(
                  id: descIdController.text.trim(),
                  en: descEnController.text.trim(),
                ),
                iconName: selectedIcon,
                order: int.tryParse(orderController.text) ?? 1,
              );
              Navigator.of(context).pop();
            },
            child: Text(l10n.adminSave),
          ),
        ],
      ),
    ),
  );
}
