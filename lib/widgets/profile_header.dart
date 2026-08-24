import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/app_text.dart';

class ProfileHeader extends StatelessWidget {
  final String username;
  final String avatar;
  final Uint8List? profileImageBytes;
  final VoidCallback onAvatarPressed;
  final VoidCallback onEditNamePressed;
  final VoidCallback onImagePressed;
  final VoidCallback? onRemoveImagePressed;

  const ProfileHeader({
    super.key,
    required this.username,
    required this.avatar,
    required this.profileImageBytes,
    required this.onAvatarPressed,
    required this.onEditNamePressed,
    required this.onImagePressed,
    this.onRemoveImagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 64,
              backgroundColor: Colors.orange.shade100,
              backgroundImage: profileImageBytes != null
                  ? MemoryImage(profileImageBytes!)
                  : null,
              child: profileImageBytes == null
                  ? Text(avatar, style: const TextStyle(fontSize: 65))
                  : null,
            ),
            Positioned(
              right: -2,
              bottom: 2,
              child: Material(
                color: Theme.of(context).colorScheme.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onImagePressed,
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                username,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              tooltip: AppText.get("Endre navn", "Edit name"),
              onPressed: onEditNamePressed,
              icon: const Icon(Icons.edit),
            ),
          ],
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: 240,
          height: 48,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.photo_library),
            label: Text(
              AppText.get("Velg profilbilde", "Choose profile picture"),
            ),
            onPressed: onImagePressed,
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: 240,
          height: 48,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.face),
            label: Text(AppText.get("Velg avatar", "Choose avatar")),
            onPressed: onAvatarPressed,
          ),
        ),

        if (profileImageBytes != null && onRemoveImagePressed != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRemoveImagePressed,
            icon: const Icon(Icons.delete_outline),
            label: Text(
              AppText.get("Fjern profilbilde", "Remove profile picture"),
            ),
          ),
        ],
      ],
    );
  }
}
