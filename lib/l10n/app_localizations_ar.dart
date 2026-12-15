// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageName => 'العربية';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختر لغتك';

  @override
  String get appTagline => 'تجربة طعام راقية';

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get signInSubtitle => 'سجّل الدخول لمتابعة تجربتك';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get orContinueWith => 'أو تابع باستخدام';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordInfo =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String get checkYourInbox => 'تحقّق من بريدك';

  @override
  String resetLinkSent(Object email) {
    return 'أرسلنا رابط إعادة التعيين إلى\n$email';
  }

  @override
  String get done => 'تم';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createAccountTitle => 'إنشاء حساب';

  @override
  String get signUpSubtitle => 'انضم إلينا لتجربة طعام لا تُنسى';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get passwordHint => '6 أحرف على الأقل';

  @override
  String get enterName => 'يرجى إدخال اسمك';

  @override
  String get enterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get enterNewPassword => 'يرجى اختيار كلمة مرور';

  @override
  String get atLeast6 => '6 أحرف على الأقل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get confirmYourPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get iAgreeTo => 'أوافق على ';

  @override
  String get termsPrivacy => 'الشروط وسياسة الخصوصية';

  @override
  String get acceptTerms => 'يرجى قبول الشروط للمتابعة';

  @override
  String get orSignUpWith => 'أو أنشئ حسابًا باستخدام';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String continueWith(Object provider) {
    return 'المتابعة باستخدام $provider';
  }

  @override
  String get errWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errEmailInUse => 'يوجد حساب بهذا البريد الإلكتروني بالفعل';

  @override
  String get errInvalidEmail => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get errWeakPassword => 'كلمة المرور ضعيفة جدًا';

  @override
  String get errUserDisabled => 'تم تعطيل هذا الحساب';

  @override
  String get errTooManyRequests =>
      'محاولات كثيرة جدًا. انتظر قليلًا ثم حاول مجددًا';

  @override
  String get errNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errEmailSignInDisabled =>
      'تسجيل الدخول بالبريد الإلكتروني غير مفعّل بعد';

  @override
  String get errGoogleFailed => 'فشل تسجيل الدخول عبر Google. حاول مجددًا';

  @override
  String get errGeneric => 'حدث خطأ ما. حاول مجددًا';

  @override
  String get enterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get enterValidEmail => 'يرجى إدخال بريد إلكتروني صالح';

  @override
  String get enterPhone => 'يرجى إدخال رقم هاتفك';

  @override
  String get enterValidPhone => 'يرجى إدخال رقم هاتف صالح';

  @override
  String get morning => 'الصباح';

  @override
  String get afternoon => 'بعد الظهر';

  @override
  String get evening => 'المساء';

  @override
  String get openEveryDay => 'مفتوح كل يوم ';

  @override
  String get timesOutsideDisabled => 'الأوقات خارج ساعات العمل غير متاحة.';

  @override
  String get date => 'التاريخ';

  @override
  String get time => 'الوقت';

  @override
  String get today => 'اليوم';

  @override
  String todayDate(Object date) {
    return 'اليوم، $date';
  }

  @override
  String addedToCart(Object item) {
    return 'تمت إضافة $item إلى السلة!';
  }

  @override
  String get viewCart => 'عرض السلة';

  @override
  String results(int count) {
    return 'النتائج ($count)';
  }

  @override
  String get myFavorites => 'مفضّلاتي';

  @override
  String get popularDishes => 'الأطباق الأكثر طلبًا';

  @override
  String get bookATable => 'احجز طاولة';

  @override
  String get noFavoritesYet => 'لا توجد مفضّلات بعد';

  @override
  String get tapHeartToSave => 'اضغط ♡ على طبق لحفظه هنا';

  @override
  String get browseTheMenu => 'تصفّح القائمة';

  @override
  String get noDishesFound => 'لم يتم العثور على أطباق';

  @override
  String get showFullMenu => 'عرض القائمة كاملة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCart => 'السلة';

  @override
  String get navBookings => 'الحجوزات';

  @override
  String get navProfile => 'حسابي';

  @override
  String get viewAll => 'الكل';

  @override
  String get favorites => 'المفضّلة';

  @override
  String get searchHint => 'اكتشف طبقك المفضّل...';

  @override
  String noDishCalled(Object query) {
    return 'لا يوجد طبق باسم «$query» في قائمتنا';
  }

  @override
  String get closeMenu => 'إغلاق القائمة';

  @override
  String get openingHours => 'ساعات العمل';

  @override
  String get sameHoursNote => 'التوصيل والحجوزات تتبع نفس الساعات.';

  @override
  String todaySuffix(Object day) {
    return '$day (اليوم)';
  }

  @override
  String aboutText(Object hours) {
    return 'مأكولات مغربية وإيطالية وأمريكية وآسيوية. اطلب التوصيل إلى المنزل أو احجز طاولتك، كل يوم من $hours.';
  }

  @override
  String version(Object version) {
    return 'الإصدار $version';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get logOutQuestion => 'تسجيل الخروج؟';

  @override
  String get cartWillBeCleared => 'سيتم إفراغ سلتك.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get myCart => 'سلتي';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get aboutApp => 'حول Gourmet Elite';

  @override
  String get welcomeBackShort => 'مرحبًا بعودتك';

  @override
  String get memberLabel => 'عضو في Gourmet Elite';

  @override
  String get openNow => 'مفتوح الآن';

  @override
  String get closedNow => 'مغلق الآن';

  @override
  String closesAt(Object time) {
    return 'يغلق على الساعة $time • التوصيل والطاولات متاحة';
  }

  @override
  String opensAt(Object time) {
    return 'يفتح على الساعة $time • يمكنك الطلب لوقت لاحق';
  }

  @override
  String get orderNow => 'اطلب الآن';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get free => 'مجانًا';

  @override
  String get size => 'الحجم';

  @override
  String get chooseOne => 'اختر واحدًا';

  @override
  String get extras => 'إضافات';

  @override
  String get optional => 'اختياري';

  @override
  String get noteForKitchen => 'ملاحظة للمطبخ';

  @override
  String get noteHint => 'بدون بصل، صلصة إضافية، مطهو جيدًا...';

  @override
  String get popular => 'رائج';

  @override
  String ratings(Object count, Object rating) {
    return '$rating · $count تقييم';
  }

  @override
  String minutes(Object count) {
    return '$count د';
  }

  @override
  String get included => 'مشمول';

  @override
  String moreFrom(Object category) {
    return 'المزيد من المطبخ $category';
  }

  @override
  String addToCart(Object price, Object quantity) {
    return 'أضف $quantity · $price';
  }

  @override
  String itemRemoved(Object name) {
    return 'تمت إزالة $name';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get chooseDeliveryTime => 'يرجى اختيار وقت التوصيل';

  @override
  String deliveryTimeUnavailable(Object hours) {
    return 'وقت التوصيل هذا لم يعد متاحًا. نوصّل من $hours.';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طبق',
      many: '$count طبقًا',
      few: '$count أطباق',
      two: 'طبقان',
      one: 'طبق واحد',
      zero: 'لا أطباق',
    );
    return '$_temp0';
  }

  @override
  String get orderConfirmed => 'تم تأكيد الطلب!';

  @override
  String deliveryOn(Object date, Object time) {
    return 'التوصيل يوم $date على الساعة $time';
  }

  @override
  String get yourCart => 'سلتك';

  @override
  String get cartEmpty => 'سلتك فارغة';

  @override
  String get cartEmptyHint => 'أضف بعض الأطباق من القائمة لطلب التوصيل.';

  @override
  String get browseMenu => 'تصفّح القائمة';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String homeDelivery(Object items) {
    return 'توصيل إلى المنزل • $items';
  }

  @override
  String get yourOrder => 'طلبك';

  @override
  String get deliveryTime => 'وقت التوصيل';

  @override
  String get deliveryLeadNote =>
      'يحتاج التوصيل إلى 45 دقيقة على الأقل للتحضير.';

  @override
  String get deliveryDetails => 'تفاصيل التوصيل';

  @override
  String get addressHint => 'العنوان (الشارع، العمارة، الشقة)';

  @override
  String get enterAddress => 'يرجى إدخال عنوان التوصيل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get notesHint => 'ملاحظات (بدون بصل، اطرق الجرس مرتين...)';

  @override
  String get summary => 'الملخّص';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get total => 'المجموع';

  @override
  String get chooseDeliveryDateTime => 'اختر تاريخ ووقت التوصيل';

  @override
  String placeOrder(Object price) {
    return 'اطلب الآن • $price';
  }

  @override
  String get ordersSubtitle => 'طلبات التوصيل وحجوزات الطاولات';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get noReservationsYet => 'لا توجد حجوزات بعد';

  @override
  String get deliveries => 'التوصيل';

  @override
  String get reservations => 'الحجوزات';

  @override
  String get couldNotLoadHistory => 'تعذّر تحميل السجل';

  @override
  String deliveryWhen(Object when) {
    return 'توصيل • $when';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'قيد الانتظار',
      'confirmed': 'مؤكَّد',
      'delivered': 'تم التوصيل',
      'cancelled': 'ملغى',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String seatingName(String seating) {
    String _temp0 = intl.Intl.selectLogic(seating, {
      'Indoor': 'داخل المطعم',
      'Terrace': 'الشرفة',
      'VIP': 'صالة كبار الشخصيات',
      'other': '$seating',
    });
    return '$_temp0';
  }

  @override
  String guestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ضيف',
      many: '$count ضيفًا',
      few: '$count ضيوف',
      two: 'ضيفان',
      one: 'ضيف واحد',
    );
    return '$_temp0';
  }

  @override
  String get chooseReservationTime => 'يرجى اختيار وقت الحجز';

  @override
  String timeUnavailable(Object hours) {
    return 'هذا الوقت لم يعد متاحًا. نحن مفتوحون من $hours.';
  }

  @override
  String get tableReserved => 'تم حجز الطاولة!';

  @override
  String dateAt(Object date, Object time) {
    return '$date على الساعة $time';
  }

  @override
  String underName(Object name) {
    return 'باسم $name';
  }

  @override
  String get bookATableSubtitle => 'احجز مكانك في Gourmet Elite';

  @override
  String get when => 'متى';

  @override
  String get tablesLeadNote => 'يمكن حجز الطاولات قبل 30 دقيقة على الأقل.';

  @override
  String get guests => 'الضيوف';

  @override
  String get numberOfGuests => 'عدد الضيوف';

  @override
  String moreThanGuests(Object count) {
    return 'لأكثر من $count ضيوف، يرجى الاتصال بالمطعم.';
  }

  @override
  String get seating => 'مكان الجلوس';

  @override
  String get yourDetails => 'معلوماتك';

  @override
  String get specialRequestsHint =>
      'طلبات خاصة (عيد ميلاد، حساسية، كرسي أطفال...)';

  @override
  String get chooseDateTime => 'اختر التاريخ والوقت';

  @override
  String get confirmReservation => 'تأكيد الحجز';

  @override
  String get myProfile => 'حسابي';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get editProfile => 'تعديل الحساب';

  @override
  String get guest => 'زائر';

  @override
  String get profilePhoto => 'صورة الملف الشخصي';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get photoFailed => 'تعذّر تحميل هذه الصورة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notSet => 'غير محدد';

  @override
  String get profileUpdated => 'تم تحديث الحساب';

  @override
  String get yourName => 'اسمك';

  @override
  String get phoneOptional => 'الهاتف (اختياري)';

  @override
  String get addressOptional => 'عنوان التوصيل (اختياري)';

  @override
  String get addressHintShort => 'الشارع، العمارة، المدينة';

  @override
  String get saveChanges => 'حفظ التغييرات';
}
