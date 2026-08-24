enum ShopItemType { avatar, frame, theme, background }

class ShopItem {
  final String id;
  final String title;
  final String icon;
  final int price;
  final ShopItemType type;
  final bool owned;

  const ShopItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.price,
    required this.type,
    this.owned = false,
  });

  ShopItem copyWith({bool? owned}) {
    return ShopItem(
      id: id,
      title: title,
      icon: icon,
      price: price,
      type: type,
      owned: owned ?? this.owned,
    );
  }
}
