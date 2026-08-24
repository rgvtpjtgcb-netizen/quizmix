import 'package:shared_preferences/shared_preferences.dart';

import 'cosmetic_refresh_service.dart';

import '../models/avatar.dart';
import 'app_text.dart';
import 'avatar_catalog.dart';

class AvatarService {
  static const String selectedAvatarKey = "selected_avatar";

  static Future<List<Avatar>> getAvatars() async {
    final prefs = await SharedPreferences.getInstance();

    return AvatarCatalog.items.map((item) {
      final unlockedByAvatar = prefs.getBool("avatar_${item.id}") ?? false;

      final ownedInShop = prefs.getBool("shop_${item.id}") ?? false;

      final unlocked = item.id == "default" || unlockedByAvatar || ownedInShop;

      return Avatar(
        id: item.id,
        name: AppText.get(item.nameNo, item.nameEn),
        emoji: item.emoji,
        unlocked: unlocked,
      );
    }).toList();
  }

  static Future<void> unlockAvatar(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("avatar_$id", true);
  }

  static Future<void> selectAvatar(String id) async {
    final avatars = await getAvatars();

    final canSelect = avatars.any(
      (avatar) => avatar.id == id && avatar.unlocked,
    );

    if (!canSelect) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedAvatarKey, id);
    CosmeticRefreshService.notifyChanged();
  }

  static Future<String> getSelectedAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final selected = prefs.getString(selectedAvatarKey) ?? "default";

    final exists = AvatarCatalog.items.any((avatar) => avatar.id == selected);

    return exists ? selected : "default";
  }

  static Future<String> getAvatarEmoji(String id) async {
    for (final avatar in AvatarCatalog.items) {
      if (avatar.id == id) {
        return avatar.emoji;
      }
    }

    return "\u{1F600}";
  }

  static Future<void> resetAvatars() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(selectedAvatarKey);

    for (final avatar in AvatarCatalog.items) {
      if (avatar.id != "default") {
        await prefs.remove("avatar_${avatar.id}");
      }
    }
  }
}
