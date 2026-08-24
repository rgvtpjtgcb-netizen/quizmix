import 'package:flutter/material.dart';

import '../models/avatar.dart';
import '../services/app_text.dart';
import '../services/avatar_service.dart';

class AvatarPage extends StatefulWidget {
  const AvatarPage({super.key});

  @override
  State<AvatarPage> createState() => _AvatarPageState();
}

class _AvatarPageState extends State<AvatarPage> {
  List<Avatar> avatars = [];
  String selectedAvatar = "";

  @override
  void initState() {
    super.initState();
    loadAvatars();
  }

  Future<void> loadAvatars() async {
    avatars = await AvatarService.getAvatars();
    selectedAvatar = await AvatarService.getSelectedAvatar();

    if (!mounted) return;

    setState(() {});
  }

  Future<void> select(Avatar avatar) async {
    if (!avatar.unlocked) return;

    await AvatarService.selectAvatar(avatar.id);

    await loadAvatars();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.get("Velg avatar", "Choose avatar")),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: avatars.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemBuilder: (context, index) {
          final avatar = avatars[index];

          final isSelected = avatar.id == selectedAvatar;

          return InkWell(
            onTap: () => select(avatar),
            borderRadius: BorderRadius.circular(20),
            child: Card(
              color: isSelected ? Colors.orange.shade100 : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(avatar.emoji, style: const TextStyle(fontSize: 64)),

                  const SizedBox(height: 12),

                  Text(
                    avatar.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  if (!avatar.unlocked)
                    const Icon(Icons.lock, color: Colors.grey),

                  if (isSelected)
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
