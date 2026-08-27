import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

class QuizmixUpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String minimumVersion;
  final String message;
  final String androidUrl;
  final String iosUrl;
  final bool forceUpdate;
  final bool updateAvailable;
  final bool updateRequired;

  const QuizmixUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.minimumVersion,
    required this.message,
    required this.androidUrl,
    required this.iosUrl,
    required this.forceUpdate,
    required this.updateAvailable,
    required this.updateRequired,
  });

  String get updateUrl {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return iosUrl;

      case TargetPlatform.android:
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return androidUrl;
    }
  }
}

class UpdateService {
  static Future<QuizmixUpdateInfo?> checkForUpdate() async {
    final packageInfo = await PackageInfo.fromPlatform();

    final snapshot = await FirebaseFirestore.instance
        .collection('app_config')
        .doc('update')
        .get();

    if (!snapshot.exists) {
      return null;
    }

    final data = snapshot.data();

    if (data == null) {
      return null;
    }

    final currentVersion = packageInfo.version;

    final latestVersion = data['latestVersion']?.toString() ?? currentVersion;

    final minimumVersion = data['minimumVersion']?.toString() ?? currentVersion;

    final forceUpdate = data['forceUpdate'] == true;

    final updateAvailable = _compareVersions(currentVersion, latestVersion) < 0;

    final belowMinimum = _compareVersions(currentVersion, minimumVersion) < 0;

    return QuizmixUpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      minimumVersion: minimumVersion,
      message:
          data['updateMessage']?.toString() ??
          'En ny versjon av Quizmix-Challenge er tilgjengelig.',
      androidUrl: data['androidUrl']?.toString() ?? '',
      iosUrl: data['iosUrl']?.toString() ?? '',
      forceUpdate: forceUpdate,
      updateAvailable: updateAvailable,
      updateRequired: updateAvailable && (forceUpdate || belowMinimum),
    );
  }

  static int _compareVersions(String current, String other) {
    final a = _parts(current);
    final b = _parts(other);

    final length = a.length > b.length ? a.length : b.length;

    for (var i = 0; i < length; i++) {
      final first = i < a.length ? a[i] : 0;
      final second = i < b.length ? b[i] : 0;

      if (first < second) {
        return -1;
      }

      if (first > second) {
        return 1;
      }
    }

    return 0;
  }

  static List<int> _parts(String version) {
    final clean = version.split('+').first.split('-').first;

    return clean.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  }
}
