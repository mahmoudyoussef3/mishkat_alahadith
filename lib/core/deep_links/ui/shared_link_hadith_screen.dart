import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/deep_links/ui/link_opening_view.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_details/hadith_by_category_details_cubit.dart';

/// Loads a hadith by id, then resets the stack to Home → hadith.
class SharedLinkHadithScreen extends StatefulWidget {
  final String hadithId;

  const SharedLinkHadithScreen({super.key, required this.hadithId});

  @override
  State<SharedLinkHadithScreen> createState() => _SharedLinkHadithScreenState();
}

class _SharedLinkHadithScreenState extends State<SharedLinkHadithScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      HadithByCategoryDetailsCubit,
      HadithByCategoryDetailsState
    >(
      listener: (context, state) {
        if (_navigated) return;

        if (state is HadithByCategoryDetailsLoaded) {
          _navigated = true;
          openLinkedHadith(
            context,
            Routes.hadithOfTheDay,
            arguments: {
              'model': state.dailyHadithModel,
              'title': 'تفاصيل الحديث',
              'description': 'نص حديث نبوي شريف مع شرحه',
            },
          );
        }
      },
      builder:
          (context, state) => LinkOpeningView(
            error:
                state is HadithByCategoryDetailsError ? state.message : null,
            onRetry:
                () => context.read<HadithByCategoryDetailsCubit>().fetchById(
                  widget.hadithId,
                ),
          ),
    );
  }
}
