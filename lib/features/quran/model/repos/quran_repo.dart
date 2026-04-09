import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/surah_detail_model.dart';
import '../models/surah_model.dart';


abstract class QuranApi {
  static Future<List<SurahModel>> getSurahs() async {
    Uri url = Uri.parse('https://api.alquran.cloud/v1/surah');
    var response = await http.get(url);
    var json = jsonDecode(response.body);
    List data = json['data'];
    return data.map((s) => SurahModel.fromJson(s)).toList();
  }


}