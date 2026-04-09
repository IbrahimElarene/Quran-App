import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../model/models/surah_detail_model.dart';
import '../../model/repos/surah_repo.dart';

part 'detail_state.dart';

class DetailCubit extends Cubit<DetailState> {
  DetailCubit() : super(DetailInitial());

  Future<void> getSurahDetail(int number, String surahName, String reciterIdentifier) async {
    emit(DetailLoading());
    try {
      final ayahs = await SurahRepoApi.getSurahDetail(number, reciterIdentifier);
      emit(DetailSuccess(ayahs, surahName));
    } catch (e) {
      emit(DetailError(e.toString()));
    }
  }
}
