// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Wanderly';

  @override
  String get getDirections => 'Route anzeigen';

  @override
  String get editPlace => 'Ort bearbeiten';

  @override
  String get messageOwner => 'Eigentümer kontaktieren';

  @override
  String get addReminder => 'Erinnerung hinzufügen';

  @override
  String get editReminder => 'Erinnerung bearbeiten';

  @override
  String get saveToEnableReminders =>
      'Speichere diesen Ort, um Erinnerungen zu aktivieren.';

  @override
  String get localTips => 'Lokale Tipps';

  @override
  String get reviews => 'Bewertungen';

  @override
  String get about => 'Über';

  @override
  String get communityReviews => 'Community-Bewertungen';

  @override
  String get writeReview => 'Bewertung schreiben';

  @override
  String get noReviewsYet => 'Noch keine Bewertungen';

  @override
  String get shareExperienceWithCommunity =>
      'Teile deine Erfahrung mit der Community';

  @override
  String get reviewHint =>
      'Beschreibe deinen Besuch – was hat dir gefallen oder nicht? (optional)';

  @override
  String get wanderlySpot => 'Wanderly-Ort';

  @override
  String get defaultPlaceDescription =>
      'Entdecke diesen wunderschönen Ort, der von der Wanderly-Community hinzugefügt wurde.';

  @override
  String get chat => 'Chat';

  @override
  String reviewsCount(String count) {
    return 'Bewertungen $count';
  }

  @override
  String kmAway(String km) {
    return '$km km entfernt';
  }

  @override
  String mAway(String m) {
    return '$m m entfernt';
  }

  @override
  String sharePlace(String name, String description) {
    return 'Schau dir $name auf Wanderly an! $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'Fehler beim Laden der Bewertungen: $error';
  }

  @override
  String get youAlreadyReviewed =>
      'Du hast diesen Ort bereits bewertet. Nutze das Menü deiner Bewertung zum Bearbeiten.';

  @override
  String get editingYourReview => 'Deine Bewertung bearbeiten';

  @override
  String get shareYourExperience => 'Teile deine Erfahrung…';

  @override
  String get submitReview => 'Bewertung absenden';

  @override
  String get updateReview => 'Bewertung aktualisieren';

  @override
  String get beFirstToReview => 'Sei der Erste, der diesen Ort bewertet!';

  @override
  String get deleteReview => 'Bewertung löschen?';

  @override
  String get deleteCannotBeUndone =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get showOriginal => 'Original anzeigen';

  @override
  String get showTranslation => 'Übersetzung anzeigen';

  @override
  String get translationUnavailable => 'Übersetzung nicht verfügbar';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get email => 'E-Mail';

  @override
  String get interests => 'Interessen';

  @override
  String get noInterestsSelected => 'Keine Interessen ausgewählt';

  @override
  String get budgetRange => 'Budgetbereich';

  @override
  String get notSet => 'Nicht festgelegt';

  @override
  String get language => 'Sprache';

  @override
  String get systemDefault => 'Systemsprache';

  @override
  String get appLanguage => 'App-Sprache';

  @override
  String get languageSubtitle =>
      'Das Ändern der Sprache übersetzt auch Ortsnamen und Beschreibungen automatisch.';

  @override
  String get apply => 'Anwenden';

  @override
  String get chatAvailability => 'Chat-Verfügbarkeit';

  @override
  String get alwaysAvailable => 'Immer verfügbar';

  @override
  String get scheduled => 'Geplant';

  @override
  String get editSchedule => 'Zeitplan bearbeiten';

  @override
  String get controlWhenOthersMessage =>
      'Steuere, wann andere dir Nachrichten senden können.';

  @override
  String get useSchedule => 'Zeitplan verwenden';

  @override
  String get outsideSchedule => 'Außerhalb des Zeitplans';

  @override
  String get weeklySchedule => 'Wöchentlicher Zeitplan';

  @override
  String get save => 'Speichern';

  @override
  String get savedPlaces => 'Gespeicherte Orte';

  @override
  String get noSavedPlaces => 'Noch keine gespeicherten Orte';

  @override
  String get myPlaces => 'Meine Orte';

  @override
  String get noPlacesAdded => 'Noch keine Orte hinzugefügt';

  @override
  String get logout => 'Abmelden';

  @override
  String get madeWithLove => 'Mit ❤️ für Reisende gemacht';

  @override
  String get leaderboard => 'Rangliste';

  @override
  String get changeArea => 'Bereich ändern';

  @override
  String get allUsers => 'Alle Benutzer';

  @override
  String get superUsers => 'Super-Benutzer';

  @override
  String get customArea => 'Benutzerdefinierter Bereich';

  @override
  String get showingEveryone => 'Alle anzeigen';

  @override
  String kmRadius(String km) {
    return '$km km Radius';
  }

  @override
  String get superUser => 'Super-Benutzer';

  @override
  String get yourPosition => 'Deine Position';

  @override
  String get notRankedInArea => 'In diesem Bereich nicht gerankt';

  @override
  String get pts => 'Pkt.';

  @override
  String get places => 'Orte';

  @override
  String get noUsersYet => 'Noch keine Benutzer.';

  @override
  String get noSuperUsersYet => 'Noch keine Super-Benutzer.';

  @override
  String get noUsersInArea => 'Noch keine Benutzer in diesem Bereich.';

  @override
  String get noSuperUsersInArea =>
      'Noch keine Super-Benutzer in diesem Bereich.';

  @override
  String get couldNotLoadLeaderboard =>
      'Rangliste konnte nicht geladen werden.';

  @override
  String get badgeTopExplorer => 'Top-Entdecker';

  @override
  String get badgeHelpfulReviewer => 'Hilfreicher Bewerter';

  @override
  String get badgeChatHelper => 'Chat-Helfer';

  @override
  String get badgeCommunityHelper => 'Community-Helfer';

  @override
  String get badgeRisingStar => 'Aufgehender Stern';

  @override
  String get search => 'Suchen';

  @override
  String get searchPlaces => 'Orte suchen…';

  @override
  String get noResultsFound => 'Keine Ergebnisse gefunden.';

  @override
  String get explore => 'Entdecken';

  @override
  String get messages => 'Nachrichten';

  @override
  String get noConversationsYet => 'Noch keine Unterhaltungen.';

  @override
  String get typeMessage => 'Nachricht eingeben…';

  @override
  String get completeYourProfile => 'Profil vervollständigen';

  @override
  String get personalizeExperience =>
      'Hilf uns, dein Erlebnis zu personalisieren';

  @override
  String get yourName => 'Dein Name';

  @override
  String get whatInterestsYou => 'Was interessiert dich?';

  @override
  String get selectCategories => 'Wähle deine Lieblingskategorien (optional)';

  @override
  String get preferredBudget => 'Bevorzugter Budgetbereich';

  @override
  String get selectOne => 'Wähle eine oder mehrere aus (optional)';

  @override
  String get continueBtn => 'Weiter';

  @override
  String get name => 'Name';

  @override
  String get addPlace => 'Ort hinzufügen';

  @override
  String get placeName => 'Ortsname';

  @override
  String get description => 'Beschreibung';

  @override
  String get category => 'Kategorie';

  @override
  String get tips => 'Tipps';

  @override
  String get addTip => 'Tipp hinzufügen';

  @override
  String get budget => 'Budget';

  @override
  String get pickLocation => 'Standort auswählen';

  @override
  String get uploadImage => 'Bild hochladen';

  @override
  String get submit => 'Absenden';

  @override
  String get userNotFound => 'Benutzer nicht gefunden';

  @override
  String get errorLoadingProfile => 'Fehler beim Laden des Profils';

  @override
  String get retry => 'Wiederholen';

  @override
  String get welcomeBack => 'Willkommen zurück';

  @override
  String get login => 'Anmelden';

  @override
  String get signUp => 'Registrieren';

  @override
  String get password => 'Passwort';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get orContinueWith => 'Oder fortfahren mit';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';
}
