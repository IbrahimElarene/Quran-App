




import 'package:flutter/material.dart';

import '../../quran/view/quran_screen.dart';


class HomeScreen extends StatelessWidget {
  /// Callback to switch Bottom Nav tab without push
  /// 1=القرآن  2=الأذكار  3=المهام
  final void Function(int tabIndex) onTabChange;

  const HomeScreen({super.key, required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'زاد المسلم',
          style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.menu, color: Color(0xFF1B5E20)), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderBanner(),
            const SizedBox(height: 16),
            _buildFeaturesGrid(context),
            const SizedBox(height: 20),
            _buildAyahSection(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─────────────────── HEADER BANNER ───────────────────
  Widget _buildHeaderBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5C20), Color(0xFF2E8B3A), Color(0xFF56C16A)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -10, bottom: 0,
            child: Opacity(
              opacity: 0.18,
              child: SizedBox(width: 200, height: 130, child: CustomPaint(painter: MosquePainter())),
            ),
          ),
          Positioned(left: 50, top: 8,
              child: Text('✦', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.4)))),
          Positioned(left: 30, bottom: 20,
              child: Text('+', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w200, color: Colors.white.withOpacity(0.3)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text('السلام عليكم 🌙 إبهايم',
                        style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold, height: 1.3),
                        textDirection: TextDirection.rtl),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle),
                      child: const Icon(Icons.mosque, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('المنصورة، مصر',
                    style: TextStyle(color: Colors.white70, fontSize: 14), textDirection: TextDirection.rtl),
                const SizedBox(height: 14),
                Container(height: 1, color: Colors.white.withOpacity(0.2)),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('الوقت الحالي ع',
                      style: TextStyle(color: Colors.white60, fontSize: 12), textDirection: TextDirection.rtl),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        Text('العصر، 4:20 م',
                            style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                            textDirection: TextDirection.rtl),
                        SizedBox(height: 2),
                        Text('باقي ٣٥ دقيقة',
                            style: TextStyle(color: Colors.white70, fontSize: 13), textDirection: TextDirection.rtl),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18), shape: BoxShape.circle,
                        border: Border.all(color: Colors.white30, width: 1.5),
                      ),
                      child: const Icon(Icons.access_time_rounded, color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────── FEATURES GRID ───────────────────
  // القرآن(1)، الأذكار(2)، المهام(3) → يغيروا الـ tab مباشرة بدون push
  // باقي الـ features → Navigator.push عادي
  Widget _buildFeaturesGrid(BuildContext context) {
    final List<Map<String, dynamic>> features = [
      // ── Bottom Nav shortcuts (بدون back button) ──
      {
        'icon': Icons.auto_stories,
        'label': 'القرآن',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),

        'screen': const QuranScreen(),
      },
      {
        'icon': Icons.blur_circular_sharp,
        'label': 'الأذكار',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),
        'tabIndex': 2, // switch to الأذكار tab
      },
      {
        'icon': Icons.checklist_rounded,
        'label': 'المهام',
        'iconColor': const Color(0xFF2E7D32),
        'bgColor': const Color(0xFFE8F5E9),
        'hasCheck': true,
        'tabIndex': 3, // switch to المهام tab
      },
      // ── Push screens (عندهم back button) ──
      {
        'icon': Icons.explore_rounded,
        'label': 'القبلة',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),
       // 'screen': const QiblaScreen(),
      },
      {
        'icon': Icons.mosque_rounded,
        'label': 'أقرب مسجد',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),
        //'screen': const NearestMosqueScreen(),
      },
      {
        'icon': Icons.monetization_on_rounded,
        'label': 'الزكاة',
        'iconColor': const Color(0xFFE6A817),
        'bgColor': const Color(0xFFFFFDE7),
        //'screen': const ZakatScreen(),
      },
      {
        'icon': Icons.volunteer_activism_rounded,
        'label': 'الدعاء',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),
       // 'screen': const DuaaScreen(),
      },
      {
        'icon': Icons.touch_app_rounded,
        'label': 'التسبيح',
        'iconColor': const Color(0xFF1B5E20),
        'bgColor': const Color(0xFFE8F5E9),
        //'screen': const TasbihScreen(),
      },
      {
        'icon': Icons.calendar_month_rounded,
        'label': 'النقويم',
        'iconColor': const Color(0xFFE6A817),
        'bgColor': const Color(0xFFFFFDE7),
        'hasCheck': true,
        //'screen': const CalendarScreen(),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: features.length,
        itemBuilder: (context, index) => _buildFeatureCard(context, features[index]),
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, Map<String, dynamic> item) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1.5,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        splashColor: const Color(0xFF1B5E20).withOpacity(0.08),
        highlightColor: const Color(0xFF1B5E20).withOpacity(0.04),
        onTap: () {
          // إذا عنده tabIndex → switch tab بدون push (مفيش back button)
          if (item['tabIndex'] != null) {
            onTabChange(item['tabIndex'] as int);
          }
          // إذا عنده screen → push عادي (عنده back button)
          else if (item['screen'] != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => item['screen'] as Widget),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: item['bgColor'] as Color, shape: BoxShape.circle),
                    child: Icon(item['icon'] as IconData, color: item['iconColor'] as Color, size: 26),
                  ),
                  if (item['hasCheck'] == true)
                    Positioned(
                      right: -3, bottom: -3,
                      child: Container(
                        width: 18, height: 18,
                        decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: Colors.white, size: 11),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                item['label'] as String,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF2B2B2B), height: 1.2),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────── AYAH SECTION ───────────────────
  Widget _buildAyahSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('✨', style: TextStyle(fontSize: 18)),
              SizedBox(width: 10),
              Text('آية اليوم',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                  textDirection: TextDirection.rtl),
              SizedBox(width: 10),
              Text('✨', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Container(height: 1, decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.transparent, const Color(0xFFD4AF37).withOpacity(0.5)])))),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.star_rounded, color: Color(0xFFD4AF37), size: 14)),
            Expanded(child: Container(height: 1, decoration: BoxDecoration(
                gradient: LinearGradient(colors: [const Color(0xFFD4AF37).withOpacity(0.5), Colors.transparent])))),
          ]),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 3))],
            ),
            child: Column(children: [
              const Text('﴿', style: TextStyle(fontSize: 26, color: Color(0xFFD4AF37), height: 1)),
              const SizedBox(height: 8),
              const Text(
                'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
                style: TextStyle(fontSize: 26, color: Color(0xFF1B1B1B), height: 1.9, fontWeight: FontWeight.w500),
                textDirection: TextDirection.rtl, textAlign: TextAlign.center,
              ),
              const Text('﴾', style: TextStyle(fontSize: 26, color: Color(0xFFD4AF37), height: 1)),
              const SizedBox(height: 6),
              const Text('سورة الشرح • آية ٦',
                  style: TextStyle(fontSize: 12, color: Colors.grey), textDirection: TextDirection.rtl),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0,
                    ),
                    child: const Text('مشاركة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2E7D32),
                      side: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('تفسير', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
                  ),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

// ─────────────────── MOSQUE PAINTER ───────────────────
class MosquePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, size.height * 0.55);
    path.lineTo(size.width * 0.92, size.height * 0.55);
    path.lineTo(size.width * 0.92, size.height * 0.25);
    path.quadraticBezierTo(size.width * 0.885, size.height * 0.08, size.width * 0.855, size.height * 0.15);
    path.lineTo(size.width * 0.835, size.height * 0.25);
    path.lineTo(size.width * 0.835, size.height * 0.55);
    path.lineTo(size.width * 0.65, size.height * 0.55);
    path.quadraticBezierTo(size.width * 0.5, 0, size.width * 0.35, size.height * 0.55);
    path.lineTo(size.width * 0.165, size.height * 0.55);
    path.lineTo(size.width * 0.165, size.height * 0.25);
    path.quadraticBezierTo(size.width * 0.115, size.height * 0.08, size.width * 0.085, size.height * 0.15);
    path.lineTo(size.width * 0.065, size.height * 0.25);
    path.lineTo(size.width * 0.065, size.height * 0.55);
    path.lineTo(0, size.height * 0.55);
    path.close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
























