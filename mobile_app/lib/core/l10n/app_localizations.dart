import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiny hand-written i18n (no code generation) so it is easy to read.
///
/// Add a string: put the key in BOTH maps below, then use `context.tr('key')`.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('ar'), Locale('en')];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  String tr(String key) => _strings[locale.languageCode]?[key] ?? key;

  static const delegate = _Delegate();

  static const _strings = <String, Map<String, String>>{
    'en': {
      'app_name': 'Saraha',
      'login': 'Log in',
      'signup': 'Sign up',
      'logout': 'Log out',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm password',
      'first_name': 'First name',
      'last_name': 'Last name',
      'phone_optional': 'Phone (optional)',
      'required': 'This field is required',
      'invalid_email': 'Enter a valid email',
      'password_min': 'At least 8 characters',
      'password_strong':
          'Use upper and lower case letters, a number and a symbol',
      'password_mismatch': 'Passwords do not match',
      'name_min': 'At least 3 characters',
      'no_account': "Don't have an account? Sign up",
      'have_account': 'Already have an account? Log in',
      'confirm_email_title': 'Confirm your email',
      'confirm_email_hint': 'Enter the 6-digit code we sent to',
      'otp': 'Code',
      'otp_invalid': 'Enter the 6-digit code',
      'confirm': 'Confirm',
      'resend_code': 'Resend code',
      'resend_in': 'Resend in',
      'forgot_password': 'Forgot password?',
      'forgot_title': 'Forgot your password?',
      'forgot_hint': "Enter your email and we'll send you a 6-digit code.",
      'send_code': 'Send code',
      'reset_title': 'Reset password',
      'reset_hint': 'We sent a 6-digit code to',
      'reset_button': 'Reset password',
      'password_reset_done': 'Password changed. Log in with the new one.',
      'back_to_login': 'Back to log in',
      'forgot_sent': 'If the email is registered, a code was sent.',
      'code_sent': 'A new code was sent to your email',
      'email_confirmed': 'Email confirmed. You can log in now.',
      'signup_done': 'Account created. Check your email for the code.',
      'home_title': 'Home',
      'home_welcome': 'You are logged in.',
      'home_todo':
          'Inbox, send page and settings are the next features. See mobile_app/README.md.',
      'inbox': 'Inbox',
      'settings': 'Settings',
      'filter_all': 'All',
      'filter_unread': 'Unread',
      'filter_starred': 'Starred',
      'no_messages': 'No messages yet',
      'load_more': 'Load more',
      'retry': 'Retry',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'delete_message_q': 'Delete this message?',
      'share_title': 'Your ID',
      'theme': 'Theme',
      'theme_light': 'Light',
      'theme_dark': 'Dark',
      'danger_zone': 'Danger zone',
      'share_hint':
          'Give this ID to people so they can send you anonymous messages.',
      'copy': 'Copy',
      'copied': 'Copied',
      'attachment': 'Attachment',
      'profile': 'Profile',
      'save': 'Save',
      'saved': 'Saved',
      'change_photo': 'Change photo',
      'change_password': 'Change password',
      'current_password': 'Current password',
      'new_password': 'New password',
      'password_changed': 'Password changed. Other devices were logged out.',
      'delete_account': 'Delete account',
      'delete_account_warning':
          'This deletes your account and all your messages permanently. Enter your password to confirm.',
      'send_anonymous': 'Send an anonymous message',
      'enter_id_or_link': 'Paste the ID or link of the person',
      'id_invalid': 'This does not look like a valid ID',
      'continue': 'Continue',
      'send_to': 'Send an anonymous message to',
      'message_hint': 'Write something honest...',
      'send': 'Send',
      'sent_ok': 'Your message was sent anonymously.',
      'send_another': 'Send another',
      'attach': 'Attach image',
      'attachments_max': 'You can attach up to 3 files',
      'message_empty': 'Write a message or attach a file',
      'go_login': 'Back to login',
      'language': 'العربية',
    },
    'ar': {
      'app_name': 'صراحة',
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'logout': 'تسجيل الخروج',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'confirm_password': 'تأكيد كلمة المرور',
      'first_name': 'الاسم الأول',
      'last_name': 'اسم العائلة',
      'phone_optional': 'رقم الموبايل (اختياري)',
      'required': 'الحقل ده مطلوب',
      'invalid_email': 'اكتب إيميل صحيح',
      'password_min': '8 حروف على الأقل',
      'password_strong': 'استخدم حروف كبيرة وصغيرة ورقم ورمز',
      'password_mismatch': 'كلمتين المرور مش متطابقين',
      'name_min': '3 حروف على الأقل',
      'no_account': 'معندكش حساب؟ سجل دلوقتي',
      'have_account': 'عندك حساب؟ سجل دخول',
      'confirm_email_title': 'أكد إيميلك',
      'confirm_email_hint': 'اكتب الكود المكون من 6 أرقام اللي اتبعت على',
      'otp': 'الكود',
      'otp_invalid': 'اكتب الكود المكون من 6 أرقام',
      'confirm': 'تأكيد',
      'resend_code': 'ابعت الكود تاني',
      'resend_in': 'إعادة الإرسال بعد',
      'forgot_password': 'نسيت كلمة المرور؟',
      'forgot_title': 'نسيت كلمة المرور؟',
      'forgot_hint': 'اكتب إيميلك وهنبعتلك كود من 6 أرقام.',
      'send_code': 'ابعت الكود',
      'reset_title': 'إعادة تعيين كلمة المرور',
      'reset_hint': 'بعتنا كود من 6 أرقام على',
      'reset_button': 'غيّر كلمة المرور',
      'password_reset_done': 'اتغيرت كلمة المرور. سجل دخول بالجديدة.',
      'back_to_login': 'رجوع لتسجيل الدخول',
      'forgot_sent': 'لو الإيميل مسجل، الكود اتبعت.',
      'code_sent': 'اتبعت كود جديد على إيميلك',
      'email_confirmed': 'اتأكد الإيميل. تقدر تسجل دخول دلوقتي.',
      'signup_done': 'اتعمل الحساب. شوف الكود على إيميلك.',
      'home_title': 'الرئيسية',
      'home_welcome': 'انت مسجل دخول.',
      'home_todo':
          'الـ inbox وصفحة الإرسال والإعدادات هي الـ features الجاية. شوف mobile_app/README.md.',
      'inbox': 'الرسائل',
      'settings': 'الإعدادات',
      'filter_all': 'الكل',
      'filter_unread': 'غير مقروء',
      'filter_starred': 'المميزة',
      'no_messages': 'مفيش رسائل لسه',
      'load_more': 'عرض المزيد',
      'retry': 'حاول تاني',
      'delete': 'حذف',
      'cancel': 'إلغاء',
      'delete_message_q': 'تمسح الرسالة دي؟',
      'share_title': 'الـ ID بتاعك',
      'theme': 'المظهر',
      'theme_light': 'فاتح',
      'theme_dark': 'ليلي',
      'danger_zone': 'منطقة الخطر',
      'share_hint': 'ادي الـ ID ده للناس عشان يبعتولك رسائل مجهولة.',
      'copy': 'نسخ',
      'copied': 'اتنسخ',
      'attachment': 'مرفق',
      'profile': 'الملف الشخصي',
      'save': 'حفظ',
      'saved': 'اتحفظ',
      'change_photo': 'غيّر الصورة',
      'change_password': 'تغيير كلمة المرور',
      'current_password': 'كلمة المرور الحالية',
      'new_password': 'كلمة المرور الجديدة',
      'password_changed': 'اتغيرت كلمة المرور. الأجهزة التانية اتسجل خروجها.',
      'delete_account': 'حذف الحساب',
      'delete_account_warning':
          'ده هيمسح حسابك وكل رسايلك نهائيًا. اكتب كلمة المرور للتأكيد.',
      'send_anonymous': 'ابعت رسالة مجهولة',
      'enter_id_or_link': 'الصق الـ ID أو الرابط بتاع الشخص',
      'id_invalid': 'ده شكله مش ID صحيح',
      'continue': 'استمرار',
      'send_to': 'ابعت رسالة مجهولة إلى',
      'message_hint': 'اكتب حاجة بصراحة...',
      'send': 'إرسال',
      'sent_ok': 'رسالتك اتبعتت بشكل مجهول.',
      'send_another': 'ابعت رسالة تانية',
      'attach': 'إرفاق صورة',
      'attachments_max': 'تقدر ترفق 3 ملفات بالكتير',
      'message_empty': 'اكتب رسالة أو ارفق ملف',
      'go_login': 'الرجوع لتسجيل الدخول',
      'language': 'English',
    },
  };
}

class _Delegate extends LocalizationsDelegate<AppLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_Delegate old) => false;
}

extension TrContext on BuildContext {
  String tr(String key) => AppLocalizations.of(this).tr(key);
}

/// Holds the current language (default Arabic) and remembers it.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(Locale(_prefs.getString(_key) ?? 'ar'));

  final SharedPreferences _prefs;
  static const _key = 'language';

  Future<void> toggle() async {
    final next = state.languageCode == 'ar' ? 'en' : 'ar';
    await _prefs.setString(_key, next);
    emit(Locale(next));
  }
}
