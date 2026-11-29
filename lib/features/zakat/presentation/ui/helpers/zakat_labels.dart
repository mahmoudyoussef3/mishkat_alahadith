import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_form.dart';

/// The Arabic labels of the calculator.
abstract final class ZakatLabels {
  static String field(ZakatField field) => switch (field) {
    ZakatField.cash => 'النقود والمدخرات',
    ZakatField.goldGrams => 'الذهب (بالغرام)',
    ZakatField.silverGrams => 'الفضة (بالغرام)',
    ZakatField.stocks => 'الأسهم والصكوك',
    ZakatField.businessGoods => 'عروض التجارة',
    ZakatField.otherInvestments => 'استثمارات أخرى',
    ZakatField.liabilities => 'الديون المستحقة عليك',
    ZakatField.goldPrice => 'سعر غرام الذهب',
    ZakatField.silverPrice => 'سعر غرام الفضة',
  };

  static String? hint(ZakatField field) => switch (field) {
    ZakatField.cash => 'نقداً وفي الحسابات البنكية',
    ZakatField.goldGrams => 'السبائك والحلي المدّخرة',
    ZakatField.silverGrams => 'السبائك والحلي المدّخرة',
    ZakatField.businessGoods => 'قيمة البضائع المعدّة للبيع',
    ZakatField.liabilities => 'تُخصم من المال قبل الحساب',
    ZakatField.goldPrice ||
    ZakatField.silverPrice => 'اتركه فارغاً للسعر الحالي',
    ZakatField.stocks || ZakatField.otherInvestments => null,
  };

  static String amountError(AmountError error) => switch (error) {
    AmountError.required => 'أدخل القيمة',
    AmountError.invalidFormat => 'أدخل أرقاماً فقط مع فاصلة عشرية واحدة',
    AmountError.negative => 'لا يقبل قيمة سالبة',
    AmountError.notPositive => 'يجب أن تكون القيمة أكبر من صفر',
    AmountError.tooLarge => 'القيمة كبيرة جداً',
  };
}
