




// ===== سکشن بانک‌ها =====
import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/config/util/launch_util.dart';

class BankCardsSection extends StatelessWidget {
  final List<BankCardModel> cards;
  final bool isGrey;

  const BankCardsSection({required this.cards, this.isGrey = false});

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          const ChipWidget(text: 'شماره کارت'),
          GapConstant.h56,
          _listCards(context),
        ],
      ),
    );
  }

  Widget _listCards(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 24,
      spacing: 24,
      children: cards.map((card) => _BankCardItem(card: card)).toList(),
    );
  }
}

class _BankCardItem extends StatelessWidget {
  final BankCardModel card;

  const _BankCardItem({required this.card});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final cardNumber = card.card_number ?? '';
    final shabaNumber = card.shaba_number ?? '';
    final nameFa = card.name_fa ?? '';
    final fullname = card.fullname ?? '';

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 390),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onInverseSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
            width: 0.4,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 4),
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.icon_url != null && card.icon_url!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  card.icon_url!,
                  width: 42,
                  height: 42,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 32,
                      height: 32,
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Typicons.credit_card,
                        size: 20,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            if (card.icon_url != null && card.icon_url!.isNotEmpty)
              GapConstant.h12,
            if (cardNumber.isNotEmpty)
              Row(
                children: [
                  IconButton(
                    onPressed: () => LaunchUtil.copyToClipboard(
                      context,
                      cardNumber,
                      'شماره کارت',
                    ),
                    icon: Image.asset(
                      'assets/icons/copy_icon.png',
                      width: 20,
                      height: 20,
                      color: Theme.of(context).iconTheme.color, // ✅ تغییر رنگ با تم
                    ),
                    tooltip: 'کپی شماره کارت',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  GapConstant.w8,
                  Expanded(
                    child: Text(
                      cardNumber,
                      style: context.titleLarge,
                      textScaleFactor: context.titleScaleFactor,
                    ),
                  ),
                ],
              ),
            if (cardNumber.isNotEmpty) GapConstant.h12,
            if (cardNumber.isNotEmpty)
              Container(color: Colors.grey.shade600, width: 120, height: 2),
            if (cardNumber.isNotEmpty)GapConstant.h12,
            if (shabaNumber.isNotEmpty)
              Row(
                children: [
                  IconButton(
                    onPressed: () => LaunchUtil.copyToClipboard(
                      context,
                      shabaNumber,
                      'شماره شبا',
                    ),
                    icon: Image.asset(
                      'assets/icons/copy_icon.png',
                      width: 20,
                      height: 20,
                      color: Theme.of(context).iconTheme.color, // ✅ تغییر رنگ با تم
                    ),
                    tooltip: 'کپی شماره شبا',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  GapConstant.w8,
                  Expanded(child: Text(shabaNumber)),
                ],
              ),
            if (shabaNumber.isNotEmpty) GapConstant.h12,
            if (nameFa.isNotEmpty || fullname.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (nameFa.isNotEmpty)
                    Text(
                      nameFa,
                      style: context.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (fullname.isNotEmpty)
                    Text(
                      fullname,
                      style: context.bodySmall,
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}