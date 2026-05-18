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
  String get minimumRating => 'Minimum Rating';

  @override
  String get any => 'Any';

  @override
  String get maximumDistance => 'Maximum Distance';

  @override
  String get reset => 'Reset';

  @override
  String get applyFilters => 'Apply Filters';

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
  String get filters => 'Filters';

  @override
  String get sortBy => 'Sort By';

  @override
  String get nearest => 'Nearest';

  @override
  String get nearestSubtitle => 'Show closest places first';

  @override
  String get highestRated => 'Highest Rated';

  @override
  String get highestRatedSubtitle => 'Show top-rated places first';

  @override
  String get mostPopular => 'Most Popular';

  @override
  String get mostPopularSubtitle => 'Show popular places first';

  @override
  String get superUserPostsFirst => 'Super User Posts First';

  @override
  String get superUserPostsFirstSubtitle => 'AI-recommended places first';

  @override
  String get all => 'All';

  @override
  String get outdoor => 'Outdoor';

  @override
  String get parks => 'Parks';

  @override
  String get historic => 'Historic';

  @override
  String get museums => 'Museums';

  @override
  String get food => 'Food';

  @override
  String get cafes => 'Cafes';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get shopping => 'Shopping';

  @override
  String get beaches => 'Beaches';

  @override
  String get nature => 'Nature';

  @override
  String get landmarks => 'Landmarks';

  @override
  String get viewpoints => 'Viewpoints';

  @override
  String get adventure => 'Adventure';

  @override
  String get family => 'Family';

  @override
  String get clearAll => 'Clear all';

  @override
  String get forYou => 'For You';

  @override
  String placesFound(String count) {
    return '$count Places Found';
  }

  @override
  String get noPlacesInCategory => 'No places in this category';

  @override
  String get switchToAll => 'Switch to \"All\" or add a new place.';

  @override
  String get tryDifferentName => 'Try a different name or category.';

  @override
  String get sort => 'Sort';

  @override
  String get blockedUserLabel => 'Blocked';

  @override
  String get nearbyAlerts => 'Nearby Places Alerts';

  @override
  String get nearbyAlertsSubtitle =>
      'Get notified when you are close to highly-rated places.';
}
