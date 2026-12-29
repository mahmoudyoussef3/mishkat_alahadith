import 'package:mishkat_almasabih/core/notification/notification_toggle/notification_toggle_cubit.dart';

import '../../../domain/usecases/collection_reminder_use_cases.dart';

/// The switch for the reminders that suggest a curated collection at its
/// time.
class CollectionRemindersCubit extends NotificationToggleCubit {
  static const String enabledMessage =
      'سنذكّرك بسورة الكهف يوم الجمعة، وبسور الصباح وقبل النوم كل يوم';
  static const String disabledMessage = 'تم إيقاف تذكير المجموعات المختارة';

  CollectionRemindersCubit(
    GetCollectionRemindersEnabledUseCase getEnabled,
    SetCollectionRemindersEnabledUseCase setEnabled,
  ) : super(
        isEnabled: getEnabled.call,
        setEnabled: setEnabled.call,
        enabledMessage: enabledMessage,
        disabledMessage: disabledMessage,
      );
}
