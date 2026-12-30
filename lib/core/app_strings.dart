class AppStrings {
  static String t(String key, bool isFa) {
    final map = <String, List<String>>{
      'studio': ['استودیو ساخت', 'AI Studio'],
      'gallery': ['گالری من', 'My Gallery'],
      'admin': ['پنل مدیریت', 'Admin'],
      'prompt_hint': [
        'توصیف عکس را به فارسی یا انگلیسی بنویسید...',
        'Describe your image in English or Persian...'
      ],
      'presets': ['ایده‌های آماده (یک لمس)', 'Quick Ideas (1-Tap)'],
      'style': ['سبک هنری', 'Art Style'],
      'ratio': ['ابعاد تصویر', 'Aspect Ratio'],
      'count': ['تعداد', 'Batch'],
      'ref_image': ['الهام از عکس گالری (اختیاری)', 'Gallery Reference Image (Optional)'],
      'pick_img': ['انتخاب عکس از گالری', 'Pick from Gallery'],
      'clear_img': ['حذف عکس مرجع', 'Remove Reference'],
      'generate': ['خلق تصویر با هوش مصنوعی', 'Generate AI Image'],
      'generating': ['در حال خلق شاهکار شما...', 'Creating your masterpiece...'],
      'save': ['ذخیره در گوشی', 'Save'],
      'share': ['ارسال', 'Share'],
      'empty_gallery': [
        'هنوز عکسی ساخته نشده است. از تب استودیو شروع کنید!',
        'No images yet. Start creating in Studio!'
      ],
      'quota_reached': [
        'سقف سهمیه روزانه به پایان رسید',
        'Daily generation limit reached'
      ],
      'admin_title': ['ورود به پنل مدیریت MINDX AI', 'MINDX AI Admin Login'],
      'admin_pass': ['رمز عبور مدیر', 'Admin Password'],
      'login': ['ورود امن', 'Secure Login'],
      'daily_limit': ['سقف تولید روزانه هر کاربر', 'Daily User Image Limit'],
      'img2img_toggle': ['فعال بودن قابلیت عکس به عکس', 'Enable Image-to-Image'],
      'notice_label': ['پیام اطلاع‌رسانی بالای صفحه', 'Top Banner Notice'],
      'save_settings': ['ذخیره تنظیمات مدیریت', 'Save Admin Settings'],
    };
    final entry = map[key];
    if (entry == null) return key;
    return isFa ? entry[0] : entry[1];
  }
}
