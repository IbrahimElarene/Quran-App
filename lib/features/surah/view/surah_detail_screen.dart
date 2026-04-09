import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/models/reciters.dart';
import '../model/models/surah_detail_model.dart';
import '../model/repos/surah_repo.dart';
import '../view_model/detail/detail_cubit.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';
class SurahDetailScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const SurahDetailScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  // ✅ Logic unchanged
  final AudioPlayer _player = AudioPlayer();
  int? _playingIndex;
  Reciter _selectedReciter = reciters[0];
  late DetailCubit _cubit;
  Map<int, Color> _favorites = {};

  @override
  void initState() {
    super.initState();
    _cubit = DetailCubit();
    _loadSurah();
  }

  void _loadSurah() {
    _cubit.getSurahDetail(
      widget.surahNumber,
      widget.surahName,
      _selectedReciter.identifier,
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _playAudio(String url, int index) async {
    if (_playingIndex == index) {
      await _player.stop();
      await _player.play(UrlSource(url));
    } else {
      await _player.stop();
      await _player.play(UrlSource(url));
      setState(() => _playingIndex = index);
      _player.onPlayerComplete.listen((_) {
        _playNext();
      });
    }
  }

  void _playNext() {
    final s = _cubit.state;
    if (s is DetailSuccess && _playingIndex != null) {
      final next = _playingIndex! + 1;
      if (next < s.ayahs.length && s.ayahs[next].audio != null) {
        _playAudio(s.ayahs[next].audio!, next);
      }
    }
  }

  // ✅ UI Updated to Quranic Style inside build and helper methods
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        // لون ورق المصحف الحقيقي (بيج هادئ)
        backgroundColor: const Color(0xFFFBF4E2),
        bottomSheet: _playingIndex != null ? _buildAudioPlayer() : null,
        appBar: AppBar(
          backgroundColor: const Color(0xFF2E5A27), // أخضر غامق ملكي
          foregroundColor: Colors.white,
          title: Text(
            widget.surahName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Amiri'),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) {
            if (state is DetailLoading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF2E5A27)));
            }
            if (state is DetailSuccess) {
              return Container(
                margin: const EdgeInsets.all(10),
                // برواز الصفحة
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF8B6B23), width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF8B6B23), width: 1),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 12,
                      right: 12,
                      top: 20,
                      bottom: _playingIndex != null ? 140 : 20,
                    ),
                    child: Column(
                      children: [
                        // البسملة بتنسيق فخم
                        if (widget.surahNumber != 9)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 25),
                            child: Text(
                              "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Amiri',
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        // النص القرآني المسترسل
                        _buildQuranicPage(state.ayahs),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (state is DetailError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  // ✅ تحويل النص القرآني إلى شكل صفحة حقيقية مسترسلة
  Widget _buildQuranicPage(List<AyahModel> ayahs) {
    return Text.rich(
      TextSpan(
        children: ayahs.map((ayah) {
          final isPlaying = _playingIndex == ayah.numberInSurah - 1;
          final favColor = _favorites[ayah.numberInSurah];

          return TextSpan(
            children: [
              TextSpan(
                text: "${ayah.text} ",
                style: TextStyle(
                  fontSize: 24,
                  height: 2.3,
                  fontFamily: 'Amiri',
                  color: Colors.black.withOpacity(0.85),
                  backgroundColor: isPlaying
                      ? Colors.green.withOpacity(0.2)
                      : (favColor != null ? favColor.withOpacity(0.2) : null),
                ),
                recognizer: TapGestureRecognizer()..onTap = () => _showAyahOptions(context, ayah),
              ),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: GestureDetector(
                  onTap: () => _showAyahOptions(context, ayah),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    // زخرفة رقم الآية
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF8B6B23), width: 1.5),
                    ),
                    child: Text(
                      "${ayah.numberInSurah}",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E5A27),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
  }

  // --- بقية الـ Logic (Show Modal Bottom Sheets) كما هي بدون أي تغيير في الوظائف ---

  void _showAyahOptions(BuildContext context, AyahModel ayah) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    ayah.text.length > 60 ? "${ayah.text.substring(0, 60)}..." : ayah.text,
                    textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 16, height: 1.8),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.menu_book, color: Colors.brown),
                  title: const Text("التفسير", textAlign: TextAlign.right),
                  onTap: () { Navigator.pop(context); _showTafseer(context, ayah); },
                ),
                ListTile(
                  leading: const Icon(Icons.translate, color: Colors.blue),
                  title: const Text("الترجمة", textAlign: TextAlign.right),
                  onTap: () { Navigator.pop(context); _showTranslation(context, ayah); },
                ),
                ListTile(
                  leading: Icon(_playingIndex == ayah.numberInSurah - 1 ? Icons.pause_circle : Icons.play_circle, color: Colors.green),
                  title: const Text("الاستماع للآية", textAlign: TextAlign.right),
                  onTap: () {
                    Navigator.pop(context);
                    if (ayah.audio != null) { _playAudio(ayah.audio!, ayah.numberInSurah - 1); }
                  },
                ),
                ListTile(
                  leading: Icon(_favorites.containsKey(ayah.numberInSurah) ? Icons.bookmark : Icons.bookmark_border,
                      color: _favorites[ayah.numberInSurah] ?? Colors.orange),
                  title: Text(_favorites.containsKey(ayah.numberInSurah) ? "إزالة من المفضلة" : "أضف للمفضلة", textAlign: TextAlign.right),
                  onTap: () {
                    Navigator.pop(context);
                    if (_favorites.containsKey(ayah.numberInSurah)) {
                      setState(() => _favorites.remove(ayah.numberInSurah));
                    } else { _showColorPicker(context, ayah); }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.share, color: Colors.teal),
                  title: const Text("نشر", textAlign: TextAlign.right),
                  onTap: () {
                    Navigator.pop(context);
                    Share.share("${ayah.text}\n\n[${widget.surahName} - آية ${ayah.numberInSurah}]");
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTranslation(BuildContext context, AyahModel ayah) {
    String selectedLang = 'English';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              expand: false, initialChildSize: 0.75, maxChildSize: 0.95, minChildSize: 0.4,
              builder: (_, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.text_fields, size: 24),
                          const Text("الترجمة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_forward)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _langButton('English', selectedLang, () => setModalState(() => selectedLang = 'English')),
                          const SizedBox(width: 8),
                          _langButton('Indonesia', selectedLang, () => setModalState(() => selectedLang = 'Indonesia')),
                        ],
                      ),
                    ),
                    const Divider(height: 20),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: const Color(0xFFF5F0E8), borderRadius: BorderRadius.circular(12)),
                            child: Text(ayah.text, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, height: 2)),
                          ),
                          const SizedBox(height: 16),
                          Text(selectedLang == 'English' ? (ayah.translation ?? "لا توجد ترجمة") : "Terjemahan tidak tersedia",
                              textAlign: TextAlign.left, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 16, height: 1.8, color: Colors.grey.shade800)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _langButton(String lang, String selected, VoidCallback onTap) {
    final isSelected = lang == selected;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: isSelected ? Colors.brown.shade400 : Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
        child: Text(lang, style: TextStyle(color: isSelected ? Colors.white : Colors.black)),
      ),
    );
  }

  void _showTafseer(BuildContext context, AyahModel ayah) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false, initialChildSize: 0.75, maxChildSize: 0.95, minChildSize: 0.4,
          builder: (_, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.text_fields, size: 24),
                      const Text("التفسير", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_forward)),
                    ],
                  ),
                ),
                const Divider(height: 20),
                Expanded(
                  child: FutureBuilder<String>(
                    future: SurahRepoApi.getTafseer(widget.surahNumber, ayah.numberInSurah),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.brown));
                      final tafseer = snapshot.data ?? "لا يوجد تفسير";
                      return ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: const Color(0xFFF5F0E8), borderRadius: BorderRadius.circular(12)),
                            child: Text(ayah.text, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, height: 2)),
                          ),
                          const SizedBox(height: 12),
                          Text(tafseer, textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 2, color: Color(0xFF3E2723))),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showColorPicker(BuildContext context, AyahModel ayah) {
    final colors = [Colors.green, Colors.red, Colors.blue, Colors.yellow, Colors.purple];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(ayah.text.length > 80 ? "${ayah.text.substring(0, 80)}..." : ayah.text,
                  textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18, height: 1.8)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text("لون الآية", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 16),
                  ...colors.map((color) => GestureDetector(
                    onTap: () { setState(() => _favorites[ayah.numberInSurah] = color); Navigator.pop(context); },
                    child: Container(
                      margin: const EdgeInsets.only(left: 8), width: 40, height: 40,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.star, color: Colors.white, size: 20),
                    ),
                  )),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAudioPlayer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E6D3),
        border: Border(top: BorderSide(color: Colors.brown.shade200)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(onTap: () async { await _player.stop(); setState(() => _playingIndex = null); }, child: const Icon(Icons.close, size: 22)),
              const Icon(Icons.timer_outlined, size: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.brown.shade200)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Reciter>(
                        isExpanded: true, value: _selectedReciter,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                        style: const TextStyle(fontSize: 13, color: Colors.black),
                        items: reciters.map((r) => DropdownMenuItem(value: r, child: Text(r.name))).toList(),
                        onChanged: (r) async {
                          if (r != null) {
                            await _player.stop();
                            setState(() { _selectedReciter = r; });
                            _loadSurah();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const Icon(Icons.settings_outlined, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Icon(Icons.repeat, size: 24),
              IconButton(onPressed: () async {
                final s = _cubit.state;
                if (s is DetailSuccess && _playingIndex != null && _playingIndex! > 0) {
                  _playAudio(s.ayahs[_playingIndex! - 1].audio!, _playingIndex! - 1);
                }
              }, icon: const Icon(Icons.skip_previous, size: 30)),
              StreamBuilder<PlayerState>(
                stream: _player.onPlayerStateChanged,
                builder: (context, snapshot) {
                  final isPlaying = snapshot.data == PlayerState.playing;
                  return GestureDetector(
                    onTap: () async { isPlaying ? await _player.pause() : await _player.resume(); setState(() {}); },
                    child: Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.brown.shade300, shape: BoxShape.circle),
                        child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 28)),
                  );
                },
              ),
              IconButton(onPressed: () => _playNext(), icon: const Icon(Icons.skip_next, size: 30)),
              const Text("1.0x", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}