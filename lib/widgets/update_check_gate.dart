import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/update_service.dart';

class UpdateCheckGate extends StatefulWidget {
  final Widget child;

  const UpdateCheckGate({super.key, required this.child});

  @override
  State<UpdateCheckGate> createState() => _UpdateCheckGateState();
}

class _UpdateCheckGateState extends State<UpdateCheckGate> {
  bool checked = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) => checkForUpdate());
  }

  Future<void> checkForUpdate() async {
    if (checked) {
      return;
    }

    checked = true;

    try {
      final update = await UpdateService.checkForUpdate();

      if (!mounted || update == null || !update.updateAvailable) {
        return;
      }

      await showUpdateDialog(update);
    } catch (error) {
      debugPrint('Update check failed: $error');
    }
  }

  Future<void> showUpdateDialog(QuizmixUpdateInfo update) async {
    final url = update.updateUrl.trim();

    // Ikke lås brukeren ute dersom
    // Firebase ikke har en butikklenke ennå.
    final trulyRequired = update.updateRequired && url.isNotEmpty;

    await showDialog<void>(
      context: context,
      barrierDismissible: !trulyRequired,
      builder: (dialogContext) {
        return PopScope(
          canPop: !trulyRequired,
          child: AlertDialog(
            icon: const Icon(Icons.system_update, size: 48),
            title: Text(
              update.updateRequired
                  ? 'Oppdatering kreves'
                  : 'Ny oppdatering tilgjengelig',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quizmix ${update.latestVersion} er tilgjengelig.'),

                const SizedBox(height: 12),

                Text(update.message),

                const SizedBox(height: 16),

                Text(
                  'Din versjon: ${update.currentVersion}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                Text(
                  'Ny versjon: ${update.latestVersion}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              if (!trulyRequired)
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Senere'),
                ),

              FilledButton.icon(
                onPressed: () async {
                  if (url.isEmpty) {
                    Navigator.pop(dialogContext);

                    if (!mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Oppdateringslenken er ikke satt ennå.'),
                      ),
                    );

                    return;
                  }

                  final uri = Uri.tryParse(url);

                  if (uri == null) {
                    return;
                  }

                  await launchUrl(uri);
                },
                icon: const Icon(Icons.download),
                label: const Text('Oppdater'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
