import 'package:flutter/material.dart';
import 'core/app_strings.dart';
import 'core/app_theme.dart';
import 'screens/admin_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/studio_screen.dart';
import 'services/ai_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindxAiRoot());
}

class MindxAiRoot extends StatefulWidget {
  const MindxAiRoot({super.key});

  @override
  State<MindxAiRoot> createState() => _MindxAiRootState();
}

class _MindxAiRootState extends State<MindxAiRoot> {
  bool _isDark = true;
  bool _isFa = true;
  int _tabIndex = 0;

  int _dailyLimit = 50;
  bool _img2imgEnabled = true;
  String _notice = '';
  int _galleryRefreshKey = 0;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final cfg = await MindxAiService.getAdminConfig();
    if (mounted) {
      setState(() {
        _dailyLimit = cfg['dailyLimit'] as int;
        _img2imgEnabled = cfg['img2imgEnabled'] as bool;
        _notice = cfg['notice'] as String;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MINDX AI',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: MindxTheme.lightTheme(),
      darkTheme: MindxTheme.darkTheme(),
      home: Directionality(
        textDirection: _isFa ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Language',
              onPressed: () => setState(() => _isFa = !_isFa),
              icon: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isDark ? Colors.white30 : Colors.black26,
                  ),
                ),
                child: Text(
                  _isFa ? 'EN' : 'فا',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            title: const Text(
              'MINDX AI',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
            ),
            actions: [
              IconButton(
                onPressed: () => setState(() => _isDark = !_isDark),
                icon: Icon(_isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              StudioScreen(
                isFa: _isFa,
                isDark: _isDark,
                dailyLimit: _dailyLimit,
                img2imgEnabled: _img2imgEnabled,
                notice: _notice,
                onImageGenerated: () => setState(() => _galleryRefreshKey++),
              ),
              GalleryScreen(
                key: ValueKey(_galleryRefreshKey),
                isFa: _isFa,
                isDark: _isDark,
              ),
              AdminScreen(
                isFa: _isFa,
                isDark: _isDark,
                dailyLimit: _dailyLimit,
                img2imgEnabled: _img2imgEnabled,
                notice: _notice,
                onConfigChanged: _loadConfig,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.auto_awesome_outlined),
                selectedIcon: const Icon(Icons.auto_awesome),
                label: AppStrings.t('studio', _isFa),
              ),
              NavigationDestination(
                icon: const Icon(Icons.photo_library_outlined),
                selectedIcon: const Icon(Icons.photo_library),
                label: AppStrings.t('gallery', _isFa),
              ),
              NavigationDestination(
                icon: const Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: const Icon(Icons.admin_panel_settings),
                label: AppStrings.t('admin', _isFa),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
