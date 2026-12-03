import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/name_detail/name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/name_detail_body.dart';

/// One name in full, loaded by its number. Needs a [NameDetailCubit] above
/// it.
class NameDetailScreen extends StatelessWidget {
  const NameDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'معنى الاسم',
      actions: const [_ShareActions()],
      slivers: [
        BlocBuilder<NameDetailCubit, NameDetailState>(
          builder: (context, state) {
            final cubit = context.read<NameDetailCubit>();
            return switch (_shown(state)) {
              final name? => SliverToBoxAdapter(
                child: NameDetailBody(
                  name: name,
                  onOpen: (ref) => cubit.load(ref.id),
                ),
              ),
              null when state is NameDetailFailure => UmmahErrorSliver(
                message: state.message,
                onRetry: cubit.retry,
              ),
              null => const UmmahLoadingSliver(count: 4),
            };
          },
        ),
      ],
    );
  }
}

/// The name to show: the loaded one, or the list's copy while it loads.
IslamicName? _shown(NameDetailState state) => switch (state) {
  NameDetailLoaded(:final name) => name,
  NameDetailLoading(:final preview) => preview,
  NameDetailFailure() => null,
};

class _ShareActions extends StatelessWidget {
  const _ShareActions();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NameDetailCubit, NameDetailState, IslamicName?>(
      selector: _shown,
      builder: (context, name) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconButton(
              icon: Icons.copy_outlined,
              tooltip: 'نسخ',
              variant: AppIconButtonVariant.ghost,
              onPressed:
                  name == null
                      ? null
                      : () =>
                          UmmahShare.copy(context, NameLabels.shareText(name)),
            ),
            AppIconButton(
              icon: Icons.share_outlined,
              tooltip: 'مشاركة',
              variant: AppIconButtonVariant.ghost,
              onPressed:
                  name == null
                      ? null
                      : () => UmmahShare.share(
                        NameLabels.shareText(name),
                        subject: name.arabic,
                      ),
            ),
          ],
        );
      },
    );
  }
}
