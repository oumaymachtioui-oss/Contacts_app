// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دليل جهات الاتصال';

  @override
  String get appSubtitle => 'أدِر جهات اتصالك بسهولة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get signupTitle => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailRequired => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get invalidEmail => 'البريد الإلكتروني غير صالح';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'يرجى إدخال كلمة المرور';

  @override
  String get passwordMinLength => 'يجب ألا تقل كلمة المرور عن 6 أحرف';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get send => 'إرسال';

  @override
  String get recoveryInstructions =>
      'إذا كان الحساب موجودًا، فقد تم إعداد تعليمات الاسترداد.';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get firstNameRequired => 'يرجى إدخال الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get lastNameRequired => 'يرجى إدخال اسم العائلة';

  @override
  String get phone => 'الهاتف';

  @override
  String get phoneRequired => 'يرجى إدخال رقم الهاتف';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get alreadyAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String welcomeNewAccount(String name) {
    return 'مرحبًا $name! تم إنشاء الحساب.';
  }

  @override
  String registrationLoginFailed(String message) {
    return 'تم إنشاء الحساب، لكن تعذّر تسجيل الدخول تلقائيًا: $message';
  }

  @override
  String get contactsHeading => 'دليل جهات الاتصال';

  @override
  String get searchContacts => 'ابحث عن جهة اتصال...';

  @override
  String contactsCount(int count) {
    return 'جهات الاتصال ($count)';
  }

  @override
  String get noContacts => 'لم يتم العثور على جهات اتصال';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get editContact => 'تعديل جهة الاتصال';

  @override
  String get selectPhoto => 'إضافة صورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get contactDetails => 'تفاصيل جهة الاتصال';

  @override
  String get save => 'حفظ';

  @override
  String get deleteContactTitle => 'هل تريد حذف جهة الاتصال هذه؟';

  @override
  String contactWillBeDeleted(String name) {
    return 'سيتم حذف $name.';
  }

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String requiredField(String field) {
    return 'حقل $field مطلوب';
  }

  @override
  String get detailName => 'الاسم';

  @override
  String get detailPhone => 'الهاتف';

  @override
  String get detailEmail => 'البريد الإلكتروني';

  @override
  String get favoritesOnly => 'المفضلة فقط';

  @override
  String get sortContacts => 'ترتيب جهات الاتصال';

  @override
  String get sortByName => 'حسب الاسم';

  @override
  String get newestFirst => 'الأحدث أولاً';

  @override
  String get oldestFirst => 'الأقدم أولاً';

  @override
  String get markFavorite => 'إضافة إلى المفضلة';

  @override
  String get removeFavorite => 'إزالة من المفضلة';

  @override
  String get offlineMode =>
      'وضع عدم الاتصال: ستتم مزامنة التغييرات عند عودة الشبكة.';

  @override
  String pendingChanges(int count) {
    return 'تغييرات معلقة للمزامنة: $count';
  }

  @override
  String contactAccessibleLabel(String name, String phone) {
    return '$name، الهاتف $phone';
  }

  @override
  String get callContact => 'اتصال';

  @override
  String get smsContact => 'إرسال رسالة نصية';

  @override
  String get cannotOpenPhoneApp => 'لا يوجد تطبيق لفتح هذا الإجراء.';

  @override
  String get importCsv => 'استيراد CSV';

  @override
  String get exportCsv => 'تصدير إلى CSV';

  @override
  String get csvHeaderError =>
      'يجب أن يحتوي ملف CSV على أعمدة nom وprenom وtelephone.';

  @override
  String csvImportSummary(int imported, int duplicates, int invalid) {
    return 'تم الاستيراد: $imported · تم تجاهل المكرر: $duplicates · الصفوف غير الصالحة: $invalid';
  }

  @override
  String get csvExportSaved => 'تم تصدير ملف CSV.';
}
