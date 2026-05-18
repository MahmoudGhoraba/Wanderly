// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'واندرلي';

  @override
  String get getDirections => 'الحصول على الاتجاهات';

  @override
  String get editPlace => 'تعديل المكان';

  @override
  String get messageOwner => 'مراسلة المالك';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get saveToEnableReminders => 'احفظ هذا المكان لتفعيل التذكيرات.';

  @override
  String get localTips => 'نصائح محلية';

  @override
  String get reviews => 'التقييمات';

  @override
  String get about => 'حول';

  @override
  String get communityReviews => 'تقييمات المجتمع';

  @override
  String get writeReview => 'اكتب تقييمًا';

  @override
  String get noReviewsYet => 'لا توجد تقييمات بعد';

  @override
  String get shareExperienceWithCommunity => 'شارك تجربتك مع المجتمع';

  @override
  String get reviewHint => 'صف زيارتك، ماذا أعجبك أو لم يعجبك؟ (اختياري)';

  @override
  String get wanderlySpot => 'مكان واندرلي';

  @override
  String get defaultPlaceDescription =>
      'استكشف هذا المكان الجميل الذي أضافه مجتمع واندرلي.';

  @override
  String get chat => 'دردشة';

  @override
  String reviewsCount(String count) {
    return 'تقييمات $count';
  }

  @override
  String kmAway(String km) {
    return '$km كم بعيدًا';
  }

  @override
  String mAway(String m) {
    return '$m م بعيدًا';
  }

  @override
  String sharePlace(String name, String description) {
    return 'تعرّف على $name في واندرلي! $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'تعذر تحميل التقييمات: $error';
  }

  @override
  String get youAlreadyReviewed =>
      'لقد قيّمت هذا المكان بالفعل. استخدم القائمة الموجودة في تقييمك للتعديل.';

  @override
  String get editingYourReview => 'تعديل تقييمك';

  @override
  String get shareYourExperience => 'شارك تجربتك…';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get updateReview => 'تحديث التقييم';

  @override
  String get beFirstToReview => 'كن أول من يقيّم هذا المكان!';

  @override
  String get deleteReview => 'حذف التقييم؟';

  @override
  String get deleteCannotBeUndone => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get showOriginal => 'عرض النص الأصلي';

  @override
  String get showTranslation => 'عرض الترجمة';

  @override
  String get translationUnavailable => 'الترجمة غير متوفرة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get interests => 'الاهتمامات';

  @override
  String get noInterestsSelected => 'لم يتم تحديد اهتمامات';

  @override
  String get budgetRange => 'نطاق الميزانية';

  @override
  String get notSet => 'غير محدد';

  @override
  String get language => 'اللغة';

  @override
  String get systemDefault => 'الافتراضي للنظام';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get languageSubtitle =>
      'تغيير اللغة سيترجم أيضًا أسماء الأماكن والأوصاف تلقائيًا.';

  @override
  String get apply => 'تطبيق';

  @override
  String get chatAvailability => 'توفر الدردشة';

  @override
  String get alwaysAvailable => 'متاح دائمًا';

  @override
  String get scheduled => 'مجدول';

  @override
  String get editSchedule => 'تعديل الجدول';

  @override
  String get controlWhenOthersMessage => 'تحكم في وقت مراسلة الآخرين لك.';

  @override
  String get useSchedule => 'استخدام جدول زمني';

  @override
  String get outsideSchedule => 'خارج الجدول الزمني';

  @override
  String get weeklySchedule => 'الجدول الأسبوعي';

  @override
  String get save => 'حفظ';

  @override
  String get savedPlaces => 'الأماكن المحفوظة';

  @override
  String get noSavedPlaces => 'لا توجد أماكن محفوظة بعد';

  @override
  String get myPlaces => 'أماكني';

  @override
  String get noPlacesAdded => 'لم تتم إضافة أماكن بعد';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get madeWithLove => 'صُنع بـ ❤️ للمسافرين';

  @override
  String get leaderboard => 'لوحة المتصدرين';

  @override
  String get changeArea => 'تغيير المنطقة';

  @override
  String get allUsers => 'جميع المستخدمين';

  @override
  String get superUsers => 'المستخدمون المميزون';

  @override
  String get customArea => 'منطقة مخصصة';

  @override
  String get showingEveryone => 'عرض الجميع';

  @override
  String kmRadius(String km) {
    return 'دائرة $km كم';
  }

  @override
  String get superUser => 'مستخدم مميز';

  @override
  String get yourPosition => 'موقعك';

  @override
  String get notRankedInArea => 'غير مصنف في هذه المنطقة';

  @override
  String get pts => 'نقطة';

  @override
  String get places => 'أماكن';

  @override
  String get noUsersYet => 'لا يوجد مستخدمون بعد.';

  @override
  String get noSuperUsersYet => 'لا يوجد مستخدمون مميزون بعد.';

  @override
  String get noUsersInArea => 'لا يوجد مستخدمون في هذه المنطقة بعد.';

  @override
  String get noSuperUsersInArea =>
      'لا يوجد مستخدمون مميزون في هذه المنطقة بعد.';

  @override
  String get couldNotLoadLeaderboard => 'تعذر تحميل لوحة المتصدرين.';

  @override
  String get badgeTopExplorer => 'مستكشف متميز';

  @override
  String get badgeHelpfulReviewer => 'مقيّم مفيد';

  @override
  String get badgeChatHelper => 'مساعد الدردشة';

  @override
  String get badgeCommunityHelper => 'مساعد المجتمع';

  @override
  String get badgeRisingStar => 'نجم صاعد';

  @override
  String get search => 'بحث';

  @override
  String get searchPlaces => 'البحث عن أماكن…';

  @override
  String get noResultsFound => 'لم يتم العثور على نتائج.';

  @override
  String get explore => 'استكشاف';

  @override
  String get messages => 'الرسائل';

  @override
  String get noConversationsYet => 'لا توجد محادثات بعد.';

  @override
  String get typeMessage => 'اكتب رسالة…';

  @override
  String get completeYourProfile => 'أكمل ملفك الشخصي';

  @override
  String get personalizeExperience => 'ساعدنا في تخصيص تجربتك';

  @override
  String get yourName => 'اسمك';

  @override
  String get whatInterestsYou => 'ما الذي يثير اهتمامك؟';

  @override
  String get selectCategories => 'اختر فئاتك المفضلة (اختياري)';

  @override
  String get preferredBudget => 'نطاق الميزانية المفضل';

  @override
  String get selectOne => 'اختر واحدة أو أكثر (اختياري)';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get name => 'الاسم';

  @override
  String get addPlace => 'إضافة مكان';

  @override
  String get placeName => 'اسم المكان';

  @override
  String get description => 'الوصف';

  @override
  String get category => 'الفئة';

  @override
  String get tips => 'نصائح';

  @override
  String get addTip => 'إضافة نصيحة';

  @override
  String get budget => 'الميزانية';

  @override
  String get pickLocation => 'اختر الموقع';

  @override
  String get uploadImage => 'رفع صورة';

  @override
  String get submit => 'إرسال';

  @override
  String get userNotFound => 'المستخدم غير موجود';

  @override
  String get errorLoadingProfile => 'خطأ في تحميل الملف الشخصي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get orContinueWith => 'أو تابع بـ';

  @override
  String get continueWithGoogle => 'تابع بحساب Google';

  @override
  String get couldNotLoadConversations => 'Could not load conversations.';

  @override
  String get startConversationSubtitle =>
      'Message a place owner to start a conversation.';

  @override
  String rePlace(String placeName) {
    return 'Re: $placeName';
  }

  @override
  String get conversation => 'Conversation';

  @override
  String get startConversationHint => 'Start a conversation...';

  @override
  String get wanderlyAi => 'Wanderly AI';

  @override
  String get premiumLocalCompanion => 'Premium Local Companion';

  @override
  String get chatbotHint => 'Ask Wanderly AI anything...';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get placeLimitReached => 'Upload Limit Reached';

  @override
  String get placeLimitDescription =>
      'Free users are limited to 3 place submissions. Upgrade to premium for unlimited uploads and get featured!';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get setPlaceLocationFirst => 'Please select a location first.';

  @override
  String failedToAddPlace(String error) {
    return 'Failed to save place: $error';
  }

  @override
  String get placeNameHint => 'Enter the name of the place...';

  @override
  String get nameRequired => 'Please enter a place name.';

  @override
  String get placeDescriptionHint =>
      'Describe this place, its atmosphere, why travelers should visit...';

  @override
  String get descriptionRequired => 'Please enter a description.';

  @override
  String get addTipHint => 'e.g., Best sunset views at 6 PM';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get addPhotoOptional => 'Add Photo (Optional)';

  @override
  String get rating => 'Rating';

  @override
  String get locationSet => 'Location Selected';

  @override
  String get useCurrentLocation => 'Use Current Location';

  @override
  String get unblockUser => 'Unblock User';

  @override
  String get blockUser => 'Block User';

  @override
  String get couldNotLoadMessages => 'Could not load messages.';

  @override
  String get sayHello => 'Say hello to start the conversation!';

  @override
  String get messagingDisabledByOwner => 'Messaging is disabled by the owner.';

  @override
  String get ownerUnavailableNow =>
      'Owner is currently unavailable according to their schedule.';

  @override
  String get ownerOffline => 'Owner is currently offline.';

  @override
  String get messagingDisabled => 'Messaging is disabled';

  @override
  String get ownerUnavailable => 'Owner unavailable';

  @override
  String get minimumRating => 'الحد الأدنى للتقييم';

  @override
  String get any => 'أي';

  @override
  String get maximumDistance => 'المسافة القصوى';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get applyFilters => 'تطبيق عوامل التصفية';

  @override
  String get welcomePremium =>
      'Welcome to premium status! Enjoy unlimited uploads and rank boosts.';

  @override
  String paymentFailed(String error) {
    return 'Payment failed: $error';
  }

  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  @override
  String get wanderlyPro => 'WANDERLY PRO';

  @override
  String get elevateJourney => 'Elevate Your Journey';

  @override
  String get premiumPitch =>
      'Unlock the full power of Wanderly. Support local communities and gain exclusive privileges.';

  @override
  String get unlimitedPlaceSubmissions => 'Unlimited place submissions';

  @override
  String get premiumBadgeProfile => 'Super User premium profile badge';

  @override
  String get priorityPlacement => 'Priority placement in search results';

  @override
  String get pricePerMonth => '\$4.99 / month';

  @override
  String get bestValue => 'BEST VALUE';

  @override
  String get unlockPremiumNow => 'Unlock Premium Now';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String get chatWithUser => 'Chat with User';

  @override
  String get contributionScore => 'Contribution Score';

  @override
  String pointsValue(String points) {
    return '$points points';
  }

  @override
  String get chats => 'Chats';

  @override
  String get badges => 'Badges';

  @override
  String get filters => 'عوامل التصفية';

  @override
  String get sortBy => 'فرز حسب';

  @override
  String get nearest => 'الأقرب';

  @override
  String get nearestSubtitle => 'عرض أقرب الأماكن أولاً';

  @override
  String get highestRated => 'الأعلى تقييماً';

  @override
  String get highestRatedSubtitle => 'عرض الأماكن ذات التقييم الأعلى أولاً';

  @override
  String get mostPopular => 'الأكثر شهرة';

  @override
  String get mostPopularSubtitle => 'عرض الأماكن الشهيرة أولاً';

  @override
  String get superUserPostsFirst => 'منشورات المستخدمين المميزين أولاً';

  @override
  String get superUserPostsFirstSubtitle =>
      'الأماكن الموصى بها من الذكاء الاصطناعي أولاً';

  @override
  String get all => 'الكل';

  @override
  String get outdoor => 'خارجي';

  @override
  String get parks => 'متنزهات';

  @override
  String get historic => 'تاريخي';

  @override
  String get museums => 'متاحف';

  @override
  String get food => 'طعام';

  @override
  String get cafes => 'مقاهي';

  @override
  String get restaurants => 'مطاعم';

  @override
  String get shopping => 'تسوق';

  @override
  String get beaches => 'شواطئ';

  @override
  String get nature => 'طبيعة';

  @override
  String get landmarks => 'معالم';

  @override
  String get viewpoints => 'إطلالات';

  @override
  String get adventure => 'مغامرة';

  @override
  String get family => 'عائلة';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get forYou => 'لك';

  @override
  String placesFound(String count) {
    return 'تم العثور على $count مكان';
  }

  @override
  String get noPlacesInCategory => 'لا توجد أماكن في هذه الفئة';

  @override
  String get switchToAll => 'بدّل إلى \"الكل\" أو أضف مكانًا جديدًا.';

  @override
  String get tryDifferentName => 'جرب اسمًا أو فئة مختلفة.';

  @override
  String get sort => 'فرز';

  @override
  String get blockedUserLabel => 'محظور';

  @override
  String get nearbyAlerts => 'تنبيهات الأماكن القريبة';

  @override
  String get nearbyAlertsSubtitle =>
      'تلقى إشعارات عندما تكون بالقرب من أماكن ذات تقييم عالٍ.';
}
