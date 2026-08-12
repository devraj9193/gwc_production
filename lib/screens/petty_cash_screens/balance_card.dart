import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class WalletBalanceCard extends StatelessWidget {
  final String wallet;

  const WalletBalanceCard({
    super.key,
    required this.wallet,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: double.tryParse(wallet) ?? 0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [Color(0xff16A34A), Color(0xff22C55E)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withAlpha(40),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: gWhiteColor,
                  size: 12,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                wallet.isNotEmpty ? wallet : "Loading...",
                style: TextStyle(
                  color: gWhiteColor,
                  fontSize: fontSize12,
                  fontFamily: fontBold,
                ),
              ),
              Icon(
                Icons.currency_rupee,
                color: Colors.white.withAlpha(25),
                size: 24,
              ),
            ],
          ),
        );
      },
    );
  }
}
