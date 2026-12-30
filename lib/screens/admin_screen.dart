import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../services/ai_service.dart';

class AdminScreen extends StatefulWidget {
  final bool isFa;
  final bool isDark;
  final int dailyLimit;
  final bool img2imgEnabled;
  final String notice;
  final VoidCallback onConfigChanged;

  const AdminScreen({
    super.key,
    required this.isFa,
    required this.isDark,
    required this.dailyLimit,
    required this.img2imgEnabled,
    required this.notice,
    required this.onConfigChanged,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _unlocked = false;
  final _passCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  late TextEditingController _noticeCtrl;
  late double _limitSlider;
  late bool _img2img;

  @override
  void initState() {
    super.initState();
    _noticeCtrl = TextEditingController(text: widget.notice);
    _limitSlider = widget.dailyLimit.toDouble();
    _img2img = widget.img2imgEnabled;
  }

  @override
  Widget build(BuildContext context) {
    final isFa = widget.isFa;
    final isDark = widget.isDark;

    if (!_unlocked) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: MindxTheme.luxuryCard(isDark),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 48),
                const SizedBox(height: 14),
                Text(
                  AppStrings.t('admin_title', isFa),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  isFa ? 'رمز اولیه: MINDX2026' : 'Default: MINDX2026',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: AppStrings.t('admin_pass', isFa),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Colors.white : Colors.black,
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final ok = await MindxAiService.checkAdminPass(_passCtrl.text.trim());
                      if (ok && mounted) {
                        setState(() => _unlocked = true);
                      } else if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(isFa ? 'رمز نادرست است' : 'Wrong password')),
                        );
                      }
                    },
                    child: Text(AppStrings.t('login', isFa)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: MindxTheme.luxuryCard(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.t('daily_limit', isFa)}: ${_limitSlider.round()}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Slider(
                value: _limitSlider,
                min: 5,
                max: 100,
                divisions: 19,
                label: '${_limitSlider.round()}',
                onChanged: (v) => setState(() => _limitSlider = v),
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppStrings.t('img2img_toggle', isFa)),
                value: _img2img,
                onChanged: (v) => setState(() => _img2img = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noticeCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.t('notice_label', isFa),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    await MindxAiService.saveAdminConfig(
                      dailyLimit: _limitSlider.round(),
                      img2imgEnabled: _img2img,
                      notice: _noticeCtrl.text.trim(),
                    );
                    widget.onConfigChanged();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isFa ? 'تنظیمات ذخیره شد' : 'Settings saved')),
                      );
                    }
                  },
                  child: Text(AppStrings.t('save_settings', isFa)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: MindxTheme.luxuryCard(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFa ? 'تغییر رمز عبور پنل مدیریت' : 'Change Admin Password',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _newPassCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: isFa ? 'رمز عبور جدید' : 'New Password',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  if (_newPassCtrl.text.trim().length >= 4) {
                    await MindxAiService.setAdminPass(_newPassCtrl.text.trim());
                    _newPassCtrl.clear();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isFa ? 'رمز تغییر کرد' : 'Password updated')),
                      );
                    }
                  }
                },
                child: Text(isFa ? 'ثبت رمز جدید' : 'Update Password'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
