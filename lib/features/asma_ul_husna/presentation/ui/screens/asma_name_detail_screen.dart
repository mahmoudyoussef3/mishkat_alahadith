import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_name_detail/asma_name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/helpers/asma_labels.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/models/asma_name_detail_args.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_name_detail_view.dart';

/// One of the 99 names in full, stepping through 1–99.
///
/// Needs an [AsmaNameDetailCubit] above it, loaded with [args]' number.
class AsmaNameDetailScreen extends StatelessWidget {
  const AsmaNameDetailScreen({super.key, required this.args});

  final AsmaNameDetailArgs args;

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'أسماء الله الحسنى',
      actions: const [_CopyAction(), _ShareAction()],
      slivers: [
        BlocBuilder<AsmaNameDetailCubit, AsmaNameDetailState>(
          builder: (context, state) {
            final cubit = context.read<AsmaNameDetailCubit>();
            return switch (state) {
              AsmaNameDetailLoading(previous: null) => const UmmahLoadingSliver(
                count: 3,
              ),
              AsmaNameDetailLoading(previous: final detail?) =>
                SliverToBoxAdapter(
                  child: Opacity(
                    opacity: 0.5,
                    child: AsmaNameDetailView(
                      detail: detail,
                      onPrevious: null,
                      onNext: null,
                    ),
                  ),
                ),
              AsmaNameDetailFailure(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: cubit.retry,
              ),
              AsmaNameDetailLoaded(:final detail) => SliverToBoxAdapter(
                child: AsmaNameDetailView(
                  detail: detail,
                  onPrevious: cubit.showPrevious,
                  onNext: cubit.showNext,
                ),
              ),
            };
          },
        ),
      ],
    );
  }
}

/// The name shown, or null while there is none.
AsmaName? _shownName(AsmaNameDetailState state) => switch (state) {
  AsmaNameDetailLoaded(:final detail) => detail.name,
  _ => null,
};

class _CopyAction extends StatelessWidget {
  const _CopyAction();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AsmaNameDetailCubit, AsmaNameDetailState, AsmaName?>(
      selector: _shownName,
      builder:
          (context, name) => AppIconButton(
            tooltip: 'نسخ الاسم',
            icon: Icons.copy_outlined,
            onPressed:
                name == null
                    ? null
                    : () => UmmahShare.copy(context, asmaShareText(name)),
          ),
    );
  }
}

class _ShareAction extends StatelessWidget {
  const _ShareAction();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AsmaNameDetailCubit, AsmaNameDetailState, AsmaName?>(
      selector: _shownName,
      builder:
          (context, name) => AppIconButton(
            tooltip: 'مشاركة الاسم',
            icon: Icons.share_outlined,
            onPressed: name == null ? null : () => _share(context, name),
          ),
    );
  }

  Future<void> _share(BuildContext context, AsmaName name) async {
    try {
      await UmmahShare.share(asmaShareText(name), subject: 'أسماء الله الحسنى');
    } on PlatformException {
      if (context.mounted) showErrorSnackbar(context, 'تعذرت مشاركة الاسم');
    }
  }
}
