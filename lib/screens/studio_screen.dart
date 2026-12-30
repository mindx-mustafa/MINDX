import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../services/ai_service.dart';

class StudioScreen extends StatefulWidget {
  final bool isFa;
  final bool isDark;
  final int dailyLimit;
  final bool img2imgEnabled;
  final String notice;
  final VoidCallback onImageGenerated;

  const StudioScreen({
    super.key,
    required this.isFa,
    required this.isDark,
    required this.dailyLimit,
    required this.img2imgEnabled,
    required this.notice,
    required this.onImageGenerated,
  });

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final TextEditingController _promptCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedStyleKey = 'cinematic';
  String _selectedRatioKey = 'square';
  int _batchCount = 1;
  File? _referenceImage;
  bool _loading = false;
  int _usedToday = 0;
  final List<Uint8List> _currentResults = [];

  final Map<String, Map<String, String>> _styles = {
    'cinematic': {
      'fa': 'واقعی و سینمایی',
      'en': 'Cinematic Realistic',
      'prompt': 'photorealistic, 8k uhd, dramatic lighting, sharp focus, masterpiece',
    },
    'anime': {
      'fa': 'انیمه مدرن',
      'en': 'Modern Anime',
      'prompt': 'modern anime art, vibrant aesthetic, clean lineart, studio quality',
    },
    'minimal3d': {
      'fa': 'سه‌بعدی مینیمال',
      'en': 'Minimal 3D',
      'prompt': 'sleek 3d render, monochrome luxury aesthetic, soft studio shadows, octane render',
    },
    'cyber': {
      'fa': 'فانتزی و سایبرپانک',
      'en': 'Fantasy & Cyber',
      'prompt': 'epic dark fantasy, futuristic neon accents, hyper detailed digital art',
    },
    'logo': {
      'fa': 'لوگو و گرافیک',
      'en': 'Logo & Vector',
      'prompt': 'minimalist luxury vector logo, clean geometric shapes, high contrast',
    },
  };

  final Map<String, Map<String, dynamic>> _ratios = {
    'square': {'fa': 'مربع (1:1)', 'en': 'Square (1:1)', 'w': 1024, 'h': 1024},
    'portrait': {'fa': 'استوری / والپیپر (9:16)', 'en': 'Wallpaper (9:16)', 'w': 768, 'h': 1344},
    'landscape': {'fa': 'افقی (16:9)', 'en': 'Wide (16:9)', 'w': 1344, 'h': 768},
  };

  final List<Map<String, String>> _presets = [
    {
      'fa': 'خودروی اسپرت مشکی در باران شب',
      'en': 'Matte black sports car in neon night rain',
    },
    {
      'fa': 'پروفایل پسرانه فضانورد مینیمال',
      'en': 'Minimalist black and white astronaut portrait',
    },
    {
      'fa': 'کلبه‌ای آرام در کوهستان برفی هنگام غروب',
      'en': 'Cozy cabin in snowy mountains at golden sunset',
    },
    {
      'fa': 'گرگ سایبری با چشمان درخشان سفید',
      'en': 'Cybernetic silver wolf with glowing white eyes, dark background',
    },
    {
      'fa': 'معماری مدرن سفید و مشکی کنار دریا',
      'en': 'Ultra modern black and white minimalist villa by the ocean',
    },
  ];

  @override
  void initState() {
    super.initState();
    _refreshUsage();
  }

  Future<void> _refreshUsage() async {
    final u = await MindxAiService.getTodayUsage();
    if (mounted) setState(() => _usedToday = u);
  }

  Future<void> _pickReference() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null && mounted) {
      setState(() => _referenceImage = File(picked.path));
    }
  }

  Future<void> _startGeneration() async {
    final text = _promptCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t('prompt_hint', widget.isFa))),
      );
      return;
    }

    if (_usedToday + _batchCount > widget.dailyLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t('quota_reached', widget.isFa))),
      );
      return;
    }

    setState(() {
      _loading = true;
      _currentResults.clear();
    });

    try {
      final stylePrompt = _styles[_selectedStyleKey]!['prompt']!;
      final w = _ratios[_selectedRatioKey]!['w'] as int;
      final h = _ratios[_selectedRatioKey]!['h'] as int;

      final images = await MindxAiService.generateBatch(
        rawPrompt: text,
        stylePrompt: stylePrompt,
        width: w,
        height: h,
        batchCount: _batchCount,
        referenceImage: widget.img2imgEnabled ? _referenceImage : null,
      );

      for (int i = 0; i < images.length; i++) {
        await MindxAiService.saveToGallery(images[i], i + 1);
      }

      await MindxAiService.incrementUsage(images.length);
      await _refreshUsage();
      widget.onImageGenerated();

      if (mounted) {
        setState(() => _currentResults.addAll(images));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isFa
                ? 'خطا در ارتباط با سرور؛ اینترنت را بررسی کنید'
                : 'Connection error; please check your internet'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _shareBytes(Uint8List bytes, int idx) async {
    final file = await MindxAiService.saveToGallery(bytes, idx);
    await Share.shareXFiles([XFile(file.path)], text: 'Created with MINDX AI');
  }

  @override
  Widget build(BuildContext context) {
    final isFa = widget.isFa;
    final isDark = widget.isDark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        if (widget.notice.trim().isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: MindxTheme.luxuryCard(isDark),
            child: Row(
              children: [
                const Icon(Icons.notifications_active_outlined, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.notice,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),

        // کارت ورودی پرامپت و ایده‌های آماده
        Container(
          padding: const EdgeInsets.all(16),
          decoration: MindxTheme.luxuryCard(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.t('studio', isFa),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white12 : Colors.black12,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_usedToday / ${widget.dailyLimit}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promptCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: AppStrings.t('prompt_hint', isFa),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.t('presets', isFa),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _presets.map((p) {
                    final label = isFa ? p['fa']! : p['en']!;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8, right: 4),
                      child: ActionChip(
                        label: Text(label, style: const TextStyle(fontSize: 12)),
                        onPressed: () => setState(() => _promptCtrl.text = label),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // کارت تنظیمات سبک، ابعاد و عکس مرجع
        Container(
          padding: const EdgeInsets.all(16),
          decoration: MindxTheme.luxuryCard(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t('style', isFa),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _styles.entries.map((e) {
                  final selected = _selectedStyleKey == e.key;
                  return ChoiceChip(
                    label: Text(isFa ? e.value['fa']! : e.value['en']!),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedStyleKey = e.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _selectedRatioKey,
                      decoration: InputDecoration(
                        labelText: AppStrings.t('ratio', isFa),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: _ratios.entries
                          .map((r) => DropdownMenuItem(
                                value: r.key,
                                child: Text(isFa ? r.value['fa'] : r.value['en'],
                                    style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedRatioKey = v!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      value: _batchCount,
                      decoration: InputDecoration(
                        labelText: AppStrings.t('count', isFa),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: [1, 2, 3, 4]
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text('$c', style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _batchCount = v!),
                    ),
                  ),
                ],
              ),
              if (widget.img2imgEnabled) ...[
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickReference,
                        icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                        label: Text(
                          _referenceImage == null
                              ? AppStrings.t('pick_img', isFa)
                              : AppStrings.t('clear_img', isFa),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    if (_referenceImage != null) ...[
                      const SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(_referenceImage!, width: 44, height: 44, fit: BoxFit.cover),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _referenceImage = null),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // دکمه اصلی ساخت تصویر
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.white : Colors.black,
              foregroundColor: isDark ? Colors.black : Colors.white,
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            onPressed: _loading ? null : _startGeneration,
            icon: _loading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark ? Colors.black : Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(
              _loading ? AppStrings.t('generating', isFa) : AppStrings.t('generate', isFa),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // نمایش نتایج ساخته‌شده
        ..._currentResults.asMap().entries.map((entry) {
          final idx = entry.key;
          final bytes = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: MindxTheme.luxuryCard(isDark),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Image.memory(bytes, fit: BoxFit.cover, width: double.infinity),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isFa ? 'ذخیره خودکار در گالری انجام شد ✓' : 'Auto-saved to Gallery ✓',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _shareBytes(bytes, idx + 1),
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: Text(AppStrings.t('share', isFa)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
