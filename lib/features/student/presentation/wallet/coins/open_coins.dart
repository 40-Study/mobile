import 'package:flutter/material.dart';

import 'coin_gift_screen.dart';
import 'coin_purchase_screen.dart';

export 'coin_gift_screen.dart' show CoinGiftReceiver;

/// Ví → Mua xu
Future<void> openCoinPurchase(BuildContext context) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const CoinPurchaseScreen()),
    );

/// Ví / hồ sơ bạn bè → Tặng xu ([receiver] điền sẵn)
Future<void> openCoinGift(BuildContext context, {CoinGiftReceiver? receiver}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CoinGiftScreen(receiver: receiver),
      ),
    );
