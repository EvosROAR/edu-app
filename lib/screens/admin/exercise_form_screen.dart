import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/course_model.dart';
import '../../models/exercise_model.dart';
import '../../models/lesson_model.dart';
import '../../models/localized_string.dart';
import '../../services/admin_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/admin/localized_field_editor.dart';

class ExerciseFormScreen extends StatefulWidget {
  final Course course;
  final Lesson lesson;
  final Exercise? existing;

  const ExerciseFormScreen({
    super.key,
    required this.course,
    required this.lesson,
    this.existing,
  });

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  late final TextEditingController _idController;
  late final TextEditingController _questionIdController;
  late final TextEditingController _questionEnController;
  late final TextEditingController _correctAnswerIdController;
  late final TextEditingController _correctAnswerEnController;
  late final TextEditingController _explanationIdController;
  late final TextEditingController _explanationEnController;
  late final TextEditingController _pointsController;
  late final TextEditingController _orderController;
  late ExerciseType _type;
  late List<TextEditingController> _optionIdControllers;
  late List<TextEditingController> _optionEnControllers;
  bool _saving = false;

  static final _idPattern = RegExp(r'^[a-z0-9_-]+$');

  bool get _isEditing => widget.existing != null;

  List<String> get _nonEmptyIdOptions => _optionIdControllers
      .map((c) => c.text.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  List<String> get _nonEmptyEnOptions => _optionEnControllers
      .map((c) => c.text.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _idController = TextEditingController(text: e?.id ?? '');
    _questionIdController = TextEditingController(text: e?.question.id ?? '');
    _questionEnController = TextEditingController(text: e?.question.en ?? '');
    _correctAnswerIdController = TextEditingController(text: e?.correctAnswer.id ?? '');
    _correctAnswerEnController = TextEditingController(text: e?.correctAnswer.en ?? '');
    _explanationIdController = TextEditingController(text: e?.explanation.id ?? '');
    _explanationEnController = TextEditingController(text: e?.explanation.en ?? '');
    _pointsController = TextEditingController(text: (e?.points ?? 10).toString());
    _orderController = TextEditingController(text: (e?.order ?? 1).toString());
    _type = e?.type ?? ExerciseType.multipleChoice;

    final idOptions = e?.options.id.isNotEmpty == true ? e!.options.id : ['', ''];
    final enOptions = e?.options.en.isNotEmpty == true
        ? e!.options.en
        : List<String>.filled(idOptions.length, '');

    _optionIdControllers = idOptions.map((o) => TextEditingController(text: o)).toList();
    _optionEnControllers = enOptions.map((o) => TextEditingController(text: o)).toList();
    _syncOptionControllerCounts();
  }

  @override
  void dispose() {
    _idController.dispose();
    _questionIdController.dispose();
    _questionEnController.dispose();
    _correctAnswerIdController.dispose();
    _correctAnswerEnController.dispose();
    _explanationIdController.dispose();
    _explanationEnController.dispose();
    _pointsController.dispose();
    _orderController.dispose();
    _disposeOptionControllers();
    super.dispose();
  }

  void _disposeOptionControllers() {
    for (final c in _optionIdControllers) {
      c.dispose();
    }
    for (final c in _optionEnControllers) {
      c.dispose();
    }
  }

  void _syncOptionControllerCounts() {
    while (_optionEnControllers.length < _optionIdControllers.length) {
      _optionEnControllers.add(TextEditingController());
    }
    while (_optionEnControllers.length > _optionIdControllers.length) {
      _optionEnControllers.removeLast().dispose();
    }
  }

  void _setType(ExerciseType type) {
    if (_type == type) return;
    setState(() {
      _type = type;
      _disposeOptionControllers();
      switch (type) {
        case ExerciseType.trueFalse:
          _optionIdControllers = [
            TextEditingController(text: 'Benar'),
            TextEditingController(text: 'Salah'),
          ];
          _optionEnControllers = [
            TextEditingController(text: 'True'),
            TextEditingController(text: 'False'),
          ];
        case ExerciseType.multipleChoice:
          _optionIdControllers = [
            TextEditingController(),
            TextEditingController(),
          ];
          _optionEnControllers = [
            TextEditingController(),
            TextEditingController(),
          ];
        case ExerciseType.fillBlank:
          _optionIdControllers = [];
          _optionEnControllers = [];
      }
      if (!_nonEmptyIdOptions.any(
        (o) => o.toLowerCase() == _correctAnswerIdController.text.trim().toLowerCase(),
      )) {
        _correctAnswerIdController.clear();
        _correctAnswerEnController.clear();
      }
    });
  }

  String? _validate(AppLocalizations l10n) {
    final id = _idController.text.trim();
    if (id.isEmpty ||
        _questionIdController.text.trim().isEmpty ||
        _correctAnswerIdController.text.trim().isEmpty) {
      return l10n.adminValidationExerciseRequired;
    }
    if (!_isEditing && !_idPattern.hasMatch(id)) {
      return l10n.adminValidationIdFormat;
    }

    if (_type != ExerciseType.fillBlank) {
      final options = _nonEmptyIdOptions;
      if (options.length < 2) {
        return l10n.adminValidationMinOptions;
      }
      final correct = _correctAnswerIdController.text.trim();
      if (!options.any((o) => o.toLowerCase() == correct.toLowerCase())) {
        return l10n.adminValidationCorrectMustMatch;
      }
    }

    return null;
  }

  String? _matchedCorrectAnswerId() {
    final correct = _correctAnswerIdController.text.trim();
    if (correct.isEmpty) return null;
    for (final o in _nonEmptyIdOptions) {
      if (o.toLowerCase() == correct.toLowerCase()) return o;
    }
    return null;
  }

  LocalizedString _buildCorrectAnswerLocalized() {
    if (_type == ExerciseType.fillBlank) {
      return LocalizedString(
        id: _correctAnswerIdController.text.trim(),
        en: _correctAnswerEnController.text.trim(),
      );
    }

    final idOptions = _nonEmptyIdOptions;
    final enOptions = _nonEmptyEnOptions;
    final correctId = _matchedCorrectAnswerId() ?? _correctAnswerIdController.text.trim();
    final idx = idOptions.indexWhere((o) => o.toLowerCase() == correctId.toLowerCase());
    final correctEn = idx >= 0 && idx < enOptions.length
        ? enOptions[idx]
        : _correctAnswerEnController.text.trim();

    return LocalizedString(id: correctId, en: correctEn);
  }

  Future<void> _save() async {
    final l10n = context.read<LocaleService>().l10n;
    final error = _validate(l10n);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _saving = true);
    try {
      final admin = context.read<AdminService>();
      final options = _type == ExerciseType.fillBlank
          ? const LocalizedStringList()
          : LocalizedStringList(id: _nonEmptyIdOptions, en: _nonEmptyEnOptions);

      await admin.saveExercise(
        courseId: widget.course.id,
        lessonId: widget.lesson.id,
        exerciseId: _idController.text.trim(),
        type: _type.name,
        question: LocalizedString(
          id: _questionIdController.text.trim(),
          en: _questionEnController.text.trim(),
        ),
        options: options,
        correctAnswer: _buildCorrectAnswerLocalized(),
        explanation: LocalizedString(
          id: _explanationIdController.text.trim(),
          en: _explanationEnController.text.trim(),
        ),
        points: int.tryParse(_pointsController.text) ?? 10,
        order: int.tryParse(_orderController.text) ?? 1,
      );
      await admin.recountExercises(widget.course.id, widget.lesson.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminSaveFailed(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildCorrectAnswerField(AppLocalizations l10n) {
    if (_type == ExerciseType.fillBlank) {
      return LocalizedFieldEditor(
        label: l10n.adminCorrectAnswerLabel,
        idController: _correctAnswerIdController,
        enController: _correctAnswerEnController,
        idHelper: l10n.adminCorrectAnswerFillHelper,
        enHelper: l10n.adminCorrectAnswerFillEnHelper,
      );
    }

    final options = _nonEmptyIdOptions;
    if (options.length < 2) {
      return TextField(
        controller: _correctAnswerIdController,
        enabled: false,
        decoration: InputDecoration(
          labelText: l10n.adminCorrectAnswerIdLabel,
          helperText: l10n.adminCorrectAnswerIdHelper,
        ),
      );
    }

    return DropdownButtonFormField<String>(
      key: ValueKey(_nonEmptyIdOptions.join('|')),
      initialValue: _matchedCorrectAnswerId(),
      decoration: InputDecoration(
        labelText: l10n.adminCorrectAnswerIdLabel,
        helperText: l10n.adminCorrectAnswerDropdownHelper,
      ),
      items: options
          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
          .toList(),
      onChanged: (v) => setState(() {
        _correctAnswerIdController.text = v ?? '';
        final idx = options.indexOf(v ?? '');
        if (idx >= 0 && idx < _nonEmptyEnOptions.length) {
          _correctAnswerEnController.text = _nonEmptyEnOptions[idx];
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.adminEditExercise : l10n.adminNewExerciseTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _idController,
            enabled: !_isEditing,
            decoration: InputDecoration(
              labelText: l10n.adminExerciseIdLabel,
              helperText: _isEditing ? l10n.adminIdImmutable : l10n.adminExerciseIdHelper,
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.adminQuestionType, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<ExerciseType>(
            segments: [
              ButtonSegment(
                value: ExerciseType.multipleChoice,
                label: Text(l10n.adminMcq),
              ),
              ButtonSegment(value: ExerciseType.trueFalse, label: Text(l10n.adminTrueFalse)),
              ButtonSegment(value: ExerciseType.fillBlank, label: Text(l10n.adminFillBlank)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => _setType(s.first),
          ),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminQuestionLabel,
            idController: _questionIdController,
            enController: _questionEnController,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          if (_type != ExerciseType.fillBlank) ...[
            Text(l10n.adminAnswerOptions, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            ..._optionIdControllers.asMap().entries.map((entry) {
              final i = entry.key;
              final idController = entry.value;
              final enController = _optionEnControllers[i];
              final canRemove =
                  _type == ExerciseType.multipleChoice && _optionIdControllers.length > 2;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.adminOptionN(i + 1),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                        if (canRemove)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => setState(() {
                              _optionIdControllers[i].dispose();
                              _optionEnControllers[i].dispose();
                              _optionIdControllers.removeAt(i);
                              _optionEnControllers.removeAt(i);
                            }),
                          ),
                      ],
                    ),
                    TextField(
                      controller: idController,
                      enabled: _type != ExerciseType.trueFalse,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.adminFieldIndonesian,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: enController,
                      enabled: _type != ExerciseType.trueFalse,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.adminFieldEnglish,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (_type == ExerciseType.multipleChoice)
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.adminAddOption),
                onPressed: () => setState(() {
                  _optionIdControllers.add(TextEditingController());
                  _optionEnControllers.add(TextEditingController());
                }),
              ),
            const SizedBox(height: 8),
          ],
          _buildCorrectAnswerField(l10n),
          const SizedBox(height: 16),
          LocalizedFieldEditor(
            label: l10n.adminExplanationLabel,
            idController: _explanationIdController,
            enController: _explanationEnController,
            maxLines: 3,
            idHelper: l10n.adminExplanationHelper,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pointsController,
                  decoration: InputDecoration(labelText: l10n.adminPointsLabel),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _orderController,
                  decoration: InputDecoration(labelText: l10n.adminOrderLabel),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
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
