import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../models/localized_string.dart';
import '../../services/admin_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/admin/localized_field_editor.dart';

class LessonFormScreen extends StatefulWidget {
  final Course course;
  final Lesson? existing;

  const LessonFormScreen({super.key, required this.course, this.existing});

  @override
  State<LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<LessonFormScreen> {
  late final TextEditingController _idController;
  late final TextEditingController _titleIdController;
  late final TextEditingController _titleEnController;
  late final TextEditingController _contentIdController;
  late final TextEditingController _contentEnController;
  late final TextEditingController _orderController;
  late final TextEditingController _videoUrlController;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _idController = TextEditingController(text: e?.id ?? '');
    _titleIdController = TextEditingController(text: e?.title.id ?? '');
    _titleEnController = TextEditingController(text: e?.title.en ?? '');
    _contentIdController = TextEditingController(text: e?.contentMarkdown.id ?? '');
    _contentEnController = TextEditingController(text: e?.contentMarkdown.en ?? '');
    _orderController = TextEditingController(text: (e?.order ?? 1).toString());
    _videoUrlController = TextEditingController(text: e?.videoUrl ?? '');
  }

  @override
  void dispose() {
    _idController.dispose();
    _titleIdController.dispose();
    _titleEnController.dispose();
    _contentIdController.dispose();
    _contentEnController.dispose();
    _orderController.dispose();
    _videoUrlController.dispose();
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
      final admin = context.read<AdminService>();
      await admin.saveLesson(
        courseId: widget.course.id,
        lessonId: _idController.text.trim(),
        title: LocalizedString(
          id: _titleIdController.text.trim(),
          en: _titleEnController.text.trim(),
        ),
        contentMarkdown: LocalizedString(
          id: _contentIdController.text,
          en: _contentEnController.text,
        ),
        videoUrl: _videoUrlController.text.trim().isEmpty
            ? null
            : _videoUrlController.text.trim(),
        order: int.tryParse(_orderController.text) ?? 1,
        exerciseCount: widget.existing?.exerciseCount ?? 0,
      );
      await admin.recountLessons(widget.course.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? l10n.adminEditLesson : l10n.adminNewLessonTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _idController,
            enabled: !_isEditing,
            decoration: InputDecoration(
              labelText: l10n.adminLessonIdLabel,
              helperText: _isEditing ? l10n.adminIdImmutable : null,
            ),
          ),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminLessonTitleLabel,
            idController: _titleIdController,
            enController: _titleEnController,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _orderController,
            decoration: InputDecoration(labelText: l10n.adminLessonOrderLabel),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _videoUrlController,
            decoration: InputDecoration(labelText: l10n.adminVideoUrlLabel),
          ),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminLessonContentLabel,
            idController: _contentIdController,
            enController: _contentEnController,
            maxLines: 14,
            idHelper: l10n.adminLessonContentHelper,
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
