import 'package:flutter/material.dart';
import '../../services/locale_service.dart';

/// Side-by-side ID / EN text fields for authoring bilingual Firestore content.
class LocalizedFieldEditor extends StatelessWidget {
  final String label;
  final TextEditingController idController;
  final TextEditingController enController;
  final int maxLines;
  final String? idHelper;
  final String? enHelper;

  const LocalizedFieldEditor({
    super.key,
    required this.label,
    required this.idController,
    required this.enController,
    this.maxLines = 1,
    this.idHelper,
    this.enHelper,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        TextField(
          controller: idController,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: l10n.adminFieldIndonesian,
            helperText: idHelper,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: enController,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: l10n.adminFieldEnglish,
            helperText: enHelper ?? l10n.adminFieldEnOptional,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
