import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('tr')
  ];

  /// App name
  ///
  /// In en, this message translates to:
  /// **'Wanderly'**
  String get appName;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get getDirections;

  /// No description provided for @editPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit Place'**
  String get editPlace;

  /// No description provided for @messageOwner.
  ///
  /// In en, this message translates to:
  /// **'Message Owner'**
  String get messageOwner;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add Reminder'**
  String get addReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit Reminder'**
  String get editReminder;

  /// No description provided for @saveToEnableReminders.
  ///
  /// In en, this message translates to:
  /// **'Save this place to enable reminders.'**
  String get saveToEnableReminders;

  /// No description provided for @localTips.
  ///
  /// In en, this message translates to:
  /// **'Local Tips'**
  String get localTips;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @communityReviews.
  ///
  /// In en, this message translates to:
  /// **'Community Reviews'**
  String get communityReviews;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write Review'**
  String get writeReview;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @shareExperienceWithCommunity.
  ///
  /// In en, this message translates to:
  /// **'Share your experience with the community'**
  String get shareExperienceWithCommunity;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your visit, what did you like or dislike? (optional)'**
  String get reviewHint;

  /// No description provided for @wanderlySpot.
  ///
  /// In en, this message translates to:
  /// **'Wanderly Spot'**
  String get wanderlySpot;

  /// No description provided for @defaultPlaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore this beautiful global place added by our Wanderly community.'**
  String get defaultPlaceDescription;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'reviews {count}'**
  String reviewsCount(String count);

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(String km);

  /// No description provided for @mAway.
  ///
  /// In en, this message translates to:
  /// **'{m} m away'**
  String mAway(String m);

  /// No description provided for @sharePlace.
  ///
  /// In en, this message translates to:
  /// **'Check out {name} on Wanderly! {description}'**
  String sharePlace(String name, String description);

  /// No description provided for @errorLoadingReviews.
  ///
  /// In en, this message translates to:
  /// **'Error loading reviews: {error}'**
  String errorLoadingReviews(String error);

  /// No description provided for @youAlreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You already reviewed this place. Use the menu on your review to edit.'**
  String get youAlreadyReviewed;

  /// No description provided for @editingYourReview.
  ///
  /// In en, this message translates to:
  /// **'Editing your review'**
  String get editingYourReview;

  /// No description provided for @shareYourExperience.
  ///
  /// In en, this message translates to:
  /// **'Share your experience…'**
  String get shareYourExperience;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// No description provided for @updateReview.
  ///
  /// In en, this message translates to:
  /// **'Update Review'**
  String get updateReview;

  /// No description provided for @beFirstToReview.
  ///
  /// In en, this message translates to:
  /// **'Be the first to review this place!'**
  String get beFirstToReview;

  /// No description provided for @deleteReview.
  ///
  /// In en, this message translates to:
  /// **'Delete review?'**
  String get deleteReview;

  /// No description provided for @deleteCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteCannotBeUndone;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @showOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get showOriginal;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get showTranslation;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable'**
  String get translationUnavailable;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @interests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interests;

  /// No description provided for @noInterestsSelected.
  ///
  /// In en, this message translates to:
  /// **'No interests selected'**
  String get noInterestsSelected;

  /// No description provided for @budgetRange.
  ///
  /// In en, this message translates to:
  /// **'Budget Range'**
  String get budgetRange;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changing the language will also auto-translate place names and descriptions.'**
  String get languageSubtitle;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @chatAvailability.
  ///
  /// In en, this message translates to:
  /// **'Chat Availability'**
  String get chatAvailability;

  /// No description provided for @alwaysAvailable.
  ///
  /// In en, this message translates to:
  /// **'Always available'**
  String get alwaysAvailable;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @editSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit Schedule'**
  String get editSchedule;

  /// No description provided for @controlWhenOthersMessage.
  ///
  /// In en, this message translates to:
  /// **'Control when others can message you.'**
  String get controlWhenOthersMessage;

  /// No description provided for @useSchedule.
  ///
  /// In en, this message translates to:
  /// **'Use schedule'**
  String get useSchedule;

  /// No description provided for @outsideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Outside schedule'**
  String get outsideSchedule;

  /// No description provided for @weeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly schedule'**
  String get weeklySchedule;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedPlaces;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noSavedPlaces;

  /// No description provided for @myPlaces.
  ///
  /// In en, this message translates to:
  /// **'My Places'**
  String get myPlaces;

  /// No description provided for @noPlacesAdded.
  ///
  /// In en, this message translates to:
  /// **'No places added yet'**
  String get noPlacesAdded;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @madeWithLove.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ for travelers'**
  String get madeWithLove;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @changeArea.
  ///
  /// In en, this message translates to:
  /// **'Change area'**
  String get changeArea;

  /// No description provided for @allUsers.
  ///
  /// In en, this message translates to:
  /// **'All users'**
  String get allUsers;

  /// No description provided for @superUsers.
  ///
  /// In en, this message translates to:
  /// **'Super users'**
  String get superUsers;

  /// No description provided for @customArea.
  ///
  /// In en, this message translates to:
  /// **'Custom area'**
  String get customArea;

  /// No description provided for @showingEveryone.
  ///
  /// In en, this message translates to:
  /// **'Showing everyone'**
  String get showingEveryone;

  /// No description provided for @kmRadius.
  ///
  /// In en, this message translates to:
  /// **'{km} km radius'**
  String kmRadius(String km);

  /// No description provided for @superUser.
  ///
  /// In en, this message translates to:
  /// **'Super User'**
  String get superUser;

  /// No description provided for @yourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your position'**
  String get yourPosition;

  /// No description provided for @notRankedInArea.
  ///
  /// In en, this message translates to:
  /// **'Not ranked in this area'**
  String get notRankedInArea;

  /// No description provided for @pts.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pts;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'places'**
  String get places;

  /// No description provided for @noUsersYet.
  ///
  /// In en, this message translates to:
  /// **'No users yet.'**
  String get noUsersYet;

  /// No description provided for @noSuperUsersYet.
  ///
  /// In en, this message translates to:
  /// **'No super users yet.'**
  String get noSuperUsersYet;

  /// No description provided for @noUsersInArea.
  ///
  /// In en, this message translates to:
  /// **'No users in this area yet.'**
  String get noUsersInArea;

  /// No description provided for @noSuperUsersInArea.
  ///
  /// In en, this message translates to:
  /// **'No super users in this area yet.'**
  String get noSuperUsersInArea;

  /// No description provided for @couldNotLoadLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load leaderboard.'**
  String get couldNotLoadLeaderboard;

  /// No description provided for @badgeTopExplorer.
  ///
  /// In en, this message translates to:
  /// **'Top Explorer'**
  String get badgeTopExplorer;

  /// No description provided for @badgeHelpfulReviewer.
  ///
  /// In en, this message translates to:
  /// **'Helpful Reviewer'**
  String get badgeHelpfulReviewer;

  /// No description provided for @badgeChatHelper.
  ///
  /// In en, this message translates to:
  /// **'Chat Helper'**
  String get badgeChatHelper;

  /// No description provided for @badgeCommunityHelper.
  ///
  /// In en, this message translates to:
  /// **'Community Helper'**
  String get badgeCommunityHelper;

  /// No description provided for @badgeRisingStar.
  ///
  /// In en, this message translates to:
  /// **'Rising Star'**
  String get badgeRisingStar;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Search places…'**
  String get searchPlaces;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResultsFound;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get noConversationsYet;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get typeMessage;

  /// No description provided for @completeYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeYourProfile;

  /// No description provided for @personalizeExperience.
  ///
  /// In en, this message translates to:
  /// **'Help us personalize your experience'**
  String get personalizeExperience;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @whatInterestsYou.
  ///
  /// In en, this message translates to:
  /// **'What interests you?'**
  String get whatInterestsYou;

  /// No description provided for @selectCategories.
  ///
  /// In en, this message translates to:
  /// **'Select your favorite categories (optional)'**
  String get selectCategories;

  /// No description provided for @preferredBudget.
  ///
  /// In en, this message translates to:
  /// **'Preferred budget range'**
  String get preferredBudget;

  /// No description provided for @selectOne.
  ///
  /// In en, this message translates to:
  /// **'Select one or more (optional)'**
  String get selectOne;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add Place'**
  String get addPlace;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @addTip.
  ///
  /// In en, this message translates to:
  /// **'Add tip'**
  String get addTip;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get pickLocation;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @errorLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error loading profile'**
  String get errorLoadingProfile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @couldNotLoadConversations.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversations.'**
  String get couldNotLoadConversations;

  /// No description provided for @startConversationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Message a place owner to start a conversation.'**
  String get startConversationSubtitle;

  /// No description provided for @rePlace.
  ///
  /// In en, this message translates to:
  /// **'Re: {placeName}'**
  String rePlace(String placeName);

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @startConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation...'**
  String get startConversationHint;

  /// No description provided for @wanderlyAi.
  ///
  /// In en, this message translates to:
  /// **'Wanderly AI'**
  String get wanderlyAi;

  /// No description provided for @premiumLocalCompanion.
  ///
  /// In en, this message translates to:
  /// **'Premium Local Companion'**
  String get premiumLocalCompanion;

  /// No description provided for @chatbotHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Wanderly AI anything...'**
  String get chatbotHint;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @placeLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Upload Limit Reached'**
  String get placeLimitReached;

  /// No description provided for @placeLimitDescription.
  ///
  /// In en, this message translates to:
  /// **'Free users are limited to 3 place submissions. Upgrade to premium for unlimited uploads and get featured!'**
  String get placeLimitDescription;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @setPlaceLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a location first.'**
  String get setPlaceLocationFirst;

  /// No description provided for @failedToAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Failed to save place: {error}'**
  String failedToAddPlace(String error);

  /// No description provided for @placeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the name of the place...'**
  String get placeNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a place name.'**
  String get nameRequired;

  /// No description provided for @placeDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe this place, its atmosphere, why travelers should visit...'**
  String get placeDescriptionHint;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description.'**
  String get descriptionRequired;

  /// No description provided for @addTipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Best sunset views at 6 PM'**
  String get addTipHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @addPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Add Photo (Optional)'**
  String get addPhotoOptional;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @locationSet.
  ///
  /// In en, this message translates to:
  /// **'Location Selected'**
  String get locationSet;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get useCurrentLocation;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock User'**
  String get unblockUser;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @couldNotLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages.'**
  String get couldNotLoadMessages;

  /// No description provided for @sayHello.
  ///
  /// In en, this message translates to:
  /// **'Say hello to start the conversation!'**
  String get sayHello;

  /// No description provided for @messagingDisabledByOwner.
  ///
  /// In en, this message translates to:
  /// **'Messaging is disabled by the owner.'**
  String get messagingDisabledByOwner;

  /// No description provided for @ownerUnavailableNow.
  ///
  /// In en, this message translates to:
  /// **'Owner is currently unavailable according to their schedule.'**
  String get ownerUnavailableNow;

  /// No description provided for @ownerOffline.
  ///
  /// In en, this message translates to:
  /// **'Owner is currently offline.'**
  String get ownerOffline;

  /// No description provided for @messagingDisabled.
  ///
  /// In en, this message translates to:
  /// **'Messaging is disabled'**
  String get messagingDisabled;

  /// No description provided for @ownerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Owner unavailable'**
  String get ownerUnavailable;

  /// No description provided for @minimumRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum Rating'**
  String get minimumRating;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @maximumDistance.
  ///
  /// In en, this message translates to:
  /// **'Maximum Distance'**
  String get maximumDistance;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @welcomePremium.
  ///
  /// In en, this message translates to:
  /// **'Welcome to premium status! Enjoy unlimited uploads and rank boosts.'**
  String get welcomePremium;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed: {error}'**
  String paymentFailed(String error);

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @wanderlyPro.
  ///
  /// In en, this message translates to:
  /// **'WANDERLY PRO'**
  String get wanderlyPro;

  /// No description provided for @elevateJourney.
  ///
  /// In en, this message translates to:
  /// **'Elevate Your Journey'**
  String get elevateJourney;

  /// No description provided for @premiumPitch.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full power of Wanderly. Support local communities and gain exclusive privileges.'**
  String get premiumPitch;

  /// No description provided for @unlimitedPlaceSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Unlimited place submissions'**
  String get unlimitedPlaceSubmissions;

  /// No description provided for @premiumBadgeProfile.
  ///
  /// In en, this message translates to:
  /// **'Super User premium profile badge'**
  String get premiumBadgeProfile;

  /// No description provided for @priorityPlacement.
  ///
  /// In en, this message translates to:
  /// **'Priority placement in search results'**
  String get priorityPlacement;

  /// No description provided for @pricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'\$4.99 / month'**
  String get pricePerMonth;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get bestValue;

  /// No description provided for @unlockPremiumNow.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium Now'**
  String get unlockPremiumNow;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// No description provided for @chatWithUser.
  ///
  /// In en, this message translates to:
  /// **'Chat with User'**
  String get chatWithUser;

  /// No description provided for @contributionScore.
  ///
  /// In en, this message translates to:
  /// **'Contribution Score'**
  String get contributionScore;

  /// No description provided for @pointsValue.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String pointsValue(String points);

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @nearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get nearest;

  /// No description provided for @nearestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show closest places first'**
  String get nearestSubtitle;

  /// No description provided for @highestRated.
  ///
  /// In en, this message translates to:
  /// **'Highest Rated'**
  String get highestRated;

  /// No description provided for @highestRatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show top-rated places first'**
  String get highestRatedSubtitle;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get mostPopular;

  /// No description provided for @mostPopularSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show popular places first'**
  String get mostPopularSubtitle;

  /// No description provided for @superUserPostsFirst.
  ///
  /// In en, this message translates to:
  /// **'Super User Posts First'**
  String get superUserPostsFirst;

  /// No description provided for @superUserPostsFirstSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI-recommended places first'**
  String get superUserPostsFirstSubtitle;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @outdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get outdoor;

  /// No description provided for @parks.
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get parks;

  /// No description provided for @historic.
  ///
  /// In en, this message translates to:
  /// **'Historic'**
  String get historic;

  /// No description provided for @museums.
  ///
  /// In en, this message translates to:
  /// **'Museums'**
  String get museums;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @cafes.
  ///
  /// In en, this message translates to:
  /// **'Cafes'**
  String get cafes;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @beaches.
  ///
  /// In en, this message translates to:
  /// **'Beaches'**
  String get beaches;

  /// No description provided for @nature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get nature;

  /// No description provided for @landmarks.
  ///
  /// In en, this message translates to:
  /// **'Landmarks'**
  String get landmarks;

  /// No description provided for @viewpoints.
  ///
  /// In en, this message translates to:
  /// **'Viewpoints'**
  String get viewpoints;

  /// No description provided for @adventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get adventure;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get forYou;

  /// No description provided for @placesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} Places Found'**
  String placesFound(String count);

  /// No description provided for @noPlacesInCategory.
  ///
  /// In en, this message translates to:
  /// **'No places in this category'**
  String get noPlacesInCategory;

  /// No description provided for @switchToAll.
  ///
  /// In en, this message translates to:
  /// **'Switch to \"All\" or add a new place.'**
  String get switchToAll;

  /// No description provided for @tryDifferentName.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or category.'**
  String get tryDifferentName;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @blockedUserLabel.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blockedUserLabel;

  /// No description provided for @nearbyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Nearby Places Alerts'**
  String get nearbyAlerts;

  /// No description provided for @nearbyAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified when you are close to highly-rated places.'**
  String get nearbyAlertsSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'tr'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
