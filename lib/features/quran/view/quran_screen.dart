import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../model/models/reciters.dart';
import '../model/models/surah_detail_model.dart';
import '../model/repos/quran_repo.dart';
import '../view_model/detail/detail_cubit.dart';
import '../view_model/surah/surah_cubit.dart';



class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SurahCubit()..getSurahs(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("القرآن الكريم"),
          centerTitle: true,
        ),
        body: BlocBuilder<SurahCubit, SurahState>(
          builder: (context, state) {
            if (state is SurahLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is SurahSuccess) {
              return ListView.builder(
                itemCount: state.surahs.length,
                itemBuilder: (context, index) {
                  final surah = state.surahs[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text("${surah.number}"),
                    ),
                    title: Text(
                      surah.name,
                      style: const TextStyle(
                        fontFamily: 'Amiri', // لو عندك خط عربي
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      "${surah.englishName} • ${surah.numberOfAyahs} آيات • ${surah.revelationType}",
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (_) => SurahDetailScreen(
                      //       surahNumber: surah.number,
                      //       surahName: surah.name,
                      //     ),
                      //   ),
                      // );
                    },
                  );
                },
              );
            }
            if (state is SurahError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}









