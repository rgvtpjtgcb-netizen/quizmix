import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/app_text.dart';
import '../services/custom_question_service.dart';
import '../theme/quiz_colors.dart';

class CreateQuestionPage extends StatefulWidget {
  const CreateQuestionPage({super.key});

  @override
  State<CreateQuestionPage> createState() => _CreateQuestionPageState();
}

class _CreateQuestionPageState extends State<CreateQuestionPage> {
  final formKey = GlobalKey<FormState>();
  final questionController = TextEditingController();
  final explanationController = TextEditingController();
  final answerControllers = List.generate(4, (_) => TextEditingController());

  static const categories = [
    'Geografi',
    'Historie',
    'Sport',
    'Film',
    'Musikk',
    'Vitenskap',
    'Natur og dyr',
    'Teknologi',
    'Mat og drikke',
    'Gaming',
  ];

  String category = categories.first;
  String difficulty = 'Middels';
  int correctAnswer = 0;
  bool saving = false;
  List<SavedCustomQuestion> savedQuestions = [];

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  @override
  void dispose() {
    questionController.dispose();
    explanationController.dispose();
    for (final controller in answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> loadQuestions() async {
    final loaded = await CustomQuestionService.getSavedQuestions();
    if (!mounted) return;
    setState(() {
      savedQuestions = loaded;
    });
  }

  String categoryLabel(String value) {
    return switch (value) {
      'Geografi' => AppText.get('Geografi', 'Geography'),
      'Historie' => AppText.get('Historie', 'History'),
      'Film' => AppText.get('Film', 'Movies'),
      'Musikk' => AppText.get('Musikk', 'Music'),
      'Vitenskap' => AppText.get('Vitenskap', 'Science'),
      'Natur og dyr' => AppText.get('Natur og dyr', 'Nature and animals'),
      'Teknologi' => AppText.get('Teknologi', 'Technology'),
      'Mat og drikke' => AppText.get('Mat og drikke', 'Food and drink'),
      _ => value,
    };
  }

  String difficultyLabel(String value) {
    return switch (value) {
      'Lett' => AppText.get('Lett', 'Easy'),
      'Vanskelig' => AppText.get('Vanskelig', 'Hard'),
      'Ekspert' => AppText.get('Ekspert', 'Expert'),
      _ => AppText.get('Middels', 'Medium'),
    };
  }

  String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppText.get('Feltet må fylles ut.', 'This field is required.');
    }
    return null;
  }

  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF7FAFF),
      labelStyle: const TextStyle(
        color: Color(0xFF355780),
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB9D8FF), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: QuizColors.accent, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: QuizColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: QuizColors.error, width: 2.5),
      ),
    );
  }

  Future<void> saveQuestion() async {
    if (saving || !(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final answers = answerControllers
        .map((controller) => controller.text.trim())
        .toList();
    final uniqueAnswers = answers.map((answer) => answer.toLowerCase()).toSet();

    if (uniqueAnswers.length != answers.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              'Svaralternativene må være forskjellige.',
              'The answer choices must be different.',
            ),
          ),
        ),
      );
      return;
    }

    setState(() {
      saving = true;
    });

    final explanation = explanationController.text.trim();
    await CustomQuestionService.addQuestion(
      Question(
        category: category,
        difficulty: difficulty,
        question: questionController.text.trim(),
        answers: answers,
        correctAnswer: correctAnswer,
        explanation: explanation.isEmpty
            ? AppText.get(
                'Riktig svar er ${answers[correctAnswer]}.',
                'The correct answer is ${answers[correctAnswer]}.',
                swedish: 'Rätt svar är ${answers[correctAnswer]}.',
                danish: 'Det korrekte svar er ${answers[correctAnswer]}.',
                german: 'Die richtige Antwort ist ${answers[correctAnswer]}.',
              )
            : explanation,
      ),
    );

    questionController.clear();
    explanationController.clear();
    for (final controller in answerControllers) {
      controller.clear();
    }

    if (!mounted) return;

    setState(() {
      saving = false;
      correctAnswer = 0;
    });
    await loadQuestions();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.get(
            'Spørsmålet er lagret og kan dukke opp i quiz!',
            'The question is saved and can now appear in a quiz!',
          ),
        ),
      ),
    );
  }

  Future<void> deleteQuestion(SavedCustomQuestion saved) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppText.get('Slett spørsmål?', 'Delete question?')),
        content: Text(saved.question.question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppText.get('Avbryt', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppText.get('Slett', 'Delete')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await CustomQuestionService.deleteQuestion(saved.id);
    await loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.createQuestions), centerTitle: true),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  AppText.get(
                    'Egne spørsmål lagres på denne enheten og blandes inn i vanlige quizer.',
                    'Your questions are stored on this device and mixed into regular quizzes.',
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: category,
              style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
              dropdownColor: const Color(0xFFF7FAFF),
              iconEnabledColor: QuizColors.primary,
              decoration: fieldDecoration(AppText.get('Kategori', 'Category')),
              items: categories
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(categoryLabel(value)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: difficulty,
              style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
              dropdownColor: const Color(0xFFF7FAFF),
              iconEnabledColor: QuizColors.primary,
              decoration: fieldDecoration(
                AppText.get('Vanskelighetsgrad', 'Difficulty'),
              ),
              items: const ['Lett', 'Middels', 'Vanskelig', 'Ekspert']
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(difficultyLabel(value)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => difficulty = value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: questionController,
              validator: requiredField,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
              cursorColor: QuizColors.primary,
              decoration: fieldDecoration(AppText.get('Spørsmål', 'Question')),
            ),
            const SizedBox(height: 18),
            for (var index = 0; index < answerControllers.length; index++) ...[
              TextFormField(
                controller: answerControllers[index],
                validator: requiredField,
                style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
                cursorColor: QuizColors.primary,
                decoration: fieldDecoration(
                  AppText.get(
                    'Svar ${index + 1}',
                    'Answer ${index + 1}',
                    swedish: 'Svar ${index + 1}',
                    danish: 'Svar ${index + 1}',
                    german: 'Antwort ${index + 1}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<int>(
              initialValue: correctAnswer,
              style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
              dropdownColor: const Color(0xFFF7FAFF),
              iconEnabledColor: QuizColors.primary,
              decoration: fieldDecoration(
                AppText.get('Riktig svar', 'Correct answer'),
              ),
              items: List.generate(
                4,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text(
                    AppText.get(
                      'Svar ${index + 1}',
                      'Answer ${index + 1}',
                      swedish: 'Svar ${index + 1}',
                      danish: 'Svar ${index + 1}',
                      german: 'Antwort ${index + 1}',
                    ),
                  ),
                ),
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() => correctAnswer = value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: explanationController,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(color: Color(0xFF102C54), fontSize: 18),
              cursorColor: QuizColors.primary,
              decoration: fieldDecoration(
                AppText.get('Forklaring (valgfritt)', 'Explanation (optional)'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: QuizColors.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: saving ? null : saveQuestion,
                icon: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  AppText.get('LAGRE SPØRSMÅL', 'SAVE QUESTION'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppText.get(
                'Mine spørsmål (${savedQuestions.length})',
                'My questions (${savedQuestions.length})',
                swedish: 'Mina frågor (${savedQuestions.length})',
                danish: 'Mine spørgsmål (${savedQuestions.length})',
                german: 'Meine Fragen (${savedQuestions.length})',
              ),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: QuizColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (savedQuestions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    AppText.get(
                      'Du har ikke laget noen spørsmål ennå.',
                      'You have not created any questions yet.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...savedQuestions.map(
                (saved) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.quiz),
                    title: Text(saved.question.question),
                    subtitle: Text(
                      '${categoryLabel(saved.question.category)} • '
                      '${difficultyLabel(saved.question.difficulty)}',
                    ),
                    trailing: IconButton(
                      tooltip: AppText.get('Slett', 'Delete'),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => deleteQuestion(saved),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
