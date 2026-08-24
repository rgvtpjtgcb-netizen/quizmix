import 'package:flutter/material.dart';

import '../models/quiz_history.dart';
import '../services/app_text.dart';

class QuizHistoryDetailPage extends StatelessWidget {
  final QuizRoundLog round;

  const QuizHistoryDetailPage({super.key, required this.round});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.get(
            'Fasit',
            'Answer review',
            swedish: 'Facit',
            danish: 'Facit',
            german: 'Antwortübersicht',
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryCard(round: round),
          const SizedBox(height: 16),
          ...round.answers.indexed.map(
            (entry) => _AnswerCard(number: entry.$1 + 1, answer: entry.$2),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final QuizRoundLog round;

  const _SummaryCard({required this.round});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.fact_check_outlined,
              size: 52,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              '${round.score} / ${round.totalQuestions}',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
            ),
            Text(
              '${round.percentage} %',
              style: TextStyle(fontSize: 20, color: colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              '${_formatDate(round.playedAt)}  •  ${_categoryText(round.categories)}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.offline_pin_outlined, size: 18),
                const SizedBox(width: 6),
                Text(
                  AppText.get(
                    'Lagret offline',
                    'Saved offline',
                    swedish: 'Sparad offline',
                    danish: 'Gemt offline',
                    german: 'Offline gespeichert',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  final int number;
  final QuizAnswerLog answer;

  const _AnswerCard({required this.number, required this.answer});

  @override
  Widget build(BuildContext context) {
    final statusColor = !answer.wasAnswered
        ? Colors.orange
        : answer.isCorrect
        ? Colors.green
        : Colors.red;
    final statusIcon = !answer.wasAnswered
        ? Icons.schedule
        : answer.isCorrect
        ? Icons.check_circle
        : Icons.cancel;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.14),
          foregroundColor: statusColor,
          child: Icon(statusIcon),
        ),
        title: Text(
          '$number. ${answer.question}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(_answerStatus(answer)),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        children: [
          const Divider(),
          ...answer.answers.indexed.map(
            (entry) => _AnswerOption(
              text: entry.$2,
              isCorrect: entry.$1 == answer.correctAnswer,
              isSelected: entry.$1 == answer.selectedAnswer,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: AppText.get(
                      'Fasit: ',
                      'Correct answer: ',
                      swedish: 'Facit: ',
                      danish: 'Facit: ',
                      german: 'Richtige Antwort: ',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: answer.correctAnswerText),
                ],
              ),
            ),
          ),
          if (answer.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppText.get(
                  'Forklaring',
                  'Explanation',
                  swedish: 'Förklaring',
                  danish: 'Forklaring',
                  german: 'Erklärung',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(answer.explanation),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  final String text;
  final bool isCorrect;
  final bool isSelected;

  const _AnswerOption({
    required this.text,
    required this.isCorrect,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = isCorrect
        ? Colors.green
        : isSelected
        ? Colors.red
        : Colors.grey;
    final icon = isCorrect
        ? Icons.check_circle
        : isSelected
        ? Icons.cancel
        : Icons.circle_outlined;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isCorrect || isSelected ? 0.12 : 0.05),
        border: Border.all(color: color.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
          if (isSelected)
            Text(
              AppText.get(
                'Ditt svar',
                'Your answer',
                swedish: 'Ditt svar',
                danish: 'Dit svar',
                german: 'Deine Antwort',
              ),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}

String _answerStatus(QuizAnswerLog answer) {
  if (!answer.wasAnswered) {
    return AppText.get(
      'Ikke besvart',
      'Not answered',
      swedish: 'Inte besvarad',
      danish: 'Ikke besvaret',
      german: 'Nicht beantwortet',
    );
  }

  return AppText.get(
    'Ditt svar: ${answer.selectedAnswerText}',
    'Your answer: ${answer.selectedAnswerText}',
    swedish: 'Ditt svar: ${answer.selectedAnswerText}',
    danish: 'Dit svar: ${answer.selectedAnswerText}',
    german: 'Deine Antwort: ${answer.selectedAnswerText}',
  );
}

String _formatDate(DateTime date) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}.${twoDigits(date.month)}.${date.year} '
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

String _categoryText(List<String> categories) {
  if (categories.isEmpty) {
    return AppText.get('Blandet', 'Mixed');
  }
  if (categories.length <= 2) {
    return categories.join(', ');
  }
  return '${categories.take(2).join(', ')} +${categories.length - 2}';
}
