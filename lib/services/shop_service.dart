import 'package:shared_preferences/shared_preferences.dart';

import '../models/shop_item.dart';
import 'avatar_catalog.dart';
import 'avatar_service.dart';
import 'app_text.dart';
import 'background_service.dart';
import 'coin_service.dart';
import 'frame_service.dart';

class ShopService {
  static List<ShopItem> get items => [
    ...AvatarCatalog.items.map(
      (avatar) => ShopItem(
        id: avatar.id,
        title: AppText.get(
          "${avatar.nameNo} avatar",
          "${avatar.nameEn} avatar",
        ),
        icon: avatar.emoji,
        price: avatar.price,
        type: ShopItemType.avatar,
        owned: avatar.id == "default",
      ),
    ),

    ShopItem(
      id: "gold",
      title: AppText.get("Gullramme", "Gold frame"),
      icon: "\u{1F7E1}",
      price: 1000,
      type: ShopItemType.frame,
    ),
    ShopItem(
      id: "blue",
      title: AppText.get("Blå ramme", "Blue frame"),
      icon: "\u{1F535}",
      price: 750,
      type: ShopItemType.frame,
    ),
    ShopItem(
      id: "purple",
      title: AppText.get("Lilla ramme", "Purple frame"),
      icon: "\u{1F7E3}",
      price: 1250,
      type: ShopItemType.frame,
    ),
    ShopItem(
      id: "flame",
      title: AppText.get("Flammeramme", "Flame frame"),
      icon: "\u{1F525}",
      price: 2500,
      type: ShopItemType.frame,
    ),
    ShopItem(
      id: "diamond",
      title: AppText.get("Diamantramme", "Diamond frame"),
      icon: "\u{1F48E}",
      price: 5000,
      type: ShopItemType.frame,
    ),

    ShopItem(
      id: "space",
      title: AppText.get("Rom", "Space"),
      icon: "\u{1F30C}",
      price: 1500,
      type: ShopItemType.background,
    ),
    ShopItem(
      id: "ocean",
      title: AppText.get("Hav", "Ocean"),
      icon: "\u{1F30A}",
      price: 1250,
      type: ShopItemType.background,
    ),
    ShopItem(
      id: "fire",
      title: AppText.get("Flammer", "Flames"),
      icon: "\u{1F525}",
      price: 2500,
      type: ShopItemType.background,
    ),
    ShopItem(
      id: "nature",
      title: AppText.get("Natur", "Nature"),
      icon: "\u{1F332}",
      price: 1000,
      type: ShopItemType.background,
    ),
    ShopItem(
      id: "neon",
      title: "Neon",
      icon: "\u{1F308}",
      price: 3000,
      type: ShopItemType.background,
    ),
    ShopItem(
      id: "dark",
      title: AppText.get("Mørk", "Dark"),
      icon: "\u{1F311}",
      price: 750,
      type: ShopItemType.background,
    ),
  ];

  static Future<List<ShopItem>> getItems() async {
    final prefs = await SharedPreferences.getInstance();

    return items.map((item) {
      if (item.type == ShopItemType.avatar && item.id == "default") {
        return item.copyWith(owned: true);
      }

      return item.copyWith(owned: prefs.getBool("shop_${item.id}") ?? false);
    }).toList();
  }

  static Future<bool> buyItem(ShopItem item) async {
    if (item.type == ShopItemType.avatar && item.id == "default") {
      return true;
    }

    if (await ownsItem(item.id)) {
      return true;
    }

    final success = await CoinService().spendCoins(item.price);

    if (!success) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("shop_${item.id}", true);

    if (item.type == ShopItemType.avatar) {
      await AvatarService.unlockAvatar(item.id);
    }

    if (item.type == ShopItemType.frame) {
      await FrameService.unlockFrame(item.id);
    }

    if (item.type == ShopItemType.background) {
      await BackgroundService.unlockBackground(item.id);
    }

    return true;
  }

  static Future<bool> ownsItem(String id) async {
    if (id == "default") {
      return true;
    }

    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool("shop_$id") ?? false;
  }
}
