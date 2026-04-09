
class AyahModel {
  final int numberInSurah;
  final String text;
  final String? audio;
  final String? translation;

  AyahModel({
    required this.numberInSurah,
    required this.text,
    this.audio,
    this.translation,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json, {String? translation}) {
    return AyahModel(
      numberInSurah: json['numberInSurah'],
      text: json['text'],
      audio: json['audio'],
      translation: translation,
    );
  }
}