import 'package:flutter/material.dart';

import '../models/quiz_history.dart';
import '../services/app_text.dart';
import '../services/quiz_history_service.dart';
import 'quiz_history_detail_page.dart';

class QuizHistoryPage extends StatefulWidget {
  const QuizHistoryPage({super.key});

  @override
  State<QuizHistoryPage> createState() => _QuizHistoryPageState();
}

class _QuizHistoryPageState extends State<QuizHistoryPage> {
  List<QuizRoundLog> rounds = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRounds();
  }

  Future<void> loadRounds() async {
    final savedRounds = await QuizHistoryService.getRounds();
    if (!mounted) {
      return;
    }
    setState(() {
      rounds = savedRounds;
      loading = false;
    });
  }

  Future<void> deleteRound(QuizRoundLog round) async {
    await QuizHistoryService.deleteRound(round.id);
    await loadRounds();
  }

  Future<void> confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppText.get(
            'Slett hele quizloggen?',
            'Clear all quiz history?',
            swedish: 'Radera hela quizhistoriken?',
            danish: 'Slet hele quizloggen?',
            german: 'Gesamten Quizverlauf löschen?',
          ),
        ),
        content: Text(
          AppText.get(
            'Lagrede runder og fasit fjernes fra denne enheten.',
            'Saved rounds and answer reviews will be removed from this device.',
            swedish: 'Sparade rundor och facit tas bort från den här enheten.',
            danish: 'Gemte runder og facit fjernes fra denne enhed.',
            german:
                'Gespeicherte Runden und Antworten werden von diesem Gerät entfernt.',
          ),
        ),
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

    if (confirmed != true) {
      return;
    }
    await QuizHistoryService.clear();
    await loadRounds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.get(
            'Quizlogg',
            'Quiz history',
            swedish: 'Quizhistorik',
            danish: 'Quizlog',
            german: 'Quizverlauf',
          ),
        ),
        centerTitle: true,
        actions: [
          if (rounds.isNotEmpty)
            IconButton(
              tooltip: AppText.get('Slett hele loggen', 'Clear history'),
              onPressed: confirmClear,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : rounds.isEmpty
          ? _EmptyHistory()
          : RefreshIndicator(
              onRefresh: loadRounds,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rounds.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _OfflineInfo(roundCount: rounds.length);
                  }
                  final round = rounds[index - 1];
                  return _RoundCard(
                    round: round,
                    onOpen: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizHistoryDetailPage(round: round),
                        ),
                      );
                    },
                    onDelete: () => deleteRound(round),
                  );
                },
              ),
            ),
    );
  }
}

class _OfflineInfo extends StatelessWidget {
  final int roundCount;

  const _OfflineInfo({required this.roundCount});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.offline_pin_outlined, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppText.get(
                  '$roundCount runder er lagret på denne enheten. De ${QuizHistoryService.maxSavedRounds} nyeste beholdes og kan åpnes uten nett.',
                  '$roundCount rounds are saved on this device. The latest ${QuizHistoryService.maxSavedRounds} are kept and can be opened offline.',
                  swedish:
                      '$roundCount rundor är sparade på den här enheten. De senaste ${QuizHistoryService.maxSavedRounds} behålls och kan öppnas offline.',
                  danish:
                      '$roundCount runder er gemt på denne enhed. De seneste ${QuizHistoryService.maxSavedRounds} beholdes og kan åbnes offline.',
                  german:
                      '$roundCount Runden sind auf diesem Gerät gespeichert. Die neuesten ${QuizHistoryService.maxSavedRounds} bleiben erhalten und können offline geöffnet werden.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 82,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              AppText.get(
                'Ingen lagrede runder ennå',
                'No saved rounds yet',
                swedish: 'Inga sparade rundor ännu',
                danish: 'Ingen gemte runder endnu',
                german: 'Noch keine gespeicherten Runden',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              AppText.get(
                'Fullfør en quiz, så lagres runden og fasiten automatisk for offline bruk.',
                'Complete a quiz and the round with its answer review will be saved automatically for offline use.',
                swedish:
                    'Slutför en quiz så sparas rundan och facit automatiskt för offlineanvändning.',
                danish:
                    'Gennemfør en quiz, så gemmes runden og facit automatisk til offlinebrug.',
                german:
                    'Schließe ein Quiz ab. Die Runde und Antworten werden automatisch offline gespeichert.',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundCard extends StatelessWidget {
  final QuizRoundLog round;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _RoundCard({
    required this.round,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = round.percentage >= 80
        ? Colors.green
        : round.percentage >= 50
        ? Colors.orange
        : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 29,
                backgroundColor: scoreColor.withValues(alpha: 0.13),
                foregroundColor: scoreColor,
                child: Text(
                  '${round.percentage}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${round.score} / ${round.totalQuestions}  •  ${_categoryText(round.categories)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text('${_formatDate(round.playedAt)}  •  ${round.mode}'),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.offline_pin_outlined, size: 16),
                        const SizedBox(width: 5),
                        Text(
                          AppText.get(
                            'Tilgjengelig offline',
                            'Available offline',
                            swedish: 'Tillgänglig offline',
                            danish: 'Tilgængelig offline',
                            german: 'Offline verfügbar',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppText.get('Slett runde', 'Delete round'),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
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
  if (categories.length == 1) {
    return categories.first;
  }
  return AppText.get(
    '${categories.length} kategorier',
    '${categories.length} categories',
    swedish: '${categories.length} kategorier',
    danish: '${categories.length} kategorier',
    german: '${categories.length} Kategorien',
  );
}
