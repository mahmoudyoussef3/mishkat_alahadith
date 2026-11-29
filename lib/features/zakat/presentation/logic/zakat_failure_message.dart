import 'package:mishkat_almasabih/core/errors/failures.dart';

/// The Arabic message for a failed zakat calculation: a 400 means the API
/// refused the amounts, anything else has its own message.
String zakatFailureMessage(Failure failure) => switch (failure) {
  ServerFailure(statusCode: 400) =>
    'تعذّر الحساب: تأكد أن كل المبالغ أرقام موجبة بلا فواصل أو رموز.',
  _ => failure.message,
};
