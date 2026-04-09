import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/surah_detail_model.dart';

abstract class SurahRepoApi {



  static Future<List<AyahModel>> getSurahDetail(int number, String reciterIdentifier) async {
    final results = await Future.wait([
      http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$number/$reciterIdentifier')), // ✅ الشيخ هنا
      http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$number/en.asad')),
    ]);

    final arabicData = jsonDecode(results[0].body)['data']['ayahs'] as List;
    final englishData = jsonDecode(results[1].body)['data']['ayahs'] as List;

    return List.generate(arabicData.length, (i) {
      return AyahModel.fromJson(
        arabicData[i],
        translation: englishData[i]['text'],
      );
    });
  }

  static Future<String> getTafseer(int surahNumber, int ayahNumber) async {
    Uri url = Uri.parse(
      'https://api.alquran.cloud/v1/ayah/$surahNumber:$ayahNumber/ar.muyassar',
    );
    var response = await http.get(url);
    var json = jsonDecode(response.body);
    return json['data']['text'] ?? "لا يوجد تفسير";
  }
}