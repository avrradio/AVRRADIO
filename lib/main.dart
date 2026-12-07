import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.avr.radio.audio',
    androidNotificationChannelName: 'AVR Radio playback',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: false,
  );
  runApp(const AvrApp());
}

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
  static const String streamUrl = 'https://a4.asurahosting.com:8580/radio.mp3';
  static const String nowPlayingUrl = 'https://a4.asurahosting.com/api/nowplaying/770';
  final AudioPlayer _audioPlayer = AudioPlayer(
    // iOS is activated explicitly below; avoid a second activation inside play().
    handleAudioSessionActivation: !Platform.isIOS,
  );
  Timer? _nowPlayingTimer;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<PlaybackEvent>? _playbackEventSubscription;
  bool _isPlaying = false;
  bool _isLoadingStream = false;
  bool _streamLoaded = false;
  String _currentTrack = 'Afghanistan Voice Radio';
  String _currentArtist = 'Live Radio';
  String? _playbackError;
  String _playbackStatus = 'Ready';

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
      'notConnected': 'د افغانستان غږ راډیو ژوندۍ خپرونه.',
      'listen': 'د خپرونې د پیل لپاره چمتووالی',
      'explore': 'د AVR برخې',
      'programs': 'راډیويي خپرونې',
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
      'notConnected': 'پخش زنده رادیو صدای افغانستان.',
      'listen': 'آماده‌سازی برای پخش',
      'explore': 'بخش‌های AVR',
      'programs': 'برنامه‌های رادیویی',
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
      'notConnected': 'Afghanistan Voice Radio live broadcast.',
      'listen': 'Preparing the live broadcast',
      'explore': 'Explore AVR',
      'programs': 'Radio Programs',
      'lowData': 'Low data usage',
      'language': 'App language',
      'about': 'Afghanistan Voice Radio is an independent digital media platform.',
      'comingSoon': 'This section will be completed in a future release.',
      'chooseLanguage': 'Choose language',
    },
  };

  String tr(String key) => translations[language]![key] ?? key;

  String _visiblePlaybackStatus() {
    if (_playbackError != null) return _playbackError!;
    if (language == 'ps') {
      switch (_playbackStatus) {
        case 'Ready':
          return 'د اورېدو لپاره چمتو دی؛ د پیل تڼۍ کېکاږئ';
        case 'Play button tapped':
          return 'د Play تڼۍ لمس ثبت شو...';
        case 'Connecting to AVR...':
          return 'له افغانستان غږ راډیو سره نښلي...';
        case 'Loading live stream...':
          return 'د راډیو ژوندی غږ پرانیستل کېږي...';
        case 'Starting playback...':
          return 'د راډیو غږ پیلېږي...';
        case 'Playing':
          return 'راډیو په ژوندۍ بڼه روانه ده';
        case 'Paused':
          return 'راډیو درول شوې ده';
        case 'Stream ended':
          return 'د راډیو خپرونه پای ته ورسېده';
        case 'Playback error':
        case 'Connection or audio setup failed':
          return 'د راډیو په غږ کې ستونزه رامنځته شوه';
        default:
          return _playbackStatus;
      }
    }
    if (language == 'fa') {
      switch (_playbackStatus) {
        case 'Ready':
          return 'برای شنیدن آماده است؛ دکمه پخش را بزنید';
        case 'Connecting to AVR...':
          return 'در حال اتصال به رادیو صدای افغانستان...';
        case 'Loading live stream...':
          return 'در حال باز کردن پخش زنده...';
        case 'Starting playback...':
          return 'پخش رادیو آغاز می‌شود...';
        case 'Playing':
          return 'رادیو به‌صورت زنده در حال پخش است';
        case 'Paused':
          return 'رادیو متوقف شده است';
        case 'Stream ended':
          return 'پخش رادیو پایان یافت';
        default:
          return _playbackStatus;
      }
    }
    return 'Status: $_playbackStatus';
  }

  void _handlePlayTap() {
    if (_isLoadingStream) return;
    setState(() {
      _playbackError = null;
      _playbackStatus = 'Play button tapped';
    });
    // Show an immediate visible response before starting native audio setup.
    unawaited(Future<void>.delayed(const Duration(milliseconds: 180), () async {
      if (!mounted) return;
      await _togglePlayback();
    }));
  }

  @override
  void initState() {
    super.initState();
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
        _isLoadingStream = state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;
        if (state.playing) {
          _playbackStatus = 'Playing';
        } else if (state.processingState == ProcessingState.buffering ||
            state.processingState == ProcessingState.loading) {
          _playbackStatus = 'Buffering audio...';
        } else if (state.processingState == ProcessingState.completed) {
          _playbackStatus = 'Stream ended';
        }
      });
    });
    _playbackEventSubscription = _audioPlayer.playbackEventStream.listen(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) return;
        setState(() {
          _isPlaying = false;
          _isLoadingStream = false;
          _playbackError = 'Audio error: $error';
          _playbackStatus = 'Playback error';
        });
      },
    );
    _refreshNowPlaying();
    _nowPlayingTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshNowPlaying(),
    );
    // Do not auto-start playback. Let the user start the stream so
    // the Play control is immediately available when the screen opens.
  }

  @override
  void dispose() {
    _nowPlayingTimer?.cancel();
    _playerStateSubscription?.cancel();
    _playbackEventSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (_isLoadingStream) return;

    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _playbackStatus = 'Paused';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _isLoadingStream = true;
          _playbackError = null;
          _playbackStatus = 'Connecting to AVR...';
        });
      }

      // Android 13+ requires notification permission before media controls
      // can be shown normally. Request it from the user's Play action.
      if (Platform.isAndroid) {
        await Permission.notification.request();
      }

      // Configure the native media session with a bounded wait so the
      // control cannot remain stuck indefinitely.
      final audioSession = await AudioSession.instance
          .timeout(const Duration(seconds: 10));
      await audioSession
          .configure(const AudioSessionConfiguration.music())
          .timeout(const Duration(seconds: 10));
      final audioSessionActivated = await audioSession
          .setActive(true)
          .timeout(const Duration(seconds: 10));
      if (Platform.isIOS && !audioSessionActivated) {
        throw StateError(
          'iPhone audio session activation was denied. Close any active call or audio session and try again.',
        );
      }

      if (mounted) {
        setState(() => _playbackStatus = 'Loading live stream...');
      }

      if (!_streamLoaded) {
        await _audioPlayer
            .setAudioSource(
              AudioSource.uri(
                Uri.parse(streamUrl),
                tag: const MediaItem(
                  id: 'avr-live-radio',
                  album: 'Afghanistan Voice Radio',
                  title: 'AVR Live Radio',
                  artist: 'Afghanistan Voice Radio',
                ),
              ),
            )
            .timeout(const Duration(seconds: 25));
        _streamLoaded = true;
      }

      if (mounted) {
        setState(() {
          _isLoadingStream = false;
          _playbackStatus = 'Starting playback...';
        });
      }

      // play() completes only when playback is stopped, so run it without
      // awaiting and surface any asynchronous failure in the UI.
      unawaited(_audioPlayer.play().catchError((Object error) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _isLoadingStream = false;
            _playbackError = 'Playback failed: $error';
            _playbackStatus = 'Playback error';
          });
        }
      }));
    } catch (error) {
      _streamLoaded = false;
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isLoadingStream = false;
          _playbackError = 'Playback failed: $error';
          _playbackStatus = 'Connection or audio setup failed';
        });
      }
    }
  }

  Future<void> _refreshNowPlaying() async {
    try {
      final response = await http
          .get(Uri.parse(nowPlayingUrl))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final now = data['now_playing'] as Map<String, dynamic>?;
      final song = now?['song'] as Map<String, dynamic>?;
      final title = song?['title']?.toString();
      final artist = song?['artist']?.toString();
      if (!mounted || (title == null && artist == null)) return;
      setState(() {
        _currentTrack = (title == null || title.isEmpty)
            ? 'Afghanistan Voice Radio'
            : title;
        _currentArtist = (artist == null || artist.isEmpty)
            ? 'Live Radio'
            : artist;
      });
    } catch (_) {
      // Keep the last known track details if the API is temporarily unavailable.
    }
  }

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
            _feature(Icons.newspaper_rounded, tr('latestNews'), targetTab: 2),
            _feature(Icons.mic_rounded, tr('radioShows'), targetTab: 2),
            _feature(Icons.school_rounded, tr('education'), targetTab: 2),
            _feature(Icons.auto_stories_rounded, tr('artLiterature'), targetTab: 2),
            _feature(Icons.translate_rounded, tr('german'), targetTab: 2),
            _feature(Icons.radio_rounded, tr('live'), targetTab: 1),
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
    final foreground = Colors.white;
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
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _currentTrack,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foreground,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currentArtist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFE0E9FF)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 104,
            height: 96,
            child: ElevatedButton(
              onPressed: _isLoadingStream ? null : _handlePlayTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: foreground,
                disabledBackgroundColor: Colors.transparent,
                disabledForegroundColor: foreground.withValues(alpha: 0.7),
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ),
              child: _isLoadingStream
                  ? const SizedBox(
                      width: 42,
                      height: 42,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : Icon(
                      _isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_fill_rounded,
                      size: 66,
                      color: foreground,
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'AVR iPhone Test Build 36',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFFE0E9FF).withValues(alpha: 0.75),
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _visiblePlaybackStatus(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _playbackError == null
                  ? const Color(0xFFE0E9FF)
                  : const Color(0xFFFFD6D6),
              fontSize: 13,
              fontWeight: FontWeight.w600,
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

  Future<void> _openWebsite() async {
    final uri = Uri.parse('https://www.avrnews.com');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildSettings() {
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

  Widget _feature(IconData icon, String title, {required int targetTab}) {
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => setState(() => selectedTab = targetTab),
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

// Android and iOS cloud builds share this Flutter application source.
