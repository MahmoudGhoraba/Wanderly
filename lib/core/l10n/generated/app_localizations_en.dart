// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Wanderly';

  @override
  String get getDirections => 'Get Directions';

  @override
  String get editPlace => 'Edit Place';

  @override
  String get messageOwner => 'Message Owner';

  @override
  String get addReminder => 'Add Reminder';

  @override
  String get editReminder => 'Edit Reminder';

  @override
  String get saveToEnableReminders => 'Save this place to enable reminders.';

  @override
  String get localTips => 'Local Tips';

  @override
  String get reviews => 'Reviews';

  @override
  String get about => 'About';

  @override
  String get communityReviews => 'Community Reviews';

  @override
  String get writeReview => 'Write Review';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get shareExperienceWithCommunity =>
      'Share your experience with the community';

  @override
  String get reviewHint =>
      'Describe your visit, what did you like or dislike? (optional)';

  @override
  String get wanderlySpot => 'Wanderly Spot';

  @override
  String get defaultPlaceDescription =>
      'Explore this beautiful global place added by our Wanderly community.';

  @override
  String get chat => 'Chat';

  @override
  String reviewsCount(String count) {
    return 'reviews $count';
  }

  @override
  String kmAway(String km) {
    return '$km km away';
  }

  @override
  String mAway(String m) {
    return '$m m away';
  }

  @override
  String sharePlace(String name, String description) {
    return 'Check out $name on Wanderly! $description';
  }

  @override
  String errorLoadingReviews(String error) {
    return 'Error loading reviews: $error';
  }

  @override
  String get youAlreadyReviewed =>
      'You already reviewed this place. Use the menu on your review to edit.';

  @override
  String get editingYourReview => 'Editing your review';

  @override
  String get shareYourExperience => 'Share your experience…';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get updateReview => 'Update Review';

  @override
  String get beFirstToReview => 'Be the first to review this place!';

  @override
  String get deleteReview => 'Delete review?';

  @override
  String get deleteCannotBeUndone => 'This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get showOriginal => 'Show original';

  @override
  String get showTranslation => 'Show translation';

  @override
  String get translationUnavailable => 'Translation unavailable';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get email => 'Email';

  @override
  String get interests => 'Interests';

  @override
  String get noInterestsSelected => 'No interests selected';

  @override
  String get budgetRange => 'Budget Range';

  @override
  String get notSet => 'Not set';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get appLanguage => 'App Language';

  @override
  String get languageSubtitle =>
      'Changing the language will also auto-translate place names and descriptions.';

  @override
  String get apply => 'Apply';

  @override
  String get chatAvailability => 'Chat Availability';

  @override
  String get alwaysAvailable => 'Always available';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get editSchedule => 'Edit Schedule';

  @override
  String get controlWhenOthersMessage => 'Control when others can message you.';

  @override
  String get useSchedule => 'Use schedule';

  @override
  String get outsideSchedule => 'Outside schedule';

  @override
  String get weeklySchedule => 'Weekly schedule';

  @override
  String get save => 'Save';

  @override
  String get savedPlaces => 'Saved Places';

  @override
  String get noSavedPlaces => 'No saved places yet';

  @override
  String get myPlaces => 'My Places';

  @override
  String get noPlacesAdded => 'No places added yet';

  @override
  String get logout => 'Logout';

  @override
  String get madeWithLove => 'Made with ❤️ for travelers';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get changeArea => 'Change area';

  @override
  String get allUsers => 'All users';

  @override
  String get superUsers => 'Super users';

  @override
  String get customArea => 'Custom area';

  @override
  String get showingEveryone => 'Showing everyone';

  @override
  String kmRadius(String km) {
    return '$km km radius';
  }

  @override
  String get superUser => 'Super User';

  @override
  String get yourPosition => 'Your position';

  @override
  String get notRankedInArea => 'Not ranked in this area';

  @override
  String get pts => 'pts';

  @override
  String get places => 'places';

  @override
  String get noUsersYet => 'No users yet.';

  @override
  String get noSuperUsersYet => 'No super users yet.';

  @override
  String get noUsersInArea => 'No users in this area yet.';

  @override
  String get noSuperUsersInArea => 'No super users in this area yet.';

  @override
  String get couldNotLoadLeaderboard => 'Could not load leaderboard.';

  @override
  String get badgeTopExplorer => 'Top Explorer';

  @override
  String get badgeHelpfulReviewer => 'Helpful Reviewer';

  @override
  String get badgeChatHelper => 'Chat Helper';

  @override
  String get badgeCommunityHelper => 'Community Helper';

  @override
  String get badgeRisingStar => 'Rising Star';

  @override
  String get search => 'Search';

  @override
  String get searchPlaces => 'Search places…';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String get explore => 'Explore';

  @override
  String get messages => 'Messages';

  @override
  String get noConversationsYet => 'No conversations yet.';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String get completeYourProfile => 'Complete your profile';

  @override
  String get personalizeExperience => 'Help us personalize your experience';

  @override
  String get yourName => 'Your name';

  @override
  String get whatInterestsYou => 'What interests you?';

  @override
  String get selectCategories => 'Select your favorite categories (optional)';

  @override
  String get preferredBudget => 'Preferred budget range';

  @override
  String get selectOne => 'Select one or more (optional)';

  @override
  String get continueBtn => 'Continue';

  @override
  String get name => 'Name';

  @override
  String get addPlace => 'Add Place';

  @override
  String get placeName => 'Place name';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get tips => 'Tips';

  @override
  String get addTip => 'Add tip';

  @override
  String get budget => 'Budget';

  @override
  String get pickLocation => 'Pick Location';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get submit => 'Submit';

  @override
  String get userNotFound => 'User not found';

  @override
  String get errorLoadingProfile => 'Error loading profile';

  @override
  String get retry => 'Retry';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign Up';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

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
