import 'package:mishkat_almasabih/core/errors/failures.dart';

/// The Arabic message a failed hadith explorer read is shown with.
///
/// [Failure.message] is already Arabic; the service's own refusals come in
/// English, so the documented ones get a message of their own.
String hadithFailureMessage(Failure failure) => switch (failure) {
  ServerFailure(statusCode: 400) =>
    'تعذّر تنفيذ الطلب بهذه المدخلات، راجع كلمات البحث أو الكتاب المختار',
  ServerFailure(statusCode: 404) => 'لم نجد المطلوب في هذا الكتاب',
  ServerFailure(statusCode: 429) =>
    'طلبات كثيرة في وقت قصير، انتظر قليلاً ثم أعد المحاولة',
  _ => failure.message,
};
