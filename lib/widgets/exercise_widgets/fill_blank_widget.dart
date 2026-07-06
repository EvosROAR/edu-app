import 'package:flutter/material.dart';
import '../../models/exercise_model.dart';
import '../../services/locale_service.dart';

/// Free-text answer, graded by normalized string equality in
/// Exercise.grade(). Good for short factual answers (a term, a number, a
/// single word) — not for open-ended writing, which needs human review.
class FillBlankWidget extends StatefulWidget {
  final Exercise exercise;
  final void Function(String submittedText) onSubmit;
  final bool submitted;
  final bool? wasCorrect;

  final bool submitEnabled;

  const FillBlankWidget({
    super.key,
    required this.exercise,
    required this.onSubmit,
    required this.submitted,
    this.wasCorrect,
    this.submitEnabled = true,
  });

  @override
  State<FillBlankWidget> createState() => _FillBlankWidgetState();
}

class _FillBlankWidgetState extends State<FillBlankWidget> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = context.contentLang;
    final question = widget.exercise.question.forLanguage(lang);
    final correctAnswer = widget.exercise.correctAnswer.forLanguage(lang);
    final explanation = widget.exercise.explanation.forLanguage(lang);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          enabled: !widget.submitted,
          decoration: InputDecoration(
            hintText: l10n.typeYourAnswer,
            suffixIcon: widget.submitted
                ? Icon(
                    widget.wasCorrect == true ? Icons.check_circle : Icons.cancel,
                    color: widget.wasCorrect == true
                        ? Colors.green
                        : theme.colorScheme.error,
                  )
                : null,
          ),
          onSubmitted: widget.submitted ? null : (_) => _submit(),
        ),
        if (widget.submitted) ...[
          const SizedBox(height: 8),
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
          if (widget.wasCorrect == false) ...[
            const SizedBox(height: 4),
            Text(
              l10n.correctAnswerHint(correctAnswer),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ],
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
            onPressed: !widget.submitEnabled || !_hasText ? null : _submit,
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

  void _submit() => widget.onSubmit(_controller.text);
}
