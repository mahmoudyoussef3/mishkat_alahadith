import '../../domain/repos/quran_listening_activity_repo.dart';
import '../datasources/quran_listening_activity_datasource.dart';

class QuranListeningActivityRepoImpl implements QuranListeningActivityRepo {
  final QuranListeningActivityDataSource _source;

  QuranListeningActivityRepoImpl(this._source);

  @override
  Stream<bool> get isListening => _source.isListening;
}
