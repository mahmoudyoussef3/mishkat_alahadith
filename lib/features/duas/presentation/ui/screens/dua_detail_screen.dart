import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_share_text.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/duas_routes.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_detail_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_detail_body.dart';

/// One dua in full, with the rest of its category a step away.
///
/// Needs a [DuaDetailCubit] above it, loaded with the dua's id.
class DuaDetailScreen extends StatelessWidget {
  const DuaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'الدعاء',
      actions: const [_CopyAction(), _ShareAction()],
      slivers: [
        BlocBuilder<DuaDetailCubit, DuaDetailState>(
          builder: (context, state) {
            final cubit = context.read<DuaDetailCubit>();
            return switch (state) {
              DuaDetailLoading() => const UmmahLoadingSliver(count: 4),
              DuaDetailFailure(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: cubit.retry,
              ),
              DuaDetailNotFound() => const UmmahEmptySliver(
                title: 'لم نجد هذا الدعاء',
                subtitle: 'ربما حُذف أو تغيّر رقمه',
                icon: Icons.menu_book_outlined,
              ),
              DuaDetailLoaded() => SliverToBoxAdapter(
                child: DuaDetailBody(
                  state: state,
                  onPrevious: cubit.showPrevious,
                  onNext: cubit.showNext,
                  onOpenDua:
                      (id) => Navigator.of(context).pushNamed(
                        DuasRoutes.detail,
                        arguments: DuaDetailArgs(id),
                      ),
                ),
              ),
            };
          },
        ),
      ],
    );
  }
}

/// The dua shown, or null while there is none.
Dua? _shownDua(DuaDetailState state) => switch (state) {
  DuaDetailLoaded(:final dua) => dua,
  _ => null,
};

class _CopyAction extends StatelessWidget {
  const _CopyAction();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DuaDetailCubit, DuaDetailState, Dua?>(
      selector: _shownDua,
      builder:
          (context, dua) => AppIconButton(
            tooltip: 'نسخ الدعاء',
            icon: Icons.copy_rounded,
            onPressed:
                dua == null
                    ? null
                    : () => UmmahShare.copy(context, duaShareText(dua)),
          ),
    );
  }
}

class _ShareAction extends StatelessWidget {
  const _ShareAction();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DuaDetailCubit, DuaDetailState, Dua?>(
      selector: _shownDua,
      builder:
          (context, dua) => AppIconButton(
            tooltip: 'مشاركة الدعاء',
            icon: Icons.share_rounded,
            onPressed: dua == null ? null : () => _share(context, dua),
          ),
    );
  }

  Future<void> _share(BuildContext context, Dua dua) async {
    try {
      await UmmahShare.share(duaShareText(dua), subject: dua.title);
    } on PlatformException {
      if (context.mounted) showErrorSnackbar(context, 'تعذرت مشاركة الدعاء');
    }
  }
}
