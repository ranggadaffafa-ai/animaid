import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.init(); 
  runApp(const AnimaidApp());
}

/* --- AUDIO ENGINE --- */
final AudioPlayer sfxPlayer = AudioPlayer();
final AudioPlayer bgmPlayer = AudioPlayer();
String? currentBgmTrack;

// Perbaikan: Menambahkan stop() agar sfx tidak tumpang tindih dan pasti bunyi
void playSfx(String fileName) async {
  await sfxPlayer.stop(); 
  await sfxPlayer.play(AssetSource(fileName));
}

void playBgm(String fileName) async {
  if (currentBgmTrack == fileName) return;
  currentBgmTrack = fileName;
  await bgmPlayer.stop();
  await bgmPlayer.setReleaseMode(ReleaseMode.loop);
  await bgmPlayer.play(AssetSource(fileName));
}

/* --- STATE & STORAGE --- */
class AppState {
  static late SharedPreferences _prefs;
  static ValueNotifier<String> userName = ValueNotifier("Sobat");
  static int xp = 0;
  static List<String> badges = [];
  static Map<String, int> unlockedLevels = {"7-10": 1, "11-15": 1, "16+": 1};
  static bool hasParentalConsent = false;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    userName.value = _prefs.getString('userName') ?? "Sobat";
    xp = _prefs.getInt('xp') ?? 0;
    badges = _prefs.getStringList('badges') ?? [];
    hasParentalConsent = _prefs.getBool('hasParentalConsent') ?? false;
    String? levelsJson = _prefs.getString('unlockedLevels');
    if (levelsJson != null) {
      unlockedLevels = Map<String, int>.from(json.decode(levelsJson));
    }
  }

  static Future<void> saveData() async {
    await _prefs.setString('userName', userName.value);
    await _prefs.setInt('xp', xp);
    await _prefs.setStringList('badges', badges);
    await _prefs.setBool('hasParentalConsent', hasParentalConsent);
    await _prefs.setString('unlockedLevels', json.encode(unlockedLevels));
  }

  static void addXp(int amount) {
    xp += amount;
    saveData();
  }
}

/* --- THEME --- */
ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class AnimaidApp extends StatefulWidget {
  const AnimaidApp({super.key});
  @override
  State<AnimaidApp> createState() => _AnimaidAppState();
}

class _AnimaidAppState extends State<AnimaidApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    bgmPlayer.dispose();
    sfxPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) bgmPlayer.pause();
    else if (state == AppLifecycleState.resumed) bgmPlayer.resume();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: true,
            primarySwatch: Colors.green,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
            fontFamily: 'Baloo 2',
          ),
          home: AppState.hasParentalConsent ? const MainNavigation() : const ParentalConsentScreen(),
        );
      },
    );
  }
}

/* --- PARENTAL CONSENT --- */
class ParentalConsentScreen extends StatelessWidget {
  const ParentalConsentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.family_restroom, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text("Izin Orang Tua", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("Aplikasi ini memerlukan izin orang tua untuk menyimpan data progres anak.", textAlign: TextAlign.center),
            const SizedBox(height: 30),
            DuoButton(text: "SAYA ORANG TUA (IZINKAN)", onPressed: () {
              AppState.hasParentalConsent = true;
              AppState.saveData();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavigation()));
            }),
          ],
        ),
      ),
    );
  }
}

/* --- MAIN NAVIGATION --- */
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [StartScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.green,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profil"),
        ],
      ),
    );
  }
}

/* --- REUSABLE BUTTON --- */
class DuoButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final bool isSecondary;

  const DuoButton({super.key, required this.text, this.onPressed, this.color = Colors.green, this.isSecondary = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: isSecondary
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey.shade300, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(text.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(text.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
    );
  }
}

/* --- START SCREEN --- */
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  String selectedEmotion = "";
  @override
  void initState() { super.initState(); playBgm('bgm1.mp3'); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            playBgm('bgm1.mp3');
          })
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            ValueListenableBuilder<String>(
              valueListenable: AppState.userName,
              builder: (context, name, child) {
                return Text("HALO, ${name.toUpperCase()}!", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green));
              },
            ),
            const Text("ANIMAID", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.green, letterSpacing: 2)),
            const SizedBox(height: 20),
            Image.asset('assets/maskot1.png', height: 180, errorBuilder: (c,e,s) => const Icon(Icons.face, size: 100, color: Colors.green)),
            const SizedBox(height: 30),
            const Text("Gimana kabarmu hari ini?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ["😄", "🙂", "😐", "😢"].map((e) => GestureDetector(
                onTap: () => setState(() => selectedEmotion = e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selectedEmotion == e ? Colors.green.shade50 : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: selectedEmotion == e ? Colors.green : Colors.grey.shade300, width: 3),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 35)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 40),
            DuoButton(text: "MULAI!", onPressed: selectedEmotion.isEmpty ? null : () async {
              playSfx('mulai.aac');
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AgeSelectScreen()));
              playBgm('bgm1.mp3');
            }),
          ],
        ),
      ),
    );
  }
}

/* --- PROFIL --- */
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() { super.initState(); playBgm('bgm1.mp3'); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Pahlawan"), elevation: 0, backgroundColor: Colors.transparent, foregroundColor: Colors.green),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(alignment: Alignment.bottomRight, children: [
              const CircleAvatar(radius: 50, backgroundColor: Colors.green, child: Icon(Icons.person, size: 60, color: Colors.white)),
              IconButton(
                onPressed: () {
                  TextEditingController c = TextEditingController(text: AppState.userName.value);
                  showDialog(context: context, builder: (ctx) => AlertDialog(
                    title: const Text("Ganti Nama"),
                    content: TextField(controller: c),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
                      TextButton(onPressed: () {
                        AppState.userName.value = c.text;
                        AppState.saveData();
                        Navigator.pop(ctx);
                        setState(() {});
                      }, child: const Text("Simpan"))
                    ],
                  ));
                }, 
                icon: const CircleAvatar(radius: 15, backgroundColor: Colors.orange, child: Icon(Icons.edit, size: 15, color: Colors.white))
              )
            ]),
            const SizedBox(height: 16),
            ValueListenableBuilder<String>(
              valueListenable: AppState.userName,
              builder: (context, name, child) {
                return Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
              }
            ),
            Text("${AppState.xp} XP", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(height: 40),
            const Align(alignment: Alignment.centerLeft, child: Text("Badge Kamu", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),
            AppState.badges.isEmpty 
              ? const Text("Belum ada badge. Selesaikan tantangan!", style: TextStyle(color: Colors.grey))
              : Wrap(spacing: 8, children: AppState.badges.map((b) => Chip(label: Text(b), backgroundColor: Colors.orange.shade100)).toList()),
          ],
        ),
      ),
    );
  }
}

/* --- PILIH USIA --- */
class AgeSelectScreen extends StatefulWidget {
  const AgeSelectScreen({super.key});
  @override State<AgeSelectScreen> createState() => _AgeSelectScreenState();
}
class _AgeSelectScreenState extends State<AgeSelectScreen> {
  @override void initState() { super.initState(); playBgm('bgm2.mp3'); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pilih Usia")),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        _ageBtn(context, "🧒 7 – 10 TAHUN", "7-10"),
        const SizedBox(height: 12),
        _ageBtn(context, "👦 11 – 15 TAHUN", "11-15"),
        const SizedBox(height: 12),
        _ageBtn(context, "👨 16+ TAHUN", "16+"),
      ])),
    );
  }
  Widget _ageBtn(BuildContext ctx, String t, String k) => DuoButton(text: t, isSecondary: true, onPressed: () async {
    await Navigator.push(ctx, MaterialPageRoute(builder: (_) => ModuleHubScreen(ageGroup: k)));
    playBgm('bgm2.mp3');
  });
}

/* --- HUB MODUL --- */
class ModuleHubScreen extends StatefulWidget {
  final String ageGroup;
  const ModuleHubScreen({super.key, required this.ageGroup});
  @override State<ModuleHubScreen> createState() => _ModuleHubScreenState();
}
class _ModuleHubScreenState extends State<ModuleHubScreen> {
  @override void initState() { super.initState(); playBgm('bgm2.mp3'); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Modul ${widget.ageGroup} Tahun")),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        DuoButton(text: "📖 Baca Materi", isSecondary: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LearningModuleScreen(ageGroup: widget.ageGroup)))),
        const SizedBox(height: 16),
        DuoButton(text: "📚 Kamus Visual", isSecondary: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => KamusFullPage(ageGroup: widget.ageGroup)))),
        const SizedBox(height: 16),
        DuoButton(text: "🎯 Tantangan Kuis", onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => LevelSelectScreen(ageGroup: widget.ageGroup)));
          if (res == true) setState(() {});
        }),
      ])),
    );
  }
}

/* --- KAMUS VISUAL --- */
class KamusFullPage extends StatefulWidget {
  final String ageGroup;
  const KamusFullPage({super.key, required this.ageGroup});
  @override State<KamusFullPage> createState() => _KamusFullPageState();
}
class _KamusFullPageState extends State<KamusFullPage> {
  @override void initState() { super.initState(); playBgm('bgm3.mp3'); }
  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> data = [];
    if (widget.ageGroup == "7-10") {
      data = [
        {"t": "Epidermis", "d": "Lapisan luar kulit yang melindungi dari kuman.", "img": "assets/kulit.png"},
        {"t": "Sabun", "d": "Gunakan untuk membersihkan sekitar luka.", "img": "assets/toolsabun.png"},
        {"t": "Plester", "d": "Menutup luka kecil agar tetap bersih.", "img": "assets/toolplester.png"},
        {"t": "Air Mengalir", "d": "Cara terbaik membilas kuman dari luka.", "img": "assets/toolair.png"},
      ];
    } else if (widget.ageGroup == "11-15") {
      data = [
        {"t": "Benda Menancap", "d": "Jangan dicabut! Cabut benda bisa picu darah deras.", "img": "assets/lukasobek.png"},
        {"t": "Patah Tulang", "d": "Gunakan bidai untuk menahan posisi tulang.", "img": "assets/toolbidai.png"},
        {"t": "Validasi", "d": "Mengakui perasaan teman (Contoh: 'Wajar jika takut').", "img": "assets/orangsedih.png"},
        {"t": "Airway", "d": "Jalur napas yang harus bersih dari sumbatan.", "img": "assets/orangp3k.png"},
      ];
    } else {
      data = [
        {"t": "Tourniquet", "d": "Alat penghenti darah arteri di tangan/kaki.", "img": "assets/toolbidai.png"},
        {"t": "DRSCAB", "d": "Danger, Response, Shout, Circulation, Airway, Breathing.", "img": "assets/toolambulans.png"},
        {"t": "Safety Plan", "d": "Rencana keselamatan untuk risiko kesehatan mental.", "img": "assets/maskot2.png"},
        {"t": "Luka Bakar", "d": "Dinginkan dengan air mengalir minimal 10-20 menit.", "img": "assets/kulit.png"},
      ];
    }
    return Scaffold(
      appBar: AppBar(title: Text("Kamus Visual ${widget.ageGroup}")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (c, i) => Card(
          elevation: 2, margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            leading: Image.asset(data[i]['img']!, width: 50, height: 50, errorBuilder: (c,e,s)=>const Icon(Icons.image)),
            title: Text(data[i]['t']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(data[i]['d']!),
          ),
        ),
      ),
    );
  }
}

/* --- MATERI BELAJAR --- */
class LearningModuleScreen extends StatefulWidget {
  final String ageGroup;
  const LearningModuleScreen({super.key, required this.ageGroup});
  @override State<LearningModuleScreen> createState() => _LearningModuleScreenState();
}
class _LearningModuleScreenState extends State<LearningModuleScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  List<Map<String, String>> slides = [];

  @override void initState() {
    super.initState();
    playBgm('bgm3.mp3');
    if (widget.ageGroup == "7-10") {
      slides = [
        {"t": "Anatomi Kulit", "d": "Kulitmu punya 3 lapis. Yang paling luar namanya EPIDERMIS. Lapisan ini menjaga kuman tidak masuk.", "img": "assets/kulit.png"},
        {"t": "Mimisan", "d": "Jangan tengadah! Condongkan badan ke depan dan pencet hidung selama 10 menit tanpa henti.", "img": "assets/orangmimis.png"},
        {"t": "Mencuci Luka", "d": "Gunakan air mengalir untuk membuang kotoran. Jangan ditiup karena mulut mengandung kuman.", "img": "assets/toolsabun.png"},
        {"t": "Luka Bakar Kecil", "d": "Segera siram air keran yang sejuk. Jangan pakai pasta gigi atau mentega ya!", "img": "assets/kulit.png"},
      ];
    } else if (widget.ageGroup == "11-15") {
      slides = [
        {"t": "Protokol ABCD", "d": "Airway (Jalur Napas), Breathing (Napas), Circulation (Darah), Disability. Prioritaskan jalur napas!", "img": "assets/orangp3k.png"},
        {"t": "Benda Menancap", "d": "JANGAN CABUT! Benda yang menancap membantu menyumbat pendarahan di dalam. Cukup stabilkan posisinya.", "img": "assets/lukasobek.png"},
        {"t": "Empati & Validasi", "d": "Saat teman takut, jangan katakan 'Jangan takut'. Katakan 'Wajar kalau kamu takut, aku di sini membantumu'.", "img": "assets/orangsedih.png"},
        {"t": "Patah Tulang", "d": "Pasang bidai (kayu datar) di antara tulang yang patah untuk mencegah pergerakan yang memperparah nyeri.", "img": "assets/toolbidai.png"},
      ];
    } else {
      slides = [
        {"t": "Sistem DRSCAB", "d": "Danger (Bahaya), Response (Respon), Shout (Panggil), Circulation, Airway, Breathing. Cek bahaya dulu sebelum menolong!", "img": "assets/orangpingsan.png"},
        {"t": "Tourniquet", "d": "Gunakan hanya untuk pendarahan masif di tangan/kaki. Pasang di atas luka dan kencangkan sampai darah berhenti.", "img": "assets/toolbidai.png"},
        {"t": "Kesehatan Mental", "d": "Tanyakan langsung: 'Apakah kamu merasa ingin mencelakai diri sendiri?'. Pertanyaan langsung tidak memberikan ide, justru menyelamatkan.", "img": "assets/maskot2.png"},
        {"t": "Luka Bakar Berat", "d": "Dinginkan dengan air mengalir selama 20 menit. Jangan lepaskan baju yang menempel pada luka bakar.", "img": "assets/kulit.png"},
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Materi")),
      body: Column(children: [
        Expanded(child: PageView.builder(
          controller: _pageController,
          onPageChanged: (i) => setState(() => _currentPage = i),
          itemCount: slides.length,
          itemBuilder: (c, i) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Image.asset(slides[i]['img']!, height: 150, errorBuilder: (c,e,s)=>const Icon(Icons.book, size: 80)),
            const SizedBox(height: 20),
            Text(slides[i]['t']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Padding(padding: const EdgeInsets.all(24), child: Text(slides[i]['d']!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18))),
          ])),
        ),
        Padding(padding: const EdgeInsets.all(24), child: DuoButton(text: "LANJUT", onPressed: () {
          if (_currentPage < slides.length - 1) _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
          else Navigator.pop(context);
        }))
      ]),
    );
  }
}

/* --- KUIS --- */
class QuizScreen extends StatefulWidget {
  final String ageGroup;
  final int level;
  const QuizScreen({super.key, required this.ageGroup, required this.level});
  @override State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int cur = 0, hearts = 3, selectedIndex = -1;
  bool isChecked = false;
  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();
    playBgm('bgm3.mp3');
    _loadQuestions();
  }

  void _loadQuestions() {
    if (widget.ageGroup == "7-10") {
      questions = [
        {"q": "Apa nama lapisan luar kulit?", "o": ["Epidermis", "Dermis", "Lemak"], "c": 0, "f": "Epidermis adalah lapisan pelindung terluar tubuh."},
        {"q": "Kenapa dilarang meniup luka?", "o": ["Biar dingin", "Mulut mengandung kuman", "Biar cepat sembuh"], "c": 1, "f": "Tiupan mulut justru membawa kuman ke dalam luka."},
        {"q": "Posisi saat mimisan yang benar adalah...", "o": ["Tengadah ke belakang", "Condong ke depan", "Berbaring"], "c": 1, "f": "Condong ke depan agar darah tidak tertelan."},
        {"q": "Bahan yang dilarang untuk luka bakar kecil adalah...", "o": ["Air sejuk", "Pasta gigi", "Plester"], "c": 1, "f": "Pasta gigi justru memerangkap panas di kulit."},
      ];
    } else if (widget.ageGroup == "11-15") {
      questions = [
        {"q": "Apa prioritas pertama dalam protokol ABCD?", "o": ["Ambulans", "Airway (Jalan Napas)", "Darah"], "c": 1, "f": "Pastikan korban bisa bernapas lebih dulu."},
        {"q": "Apa tindakan yang benar untuk benda menancap?", "o": ["Cabut pelan-pelan", "Cabut cepat", "Jangan dicabut"], "c": 2, "f": "Benda menancap membantu menyumbat pendarahan dalam."},
        {"q": "Maksud dari validasi perasaan adalah...", "o": ["Menyuruh teman diam", "Mengakui rasa takutnya", "Menertawakannya"], "c": 1, "f": "Mengakui emosi korban membantu mereka tetap tenang."},
        {"q": "Alat untuk menahan posisi tulang patah disebut...", "o": ["Bidai", "Plester", "Sabun"], "c": 0, "f": "Bidai menjaga tulang agar tidak bergeser."},
      ];
    } else {
      questions = [
        {"q": "Langkah pertama sistem DRSCAB adalah...", "o": ["Response", "Danger (Bahaya)", "Shout"], "c": 1, "f": "Cek lokasi aman (Danger) sebelum menolong orang lain."},
        {"q": "Kapan Tourniquet digunakan?", "o": ["Luka lecet", "Pendarahan hebat tangan/kaki", "Luka bakar"], "c": 1, "f": "Tourniquet hanya untuk pendarahan fatal arteri."},
        {"q": "Tanya 'Kamu ingin mencelakai diri?' ke teman...", "o": ["Dilarang", "Sangat Dianjurkan", "Hanya jika dokter"], "c": 1, "f": "Tanya langsung membuka jalan untuk bantuan profesional."},
        {"q": "Berapa lama minimal mendinginkan luka bakar?", "o": ["1 Menit", "5 Menit", "10-20 Menit"], "c": 2, "f": "Minimal 10-20 menit agar panas benar-benar hilang."},
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    var q = questions[cur];
    return Scaffold(
      appBar: AppBar(title: Text("❤️ $hearts")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(q['q'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          ...List.generate(q['o'].length, (i) {
            // LOGIKA WARNA TOMBOL
            Color btnColor = Colors.green;
            bool isSecondary = selectedIndex != i;
            
            if (isChecked) {
              if (i == q['c']) { // Jika ini adalah jawaban BENAR
                btnColor = Colors.green;
                isSecondary = false;
              } else if (i == selectedIndex && selectedIndex != q['c']) { // Jika ini pilihan SALAH kamu
                btnColor = Colors.red;
                isSecondary = false;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DuoButton(
                text: q['o'][i], 
                isSecondary: isSecondary,
                color: btnColor,
                onPressed: isChecked ? null : () => setState(() => selectedIndex = i),
              ),
            );
          }),
          const Spacer(),
          if (isChecked) Text(
            q['f'], 
            textAlign: TextAlign.center, 
            style: TextStyle(
              color: selectedIndex == q['c'] ? Colors.green : Colors.red, 
              fontWeight: FontWeight.bold,
              fontSize: 16
            )
          ),
          const SizedBox(height: 10),
          DuoButton(text: isChecked ? "LANJUTKAN" : "PERIKSA", onPressed: selectedIndex == -1 ? null : () async {
            if (!isChecked) {
              // LOGIKA SUARA & CEK JAWABAN
              if (selectedIndex == q['c']) {
                playSfx('benar.aac'); // MAIN SUARA BENAR
              } else {
                hearts--;
                playSfx('salah.aac'); // MAIN SUARA SALAH
              }
              setState(() => isChecked = true);
              if (hearts == 0) {
                 showDialog(context: context, builder: (c) => AlertDialog(
                  title: const Text("💔 Nyawa Habis"),
                  content: const Text("Gagal itu wajar, ayo belajar lagi!"),
                  actions: [TextButton(onPressed: () => Navigator.popUntil(context, (r) => r.isFirst), child: const Text("OK"))]
                ));
              }
            } else {
              if (cur < questions.length - 1) {
                setState(() { cur++; isChecked = false; selectedIndex = -1; });
              } else {
                AppState.addXp(100);
                if (widget.level == 2) AppState.badges.add("Pahlawan ${widget.ageGroup}");
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const SuccessScreen()));
                Navigator.pop(context, true);
              }
            }
          })
        ]),
      ),
    );
  }
}

/* --- LEVEL & SUCCESS --- */
class LevelSelectScreen extends StatefulWidget {
  final String ageGroup;
  const LevelSelectScreen({super.key, required this.ageGroup});
  @override State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}
class _LevelSelectScreenState extends State<LevelSelectScreen> {
  @override Widget build(BuildContext context) {
    int unlocked = AppState.unlockedLevels[widget.ageGroup] ?? 1;
    return Scaffold(
      appBar: AppBar(title: const Text("Pilih Level")),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
        DuoButton(text: "Level 1: Dasar", isSecondary: true, onPressed: () async {
          final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(ageGroup: widget.ageGroup, level: 1)));
          if (r == true) { AppState.unlockedLevels[widget.ageGroup] = 2; AppState.saveData(); setState(() {}); }
        }),
        const SizedBox(height: 12),
        DuoButton(text: unlocked >= 2 ? "Level 2: Misi Pahlawan" : "🔒 Terkunci", isSecondary: true, onPressed: unlocked >= 2 ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(ageGroup: widget.ageGroup, level: 2))) : null),
      ])),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.stars, size: 100, color: Colors.orange),
    const Text("BERHASIL!", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
    const SizedBox(height: 20),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: DuoButton(text: "KLAIM XP", onPressed: () { playSfx('selesai.aac'); Navigator.pop(context); }))
  ])));
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Pengaturan")),
    body: ListView(children: [
      ListTile(
        leading: const Icon(Icons.dark_mode),
        title: const Text("Mode Gelap"),
        trailing: Switch(
          value: themeNotifier.value == ThemeMode.dark,
          onChanged: (v) => themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
      ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: const Text("Hapus Semua Data"), onTap: () async {
        SharedPreferences p = await SharedPreferences.getInstance();
        await p.clear();
        await AppState.init();
        Navigator.popUntil(context, (r) => r.isFirst);
      })
    ]),
  );
}