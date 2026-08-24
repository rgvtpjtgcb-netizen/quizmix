import 'package:flutter/material.dart';

import '../services/language_service.dart';

class LanguageSelector extends StatefulWidget {
  const LanguageSelector({super.key, this.onLanguageChanged});

  final VoidCallback? onLanguageChanged;

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  String selectedLanguage = LanguageService.norwegian;

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    final language = await LanguageService.getLanguage();

    if (!mounted) return;

    setState(() {
      selectedLanguage = language;
    });
  }

  Future<void> selectLanguage(String language) async {
    await LanguageService.setLanguage(language);

    if (!mounted) return;

    setState(() {
      selectedLanguage = language;
    });

    widget.onLanguageChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final languages = [
      (LanguageService.norwegian, "🇳🇴", "Norsk"),
      (LanguageService.english, "🇬🇧", "English"),
      (LanguageService.swedish, "🇸🇪", "Svenska"),
      (LanguageService.danish, "🇩🇰", "Dansk"),
      (LanguageService.german, "🇩🇪", "Deutsch"),
    ];

    return Column(
      children: languages
          .map(
            (language) => ListTile(
              leading: Text(language.$2, style: const TextStyle(fontSize: 28)),
              title: Text(language.$3),
              trailing: selectedLanguage == language.$1
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () => selectLanguage(language.$1),
            ),
          )
          .toList(),
    );
  }
}
