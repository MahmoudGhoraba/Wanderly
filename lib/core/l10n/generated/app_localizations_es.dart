// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Wanderly';

  @override
  String get getDirections => 'Obtener direcciones';

  @override
  String get editPlace => 'Editar lugar';

  @override
  String get messageOwner => 'Contactar al propietario';

  @override
  String get addReminder => 'Añadir recordatorio';

  @override
  String get editReminder => 'Editar recordatorio';

  @override
  String get saveToEnableReminders =>
      'Guarda este lugar para activar recordatorios.';

  @override
  String get localTips => 'Consejos locales';

  @override
  String get reviews => 'Reseñas';

  @override
  String get about => 'Acerca de';

  @override
  String get communityReviews => 'Reseñas de la comunidad';

  @override
  String get writeReview => 'Escribir reseña';

  @override
  String get noReviewsYet => 'Aún no hay reseñas';

  @override
  String get shareExperienceWithCommunity =>
      'Comparte tu experiencia con la comunidad';

  @override
  String get reviewHint => 'Describe tu visita, ¿qué te gustó o no? (opcional)';

  @override
  String get wanderlySpot => 'Lugar Wanderly';

  @override
  String get defaultPlaceDescription =>
      'Explora este hermoso lugar añadido por la comunidad de Wanderly.';

  @override
  String get chat => 'Chat';

  @override
  String reviewsCount(String count) {
    return 'reseñas $count';
  }

  @override
  String kmAway(String km) {
    return 'A $km km';
  }

  @override
  String mAway(String m) {
    return 'A $m m';
  }

  @override
  String sharePlace(String name, String description) {
    return 'Descubre $name en Wanderly. $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'Error al cargar reseñas: $error';
  }

  @override
  String get youAlreadyReviewed =>
      'Ya has reseñado este lugar. Usa el menú de tu reseña para editarla.';

  @override
  String get editingYourReview => 'Editando tu reseña';

  @override
  String get shareYourExperience => 'Comparte tu experiencia…';

  @override
  String get submitReview => 'Enviar reseña';

  @override
  String get updateReview => 'Actualizar reseña';

  @override
  String get beFirstToReview => '¡Sé el primero en reseñar este lugar!';

  @override
  String get deleteReview => '¿Eliminar reseña?';

  @override
  String get deleteCannotBeUndone => 'Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get showOriginal => 'Mostrar original';

  @override
  String get showTranslation => 'Mostrar traducción';

  @override
  String get translationUnavailable => 'Traducción no disponible';

  @override
  String get profile => 'Perfil';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get email => 'Correo electrónico';

  @override
  String get interests => 'Intereses';

  @override
  String get noInterestsSelected => 'Ningún interés seleccionado';

  @override
  String get budgetRange => 'Rango de presupuesto';

  @override
  String get notSet => 'No configurado';

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Idioma del sistema';

  @override
  String get appLanguage => 'Idioma de la aplicación';

  @override
  String get languageSubtitle =>
      'Cambiar el idioma también traducirá automáticamente los nombres y descripciones de los lugares.';

  @override
  String get apply => 'Aplicar';

  @override
  String get chatAvailability => 'Disponibilidad de chat';

  @override
  String get alwaysAvailable => 'Siempre disponible';

  @override
  String get scheduled => 'Programado';

  @override
  String get editSchedule => 'Editar horario';

  @override
  String get controlWhenOthersMessage =>
      'Controla cuándo otros pueden enviarte mensajes.';

  @override
  String get useSchedule => 'Usar horario';

  @override
  String get outsideSchedule => 'Fuera del horario';

  @override
  String get weeklySchedule => 'Horario semanal';

  @override
  String get save => 'Guardar';

  @override
  String get savedPlaces => 'Lugares guardados';

  @override
  String get noSavedPlaces => 'Aún no hay lugares guardados';

  @override
  String get myPlaces => 'Mis lugares';

  @override
  String get noPlacesAdded => 'Aún no se han añadido lugares';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get madeWithLove => 'Hecho con ❤️ para viajeros';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String get changeArea => 'Cambiar área';

  @override
  String get allUsers => 'Todos los usuarios';

  @override
  String get superUsers => 'Super usuarios';

  @override
  String get customArea => 'Área personalizada';

  @override
  String get showingEveryone => 'Mostrando a todos';

  @override
  String kmRadius(String km) {
    return 'Radio de $km km';
  }

  @override
  String get superUser => 'Super usuario';

  @override
  String get yourPosition => 'Tu posición';

  @override
  String get notRankedInArea => 'No clasificado en esta área';

  @override
  String get pts => 'pts';

  @override
  String get places => 'lugares';

  @override
  String get noUsersYet => 'Aún no hay usuarios.';

  @override
  String get noSuperUsersYet => 'Aún no hay super usuarios.';

  @override
  String get noUsersInArea => 'Aún no hay usuarios en esta área.';

  @override
  String get noSuperUsersInArea => 'Aún no hay super usuarios en esta área.';

  @override
  String get couldNotLoadLeaderboard => 'No se pudo cargar la clasificación.';

  @override
  String get badgeTopExplorer => 'Explorador destacado';

  @override
  String get badgeHelpfulReviewer => 'Reseñador útil';

  @override
  String get badgeChatHelper => 'Ayudante de chat';

  @override
  String get badgeCommunityHelper => 'Ayudante de la comunidad';

  @override
  String get badgeRisingStar => 'Estrella en ascenso';

  @override
  String get search => 'Buscar';

  @override
  String get searchPlaces => 'Buscar lugares…';

  @override
  String get noResultsFound => 'No se encontraron resultados.';

  @override
  String get explore => 'Explorar';

  @override
  String get messages => 'Mensajes';

  @override
  String get noConversationsYet => 'Aún no hay conversaciones.';

  @override
  String get typeMessage => 'Escribe un mensaje…';

  @override
  String get completeYourProfile => 'Completa tu perfil';

  @override
  String get personalizeExperience => 'Ayúdanos a personalizar tu experiencia';

  @override
  String get yourName => 'Tu nombre';

  @override
  String get whatInterestsYou => '¿Qué te interesa?';

  @override
  String get selectCategories =>
      'Selecciona tus categorías favoritas (opcional)';

  @override
  String get preferredBudget => 'Rango de presupuesto preferido';

  @override
  String get selectOne => 'Selecciona uno o más (opcional)';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get name => 'Nombre';

  @override
  String get addPlace => 'Añadir lugar';

  @override
  String get placeName => 'Nombre del lugar';

  @override
  String get description => 'Descripción';

  @override
  String get category => 'Categoría';

  @override
  String get tips => 'Consejos';

  @override
  String get addTip => 'Añadir consejo';

  @override
  String get budget => 'Presupuesto';

  @override
  String get pickLocation => 'Elegir ubicación';

  @override
  String get uploadImage => 'Subir imagen';

  @override
  String get submit => 'Enviar';

  @override
  String get userNotFound => 'Usuario no encontrado';

  @override
  String get errorLoadingProfile => 'Error al cargar el perfil';

  @override
  String get retry => 'Reintentar';

  @override
  String get welcomeBack => 'Bienvenido de nuevo';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get signUp => 'Registrarse';

  @override
  String get password => 'Contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get orContinueWith => 'O continúa con';

  @override
  String get continueWithGoogle => 'Continuar con Google';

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
