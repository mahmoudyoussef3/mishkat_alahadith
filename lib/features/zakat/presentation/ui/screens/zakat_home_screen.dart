import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/currency_button.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/nisab_card.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/prices_card.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_tools.dart';

/// Zakat: today's gold and silver prices and the nisab in the chosen
/// currency, and the calculators and guide. Needs a [ZakatHomeCubit] above
/// it.
class ZakatHomeScreen extends StatelessWidget {
  const ZakatHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'الزكاة',
      subtitle: 'الأسعار والنصاب والحاسبة',
      actions: const [CurrencyButton()],
      onRefresh: () => context.read<ZakatHomeCubit>().refresh(),
      slivers: const [
        SliverToBoxAdapter(child: PricesCard()),
        SliverToBoxAdapter(child: NisabCard()),
        SliverToBoxAdapter(child: ZakatTools()),
      ],
    );
  }
}
