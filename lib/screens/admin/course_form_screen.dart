import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/localized_string.dart';
import '../../models/track_model.dart';
import '../../services/admin_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/admin/localized_field_editor.dart';
import '../../widgets/tech_badge.dart';

class CourseFormScreen extends StatefulWidget {
  final Track track;
  final Course? existing; // null = creating new

  const CourseFormScreen({super.key, required this.track, this.existing});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  late final TextEditingController _idController;
  late final TextEditingController _titleIdController;
  late final TextEditingController _titleEnController;
  late final TextEditingController _descIdController;
  late final TextEditingController _descEnController;
  late final TextEditingController _orderController;
  late final TextEditingController _thumbnailController;
  late String _language;
  late bool _published;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _idController = TextEditingController(text: e?.id ?? '');
    _titleIdController = TextEditingController(text: e?.title.id ?? '');
    _titleEnController = TextEditingController(text: e?.title.en ?? '');
    _descIdController = TextEditingController(text: e?.description.id ?? '');
    _descEnController = TextEditingController(text: e?.description.en ?? '');
    _orderController = TextEditingController(text: (e?.order ?? 1).toString());
    _thumbnailController = TextEditingController(text: e?.thumbnailUrl ?? '');
    _language = e?.language.isNotEmpty == true ? e!.language : techBadgeMap.keys.first;
    _published = e?.published ?? false;
  }

  @override
  void dispose() {
    _idController.dispose();
    _titleIdController.dispose();
    _titleEnController.dispose();
    _descIdController.dispose();
    _descEnController.dispose();
    _orderController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.read<LocaleService>().l10n;
    if (_idController.text.trim().isEmpty || _titleIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRequiredIdTitle)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AdminService>().saveCourse(
            id: _idController.text.trim(),
            title: LocalizedString(
              id: _titleIdController.text.trim(),
              en: _titleEnController.text.trim(),
            ),
            description: LocalizedString(
              id: _descIdController.text.trim(),
              en: _descEnController.text.trim(),
            ),
            thumbnailUrl: _thumbnailController.text.trim(),
            tags: [widget.track.id],
            trackId: widget.track.id,
            language: _language,
            order: int.tryParse(_orderController.text) ?? 1,
            published: _published,
            lessonCount: widget.existing?.lessonCount ?? 0,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.adminEditCourse : l10n.adminNewCourseTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.adminTrackLabel(widget.track.title.forLanguage(lang)),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _idController,
            enabled: !_isEditing,
            decoration: InputDecoration(
              labelText: l10n.adminCourseIdLabel,
              helperText: _isEditing ? l10n.adminIdImmutable : null,
            ),
          ),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminCourseTitleLabel,
            idController: _titleIdController,
            enController: _titleEnController,
          ),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminCourseDescLabel,
            idController: _descIdController,
            enController: _descEnController,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _thumbnailController,
            decoration: InputDecoration(labelText: l10n.adminThumbnailLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _orderController,
            decoration: InputDecoration(
              labelText: l10n.adminCourseOrderLabel,
              helperText: l10n.adminCourseOrderHelper,
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Text(l10n.adminLanguageFramework, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: techBadgeMap.keys.map((key) {
              final selected = _language == key;
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TechBadge(language: key, size: 22),
                    const SizedBox(width: 6),
                    Text(techBadgeMap[key]!.label),
                  ],
                ),
                selected: selected,
                onSelected: (_) => setState(() => _language = key),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.adminPublishedToggle),
            subtitle: Text(l10n.adminPublishedHint),
            value: _published,
            onChanged: (v) => setState(() => _published = v),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.adminSave),
          ),
        ],
      ),
    );
  }
}
