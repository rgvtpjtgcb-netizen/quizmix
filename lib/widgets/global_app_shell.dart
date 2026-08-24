import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/avatar_service.dart';
import '../services/background_service.dart';
import '../services/cosmetic_refresh_service.dart';
import '../services/frame_service.dart';
import '../services/profile_service.dart';

class GlobalAppShell extends StatefulWidget {
  final Widget child;
  final VoidCallback onProfilePressed;

  const GlobalAppShell({
    super.key,
    required this.child,
    required this.onProfilePressed,
  });

  @override
  State<GlobalAppShell> createState() => _GlobalAppShellState();
}

class _GlobalAppShellState extends State<GlobalAppShell> {
  String selectedBackground = 'default';
  String selectedFrame = 'default';
  String selectedAvatar = '\u{1F600}';
  Uint8List? profileImageBytes;

  @override
  void initState() {
    super.initState();
    CosmeticRefreshService.revision.addListener(_cosmeticsChanged);
    _loadCosmetics();
  }

  @override
  void dispose() {
    CosmeticRefreshService.revision.removeListener(_cosmeticsChanged);
    super.dispose();
  }

  void _cosmeticsChanged() {
    _loadCosmetics();
  }

  Future<void> _loadCosmetics() async {
    final background = await BackgroundService.getSelectedBackground();
    final frame = await FrameService.getSelectedFrame();
    final selectedId = await AvatarService.getSelectedAvatar();
    final avatars = await AvatarService.getAvatars();
    final imageBase64 = await ProfileService().getProfileImage();

    String avatarEmoji = '\u{1F600}';

    for (final avatar in avatars) {
      if (avatar.id == selectedId) {
        avatarEmoji = avatar.emoji;
        break;
      }
    }

    Uint8List? loadedImage;

    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        loadedImage = base64Decode(imageBase64);
      } catch (_) {
        loadedImage = null;
      }
    }

    if (!mounted) return;

    setState(() {
      selectedBackground = background;
      selectedFrame = frame;
      selectedAvatar = avatarEmoji;
      profileImageBytes = loadedImage;
    });
  }

  Color _pageBackground(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    switch (selectedBackground) {
      case 'space':
        return dark ? const Color(0xFF171827) : const Color(0xFFF0F1FF);

      case 'ocean':
        return dark ? const Color(0xFF102832) : const Color(0xFFE8F7FC);

      case 'fire':
        return dark ? const Color(0xFF30201C) : const Color(0xFFFFF1E8);

      case 'nature':
        return dark ? const Color(0xFF182B1D) : const Color(0xFFEEF8E9);

      case 'neon':
        return dark ? const Color(0xFF271D2D) : const Color(0xFFF7EEFF);

      case 'dark':
        return const Color(0xFF202329);

      default:
        return Theme.of(context).scaffoldBackgroundColor;
    }
  }

  LinearGradient? _frameGradient() {
    switch (selectedFrame) {
      case 'gold':
        return const LinearGradient(colors: [Colors.amber, Colors.orange]);

      case 'blue':
        return const LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.blue],
        );

      case 'purple':
        return const LinearGradient(
          colors: [Colors.purpleAccent, Colors.deepPurple],
        );

      case 'flame':
        return const LinearGradient(
          colors: [Colors.yellow, Colors.orange, Colors.red],
        );

      case 'diamond':
        return const LinearGradient(
          colors: [Colors.cyanAccent, Colors.white, Colors.lightBlueAccent],
        );

      default:
        return null;
    }
  }

  Widget _buildProfileBadge(BuildContext context) {
    final gradient = _frameGradient();

    return Tooltip(
      message: 'Profil',
      child: GestureDetector(
        onTap: widget.onProfilePressed,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: gradient,
            color: gradient == null
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : null,
            border: gradient == null
                ? Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            backgroundImage: profileImageBytes != null
                ? MemoryImage(profileImageBytes!)
                : null,
            child: profileImageBytes == null
                ? Text(selectedAvatar, style: const TextStyle(fontSize: 24))
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        Positioned.fill(
          child: Theme(
            data: theme.copyWith(
              scaffoldBackgroundColor: _pageBackground(context),
            ),
            child: widget.child,
          ),
        ),

        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            minimum: const EdgeInsets.only(top: 8, right: 10),
            child: _buildProfileBadge(context),
          ),
        ),
      ],
    );
  }
}
