import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../model/models/surah_model.dart';
import '../../model/repos/quran_repo.dart';

part 'surah_state.dart';

class SurahCubit extends Cubit<SurahState> {
  SurahCubit() : super(SurahInitial());
  Future<void> getSurahs() async {
    emit(SurahLoading());
    try {
      final surahs = await QuranApi.getSurahs();
      emit(SurahSuccess(surahs));
    } catch (e) {
      emit(SurahError(e.toString()));
    }
  }
}
