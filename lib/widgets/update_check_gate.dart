
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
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


  Future<void> downloadAndInstallApk(String url) async {
    final progress = ValueNotifier<double>(0.0);
    var progressDialogOpen = false;

    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        throw Exception('Kunne ikke finne lagringsmappe.');
      }

      final filePath = '${directory.path}/Quizmix-Challenge-update.apk';

      if (!mounted) {
        return;
      }

      progressDialogOpen = true;

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: false,
            child: AlertDialog(
              title: const Text('Laster ned oppdatering'),
              content: ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (context, value, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(value: value),
                      const SizedBox(height: 12),
                      Text('${(value * 100).toStringAsFixed(0)} %'),
                    ],
                  );
                },
              ),
            ),
          );
        },
      );

      await Dio().download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            progress.value = received / total;
          }
        },
      );

      if (mounted && progressDialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
        progressDialogOpen = false;
      }

      await OpenFilex.open(filePath);
    } catch (e) {
      if (mounted && progressDialogOpen) {
        Navigator.of(context, rootNavigator: true).pop();
        progressDialogOpen = false;
      }

      debugPrint('APK update failed: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kunne ikke installere oppdatering: $e'),
          ),
        );
      }
    } finally {
      progress.dispose();
    }
  }
  Future<void> showUpdateDialog(QuizmixUpdateInfo update) async {
    final url = update.updateUrl.trim();

    // Ikke lÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¥s brukeren ute dersom
    // Firebase ikke har en butikklenke ennÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¥.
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
                Text('Quizmix-Challenge ${update.latestVersion} er tilgjengelig.'),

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
                        content: Text('Oppdateringslenken er ikke satt ennÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¥.'),
                      ),
                    );

                    return;
                  }

                  await downloadAndInstallApk(url);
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

