// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Wanderly';

  @override
  String get getDirections => 'Obtenir l\'itinéraire';

  @override
  String get editPlace => 'Modifier le lieu';

  @override
  String get messageOwner => 'Contacter le propriétaire';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get editReminder => 'Modifier le rappel';

  @override
  String get saveToEnableReminders =>
      'Enregistrez ce lieu pour activer les rappels.';

  @override
  String get localTips => 'Conseils locaux';

  @override
  String get reviews => 'Avis';

  @override
  String get about => 'À propos';

  @override
  String get communityReviews => 'Avis de la communauté';

  @override
  String get writeReview => 'Rédiger un avis';

  @override
  String get noReviewsYet => 'Aucun avis pour l\'instant';

  @override
  String get shareExperienceWithCommunity =>
      'Partagez votre expérience avec la communauté';

  @override
  String get reviewHint =>
      'Décrivez votre visite, qu\'avez-vous aimé ou non ? (facultatif)';

  @override
  String get wanderlySpot => 'Lieu Wanderly';

  @override
  String get defaultPlaceDescription =>
      'Explorez ce magnifique lieu ajouté par la communauté Wanderly.';

  @override
  String get chat => 'Chat';

  @override
  String reviewsCount(String count) {
    return 'avis $count';
  }

  @override
  String kmAway(String km) {
    return 'À $km km';
  }

  @override
  String mAway(String m) {
    return 'À $m m';
  }

  @override
  String sharePlace(String name, String description) {
    return 'Découvrez $name sur Wanderly ! $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'Erreur de chargement des avis : $error';
  }

  @override
  String get youAlreadyReviewed =>
      'Vous avez déjà évalué ce lieu. Utilisez le menu sur votre avis pour le modifier.';

  @override
  String get editingYourReview => 'Modification de votre avis';

  @override
  String get shareYourExperience => 'Partagez votre expérience…';

  @override
  String get submitReview => 'Soumettre l\'avis';

  @override
  String get updateReview => 'Mettre à jour l\'avis';

  @override
  String get beFirstToReview => 'Soyez le premier à évaluer ce lieu !';

  @override
  String get deleteReview => 'Supprimer l\'avis ?';

  @override
  String get deleteCannotBeUndone => 'Cette action est irréversible.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get showOriginal => 'Afficher l\'original';

  @override
  String get showTranslation => 'Afficher la traduction';

  @override
  String get translationUnavailable => 'Traduction non disponible';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get email => 'E-mail';

  @override
  String get interests => 'Intérêts';

  @override
  String get noInterestsSelected => 'Aucun intérêt sélectionné';

  @override
  String get budgetRange => 'Fourchette de budget';

  @override
  String get notSet => 'Non défini';

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String get appLanguage => 'Langue de l\'application';

  @override
  String get languageSubtitle =>
      'Changer la langue traduit aussi les noms et descriptions des lieux.';

  @override
  String get apply => 'Appliquer';

  @override
  String get chatAvailability => 'Disponibilité du chat';

  @override
  String get alwaysAvailable => 'Toujours disponible';

  @override
  String get scheduled => 'Planifié';

  @override
  String get editSchedule => 'Modifier le planning';

  @override
  String get controlWhenOthersMessage =>
      'Contrôlez quand les autres peuvent vous envoyer des messages.';

  @override
  String get useSchedule => 'Utiliser un planning';

  @override
  String get outsideSchedule => 'En dehors du planning';

  @override
  String get weeklySchedule => 'Planning hebdomadaire';

  @override
  String get save => 'Enregistrer';

  @override
  String get savedPlaces => 'Lieux enregistrés';

  @override
  String get noSavedPlaces => 'Aucun lieu enregistré pour l\'instant';

  @override
  String get myPlaces => 'Mes lieux';

  @override
  String get noPlacesAdded => 'Aucun lieu ajouté pour l\'instant';

  @override
  String get logout => 'Déconnexion';

  @override
  String get madeWithLove => 'Fait avec ❤️ pour les voyageurs';

  @override
  String get leaderboard => 'Classement';

  @override
  String get changeArea => 'Changer la zone';

  @override
  String get allUsers => 'Tous les utilisateurs';

  @override
  String get superUsers => 'Super utilisateurs';

  @override
  String get customArea => 'Zone personnalisée';

  @override
  String get showingEveryone => 'Afficher tout le monde';

  @override
  String kmRadius(String km) {
    return 'Rayon de $km km';
  }

  @override
  String get superUser => 'Super utilisateur';

  @override
  String get yourPosition => 'Votre position';

  @override
  String get notRankedInArea => 'Non classé dans cette zone';

  @override
  String get pts => 'pts';

  @override
  String get places => 'lieux';

  @override
  String get noUsersYet => 'Aucun utilisateur pour l\'instant.';

  @override
  String get noSuperUsersYet => 'Aucun super utilisateur pour l\'instant.';

  @override
  String get noUsersInArea =>
      'Aucun utilisateur dans cette zone pour l\'instant.';

  @override
  String get noSuperUsersInArea =>
      'Aucun super utilisateur dans cette zone pour l\'instant.';

  @override
  String get couldNotLoadLeaderboard => 'Impossible de charger le classement.';

  @override
  String get badgeTopExplorer => 'Grand explorateur';

  @override
  String get badgeHelpfulReviewer => 'Évaluateur utile';

  @override
  String get badgeChatHelper => 'Assistant chat';

  @override
  String get badgeCommunityHelper => 'Aide communautaire';

  @override
  String get badgeRisingStar => 'Étoile montante';

  @override
  String get search => 'Rechercher';

  @override
  String get searchPlaces => 'Rechercher des lieux…';

  @override
  String get noResultsFound => 'Aucun résultat trouvé.';

  @override
  String get explore => 'Explorer';

  @override
  String get messages => 'Messages';

  @override
  String get noConversationsYet => 'Aucune conversation pour l\'instant.';

  @override
  String get typeMessage => 'Tapez un message…';

  @override
  String get completeYourProfile => 'Complétez votre profil';

  @override
  String get personalizeExperience =>
      'Aidez-nous à personnaliser votre expérience';

  @override
  String get yourName => 'Votre nom';

  @override
  String get whatInterestsYou => 'Qu\'est-ce qui vous intéresse ?';

  @override
  String get selectCategories =>
      'Sélectionnez vos catégories préférées (facultatif)';

  @override
  String get preferredBudget => 'Fourchette de budget préférée';

  @override
  String get selectOne => 'Sélectionnez-en un ou plusieurs (facultatif)';

  @override
  String get continueBtn => 'Continuer';

  @override
  String get name => 'Nom';

  @override
  String get addPlace => 'Ajouter un lieu';

  @override
  String get placeName => 'Nom du lieu';

  @override
  String get description => 'Description';

  @override
  String get category => 'Catégorie';

  @override
  String get tips => 'Conseils';

  @override
  String get addTip => 'Ajouter un conseil';

  @override
  String get budget => 'Budget';

  @override
  String get pickLocation => 'Choisir un emplacement';

  @override
  String get uploadImage => 'Télécharger une image';

  @override
  String get submit => 'Soumettre';

  @override
  String get userNotFound => 'Utilisateur introuvable';

  @override
  String get errorLoadingProfile => 'Erreur lors du chargement du profil';

  @override
  String get retry => 'Réessayer';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get login => 'Connexion';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get orContinueWith => 'Ou continuer avec';

  @override
  String get continueWithGoogle => 'Continuer avec Google';
}
