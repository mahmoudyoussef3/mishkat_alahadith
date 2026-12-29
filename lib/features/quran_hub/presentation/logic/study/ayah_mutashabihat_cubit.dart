import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/hub_study.dart';
import '../../../domain/usecases/quran_study_use_cases.dart';
import '../common/hub_load.dart';

class AyahMutashabihatCubit extends HubLoadCubit<MutashabihEntry?> {
  final GetAyahMutashabihatUseCase _getSimilar;
  final int _surah;
  final int _ayah;

  AyahMutashabihatCubit(this._getSimilar, this._surah, this._ayah);

  @override
  Future<ApiResult<MutashabihEntry?>> fetch() => _getSimilar(_surah, _ayah);
}
