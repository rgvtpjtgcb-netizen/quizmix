import 'package:flutter/material.dart';

import '../models/shop_item.dart';
import '../services/avatar_service.dart';
import '../services/app_text.dart';
import '../services/background_service.dart';
import '../services/frame_service.dart';
import '../services/shop_service.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  List<ShopItem> items = [];

  String selectedAvatar = "default";
  String selectedFrame = "default";
  String selectedBackground = "default";

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final loadedItems = await ShopService.getItems();
    final loadedAvatar = await AvatarService.getSelectedAvatar();
    final loadedFrame = await FrameService.getSelectedFrame();
    final loadedBackground = await BackgroundService.getSelectedBackground();

    if (!mounted) return;

    setState(() {
      items = loadedItems;
      selectedAvatar = loadedAvatar;
      selectedFrame = loadedFrame;
      selectedBackground = loadedBackground;
    });
  }

  Future<void> buyItem(ShopItem item) async {
    final success = await ShopService.buyItem(item);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppText.get(
              "Du har ikke nok Coins.",
              "You do not have enough coins.",
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await loadItems();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "${item.icon} ${item.title} ${AppText.get("kjøpt!", "purchased!")}",
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> selectItem(ShopItem item) async {
    switch (item.type) {
      case ShopItemType.avatar:
        await AvatarService.selectAvatar(item.id);
        break;

      case ShopItemType.frame:
        await FrameService.selectFrame(item.id);
        break;

      case ShopItemType.background:
        await BackgroundService.selectBackground(item.id);
        break;

      case ShopItemType.theme:
        break;
    }

    await loadItems();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "${item.icon} ${item.title} ${AppText.get("valgt!", "selected!")}",
        ),
        backgroundColor: Colors.blue,
      ),
    );
  }

  bool isSelected(ShopItem item) {
    switch (item.type) {
      case ShopItemType.avatar:
        return selectedAvatar == item.id;

      case ShopItemType.frame:
        return selectedFrame == item.id;

      case ShopItemType.background:
        return selectedBackground == item.id;

      case ShopItemType.theme:
        return false;
    }
  }

  String getTypeName(ShopItemType type) {
    switch (type) {
      case ShopItemType.avatar:
        return "Avatar";

      case ShopItemType.frame:
        return AppText.get("Profilramme", "Profile frame");

      case ShopItemType.theme:
        return AppText.get("Tema", "Theme");

      case ShopItemType.background:
        return AppText.get("Bakgrunn", "Background");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.shop), centerTitle: true),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = isSelected(item);

          Widget trailing;

          if (!item.owned) {
            trailing = ElevatedButton(
              onPressed: () => buyItem(item),
              child: Text(AppText.get("Kjøp", "Buy")),
            );
          } else if (selected) {
            trailing = Chip(
              label: Text(AppText.get("Valgt", "Selected")),
              backgroundColor: Colors.blue,
            );
          } else if (item.type == ShopItemType.theme) {
            trailing = const SizedBox.shrink();
          } else {
            trailing = ElevatedButton(
              onPressed: () => selectItem(item),
              child: Text(AppText.get("Velg", "Select")),
            );
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: Text(item.icon, style: const TextStyle(fontSize: 34)),
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "${getTypeName(item.type)} • ${item.price} ${AppText.coins}",
              ),
              trailing: trailing,
            ),
          );
        },
      ),
    );
  }
}
