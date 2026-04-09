part of 'detail_cubit.dart';

@immutable
sealed class DetailState {}

final class DetailInitial extends DetailState {}
final class DetailLoading extends DetailState {}
final class DetailSuccess extends DetailState {
  final List<AyahModel> ayahs;
  final String surahName;
  DetailSuccess(this.ayahs, this.surahName);
}
final class DetailError extends DetailState {
  final String message;
  DetailError(this.message);
}