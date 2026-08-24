import 'package:flutter/material.dart';

import '../services/coin_service.dart';

class CoinCounter extends StatefulWidget {
  const CoinCounter({super.key});

  @override
  State<CoinCounter> createState() => _CoinCounterState();
}

class _CoinCounterState extends State<CoinCounter> {
  int coins = 0;

  @override
  void initState() {
    super.initState();
    loadCoins();
  }

  Future<void> loadCoins() async {
    final currentCoins = await CoinService().getCoins();

    if (!mounted) return;

    setState(() {
      coins = currentCoins;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loadCoins,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.amber.shade100,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.orange, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on, color: Colors.orange),
            const SizedBox(width: 6),
            Text(
              "$coins",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
