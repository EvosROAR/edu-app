import 'package:flutter/material.dart';
import '../../models/exercise_model.dart';
import '../../services/locale_service.dart';

/// Renders a single-select multiple choice (or true/false, since it's just
/// options with length 2) question. Calls [onSubmit] with the raw selected
/// option text — grading happens in Exercise.grade(), not here, so this
/// widget stays purely presentational and reusable.
class MultipleChoiceWidget extends StatefulWidget {
  final Exercise exercise;
  final void Function(String selectedOption) onSubmit;
  final bool submitted;
  final bool? wasCorrect;

  final bool submitEnabled;

  const MultipleChoiceWidget({
    super.key,
    required this.exercise,
    required this.onSubmit,
    required this.submitted,
    this.wasCorrect,
    this.submitEnabled = true,
  });

  @override
  State<MultipleChoiceWidget> createState() => _MultipleChoiceWidgetState();
}

class _MultipleChoiceWidgetState extends State<MultipleChoiceWidget> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = context.contentLang;
    final question = widget.exercise.question.forLanguage(lang);
    final options = widget.exercise.options.forLanguage(lang);
    final correctAnswer = widget.exercise.correctAnswer.forLanguage(lang);
    final explanation = widget.exercise.explanation.forLanguage(lang);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        ...options.map((option) {
          final isSelected = _selected == option;
          final isCorrectOption = widget.submitted &&
              option.toLowerCase() == correctAnswer.toLowerCase();
          final isWrongSelected =
              widget.submitted && isSelected && !isCorrectOption;

          Color? tileColor;
          if (widget.submitted) {
            if (isCorrectOption) {
              tileColor = theme.colorScheme.primaryContainer;
            } else if (isWrongSelected) {
              tileColor = theme.colorScheme.errorContainer;
            }
          } else if (isSelected) {
            tileColor = theme.colorScheme.secondaryContainer;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: tileColor ?? theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: widget.submitted
                    ? null
                    : () => setState(() => _selected = option),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(option)),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (widget.submitted) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                widget.wasCorrect == true ? Icons.check_circle : Icons.cancel,
                size: 18,
                color: widget.wasCorrect == true
                    ? Colors.green
                    : theme.colorScheme.error,
              ),
              const SizedBox(width: 6),
              Text(
                widget.wasCorrect == true ? l10n.correct : l10n.notQuite,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: widget.wasCorrect == true
                      ? Colors.green
                      : theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        if (!widget.submitted) ...[
          if (!widget.submitEnabled)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.offlineSubmitDisabled,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ElevatedButton(
            onPressed: !widget.submitEnabled || _selected == null
                ? null
                : () => widget.onSubmit(_selected!),
            child: Text(l10n.checkAnswer),
          ),
        ],
        if (widget.submitted && explanation.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(l10n.explanation,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: theme.colorScheme.primary)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(explanation, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
