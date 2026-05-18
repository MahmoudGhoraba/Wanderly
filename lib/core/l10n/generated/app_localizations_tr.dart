// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Wanderly';

  @override
  String get getDirections => 'Yol Tarifi Al';

  @override
  String get editPlace => 'Mekanı Düzenle';

  @override
  String get messageOwner => 'Sahibine Mesaj Gönder';

  @override
  String get addReminder => 'Hatırlatıcı Ekle';

  @override
  String get editReminder => 'Hatırlatıcıyı Düzenle';

  @override
  String get saveToEnableReminders =>
      'Hatırlatıcıları etkinleştirmek için bu mekanı kaydedin.';

  @override
  String get localTips => 'Yerel İpuçları';

  @override
  String get reviews => 'Yorumlar';

  @override
  String get about => 'Hakkında';

  @override
  String get communityReviews => 'Topluluk Yorumları';

  @override
  String get writeReview => 'Yorum Yaz';

  @override
  String get noReviewsYet => 'Henüz yorum yok';

  @override
  String get shareExperienceWithCommunity => 'Deneyiminizi toplulukla paylaşın';

  @override
  String get reviewHint =>
      'Ziyaretinizi anlatın, neyi beğendiniz ya da beğenmediniz? (isteğe bağlı)';

  @override
  String get wanderlySpot => 'Wanderly Mekanı';

  @override
  String get defaultPlaceDescription =>
      'Wanderly topluluğu tarafından eklenen bu güzel mekanı keşfedin.';

  @override
  String get chat => 'Sohbet';

  @override
  String reviewsCount(String count) {
    return 'yorum $count';
  }

  @override
  String kmAway(String km) {
    return '$km km uzaklıkta';
  }

  @override
  String mAway(String m) {
    return '$m m uzaklıkta';
  }

  @override
  String sharePlace(String name, String description) {
    return 'Wanderly\'de $name konumuna göz atın! $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'Yorumlar yüklenemedi: $error';
  }

  @override
  String get youAlreadyReviewed =>
      'Bu mekanı zaten değerlendirdiniz. Düzenlemek için yorumunuzdaki menüyü kullanın.';

  @override
  String get editingYourReview => 'Yorumunuzu düzenliyorsunuz';

  @override
  String get shareYourExperience => 'Deneyiminizi paylaşın…';

  @override
  String get submitReview => 'Yorum Gönder';

  @override
  String get updateReview => 'Yorumu Güncelle';

  @override
  String get beFirstToReview => 'Bu mekanı ilk değerlendiren siz olun!';

  @override
  String get deleteReview => 'Yorum silinsin mi?';

  @override
  String get deleteCannotBeUndone => 'Bu işlem geri alınamaz.';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get showOriginal => 'Orijinali Göster';

  @override
  String get showTranslation => 'Çeviriyi Göster';

  @override
  String get translationUnavailable => 'Çeviri kullanılamıyor';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Profili Düzenle';

  @override
  String get email => 'E-posta';

  @override
  String get interests => 'İlgi Alanları';

  @override
  String get noInterestsSelected => 'İlgi alanı seçilmedi';

  @override
  String get budgetRange => 'Bütçe Aralığı';

  @override
  String get notSet => 'Ayarlanmadı';

  @override
  String get language => 'Dil';

  @override
  String get systemDefault => 'Sistem Varsayılanı';

  @override
  String get appLanguage => 'Uygulama Dili';

  @override
  String get languageSubtitle =>
      'Dili değiştirmek mekan adlarını ve açıklamalarını da otomatik olarak çevirir.';

  @override
  String get apply => 'Uygula';

  @override
  String get chatAvailability => 'Sohbet Uygunluğu';

  @override
  String get alwaysAvailable => 'Her zaman müsait';

  @override
  String get scheduled => 'Programlı';

  @override
  String get editSchedule => 'Programı Düzenle';

  @override
  String get controlWhenOthersMessage =>
      'Diğerlerinin size ne zaman mesaj atabileceğini kontrol edin.';

  @override
  String get useSchedule => 'Program Kullan';

  @override
  String get outsideSchedule => 'Program Dışında';

  @override
  String get weeklySchedule => 'Haftalık Program';

  @override
  String get save => 'Kaydet';

  @override
  String get savedPlaces => 'Kaydedilen Mekanlar';

  @override
  String get noSavedPlaces => 'Henüz kaydedilen mekan yok';

  @override
  String get myPlaces => 'Mekanlarım';

  @override
  String get noPlacesAdded => 'Henüz mekan eklenmedi';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get madeWithLove => 'Gezginler için ❤️ ile yapıldı';

  @override
  String get leaderboard => 'Sıralama';

  @override
  String get changeArea => 'Alanı Değiştir';

  @override
  String get allUsers => 'Tüm Kullanıcılar';

  @override
  String get superUsers => 'Süper Kullanıcılar';

  @override
  String get customArea => 'Özel Alan';

  @override
  String get showingEveryone => 'Herkesi Göster';

  @override
  String kmRadius(String km) {
    return '$km km yarıçap';
  }

  @override
  String get superUser => 'Süper Kullanıcı';

  @override
  String get yourPosition => 'Konumunuz';

  @override
  String get notRankedInArea => 'Bu alanda sıralanmıyor';

  @override
  String get pts => 'puan';

  @override
  String get places => 'mekan';

  @override
  String get noUsersYet => 'Henüz kullanıcı yok.';

  @override
  String get noSuperUsersYet => 'Henüz süper kullanıcı yok.';

  @override
  String get noUsersInArea => 'Bu alanda henüz kullanıcı yok.';

  @override
  String get noSuperUsersInArea => 'Bu alanda henüz süper kullanıcı yok.';

  @override
  String get couldNotLoadLeaderboard => 'Sıralama yüklenemedi.';

  @override
  String get badgeTopExplorer => 'Baş Kaşif';

  @override
  String get badgeHelpfulReviewer => 'Yardımcı Yorumcu';

  @override
  String get badgeChatHelper => 'Sohbet Yardımcısı';

  @override
  String get badgeCommunityHelper => 'Topluluk Yardımcısı';

  @override
  String get badgeRisingStar => 'Yükselen Yıldız';

  @override
  String get search => 'Ara';

  @override
  String get searchPlaces => 'Mekan ara…';

  @override
  String get noResultsFound => 'Sonuç bulunamadı.';

  @override
  String get explore => 'Keşfet';

  @override
  String get messages => 'Mesajlar';

  @override
  String get noConversationsYet => 'Henüz konuşma yok.';

  @override
  String get typeMessage => 'Mesaj yazın…';

  @override
  String get completeYourProfile => 'Profilinizi Tamamlayın';

  @override
  String get personalizeExperience =>
      'Deneyiminizi kişiselleştirmemize yardımcı olun';

  @override
  String get yourName => 'Adınız';

  @override
  String get whatInterestsYou => 'Sizi ne ilgilendiriyor?';

  @override
  String get selectCategories => 'Favori kategorilerinizi seçin (isteğe bağlı)';

  @override
  String get preferredBudget => 'Tercih Edilen Bütçe Aralığı';

  @override
  String get selectOne => 'Bir veya daha fazla seçin (isteğe bağlı)';

  @override
  String get continueBtn => 'Devam';

  @override
  String get name => 'Ad';

  @override
  String get addPlace => 'Mekan Ekle';

  @override
  String get placeName => 'Mekan adı';

  @override
  String get description => 'Açıklama';

  @override
  String get category => 'Kategori';

  @override
  String get tips => 'İpuçları';

  @override
  String get addTip => 'İpucu ekle';

  @override
  String get budget => 'Bütçe';

  @override
  String get pickLocation => 'Konum Seç';

  @override
  String get uploadImage => 'Fotoğraf Yükle';

  @override
  String get submit => 'Gönder';

  @override
  String get userNotFound => 'Kullanıcı bulunamadı';

  @override
  String get errorLoadingProfile => 'Profil yüklenirken hata oluştu';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get welcomeBack => 'Tekrar hoş geldiniz';

  @override
  String get login => 'Giriş Yap';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get password => 'Şifre';

  @override
  String get forgotPassword => 'Şifrenizi mi unuttunuz?';

  @override
  String get orContinueWith => 'Veya şununla devam et';

  @override
  String get continueWithGoogle => 'Google ile devam et';
}
