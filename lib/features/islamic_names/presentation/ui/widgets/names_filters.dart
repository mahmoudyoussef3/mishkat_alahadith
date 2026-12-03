import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';

/// «الكل», «أسماء الذكور», «أسماء الإناث».
class NamesGenderFilter extends StatelessWidget {
  const NamesGenderFilter({super.key});

  static const _options = <(NameGender?, String)>[
    (null, 'الكل'),
    (NameGender.male, 'أسماء الذكور'),
    (NameGender.female, 'أسماء الإناث'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NamesListCubit, NamesListState, NameGender?>(
      selector: (state) => state.filter.gender,
      builder: (context, gender) {
        return _PillRow(
          children: [
            for (final (value, label) in _options)
              FilterPill(
                label: label,
                selected: value == gender,
                onTap: () => context.read<NamesListCubit>().setGender(value),
              ),
          ],
        );
      },
    );
  }
}

/// «كل الأصول» and one pill per origin.
class NamesOriginFilter extends StatelessWidget {
  const NamesOriginFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      NamesListCubit,
      NamesListState,
      (String?, List<String>)
    >(
      selector: (state) => (state.filter.origin, state.origins),
      builder: (context, selection) {
        final (selected, origins) = selection;
        final cubit = context.read<NamesListCubit>();
        return _PillRow(
          children: [
            FilterPill(
              label: 'كل الأصول',
              selected: selected == null,
              onTap: () => cubit.setOrigin(null),
            ),
            for (final origin in origins)
              FilterPill(
                label: NameLabels.originPart(origin),
                selected: origin == selected,
                onTap: () => cubit.setOrigin(origin),
              ),
          ],
        );
      },
    );
  }
}

class _PillRow extends StatelessWidget {
  const _PillRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
        itemCount: children.length,
        separatorBuilder: (_, _) => SizedBox(width: AppSpacing.s2.w),
        itemBuilder: (_, index) => Center(child: children[index]),
      ),
    );
  }
}
