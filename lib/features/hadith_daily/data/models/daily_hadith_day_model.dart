import 'package:mishkat_almasabih/core/data/models/new_daily_hadith_model.dart';

/// One planned day of "حديث اليوم", as kept on the device.
class DailyHadithDayModel {
  /// Days from 1 January 1970, as `epochDayOf` counts them.
  final int day;
  final NewDailyHadithModel hadith;

  const DailyHadithDayModel({required this.day, required this.hadith});

  factory DailyHadithDayModel.fromJson(Map<String, dynamic> json) =>
      DailyHadithDayModel(
        day: json['day'] as int,
        hadith: NewDailyHadithModel.fromJson(
          json['hadith'] as Map<String, dynamic>,
        ),
      );

  Map<String, dynamic> toJson() => {'day': day, 'hadith': hadith.toJson()};
}
