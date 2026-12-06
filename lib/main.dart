import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const AvrApp());

const Color avrNavy = Color(0xFF082B78);
const Color avrBlue = Color(0xFF1749D8);
const Color avrPale = Color(0xFFF3F6FC);

class AvrApp extends StatefulWidget {
  const AvrApp({super.key});

  @override
  State<AvrApp> createState() => _AvrAppState();
}

class _AvrAppState extends State<AvrApp> {
  String language = 'ps';
  int selectedTab = 0;
  bool lowData = true;

  static const Map<String, Map<String, String>> translations = {
    'ps': {
      'latestNews': 'تازه خبرونه',
      'radioShows': 'راډیويي خپرونې',
      'education': 'تعلیمي پروګرامونه',
      'artLiterature': 'هنر او ادب',
      'german': 'د جرمني ژبې زده کړه',
      'website': 'وېبپاڼه',
      'visitWebsite': 'د AVR خبرونو وېبپاڼه پرانیزئ',
      'podcasts': 'پوډکاسټونه',
      'schedule': 'د خپرونو مهالوېش',
      'women': 'د ښځو تعلیم',
      'app': 'AVR Radio',
      'tagline': 'ستاسې غږ، ستاسې راډیو',
      'home': 'کور',
      'radio': 'راډیو',
      'news': 'خبرونه',
      'settings': 'تنظیمات',
      'welcome': 'ښه راغلاست!',
      'live': 'ژوندۍ راډیو',
      'notConnected': 'د ژوندۍ خپرونې رسمي لینک به د راډیو له سرور سره تر تایید وروسته ونښلول شي.',
      'listen': 'د خپرونې د پیل لپاره چمتووالی',
      'explore': 'د AVR برخې',
      'programs': 'راډیويي خپرونې',
      'podcasts': 'پوډکاسټونه',
      'schedule': 'د خپرونو مهالوېش',
      'women': 'د ښځو تعلیم',
      'education': 'تعلیمي پروګرامونه',
      'lowData': 'د انټرنېټ کم مصرف',
      'language': 'د اپلیکیشن ژبه',
      'about': 'د افغانستان غږ راډیو یوه خپلواکه ډیجیټلي رسنۍ ده.',
      'comingSoon': 'دا برخه به په راتلونکې نسخه کې بشپړه شي.',
      'chooseLanguage': 'ژبه وټاکئ',
    },
    'fa': {
      'latestNews': 'تازه‌ترین خبرها',
      'radioShows': 'برنامه‌های رادیویی',
      'education': 'برنامه‌های آموزشی',
      'artLiterature': 'هنر و ادبیات',
      'german': 'آموزش زبان آلمانی',
      'website': 'وب‌سایت',
      'visitWebsite': 'وب‌سایت خبری AVR را باز کنید',
      'podcasts': 'پادکست‌ها',
      'schedule': 'جدول برنامه‌ها',
      'women': 'آموزش زنان',
      'app': 'AVR Radio',
      'tagline': 'صدای شما، رادیوی شما',
      'home': 'خانه',
      'radio': 'رادیو',
      'news': 'خبرها',
      'settings': 'تنظیمات',
      'welcome': 'خوش آمدید!',
      'live': 'رادیوی زنده',
      'notConnected': 'پیوند رسمی پخش زنده پس از تأیید سرور رادیو وصل خواهد شد.',
      'listen': 'آماده‌سازی برای پخش',
      'explore': 'بخش‌های AVR',
      'programs': 'برنامه‌های رادیویی',
      'podcasts': 'پادکست‌ها',
      'schedule': 'جدول برنامه‌ها',
      'women': 'آموزش زنان',
      'education': 'برنامه‌های آموزشی',
      'lowData': 'مصرف کم اینترنت',
      'language': 'زبان اپلیکیشن',
      'about': 'رادیو صدای افغانستان یک رسانه دیجیتالی مستقل است.',
      'comingSoon': 'این بخش در نسخه آینده تکمیل خواهد شد.',
      'chooseLanguage': 'زبان را انتخاب کنید',
    },
    'en': {
      'latestNews': 'Latest News',
      'radioShows': 'Radio Shows',
      'education': 'Educational Programmes',
      'artLiterature': 'Arts & Literature',
      'german': 'Learn German',
      'website': 'Website',
      'visitWebsite': 'Visit the AVR news website',
      'podcasts': 'Podcasts',
      'schedule': 'Programme Schedule',
      'women': 'Women’s Education',
      'app': 'AVR Radio',
      'tagline': 'Your voice, your radio',
      'home': 'Home',
      'radio': 'Radio',
      'news': 'News',
      'settings': 'Settings',
      'welcome': 'Welcome!',
      'live': 'Live Radio',
      'notConnected': 'The official live stream will be connected after the radio server URL is confirmed.',
      'listen': 'Preparing the live broadcast',
      'explore': 'Explore AVR',
      'programs': 'Radio Programs',
      'podcasts': 'Podcasts',
      'schedule': 'Programme Schedule',
      'women': 'Women’s Education',
      'education': 'Educational Programmes',
      'lowData': 'Low data usage',
      'language': 'App language',
      'about': 'Afghanistan Voice Radio is an independent digital media platform.',
      'comingSoon': 'This section will be completed in a future release.',
      'chooseLanguage': 'Choose language',
    },
  };

  String tr(String key) => translations[language]![key] ?? key;

  @override
  Widget build(BuildContext context) {
    final rtl = language != 'en';
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AVR Radio',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: avrBlue),
        scaffoldBackgroundColor: avrPale,
        appBarTheme: const AppBarTheme(
          backgroundColor: avrNavy,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const AvrMark(size: 42),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('app'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: tr('language'),
                onSelected: (value) => setState(() => language = value),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'ps', child: Text('🇦🇫 پښتو')),
                  PopupMenuItem(value: 'fa', child: Text('🇦🇫 دری')),
                  PopupMenuItem(value: 'en', child: Text('🇬🇧 English')),
                ],
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Icon(Icons.language_rounded),
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: selectedTab,
            children: [
              _buildHome(),
              _buildRadio(),
              _buildNews(),
              _buildSettings(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedTab,
            onDestinationSelected: (index) =>
                setState(() => selectedTab = index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: tr('home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.radio_outlined),
                selectedIcon: const Icon(Icons.radio_rounded),
                label: tr('radio'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.article_outlined),
                selectedIcon: const Icon(Icons.article_rounded),
                label: tr('news'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: tr('settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHome() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [avrNavy, avrBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: avrNavy.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Column(
            children: [
              const AvrMark(size: 132),
              const SizedBox(height: 15),
              Text(
                tr('welcome'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr('tagline'),
                style: const TextStyle(color: Color(0xFFDCE7FF)),
              ),
              const SizedBox(height: 22),
              _livePanel(),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          tr('explore'),
          style: const TextStyle(
            color: avrNavy,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _feature(Icons.newspaper_rounded, tr('latestNews')),
            _feature(Icons.mic_rounded, tr('radioShows')),
            _feature(Icons.school_rounded, tr('education')),
            _feature(Icons.auto_stories_rounded, tr('artLiterature')),
            _feature(Icons.translate_rounded, tr('german')),
            _feature(Icons.radio_rounded, tr('live')),
          ],
        ),
      ],
    );
  }

  Widget _buildRadio() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 20),
        const AvrMark(size: 148),
        const SizedBox(height: 18),
        Center(
          child: Text(
            tr('live'),
            style: const TextStyle(
              color: avrNavy,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _livePanel(),
        const SizedBox(height: 18),
        Text(
          tr('notConnected'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.blueGrey, height: 1.5),
        ),
      ],
    );
  }

  Widget _livePanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.radio, color: Color(0xFFFFD56A), size: 20),
              const SizedBox(width: 8),
              Text(
                tr('live').toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white,
            size: 68,
          ),
          const SizedBox(height: 8),
          Text(
            tr('notConnected'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFE0E9FF),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNews() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr('news'),
          style: const TextStyle(
            color: avrNavy,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        _infoCard(Icons.newspaper_rounded, tr('latestNews')),
        _infoCard(Icons.mic_rounded, tr('radioShows')),
        _infoCard(Icons.school_rounded, tr('education')),
        _infoCard(Icons.auto_stories_rounded, tr('artLiterature')),
        _infoCard(Icons.translate_rounded, tr('german')),
        _infoCard(Icons.headphones_rounded, tr('podcasts')),
        const SizedBox(height: 10),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.public_rounded, color: avrBlue),
            title: Text(tr('website'), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('www.avrnews.com'),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: _openWebsite,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            tr('comingSoon'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ),
      ],
    );
  }

  Future<void> _openWebsite() async {\n    final uri = Uri.parse('https://www.avrnews.com');\n    await launchUrl(uri, mode: LaunchMode.externalApplication);\n  }\n\n  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr('settings'),
          style: const TextStyle(
            color: avrNavy,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: Colors.white,
          child: SwitchListTile(
            value: lowData,
            activeThumbColor: avrBlue,
            onChanged: (value) => setState(() => lowData = value),
            secondary: const Icon(
              Icons.signal_cellular_alt_rounded,
              color: avrBlue,
            ),
            title: Text(
              tr('lowData'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.language_rounded, color: avrBlue),
            title: Text(tr('language')),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showLanguageDialog,
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.info_outline, color: avrBlue),
            title: Text(tr('app')),
            subtitle: Text(tr('about')),
          ),
        ),
      ],
    );
  }

  void _showLanguageDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('chooseLanguage')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageChoice('پښتو', 'ps'),
            _languageChoice('دری', 'fa'),
            _languageChoice('English', 'en'),
          ],
        ),
      ),
    );
  }

  Widget _languageChoice(String label, String value) {
    return ListTile(
      title: Text(label),
      onTap: () {
        setState(() => language = value);
        Navigator.pop(context);
      },
    );
  }

  Widget _feature(IconData icon, String title) {
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => setState(() => selectedTab = 2),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [avrNavy, avrBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(19),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 31),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: avrBlue, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(tr('comingSoon')),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: _openWebsite,
      ),
    );
  }
}

class AvrMark extends StatelessWidget {
  const AvrMark({super.key, this.size = 80, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/avr_logo.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticsLabel: 'Afghanistan Voice Radio logo',
    );
  }
}

// iOS Cloud Build: formatting and unsigned IPA packaging enabled.
