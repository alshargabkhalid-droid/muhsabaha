import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' as intl;
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

// ============================================================================
// 1. النماذج (Models)
// ============================================================================
class Dhikr {
  final int? id;
  final int? remoteId;
  final String category;
  final String text;
  final String source;
  final int targetCount;
  final int currentCount;
  final bool isFavorite;
  final bool isUserCustom;
  final String updatedAt;

  Dhikr({
    this.id,
    this.remoteId,
    required this.category,
    required this.text,
    required this.source,
    this.targetCount = 33,
    this.currentCount = 0,
    this.isFavorite = false,
    this.isUserCustom = false,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'remote_id': remoteId,
        'category': category,
        'text': text,
        'source': source,
        'target_count': targetCount,
        'current_count': currentCount,
        'is_favorite': isFavorite ? 1 : 0,
        'is_user_custom': isUserCustom ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory Dhikr.fromMap(Map<String, dynamic> map) => Dhikr(
        id: map['id'],
        remoteId: map['remote_id'],
        category: map['category'] ?? '',
        text: map['text'] ?? '',
        source: map['source'] ?? '',
        targetCount: map['target_count'] ?? 33,
        currentCount: map['current_count'] ?? 0,
        isFavorite: (map['is_favorite'] ?? 0) == 1,
        isUserCustom: (map['is_user_custom'] ?? 0) == 1,
        updatedAt: map['updated_at'] ?? DateTime.now().toIso8601String(),
      );
}

// ============================================================================
// 2. مكتبة الأذكار الـ 8 المضبوطة (Seed Data)
// ============================================================================
const List<String> dhikrCategories = [
  'أذكار الصباح',
  'أذكار المساء',
  'أذكار بعد الصلاة',
  'أذكار النوم',
  'أذكار الاستيقاظ',
  'أذكار الدخول والخروج',
  'أذكار السفر',
  'الأدعية والأذكار المتنوعة',
];

final List<Dhikr> seedAdhkar = [
  Dhikr(
    remoteId: 101,
    category: 'أذكار الصباح',
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    source: 'صحيح مسلم',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 102,
    category: 'أذكار الصباح',
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    source: 'صحيح البخاري (سيد الاستغفار)',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 201,
    category: 'أذكار المساء',
    text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    source: 'صحيح مسلم',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 202,
    category: 'أذكار المساء',
    text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
    source: 'صحيح مسلم',
    targetCount: 3,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 301,
    category: 'أذكار بعد الصلاة',
    text: 'أَسْتَغْفِرُ اللَّهَ (ثَلَاثًا)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
    source: 'صحيح مسلم',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 302,
    category: 'أذكار بعد الصلاة',
    text: 'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَاللَّهُ أَكْبَرُ.',
    source: 'صحيح مسلم',
    targetCount: 33,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 401,
    category: 'أذكار النوم',
    text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
    source: 'صحيح البخاري',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 501,
    category: 'أذكار الاستيقاظ',
    text: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
    source: 'صحيح البخاري',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 601,
    category: 'أذكار الدخول والخروج',
    text: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.',
    source: 'سنن أبي داود والترمذي (الخروج من المنزل)',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 602,
    category: 'أذكار الدخول والخروج',
    text: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ.',
    source: 'صحيح مسلم (دخول المسجد)',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 701,
    category: 'أذكار السفر',
    text: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.',
    source: 'صحيح مسلم',
    targetCount: 1,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 801,
    category: 'الأدعية والأذكار المتنوعة',
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
    source: 'صحيح البخاري ومسلم',
    targetCount: 100,
    updatedAt: '2026-01-01',
  ),
  Dhikr(
    remoteId: 802,
    category: 'الأدعية والأذكار المتنوعة',
    text: 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ.',
    source: 'القرآن الكريم (سورة الأنبياء: 87)',
    targetCount: 100,
    updatedAt: '2026-01-01',
  ),
];

// ============================================================================
// 3. قاعدة البيانات المحلية SQLite (Offline-First)
// ============================================================================
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'muhsabaha_v1.db');
    _database = await openDatabase(path, version: 1, onCreate: _createDB);
    return _database!;
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE adhkar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        remote_id INTEGER UNIQUE,
        category TEXT NOT NULL,
        text TEXT NOT NULL,
        source TEXT NOT NULL,
        target_count INTEGER NOT NULL DEFAULT 33,
        current_count INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_user_custom INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasbih_logs (
        date_key TEXT PRIMARY KEY,
        count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    for (final dhikr in seedAdhkar) {
      await db.insert('adhkar', dhikr.toMap());
    }
  }

  Future<List<Dhikr>> getAdhkar({
    String? category,
    bool onlyFavorites = false,
    bool onlyCustom = false,
  }) async {
    final db = await instance.database;
    String where = '1=1';
    List<dynamic> args = [];

    if (category != null) {
      where += ' AND category = ?';
      args.add(category);
    }
    if (onlyFavorites) where += ' AND is_favorite = 1';
    if (onlyCustom) where += ' AND is_user_custom = 1';

    final result = await db.query('adhkar', where: where, whereArgs: args, orderBy: 'id ASC');
    return result.map((e) => Dhikr.fromMap(e)).toList();
  }

  Future<int> insertCustomDhikr(Dhikr dhikr) async {
    final db = await instance.database;
    return await db.insert('adhkar', dhikr.toMap());
  }

  Future<int> deleteCustomDhikr(int id) async {
    final db = await instance.database;
    return await db.delete('adhkar', where: 'id = ? AND is_user_custom = 1', whereArgs: [id]);
  }

  Future<void> updateDhikrCount(int id, int newCount) async {
    final db = await instance.database;
    final clamped = newCount.clamp(0, 10000);
    await db.update(
      'adhkar',
      {'current_count': clamped, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleFavorite(int id, bool isFav) async {
    final db = await instance.database;
    await db.update('adhkar', {'is_favorite': isFav ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> incrementTodayLog(int amount) async {
    final db = await instance.database;
    final today = intl.DateFormat('yyyy-MM-dd').format(DateTime.now());
    final existing = await db.query('tasbih_logs', where: 'date_key = ?', whereArgs: [today]);

    if (existing.isEmpty) {
      await db.insert('tasbih_logs', {'date_key': today, 'count': amount});
    } else {
      final current = existing.first['count'] as int;
      await db.update('tasbih_logs', {'count': current + amount}, where: 'date_key = ?', whereArgs: [today]);
    }
  }

  Future> getStats() async {
    final db = await instance.database;
    final now = DateTime.now();
    final todayKey = intl.DateFormat('yyyy-MM-dd').format(now);
    final monthPrefix = intl.DateFormat('yyyy-MM').format(now);
    final yearPrefix = intl.DateFormat('yyyy').format(now);

    final todayRes = await db.rawQuery('SELECT SUM(count) as total FROM tasbih_logs WHERE date_key = ?', [todayKey]);
    final monthRes = await db.rawQuery('SELECT SUM(count) as total FROM tasbih_logs WHERE date_key LIKE ?', ['$monthPrefix%']);
    final yearRes = await db.rawQuery('SELECT SUM(count) as total FROM tasbih_logs WHERE date_key LIKE ?', ['$yearPrefix%']);

    return {
      'daily': (todayRes.first['total'] as int?) ?? 0,
      'monthly': (monthRes.first['total'] as int?) ?? 0,
      'yearly': (yearRes.first['total'] as int?) ?? 0,
    };
  }

  Future<int> upsertRemotePublicAdhkar(List<dynamic> remoteItems) async {
    final db = await instance.database;
    int updated = 0;

    for (final rawItem in remoteItems) {
      final item = Map<String, dynamic>.from(rawItem as Map);
      final remoteId = item['id'] as int;
      final existing = await db.query('adhkar', where: 'remote_id = ?', whereArgs: [remoteId]);

      if (existing.isEmpty) {
        await db.insert('adhkar', {
          'remote_id': remoteId,
          'category': item['category'],
          'text': item['text'],
          'source': item['source'] ?? 'مصدر موثق',
          'target_count': item['target_count'] ?? 33,
          'current_count': 0,
          'is_favorite': 0,
          'is_user_custom': 0,
          'updated_at': item['updated_at'] ?? DateTime.now().toIso8601String(),
        });
        updated++;
      } else {
        await db.update(
          'adhkar',
          {
            'category': item['category'],
            'text': item['text'],
            'source': item['source'] ?? 'مصدر موثق',
            'target_count': item['target_count'] ?? 33,
            'updated_at': item['updated_at'] ?? DateTime.now().toIso8601String(),
          },
          where: 'remote_id = ? AND is_user_custom = 0',
          whereArgs: [remoteId],
        );
        updated++;
      }
    }
    return updated;
  }
}

// ============================================================================
// 4. خدمة المزامنة مع Supabase (HTTPS فقط بدون مفاتيح سرية)
// ============================================================================
class SyncService {
  static const String supabaseUrl = '';
  static const String supabaseAnonKey = '';

  static Future<String> syncPublicAdhkar() async {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      return 'التطبيق يعمل في الوضع المحلي الكامل (Offline-First). لم يتم ربط خادم Supabase بعد.';
    }

    try {
      final uri = Uri.parse('$supabaseUrl/rest/v1/public_adhkar?select=*&is_published=eq.true');
      final response = await http.get(
        uri,
        headers: {
          'apikey': supabaseAnonKey,
          'Authorization': 'Bearer $supabaseAnonKey',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final count = await DatabaseHelper.instance.upsertRemotePublicAdhkar(data);
        return 'تمت المزامنة بنجاح: تم تحديث $count ذكر دون المساس بأذكارك الخاصة.';
      } else {
        return 'تعذرت المزامنة (رمز الخطأ: ${response.statusCode}). تبقى النسخة المحلية سليمة.';
      }
    } catch (_) {
      return 'لا يوجد اتصال بالإنترنت حالياً. يعمل التطبيق بشكل طبيعي على النسخة المحلية.';
    }
  }
}

// ============================================================================
// 5. نقطة البداية والثيمات (الأخضر والذهبي + ليلي/نهاري)
// ============================================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MuhsabahaApp(prefs: prefs));
}

class MuhsabahaApp extends StatefulWidget {
  final SharedPreferences prefs;
  const MuhsabahaApp({super.key, required this.prefs});

  @override
  State<MuhsabahaApp> createState() => _MuhsabahaAppState();
}

class _MuhsabahaAppState extends State<MuhsabahaApp> {
  late bool _isDarkMode;
  late double _fontScale;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.prefs.getBool('dark_mode') ?? false;
    _fontScale = widget.prefs.getDouble('font_scale') ?? 1.0;
  }

  void _toggleTheme(bool val) {
    setState(() => _isDarkMode = val);
    widget.prefs.setBool('dark_mode', val);
  }

  void _changeFontScale(double val) {
    setState(() => _fontScale = val);
    widget.prefs.setDouble('font_scale', val);
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF0F5132);
    const accentGold = Color(0xFFC9A227);

    return MaterialApp(
      title: 'محسبحة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'YE'),
      supportedLocales: const [Locale('ar', 'YE'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: primaryGreen,
        colorScheme: const ColorScheme.light(primary: primaryGreen, secondary: accentGold),
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        appBarTheme: const AppBarTheme(backgroundColor: primaryGreen, foregroundColor: Colors.white, centerTitle: true),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: primaryGreen,
        colorScheme: const ColorScheme.dark(primary: Color(0xFF198754), secondary: accentGold),
        scaffoldBackgroundColor: const Color(0xFF0E1A14),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0A2E1D), foregroundColor: Colors.white, centerTitle: true),
        useMaterial3: true,
      ),
      home: MainShell(
        isDarkMode: _isDarkMode,
        fontScale: _fontScale,
        onThemeChanged: _toggleTheme,
        onFontScaleChanged: _changeFontScale,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<double> onFontScaleChanged;

  const MainShell({
    super.key,
    required this.isDarkMode,
    required this.fontScale,
    required this.onThemeChanged,
    required this.onFontScaleChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(fontScale: widget.fontScale),
      LibraryScreen(fontScale: widget.fontScale),
      CustomDhikrScreen(fontScale: widget.fontScale),
      const StatsScreen(),
      SettingsScreen(
        isDarkMode: widget.isDarkMode,
        fontScale: widget.fontScale,
        onThemeChanged: widget.onThemeChanged,
        onFontScaleChanged: widget.onFontScaleChanged,
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: pages[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.touch_app), label: 'المسبحة'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'الأذكار'),
            NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'أذكاري'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'الإحصائيات'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 6. الشاشات الخمس
// ============================================================================
class HomeScreen extends StatefulWidget {
  final double fontScale;
  const HomeScreen({super.key, required this.fontScale});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _count = 0;
  String _selectedPhrase = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ';
  final List<String> _quickPhrases = [
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
    'لَا إِلَهَ إِلَّا اللَّهُ',
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedCounter();
  }

  Future<void> _loadSavedCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _count = prefs.getInt('main_counter') ?? 0;
      _selectedPhrase = prefs.getString('main_phrase') ?? _quickPhrases.first;
    });
  }

  Future<void> _increment() async {
    if (_count >= 10000) return;
    HapticFeedback.lightImpact();
    setState(() => _count++);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('main_counter', _count);
    await DatabaseHelper.instance.incrementTodayLog(1);
  }

  Future<void> _reset() async {
    setState(() => _count = 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('main_counter', 0);
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFC9A227);
    return Scaffold(
      appBar: AppBar(
        title: const Text('محسبحة'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'إعادة العداد', onPressed: _reset),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedPhrase,
              decoration: const InputDecoration(labelText: 'اختر الذكر', border: OutlineInputBorder()),
              items: _quickPhrases.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (val) async {
                if (val == null) return;
                setState(() => _selectedPhrase = val);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('main_phrase', val);
              },
            ),
            const Spacer(),
            GestureDetector(
              onTap: _increment,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF0F5132), Color(0xFF198754)]),
                  border: Border.all(color: gold, width: 5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$_count', style: TextStyle(fontSize: 52 * widget.fontScale, fontWeight: FontWeight.bold, color: Colors.white)),
                    const Text('من 10000', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(_selectedPhrase, textAlign: TextAlign.center, style: TextStyle(fontSize: 22 * widget.fontScale, fontWeight: FontWeight.w600)),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  final double fontScale;
  const LibraryScreen({super.key, required this.fontScale});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String? _selectedCategory;
  bool _onlyFavorites = false;
  List<Dhikr> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getAdhkar(category: _selectedCategory, onlyFavorites: _onlyFavorites);
    setState(() => _items = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبة الأذكار'),
        actions: [
          IconButton(
            icon: Icon(_onlyFavorites ? Icons.favorite : Icons.favorite_border),
            onPressed: () {
              setState(() => _onlyFavorites = !_onlyFavorites);
              _load();
            },
          )
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: _selectedCategory == null,
                  onSelected: (_) {
                    setState(() => _selectedCategory = null);
                    _load();
                  },
                ),
                ...dhikrCategories.map((cat) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                          _load();
                        },
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final d = _items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(d.text, style: TextStyle(fontSize: 18 * widget.fontScale, height: 1.6)),
                        const SizedBox(height: 8),
                        Text('المصدر: ${d.source} | القسم: ${d.category}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                if (d.currentCount >= 10000) return;
                                await DatabaseHelper.instance.updateDhikrCount(d.id!, d.currentCount + 1);
                                await DatabaseHelper.instance.incrementTodayLog(1);
                                _load();
                              },
                              icon: const Icon(Icons.add),
                              label: Text('${d.currentCount} / ${d.targetCount}'),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.refresh),
                                  onPressed: () async {
                                    await DatabaseHelper.instance.updateDhikrCount(d.id!, 0);
                                    _load();
                                  },
                                ),
                                IconButton(
                                  icon: Icon(d.isFavorite ? Icons.favorite : Icons.favorite_border, color: d.isFavorite ? Colors.red : null),
                                  onPressed: () async {
                                    await DatabaseHelper.instance.toggleFavorite(d.id!, !d.isFavorite);
                                    _load();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share),
                                  onPressed: () => Share.share('${d.text}\n(${d.source}) — تطبيق محسبحة'),
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CustomDhikrScreen extends StatefulWidget {
  final double fontScale;
  const CustomDhikrScreen({super.key, required this.fontScale});

  @override
  State<CustomDhikrScreen> createState() => _CustomDhikrScreenState();
}

class _CustomDhikrScreenState extends State<CustomDhikrScreen> {
  final _textCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '33');
  List<Dhikr> _customList = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getAdhkar(onlyCustom: true);
    setState(() => _customList = data);
  }

  Future<void> _add() async {
    if (_textCtrl.text.trim().isEmpty) return;
    final target = (int.tryParse(_targetCtrl.text) ?? 33).clamp(1, 10000);
    await DatabaseHelper.instance.insertCustomDhikr(Dhikr(
      category: 'أذكاري الخاصة',
      text: _textCtrl.text.trim(),
      source: 'إضافة شخصية (محفوظ محلياً)',
      targetCount: target,
      isUserCustom: true,
      updatedAt: DateTime.now().toIso8601String(),
    ));
    _textCtrl.clear();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أذكاري الخاصة')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            TextField(
              controller: _textCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'أدخل الذكر الخاص بك', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'الهدف (حتى 10000)', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _add, child: const Text('حفظ محلياً')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _customList.length,
                itemBuilder: (context, i) {
                  final d = _customList[i];
                  return Card(
                    child: ListTile(
                      title: Text(d.text, style: TextStyle(fontSize: 16 * widget.fontScale)),
                      subtitle: Text('العداد: ${d.currentCount} / ${d.targetCount}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.add_circle),
                            onPressed: () async {
                              await DatabaseHelper.instance.updateDhikrCount(d.id!, d.currentCount + 1);
                              await DatabaseHelper.instance.incrementTodayLog(1);
                              _load();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () async {
                              await DatabaseHelper.instance.deleteCustomDhikr(d.id!);
                              _load();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, int> _stats = {'daily': 0, 'monthly': 0, 'yearly': 0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getStats();
    setState(() => _stats = data);
  }

  Widget _tile(String title, int value, IconData icon) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFFC9A227), size: 32),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إحصائيات التسبيح')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _tile('تسبيحات اليوم', _stats['daily']!, Icons.today),
            _tile('تسبيحات الشهر', _stats['monthly']!, Icons.calendar_month),
            _tile('تسبيحات السنة', _stats['yearly']!, Icons.calendar_today),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<double> onFontScaleChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.fontScale,
    required this.onThemeChanged,
    required this.onFontScaleChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _syncing = false;

  Future<void> _runSync() async {
    setState(() => _syncing = true);
    final msg = await SyncService.syncPublicAdhkar();
    setState(() => _syncing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('الوضع الليلي'),
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
          ),
          const Divider(),
          ListTile(
            title: const Text('حجم الخط العربي'),
            subtitle: Slider(
              min: 0.8,
              max: 1.5,
              divisions: 7,
              value: widget.fontScale,
              label: '${(widget.fontScale * 100).round()}%',
              onChanged: widget.onFontScaleChanged,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('مزامنة المحتوى العام من الخادم'),
            subtitle: const Text('تُحدّث الأذكار الجديدة فقط دون حذف أذكارك الخاصة'),
            trailing: _syncing ? const CircularProgressIndicator() : null,
            onTap: _syncing ? null : _runSync,
          ),
        ],
      ),
    );
  }
}
