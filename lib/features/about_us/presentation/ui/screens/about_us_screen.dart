import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/build_mishkat_inf_section.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/who_are_we.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          child: Column(
            children: [
              const DetailHeader(title: "من نحن"),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: WhoAreWe()),
                    BuildMishkatInfSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
