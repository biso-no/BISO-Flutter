import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_no.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('no'),
  ];

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'BISO'**
  String get appName;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'About BISO'**
  String get aboutMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'About this role'**
  String get aboutThisRoleMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Academic Calendar'**
  String get academicCalendarMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Access to member-only discussion groups'**
  String get accessToMemberOnlyDiscussionGroupsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Account Holder'**
  String get accountHolderMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Account number is required'**
  String get accountNumberIsRequiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Add context (optional)'**
  String get addContextOptionalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Add your bank account information to receive expense reimbursements from BISO.'**
  String
  get addYourBankAccountInformationToReceiveExpenseReimbursementsFromBISOMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavoritesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Address Information'**
  String get addressInformationMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Advanced app features and tools'**
  String get advancedAppFeaturesAndToolsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistantMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'All-Access Pass'**
  String get allAccessPassMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get allDepartmentsMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Amount (NOK)'**
  String get amountNOKMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersionMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get applyNowMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approvedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this chat? This action cannot be undone.'**
  String get areYouSureYouWantToDeleteThisChatThisActionCannotBeUndone;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your student ID? This will remove your verified status and access to student benefits.'**
  String
  get areYouSureYouWantToRemoveYourStudentIDThisWillRemoveYourVerifiedStatusAndAccessToStudentBenefitsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get areYouSureYouWantToSignOutMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Ask AI Assistant'**
  String get askAIMessage;

  /// Tooltip for the chat composer's attach-file button
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attachMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Attached Files'**
  String get attachedFilesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Authentication required. Please log in again.'**
  String get authenticationRequiredPleaseLogInAgainMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Auto-delete Messages'**
  String get autoDeleteMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Auto-delete options coming soon'**
  String get autoDeleteOptionsComingSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Auto-download Media'**
  String get autoDownloadMediaMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Auto-download options coming soon'**
  String get autoDownloadOptionsComingSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Auto-fill date, amount and description from receipts'**
  String get autoFillDateAmountAndDescriptionFromReceiptsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Automatically delete old messages'**
  String get automaticallyDeleteOldMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get bankAccountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Bank account number is required'**
  String get bankAccountNumberIsRequiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Bank Account Number'**
  String get bankAccountNumberMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'BI {selectedCampus}'**
  String biSelectedCampusNameMessage(String selectedCampus);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'BISO {widget}'**
  String bisoCampusNameMessage(String widget);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'BISO Member'**
  String get bisoMemberMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'BISO Membership'**
  String get bisoMembershipMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'BISO Shop'**
  String get bisoShopMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'BISO Webshop'**
  String get bisoWebshopMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Book rooms & resources'**
  String get bookRoomsResourcesMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get booksMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Brand New'**
  String get brandNewMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Browse as Guest'**
  String get browseAsGuestMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'1.0.0 (Build 1)'**
  String get build1Message;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get busMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Buy & sell items'**
  String get buyAndSellItemsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Buy Membership'**
  String get buyMembershipMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Buy Pass'**
  String get buyPassMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Buy & sell items'**
  String get buySellItemsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'by {event}'**
  String byOrganizerNameMessage(String event);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'By submitting, you confirm that all information is accurate and you have appropriate receipts.'**
  String
  get bySubmittingYouConfirmThatAllInformationIsAccurateAndYouHaveAppropriateReceiptsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get cacheClearedSuccessfullyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Campus & Department'**
  String get campusAndDepartmentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Campus & Interests'**
  String get campusAndInterestsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Campus events & activities'**
  String get campusEventsActivitiesMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Campus Information'**
  String get campusInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Campus Leadership'**
  String get campusLeadershipMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get campusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Auto-extracted string (used in 6 files)
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Card Payment'**
  String get cardPaymentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Career Advantages'**
  String get careerAdvantagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Behavior'**
  String get chatBehaviorMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat deleted successfully'**
  String get chatDeletedSuccessfully;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat details'**
  String get chatDetailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Info'**
  String get chatInfo;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Messages'**
  String get chatMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat muted'**
  String get chatMuted;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Notifications'**
  String get chatNotificationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Privacy'**
  String get chatPrivacyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Privacy Settings'**
  String get chatPrivacySettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat settings apply to all conversations. Individual chat settings can be changed from the chat info screen.'**
  String
  get chatSettingsApplyToAllConversationsIndividualChatSettingsCanBeChangedFromTheChatInfoScreenMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Settings'**
  String get chatSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat Storage'**
  String get chatStorageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Chat unmuted'**
  String get chatUnmuted;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Check back later or switch campus'**
  String get checkBackLaterOrSwitchCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'• Check membership status\\n• Purchase BISO membership\\n• Access exclusive features\\n• Expense reimbursements'**
  String
  get checkMembershipStatusPurchaseBISOmembershipAccessExclusiveFeaturesExpenseReimbursementsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Checking permissions...'**
  String get checkingPermissionsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Choose how others can find and contact you:'**
  String get chooseHowOthersCanFindAndContactYouMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Choose what notifications you want to receive'**
  String get chooseWhatNotificationsYouWantToReceiveMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Choose your BI campus location'**
  String get chooseYourBICampusLocationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Choose your campus and the department responsible for this expense'**
  String get chooseYourCampusAndTheDepartmentResponsibleForThisExpenseMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Choose your membership plan'**
  String get chooseYourMembershipPlanMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCacheMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Clear Session & Try Again'**
  String get clearSessionAndTryAgainMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Clear session'**
  String get clearSessionMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get clothesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get clubsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Clubs & Units'**
  String get clubsUnitsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Compensation'**
  String get compensationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get completeProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get completeSetupMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get completeYourProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Connect BI Account'**
  String get connectBIAccountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Connect with your BI student account for instant verification and access to exclusive member features.'**
  String
  get connectWithYourBIStudentAccountForInstantVerificationAndAccessToExclusiveMemberFeaturesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Contact info (optional)'**
  String get contactInfoOptionalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Contact Seller'**
  String get contactSellerMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButtonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Continue to login'**
  String get continueToLoginMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Copy token for testing'**
  String get copyTokenForTestingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Could not open mail app. Please check your email manually.'**
  String get couldNotOpenMailAppMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Currency is automatically set to NOK for BI students'**
  String get currencyIsAutomaticallySetToNOKForBIStudentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'{event}/{event} registered'**
  String currentAttendeesMaxAttendeesRegisteredMessage(String event);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Current Campus'**
  String get currentCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkModeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get dataAndStorageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormatMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Date format options coming soon'**
  String get dateFormatOptionsComingSoonMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'{date}/{date}/{date}'**
  String dateMessage(String date);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY (Norwegian)'**
  String get ddMMyyyyNorwegianMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadlineMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Delayed +{deltaMinutes}m'**
  String delayedMinutesMessage(String deltaMinutes);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Delete Chat'**
  String get deleteChat;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Departed \$minutesTo min ago'**
  String get departedMinutesAgoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Department chat • {chat} members'**
  String departmentChatMembers(String chat);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get departmentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Departures'**
  String get departuresMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Describe briefly what the expense is for'**
  String get describeBrieflyWhatTheExpenseIsForMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Details & Summary'**
  String get detailsAndSummaryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'DEUTDEFF'**
  String get deutdeffMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get direct;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Direct message'**
  String get directMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directionsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Discover events and opportunities'**
  String get discoverEventsAndOpportunitiesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Discover happenings'**
  String get discoverHappeningsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Discover student-driven organizations at {campus}'**
  String discoverStudentDrivenOrganizationsAtMessage(String campus);

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Document Stats'**
  String get documentStatsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Download photos and files automatically'**
  String get downloadPhotosAndFilesAutomaticallyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSavedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'• Draft: Your local draft before submission.\\n'**
  String get draftYourLocalDraftBeforeSubmissionMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Early {deltaMinutes}m'**
  String earlyMinutesMessage(String deltaMinutes);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Early registration for popular events'**
  String get earlyRegistrationForPopularEventsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Edit chat'**
  String get editChatMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'e.g., MacBook Pro 13\"'**
  String get egMacBookPro13Message;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get electronicsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotificationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enable system notifications first'**
  String get enableSystemNotificationsFirstMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get endedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterAValidAmountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get enterEmail;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enter valid email'**
  String get enterValidEmail;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Enter your international account number'**
  String get enterYourInternationalAccountNumberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error enabling notifications: \$e'**
  String get errorEnablingNotificationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error loading board members'**
  String get errorLoadingBoardMembersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error loading expenses'**
  String get errorLoadingExpensesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error loading notification settings'**
  String get errorLoadingNotificationSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error loading privacy settings'**
  String get errorLoadingPrivacySettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error occurred'**
  String get errorMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error picking image: \$e'**
  String get errorPickingImageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Error updating profile: \$e'**
  String get errorUpdatingProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Event access • Expense reimbursements • Marketplace discounts • Priority support'**
  String
  get eventAccessExpenseReimbursementsMarketplaceDiscountsPrioritySupportMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Events & Tickets'**
  String get eventsAndTicketsMessage;

  /// Auto-extracted string (used in 8 files)
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Exclusive Chat Channels'**
  String get exclusiveChatChannelsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Exclusive deals on marketplace items'**
  String get exclusiveDealsOnMarketplaceItemsMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Expense Details'**
  String get expenseDetailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expense History'**
  String get expenseHistoryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expense Reimbursement'**
  String get expenseReimbursementMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expense reimbursement status updates'**
  String get expenseReimbursementStatusUpdatesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expense reimbursements'**
  String get expenseReimbursementsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expense Statuses'**
  String get expenseStatusesMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Expense submitted'**
  String get expenseSubmittedMessage;

  /// Auto-extracted string (used in 5 files)
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Expires in {remainingSeconds}s'**
  String expiresInRemainingSecondsMessage(String remainingSeconds);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Explore Campus'**
  String get exploreCampusMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get facebookMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to delete chat: \$e'**
  String get failedToDeleteChat;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to generate verification token.'**
  String get failedToGenerateVerificationTokenMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load board members'**
  String get failedToLoadBoardMembersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load campuses'**
  String get failedToLoadCampusesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load chats'**
  String get failedToLoadChats;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load content'**
  String get failedToLoadContentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load membership options: {e}'**
  String failedToLoadMembershipOptionsMessage(String e);

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoadMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load product: \$e'**
  String get failedToLoadProductMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load socials: \$e'**
  String get failedToLoadSocialsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to load stop places'**
  String get failedToLoadStopPlacesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to publish: \$e'**
  String get failedToPublishMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to resend code: \$e'**
  String get failedToResendCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to save draft: \$e'**
  String get failedToSaveDraftMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to save payment information: \$e'**
  String get failedToSavePaymentInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to send message: \$e'**
  String get failedToSendMessageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to submit: \$e'**
  String get failedToSubmitMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Failed to update favorite: \$e'**
  String get failedToUpdateFavoriteMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to update privacy setting: \$e'**
  String get failedToUpdatePrivacySetting;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to update privacy setting: \$e'**
  String get failedToUpdatePrivacySettingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Failed to update setting: \$e'**
  String get failedToUpdateSettingMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get fairMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Featured Event'**
  String get featuredEventMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Featured Opportunity'**
  String get featuredOpportunityMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Featured Product'**
  String get featuredProductMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'{attachedFiles} file(s) attached'**
  String fileSAttachedMessage(String attachedFiles);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Find opportunities'**
  String get findOpportunitiesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Find us online'**
  String get findUsOnlineMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'For Business'**
  String get forBusinessMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'For faster Vipps processing'**
  String get forFasterVippsProcessingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'For prepayments, you can upload quotes or estimates'**
  String get forPrepaymentsYouCanUploadQuotesOrEstimatesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'For Students'**
  String get forStudentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Free up storage space'**
  String get freeUpStorageSpaceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'From Gallery'**
  String get fromGalleryMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get furnitureMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generatingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get a Code Instead'**
  String get getACodeInsteadMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get access to exclusive events, discounts, and more'**
  String get getAccessToExclusiveEventsDiscountsAndMoreMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get help & guidance'**
  String get getHelpGuidanceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get help & information'**
  String get getHelpInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get notified about new campus events'**
  String get getNotifiedAboutNewCampusEventsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get notified when you receive new messages in chat.'**
  String get getNotifiedWhenYouReceiveNewMessagesInChatMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Get the most out of BISO by completing your profile with campus and contact information.'**
  String
  get getTheMostOutOfBISOByCompletingYourProfileWithCampusAndContactInformationMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get goodMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Guidelines'**
  String get guidelinesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Happening at {campus}'**
  String happeningAtMessage(String campus);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Heart items you like to see them here!'**
  String get heartItemsYouLikeToSeeThemHereMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'ID: \$verificationCode'**
  String get idVerificationCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'If you leave now, your changes will not be saved.'**
  String get ifYouLeaveNowYourChangesWillNotBeSavedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'📷 Image'**
  String get image;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Important Announcement'**
  String get importantAnnouncementMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'In-app message'**
  String get inAppMessageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'In {diff} min'**
  String inMinutesMessage(String diff);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get instagramMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Interests & Departments'**
  String get interestsDepartmentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interestsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'International Account Number'**
  String get internationalAccountNumberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'International Bank Account'**
  String get internationalBankAccountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Invalid Norwegian bank account number'**
  String get invalidNorwegianBankAccountNumberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP code'**
  String get invalidOtpCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Invalid zip code'**
  String get invalidZipCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Job Opportunities'**
  String get jobOpportunitiesMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get keepEditingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Keep Private'**
  String get keepPrivateMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Language changes will take effect after restarting the app.'**
  String get languageChangesWillTakeEffectAfterRestartingTheAppMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Last Seen'**
  String get lastSeenMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMoreMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Library Services'**
  String get libraryServicesMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Like New'**
  String get likeNewMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'LinkedIn'**
  String get linkedInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Loading board members...'**
  String get loadingBoardMembersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Loading notification settings...'**
  String get loadingNotificationSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Loading privacy settings...'**
  String get loadingPrivacySettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Loading student information...'**
  String get loadingStudentInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Loading your profile...'**
  String get loadingYourProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Magic link sent! Check your email and click the link to sign in.'**
  String get magicLinkSentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Make Public'**
  String get makePublicMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Manage your account and preferences'**
  String get manageAccountAndPreferences;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Manage downloaded content'**
  String get manageDownloadedContentMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Manage reimbursements'**
  String get manageReimbursementsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Manage your account and preferences'**
  String get manageYourAccountAndPreferencesMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplaceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Member Benefits Active'**
  String get memberBenefitsActiveMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Member Discounts'**
  String get memberDiscountsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Member Since'**
  String get memberSinceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'{chat} members'**
  String members(String chat);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Membership Expired'**
  String get membershipExpiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Membership purchase initiated! Complete payment to activate.'**
  String get membershipPurchaseInitiatedCompletePaymentToActivateMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard'**
  String get messageCopiedToClipboardMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Message {product}'**
  String messageSellerMessage(String product);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Message sent successfully!'**
  String get messageSentSuccessfullyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get metroMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'{difference}m'**
  String minutes(String difference);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'+ {sources} more documents'**
  String moreDocumentsMessage(String sources);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Mute notifications during specific hours'**
  String get muteNotificationsDuringSpecificHoursMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'\$name (\$count stops)'**
  String get nameCountStopsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequiredMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get nameMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Negotiable'**
  String get negotiableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Network error: {e}'**
  String networkErrorMessage(String e);

  /// Tooltip for the AI assistant's clear-chat header action
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newConversationMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get newExpenseMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'New items and deals in the marketplace'**
  String get newItemsAndDealsInTheMarketplaceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'New messages in your chats'**
  String get newMessagesInYourChatsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No active membership found. Please purchase a BISO membership first.'**
  String get noActiveMembershipFoundPleasePurchaseABISOMembershipFirstMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No active units here yet'**
  String get noActiveUnitsHereYetMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No board members found'**
  String get noBoardMembersFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No chats found'**
  String get noChatsFound;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsYet;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No departures'**
  String get noDeparturesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No event selected'**
  String get noEventSelectedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No Events Found'**
  String get noEventsFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No expenses found'**
  String get noExpensesFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No expenses match your current filter'**
  String get noExpensesMatchYourCurrentFilterMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get noExpiryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYetMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No files uploaded yet'**
  String get noFilesUploadedYetMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No members found for \$departmentName'**
  String get noMembersFoundForDepartmentNameMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No memberships available'**
  String get noMembershipsAvailableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No recent expenses'**
  String get noRecentExpensesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No social links yet'**
  String get noSocialLinksYetMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'No stop places configured for this campus'**
  String get noStopPlacesConfiguredForThisCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'NOK {amount}'**
  String nokMessage(String amount);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'NOK (Norwegian Krone)'**
  String get nokNorwegianKroneMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Norwegian Account Number'**
  String get norwegianAccountNumberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Norwegian Bank Account'**
  String get norwegianBankAccountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Norwegian bank account must be 11 digits'**
  String get norwegianBankAccountMustBe11DigitsMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'BI Student Organisation'**
  String get norwegianBusinessSchoolMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Not authenticated'**
  String get notAuthenticatedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get notNowMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Check back soon!'**
  String get nothingHereYetCheckBackSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPreferencesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Notification Schedule'**
  String get notificationScheduleMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled successfully!'**
  String get notificationsEnabledSuccessfullyMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Official merchandise and campus gear'**
  String get officialMerchandiseAndCampusGearMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Offline data management coming soon'**
  String get offlineDataManagementComingSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Offline Data'**
  String get offlineDataMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'One ticket grants access to all events on this campus.'**
  String get oneTicketGrantsAccessToAllEventsOnThisCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Open mail app'**
  String get openMailApp;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Open Positions'**
  String get openPositionsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Open Ticket Portal'**
  String get openTicketPortalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Open Validator Mode'**
  String get openValidatorModeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Oslo Campus'**
  String get osloCampusMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Others can find and message you'**
  String get othersCanFindAndMessageYouMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Others cannot find you in search'**
  String get othersCannotFindYouInSearchMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'OTP sent to \$widget.email'**
  String get otpSentTo;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Overall description (AI-generated, editable)'**
  String get overallDescriptionAIGeneratedEditableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Overall description'**
  String get overallDescriptionMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Pay {selectedOption} NOK'**
  String paySelectedOptionPriceNokNOKMessage(String selectedOption);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Pay with '**
  String get payWithMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Payment Information'**
  String get paymentInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Payment information saved successfully'**
  String get paymentInformationSavedSuccessfullyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformationMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneNumberOptionalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Play sound for new messages'**
  String get playSoundForNewMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please add a bit more detail'**
  String get pleaseAddABitMoreDetailMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please add at least one photo'**
  String get pleaseAddAtLeastOnePhotoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please check your email manually.'**
  String get pleaseCheckYourEmailManuallyMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Please enable notifications in system settings'**
  String get pleaseEnableNotificationsInSystemSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Norwegian phone number'**
  String get pleaseEnterAValidNorwegianPhoneNumberMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please register your student ID first.'**
  String get pleaseRegisterYourStudentIDFirstMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please review all information before submitting'**
  String get pleaseReviewAllInformationBeforeSubmittingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please sign in to access \$feature and other personalized features.'**
  String get pleaseSignInToAccessAndOtherPersonalizedFeaturesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please sign in to contact seller'**
  String get pleaseSignInToContactSellerMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Please sign in to save favorites'**
  String get pleaseSignInToSaveFavoritesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please sign in to sell items'**
  String get pleaseSignInToSellItemsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Please wait while we verify your magic link...'**
  String get pleaseWaitWhileWeVerifyYourMagicLinkMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'+47 xxx xx xxx'**
  String get plus47xxxxxxxMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poorMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get popularMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Preferred contact (optional)'**
  String get preferredContactOptionalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Prefers: {contactMethodLabel}'**
  String prefersMessage(String contactMethodLabel);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Premium Features'**
  String get premiumFeaturesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Prepayment'**
  String get prepaymentMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Prepayment Request'**
  String get prepaymentRequestMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Price is negotiable'**
  String get priceIsNegotiableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Price (NOK)'**
  String get priceNOKMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Priority Event Access'**
  String get priorityEventAccessMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Privacy Information'**
  String get privacyInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Private Profile'**
  String get privateProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Product information not available'**
  String get productInformationNotAvailableMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'🛍️ \$productName: {message}'**
  String productMessage(String message);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFoundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get profileInformationMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Profile set to private - others cannot find you in search'**
  String get profileSetToPrivate;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Profile set to public - others can find and message you'**
  String get profileSetToPublic;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfullyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Public profile created - others can find you in search'**
  String get publicProfileCreatedOthersCanFindYouInSearchMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Public Profile'**
  String get publicProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {e}'**
  String purchaseFailedMessage(String e);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Purchase Membership'**
  String get purchaseMembershipMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotificationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'QR data copied to clipboard: {qrData}...'**
  String qrDataCopiedToClipboardMessage(String qrData);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'QR Error'**
  String get qrErrorMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'• \"{response}\"'**
  String queryMessage(String response);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get quickLinksMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Quiet hours feature coming soon'**
  String get quietHoursFeatureComingSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Quiet Hours'**
  String get quietHoursMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Re-run AI'**
  String get reRunAIMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Read Receipts'**
  String get readReceiptsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Ready to help'**
  String get readyToHelpMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Realtime bus & metro'**
  String get realtimeBusMetroMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Receipts are required for reimbursement'**
  String get receiptsAreRequiredForReimbursementMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Receipts & Documents'**
  String get receiptsDocumentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Receive notifications for new messages'**
  String get receiveNotificationsForNewMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Recent Expenses'**
  String get recentExpensesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Regional Settings'**
  String get regionalSettingsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Registration Required'**
  String get registrationRequiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Related Event'**
  String get relatedEventMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Relates to an event'**
  String get relatesToAnEventMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'{remainingSeconds}s'**
  String remainingSecondsMessage(String remainingSeconds);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Remove Student ID'**
  String get removeStudentIDMessage;

  /// Auto-extracted string (used in 4 files)
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavoritesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Renew Membership'**
  String get renewMembershipMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Request Prepayment'**
  String get requestPrepaymentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Required Skills'**
  String get requiredSkillsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Requires SWIFT code for international transfers'**
  String get requiresSWIFTCodeForInternationalTransfersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Resend code in {resendCountdown}s'**
  String resendCodeInMessage(String resendCountdown);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Review & Submit'**
  String get reviewAndSubmitMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Review your expense'**
  String get reviewYourExpenseMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get saveAsDraftMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChangesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Save Payment Information'**
  String get savePaymentInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Scan student QR codes to verify membership'**
  String get scanStudentQRCodesToVerifyMembershipMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Scheduled {formatTime}'**
  String scheduledTimeMessage(String formatTime);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search Chats'**
  String get searchChats;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search disabled in favorites'**
  String get searchDisabledInFavoritesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search events'**
  String get searchEventsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search marketplace'**
  String get searchMarketplaceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search Messages'**
  String get searchMessages;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search messages and chat names...'**
  String get searchMessagesAndChatNames;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search must be at least 2 characters'**
  String get searchMustBeAtLeast2CharactersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Search webshop'**
  String get searchWebshopMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Secure payment powered by Vipps MobilePay'**
  String get securePaymentPoweredByVippsMobilePayMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Secure Storage'**
  String get secureStorageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Secure Verification'**
  String get secureVerificationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Select campus and department to save draft'**
  String get selectCampusAndDepartmentToSaveDraftMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Select Campus'**
  String get selectCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get selectImageSourceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Select Interests'**
  String get selectInterestsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Select your home campus'**
  String get selectYourHomeCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Selected Plan'**
  String get selectedPlanMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Sell Item'**
  String get sellItemMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Seller Information'**
  String get sellerInformationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Send Magic Link'**
  String get sendMagicLinkMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Send a message to {product}:'**
  String sendMessageToSellerMessage(String product);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Session cleared - OTP flow should work now'**
  String get sessionClearedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'SharePoint Search'**
  String get sharePointSearchMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'🛍️ Shared \$productName'**
  String get sharedProduct;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Shop on BISO.no'**
  String get shopOnBISOnoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Show all products'**
  String get showAllProductsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Show favorites only'**
  String get showFavoritesOnlyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLessMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Show {widget} More'**
  String showMoreMessage(String widget);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Show your last seen status'**
  String get showYourLastSeenStatusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sign In Failed'**
  String get signInFailedMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sign In Required'**
  String get signInRequiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your profile'**
  String get signInToViewYourProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sign In with BI Account'**
  String get signInWithBIAccountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Signing You In...'**
  String get signingYouInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Site Listing'**
  String get siteListingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get sitesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrongMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while signing you in. Please try again.'**
  String get somethingWentWrongWhileSigningYouInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Special Event'**
  String get specialEventMessage;

  /// Auto-extracted string (used in 3 files)
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get sportsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Standard Norwegian bank account with MOD11 validation'**
  String get standardNorwegianBankAccountWithMOD11ValidationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Start Chat'**
  String get startChat;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Start a conversation with your team'**
  String get startConversationWithYourTeam;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Status History'**
  String get statusHistoryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Stop Place'**
  String get stopPlaceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Student ID not found. Please verify your student status first.'**
  String get studentIDNotFoundPleaseVerifyYourStudentStatusFirstMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get studentIdMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Student organizations'**
  String get studentOrganizationsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Student Support'**
  String get studentSupportMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Student Verification'**
  String get studentVerificationMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Submit and track your expense claims'**
  String get submitAndTrackYourExpenseClaimsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Submit for Approval'**
  String get submitForApprovalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submittedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get successMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'SWIFT/BIC Code'**
  String get swiftBICCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'SWIFT code can only contain letters and numbers'**
  String get swiftCodeCanOnlyContainLettersAndNumbersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'SWIFT code is required for international accounts'**
  String get swiftCodeIsRequiredForInternationalAccountsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'SWIFT Code'**
  String get swiftCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'SWIFT code must be 8 or 11 characters'**
  String get swiftCodeMustBe8Or11CharactersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhotoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Tap to Generate'**
  String get tapToGenerateMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Team chat • {chat} members'**
  String teamChatMembers(String chat);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teams;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'There are currently no active membership plans for your campus. This may be because membership sales are temporarily disabled or undergoing maintenance. Please check back later.'**
  String
  get thereAreCurrentlyNoActiveMembershipPlansForYourCampusThisMayBeBecauseMembershipSalesAreTemporarilyDisabledOrUndergoingMaintenancePleaseCheckBackLaterMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'There are no events matching your criteria.'**
  String get thereAreNoEventsMatchingYourCriteriaMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get thinkingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'This magic link has expired or is invalid. Please request a new one.'**
  String get thisMagicLinkHasExpiredOrIsInvalidMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get thisMessageWasDeleted;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'This will clear all cached images and data. The app may take longer to load content after clearing cache.'**
  String
  get thisWillClearAllCachedImagesAndDataTheAppMayTakeLongerToLoadContentAfterClearingCacheMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get tikTokMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleIsRequiredMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Token expires in'**
  String get tokenExpiresInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgainMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Try changing your filter or check back later'**
  String get tryChangingYourFilterOrCheckBackLaterMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get tryDifferentSearchTerm;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters'**
  String get typeAtLeast2CharactersMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get typeYourMessageMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Typing Indicators'**
  String get typingIndicatorsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unable to verify membership status. Please try again.'**
  String get unableToVerifyMembershipStatusPleaseTryAgainMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Units & Departments'**
  String get unitsDepartmentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get unknownUserMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unlock After Verification'**
  String get unlockAfterVerificationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unlock These Benefits'**
  String get unlockTheseBenefitsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Upload Document (PDF)'**
  String get uploadDocumentPDFMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Upload photos or scans of your receipts'**
  String get uploadPhotosOrScansOfYourReceiptsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Upload receipts and documents'**
  String get uploadReceiptsAndDocumentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get urgentMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use AI to extract details'**
  String get useAIToExtractDetailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use dark theme throughout the app'**
  String get useDarkThemeThroughoutTheAppMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use magic link instead'**
  String get useMagicLinkInsteadMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use the campus switcher on the home screen to change campus'**
  String get useTheCampusSwitcherOnTheHomeScreenToChangeCampusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use verification code instead'**
  String get useVerificationCodeInsteadMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Use your @bi.no email for secure, instant verification. This ensures your student ID belongs to you.'**
  String
  get useYourbiNoEmailForSecureInstantVerificationThisEnsuresYourStudentIDBelongsToYouMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Using {runningTools}...'**
  String usingToolMessage(String runningTools);

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Valid Until'**
  String get validUntilMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Validator Mode'**
  String get validatorModeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verification code copied'**
  String get verificationCodeCopiedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verification code sent successfully'**
  String get verificationCodeSentSuccessfullyMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verification QR Code'**
  String get verificationQRCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verify your BI \$campusName student status and unlock exclusive features, membership benefits, and campus-wide access.'**
  String
  get verifyYourBIcampusNameStudentStatusAndUnlockExclusiveFeaturesMembershipBenefitsAndCampusWideAccessMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Verify Your Student Status'**
  String get verifyYourStudentStatusMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Vibrate for new messages'**
  String get vibrateForNewMessagesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Vibrate for notifications'**
  String get vibrateForNotificationsMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibrationMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Vibration settings coming soon'**
  String get vibrationSettingsComingSoonMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetailsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'View History'**
  String get viewHistoryMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'View important dates'**
  String get viewImportantDatesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'View on Biso.no'**
  String get viewOnBisoNoMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Vipps'**
  String get vippsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Vipps/MobilePay'**
  String get vippsMobilePayMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Visit our website'**
  String get visitOurWebsiteMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Volunteer and job opportunities'**
  String get volunteerAndJobOpportunitiesMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Volunteer'**
  String get volunteerMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Volunteer opportunities'**
  String get volunteerOpportunitiesMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Volunteer opportunities with BISO'**
  String get volunteerOpportunitiesWithBISOMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weatherMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Webshop'**
  String get webshopMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBackMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Welcome to BISO'**
  String get welcomeToBISOMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Welcome to BISO'**
  String get welcomeToBiso;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get welcomeToMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'What was this expense for? (you can edit)'**
  String get whatWasThisExpenseForYouCanEditMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get whatYouGetMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'X'**
  String get xMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'You can change this setting anytime in your profile.'**
  String get youCanChangeThisSettingAnytimeInYourProfileMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'You cannot message yourself'**
  String get youCannotMessageYourselfMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'You may already be signed in. Try clearing your session and signing in again.'**
  String get youMayAlreadyBeSignedInMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Your item is now live!'**
  String get yourItemIsNowLiveMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Your Member Benefits'**
  String get yourMemberBenefitsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Your payment information is encrypted and stored securely. Only BISO administrators can access this information for reimbursement processing.'**
  String
  get yourPaymentInformationIsEncryptedAndStoredSecurelyOnlyBISOAdministratorsCanAccessThisInformationForReimbursementProcessingMessage;

  /// Auto-extracted string (used in 2 files)
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get zipCodeMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Connecting students across Norway\'s leading business school'**
  String get connectingStudentsMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'Volunteer opportunities with BISO'**
  String get volunteerOpportunitiesWithBISO;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllMessage;

  /// Auto-extracted string
  ///
  /// In en, this message translates to:
  /// **'BISO.no'**
  String get bisoWebsiteMessage;

  /// No description provided for @searchExploreMessage.
  ///
  /// In en, this message translates to:
  /// **'Search Explore'**
  String get searchExploreMessage;

  /// No description provided for @noSearchResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noSearchResultsMessage;

  /// Accessibility label for skeleton placeholders while content loads
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingMessage;

  /// Tooltip for the header action that turns the scanner flash on
  ///
  /// In en, this message translates to:
  /// **'Turn flash on'**
  String get turnFlashOnMessage;

  /// Tooltip for the header action that turns the scanner flash off
  ///
  /// In en, this message translates to:
  /// **'Turn flash off'**
  String get turnFlashOffMessage;

  /// Tooltip for a header action that opens more options
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreMessage;

  /// Tooltip for the header action that favorites a product
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favoriteMessage;

  /// Tooltip for the button that changes the profile photo
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhotoMessage;

  /// Member pass / scanner: memberPassTitle
  ///
  /// In en, this message translates to:
  /// **'Member pass'**
  String get memberPassTitle;

  /// Member pass / scanner: memberPassRowSubtitle
  ///
  /// In en, this message translates to:
  /// **'Show your pass at events'**
  String get memberPassRowSubtitle;

  /// Member pass / scanner: memberPassShowAction
  ///
  /// In en, this message translates to:
  /// **'Show member pass'**
  String get memberPassShowAction;

  /// Member pass / scanner: memberPassMemberLabel
  ///
  /// In en, this message translates to:
  /// **'MEMBER'**
  String get memberPassMemberLabel;

  /// Member pass / scanner: memberPassSeasonSpring
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get memberPassSeasonSpring;

  /// Member pass / scanner: memberPassSeasonFall
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get memberPassSeasonFall;

  /// Member pass / scanner: memberPassValidUntil
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String memberPassValidUntil(String date);

  /// Member pass / scanner: memberPassOffline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get memberPassOffline;

  /// Member pass / scanner: memberPassUpdating
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get memberPassUpdating;

  /// Member pass / scanner: memberPassTapToPresent
  ///
  /// In en, this message translates to:
  /// **'Tap to show full screen'**
  String get memberPassTapToPresent;

  /// Member pass / scanner: memberPassNextCodeIn
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds}s'**
  String memberPassNextCodeIn(int seconds);

  /// Member pass / scanner: memberPassNotMemberTitle
  ///
  /// In en, this message translates to:
  /// **'You\'re not a member'**
  String get memberPassNotMemberTitle;

  /// Member pass / scanner: memberPassExpiredTitle
  ///
  /// In en, this message translates to:
  /// **'Your membership has ended'**
  String get memberPassExpiredTitle;

  /// Member pass / scanner: memberPassNotMemberMessage
  ///
  /// In en, this message translates to:
  /// **'Become a member to get your pass.'**
  String get memberPassNotMemberMessage;

  /// Member pass / scanner: memberPassBecomeMember
  ///
  /// In en, this message translates to:
  /// **'Become a member'**
  String get memberPassBecomeMember;

  /// Member pass / scanner: memberPassUnavailableTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your pass'**
  String get memberPassUnavailableTitle;

  /// Member pass / scanner: memberPassUnavailableMessage
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check your membership right now.'**
  String get memberPassUnavailableMessage;

  /// Member pass / scanner: memberPassReconnectTitle
  ///
  /// In en, this message translates to:
  /// **'Reconnect to show your pass'**
  String get memberPassReconnectTitle;

  /// Member pass / scanner: memberPassReconnectMessage
  ///
  /// In en, this message translates to:
  /// **'Your pass needs a connection to get new codes.'**
  String get memberPassReconnectMessage;

  /// Member pass / scanner: memberPassSignedOutTitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your pass'**
  String get memberPassSignedOutTitle;

  /// Member pass / scanner: memberPassSignIn
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get memberPassSignIn;

  /// Member pass / scanner: walletAddAppleLabel
  ///
  /// In en, this message translates to:
  /// **'Add to Apple Wallet'**
  String get walletAddAppleLabel;

  /// Member pass / scanner: walletAddGoogleLabel
  ///
  /// In en, this message translates to:
  /// **'Add to Google Wallet'**
  String get walletAddGoogleLabel;

  /// Member pass / scanner: walletAdded
  ///
  /// In en, this message translates to:
  /// **'Added to Wallet'**
  String get walletAdded;

  /// Member pass / scanner: walletErrorNotMember
  ///
  /// In en, this message translates to:
  /// **'Your membership isn\'t active.'**
  String get walletErrorNotMember;

  /// Member pass / scanner: walletErrorNotConfigured
  ///
  /// In en, this message translates to:
  /// **'Wallet isn\'t available yet.'**
  String get walletErrorNotConfigured;

  /// Member pass / scanner: walletErrorFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Wallet — try again.'**
  String get walletErrorFailed;

  /// Member pass / scanner: walletErrorInvalid
  ///
  /// In en, this message translates to:
  /// **'The pass couldn\'t be read.'**
  String get walletErrorInvalid;

  /// Member pass / scanner: dayColorRed
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get dayColorRed;

  /// Member pass / scanner: dayColorOrange
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get dayColorOrange;

  /// Member pass / scanner: dayColorYellow
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get dayColorYellow;

  /// Member pass / scanner: dayColorLime
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get dayColorLime;

  /// Member pass / scanner: dayColorGreen
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get dayColorGreen;

  /// Member pass / scanner: dayColorTeal
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get dayColorTeal;

  /// Member pass / scanner: dayColorCyan
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get dayColorCyan;

  /// Member pass / scanner: dayColorBlue
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get dayColorBlue;

  /// Member pass / scanner: dayColorIndigo
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get dayColorIndigo;

  /// Member pass / scanner: dayColorPurple
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get dayColorPurple;

  /// Member pass / scanner: dayColorPink
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get dayColorPink;

  /// Member pass / scanner: dayColorBrown
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get dayColorBrown;

  /// Member pass / scanner: scannerTitle
  ///
  /// In en, this message translates to:
  /// **'Scan memberships'**
  String get scannerTitle;

  /// Member pass / scanner: scannerSubtitle
  ///
  /// In en, this message translates to:
  /// **'Check member passes at the door'**
  String get scannerSubtitle;

  /// Member pass / scanner: scannerAccessUntil
  ///
  /// In en, this message translates to:
  /// **'Access until {dateTime}'**
  String scannerAccessUntil(String dateTime);

  /// Member pass / scanner: scannerPointCamera
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a member pass'**
  String get scannerPointCamera;

  /// Member pass / scanner: scannerChecking
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get scannerChecking;

  /// Member pass / scanner: scannerTapToContinue
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get scannerTapToContinue;

  /// Member pass / scanner: scannerValid
  ///
  /// In en, this message translates to:
  /// **'Valid member'**
  String get scannerValid;

  /// Member pass / scanner: scannerDuplicateSeconds
  ///
  /// In en, this message translates to:
  /// **'Already scanned {seconds}s ago'**
  String scannerDuplicateSeconds(int seconds);

  /// Member pass / scanner: scannerDuplicateMinutes
  ///
  /// In en, this message translates to:
  /// **'Already scanned {minutes} min ago'**
  String scannerDuplicateMinutes(int minutes);

  /// Member pass / scanner: scannerCheckId
  ///
  /// In en, this message translates to:
  /// **'Wallet pass — check ID'**
  String get scannerCheckId;

  /// Member pass / scanner: scannerBadCode
  ///
  /// In en, this message translates to:
  /// **'Not a BISO pass'**
  String get scannerBadCode;

  /// Member pass / scanner: scannerStale
  ///
  /// In en, this message translates to:
  /// **'Old code — ask them to reopen the pass'**
  String get scannerStale;

  /// Member pass / scanner: scannerExpired
  ///
  /// In en, this message translates to:
  /// **'Membership has ended'**
  String get scannerExpired;

  /// Member pass / scanner: scannerNotMember
  ///
  /// In en, this message translates to:
  /// **'Not a member'**
  String get scannerNotMember;

  /// Member pass / scanner: scannerNotLinked
  ///
  /// In en, this message translates to:
  /// **'No linked student account'**
  String get scannerNotLinked;

  /// Member pass / scanner: scannerNotValid
  ///
  /// In en, this message translates to:
  /// **'Not valid'**
  String get scannerNotValid;

  /// Member pass / scanner: scannerUnavailable
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check — try again'**
  String get scannerUnavailable;

  /// Member pass / scanner: scannerRateLimited
  ///
  /// In en, this message translates to:
  /// **'Too many scans — wait a moment'**
  String get scannerRateLimited;

  /// Member pass / scanner: scannerNoAccess
  ///
  /// In en, this message translates to:
  /// **'You don\'t have scanning access. Ask BISO staff for an invitation.'**
  String get scannerNoAccess;

  /// Member pass / scanner: scannerSignedOut
  ///
  /// In en, this message translates to:
  /// **'You\'ve been signed out — sign in again'**
  String get scannerSignedOut;

  /// Member pass / scanner: scannerNotConfigured
  ///
  /// In en, this message translates to:
  /// **'Scanning isn\'t available right now.'**
  String get scannerNotConfigured;

  /// Member pass / scanner: scannerCheckFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check your access'**
  String get scannerCheckFailed;

  /// Member pass / scanner: scannerCameraError
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t start. Check camera access in Settings.'**
  String get scannerCameraError;

  /// Membership: membershipDurationSemester
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get membershipDurationSemester;

  /// Membership: membershipDurationYear
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get membershipDurationYear;

  /// Membership: membershipDurationThreeYears
  ///
  /// In en, this message translates to:
  /// **'3 years'**
  String get membershipDurationThreeYears;

  /// Membership: membershipDurationMonths
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String membershipDurationMonths(int count);

  /// Membership: membershipPlanValidUntil
  ///
  /// In en, this message translates to:
  /// **'{price} · valid until {date}'**
  String membershipPlanValidUntil(String price, String date);

  /// Membership: membershipPlanPeriod
  ///
  /// In en, this message translates to:
  /// **'{price} · {start} – {end}'**
  String membershipPlanPeriod(String price, String start, String end);

  /// Membership: membershipEndsOn
  ///
  /// In en, this message translates to:
  /// **'This membership ends {end}.'**
  String membershipEndsOn(String end);

  /// Membership: membershipBuyThisSemester
  ///
  /// In en, this message translates to:
  /// **'Buy for this semester (until {end})'**
  String membershipBuyThisSemester(String end);

  /// Membership: membershipStartNextSemester
  ///
  /// In en, this message translates to:
  /// **'Start next semester instead ({start} – {end})'**
  String membershipStartNextSemester(String start, String end);

  /// Membership: membershipUpcomingTitle
  ///
  /// In en, this message translates to:
  /// **'Upcoming membership'**
  String get membershipUpcomingTitle;

  /// Membership: membershipUpcomingDetails
  ///
  /// In en, this message translates to:
  /// **'Your membership starts {start} and runs until {end}. Benefits become available from the start date.'**
  String membershipUpcomingDetails(String start, String end);

  /// Membership: membershipStartsOn
  ///
  /// In en, this message translates to:
  /// **'Your membership starts {start}.'**
  String membershipStartsOn(String start);

  /// Membership: membershipPurchasedTitle
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get membershipPurchasedTitle;

  /// Membership: membershipPurchasedStarts
  ///
  /// In en, this message translates to:
  /// **'Your membership starts {start}. Benefits become available from the start date.'**
  String membershipPurchasedStarts(String start);

  /// Membership: membershipExtendedFrom
  ///
  /// In en, this message translates to:
  /// **'Your membership is extended from {start}.'**
  String membershipExtendedFrom(String start);

  /// Membership: membershipActiveNow
  ///
  /// In en, this message translates to:
  /// **'You\'re a member now.'**
  String get membershipActiveNow;

  /// Membership: memberPassUpcomingTitle
  ///
  /// In en, this message translates to:
  /// **'Your membership starts {start}'**
  String memberPassUpcomingTitle(String start);

  /// Membership: memberPassUpcomingMessage
  ///
  /// In en, this message translates to:
  /// **'Your pass becomes available on the start date.'**
  String get memberPassUpcomingMessage;

  /// Membership: memberPassViewMembership
  ///
  /// In en, this message translates to:
  /// **'See your membership'**
  String get memberPassViewMembership;

  /// BI sign-in: login button
  ///
  /// In en, this message translates to:
  /// **'Sign in with BI student account'**
  String get biSignInButton;

  /// BI sign-in: under the login button
  ///
  /// In en, this message translates to:
  /// **'BI students: your student membership and member prices follow your BI account.'**
  String get biSignInHint;

  /// BI sign-in: divider above the login-link form
  ///
  /// In en, this message translates to:
  /// **'Not a BI student? Use a login link'**
  String get biSignInDivider;

  /// BI sign-in: the sign-in failed
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in with BI. Please try again, or use a login link.'**
  String get biSignInFailed;

  /// BI sign-in: Appwrite would not sign into the account holding the BI email
  ///
  /// In en, this message translates to:
  /// **'BI could not sign you into your existing BISO account. Use a login link to your student email below, and let us know at biso.no/contact so we can fix the sign-in.'**
  String get biSignInExistingAccount;

  /// Membership: web membership.join.needsBiLink.title
  ///
  /// In en, this message translates to:
  /// **'Sign in with your BI student account'**
  String get membershipNeedsBiLinkTitle;

  /// Membership: web membership.join.needsBiLink.body
  ///
  /// In en, this message translates to:
  /// **'Your membership follows your student number, so you need to be signed in with your BI account. You are signed in with another account right now; sign in again with BI and you are set.'**
  String get membershipNeedsBiLinkBody;

  /// Membership: web membership.join.needsBiLink.cta
  ///
  /// In en, this message translates to:
  /// **'Sign in with BI'**
  String get membershipNeedsBiLinkCta;

  /// Membership: web membership.join.needsBiLink.linkFailed
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your student number after signing in. Please try again, or contact us if it keeps failing.'**
  String get membershipNeedsBiLinkFailed;

  /// Membership: web membership.join.needsBiLink.alreadyLinked
  ///
  /// In en, this message translates to:
  /// **'This BI student account already belongs to another BISO account. Sign in with that one, or contact BISO.'**
  String get membershipNeedsBiLinkAlreadyLinked;

  /// Membership: web membership.join.needsBiLink.invalidBiEmail
  ///
  /// In en, this message translates to:
  /// **'The BI account you signed in with is not a student account. Sign in with the student account for your s-number (s1234567@bi.no).'**
  String get membershipNeedsBiLinkInvalidBiEmail;

  /// Membership: web membership.join.needsDirectoryRecord.title
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify your BI record'**
  String get membershipNeedsDirectoryRecordTitle;

  /// Membership: web membership.join.needsDirectoryRecord.body
  ///
  /// In en, this message translates to:
  /// **'Your BI account is linked, but we couldn\'t read the student number BISO\'s finance system needs. We haven\'t charged you anything.'**
  String get membershipNeedsDirectoryRecordBody;

  /// Membership: web membership.join.needsDirectoryRecord.retry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get membershipNeedsDirectoryRecordRetry;

  /// Jobs: page title of a vacancy, and its type when none is set (web: 'Position')
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get jobPosition;

  /// Jobs: badge on a members-only vacancy
  ///
  /// In en, this message translates to:
  /// **'Members only'**
  String get jobMembersOnly;

  /// Jobs: web job detail 'Paid role'
  ///
  /// In en, this message translates to:
  /// **'Paid role'**
  String get jobPaidRole;

  /// Jobs: web job detail 'Volunteer role'
  ///
  /// In en, this message translates to:
  /// **'Volunteer role'**
  String get jobVolunteerRole;

  /// Jobs: web job detail 'Apply by {deadline}'
  ///
  /// In en, this message translates to:
  /// **'Apply by {date}'**
  String jobApplyBy(String date);

  /// Jobs: web job detail deadline when there is none
  ///
  /// In en, this message translates to:
  /// **'Rolling'**
  String get jobRollingDeadline;

  /// Jobs: web job detail 'About this vacancy'
  ///
  /// In en, this message translates to:
  /// **'About this vacancy'**
  String get jobAboutVacancy;

  /// Jobs: web job detail 'Commitment'
  ///
  /// In en, this message translates to:
  /// **'Commitment'**
  String get jobCommitment;

  /// Jobs: web job detail commitment 'Hours'
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get jobHours;

  /// Jobs: web job detail commitment 'Term'
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get jobTerm;

  /// Jobs: web job detail commitment 'Start date'
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get jobStartDate;

  /// Jobs: web job detail 'Vacancy details'
  ///
  /// In en, this message translates to:
  /// **'Vacancy details'**
  String get jobVacancyDetails;

  /// Jobs: web job detail 'Employer'
  ///
  /// In en, this message translates to:
  /// **'Employer'**
  String get jobEmployer;

  /// Jobs: web job detail 'Department'
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get jobDepartment;

  /// Jobs: web job detail 'Location'
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get jobLocation;

  /// Jobs: web job detail 'Campus'
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get jobCampus;

  /// Jobs: web job detail 'Contact'
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get jobContact;

  /// Jobs: web job detail 'Your data'
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get jobYourData;

  /// Jobs: web job detail GDPR notice
  ///
  /// In en, this message translates to:
  /// **'BISO stores your application data solely for this recruitment process and deletes it after 180 days.'**
  String get jobYourDataBody;

  /// Jobs: a vacancy link that no longer resolves
  ///
  /// In en, this message translates to:
  /// **'This position is no longer open'**
  String get jobNotOpenTitle;

  /// Jobs: a vacancy link that no longer resolves
  ///
  /// In en, this message translates to:
  /// **'The deadline may have passed, or the position was taken down.'**
  String get jobNotOpenBody;

  /// Jobs: web /applications empty state 'Browse open positions'
  ///
  /// In en, this message translates to:
  /// **'Browse open positions'**
  String get jobBrowseOpenPositions;

  /// Jobs: web apply form title 'Apply'
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get jobApply;

  /// Jobs: web apply gate (signed out) message
  ///
  /// In en, this message translates to:
  /// **'You need a signed-in BISO account to apply.'**
  String get jobApplySignInMessage;

  /// Jobs: web apply gate (signed out) button
  ///
  /// In en, this message translates to:
  /// **'Sign in to apply'**
  String get jobApplySignInCta;

  /// Jobs: web apply gate (members only) message
  ///
  /// In en, this message translates to:
  /// **'This position is open to BISO members only. Become a member to apply.'**
  String get jobApplyMembersOnlyMessage;

  /// Jobs: web apply gate (members only) button; no from common.navigation.becomeMember
  ///
  /// In en, this message translates to:
  /// **'Become a member'**
  String get jobApplyBecomeMember;

  /// Jobs: web apply step 'Contact'
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get jobApplyStepContact;

  /// Jobs: web apply step 'Questions'
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get jobApplyStepQuestions;

  /// Jobs: web apply step 'Documents'
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get jobApplyStepDocuments;

  /// Jobs: web apply step 'Review'
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get jobApplyStepReview;

  /// Jobs: web apply 'Full name *'
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get jobApplyFullName;

  /// Jobs: web apply hint under the email
  ///
  /// In en, this message translates to:
  /// **'Verified via your BISO account'**
  String get jobApplyEmailVerified;

  /// Jobs: web apply 'Phone (optional)'
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get jobApplyPhone;

  /// Jobs: web apply phone country code picker
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get jobApplyCountryCode;

  /// Jobs: server message for a phone number over 20 characters
  ///
  /// In en, this message translates to:
  /// **'The phone number can be at most 20 characters.'**
  String get jobApplyPhoneTooLong;

  /// Jobs: web apply 'LinkedIn (optional)'
  ///
  /// In en, this message translates to:
  /// **'LinkedIn (optional)'**
  String get jobApplyLinkedIn;

  /// Jobs: web apply 'Current role (optional)'
  ///
  /// In en, this message translates to:
  /// **'Current role (optional)'**
  String get jobApplyCurrentRole;

  /// Jobs: web apply current role placeholder
  ///
  /// In en, this message translates to:
  /// **'Student, intern…'**
  String get jobApplyCurrentRoleHint;

  /// Jobs: web apply 'Employer / school (optional)'
  ///
  /// In en, this message translates to:
  /// **'Employer / school (optional)'**
  String get jobApplyEmployer;

  /// Jobs: web apply questions step intro
  ///
  /// In en, this message translates to:
  /// **'A few questions from the hiring team.'**
  String get jobApplyQuestionsIntro;

  /// Jobs: web apply yes/no question checkbox
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get jobApplyYes;

  /// Jobs: web apply 'Cover letter (required, PDF)'
  ///
  /// In en, this message translates to:
  /// **'Cover letter (required, PDF)'**
  String get jobApplyCoverLetter;

  /// Jobs: web apply cover letter help
  ///
  /// In en, this message translates to:
  /// **'Tell BISO why you\'re applying and what you\'d bring. Max 5 MB, PDF only.'**
  String get jobApplyCoverLetterHelp;

  /// Jobs: web apply CV label when required
  ///
  /// In en, this message translates to:
  /// **'CV / Résumé (required, PDF)'**
  String get jobApplyCvRequired;

  /// Jobs: web apply CV label when optional
  ///
  /// In en, this message translates to:
  /// **'CV / Résumé (optional, PDF)'**
  String get jobApplyCvOptional;

  /// Jobs: web apply CV help
  ///
  /// In en, this message translates to:
  /// **'Max 5 MB, PDF only.'**
  String get jobApplyFileHelp;

  /// Jobs: button that opens the file picker
  ///
  /// In en, this message translates to:
  /// **'Choose PDF'**
  String get jobApplyChoosePdf;

  /// Jobs: button that replaces a picked PDF
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get jobApplyReplacePdf;

  /// Jobs: button that removes a picked optional CV
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get jobApplyRemovePdf;

  /// Jobs: web apply 'Selected: {name} ({size} KB)'
  ///
  /// In en, this message translates to:
  /// **'Selected: {name} ({size} KB)'**
  String jobApplySelectedFile(String name, String size);

  /// Jobs: web apply 'Only PDF files are allowed.'
  ///
  /// In en, this message translates to:
  /// **'Only PDF files are allowed.'**
  String get jobApplyNotPdf;

  /// Jobs: web apply 'File exceeds 5MB limit.'
  ///
  /// In en, this message translates to:
  /// **'File exceeds 5MB limit.'**
  String get jobApplyTooLarge;

  /// Jobs: both PDFs over the 9 MB the upload can carry
  ///
  /// In en, this message translates to:
  /// **'Your CV and cover letter can be at most 9 MB together. Make one of them smaller and try again.'**
  String get jobApplyTooLargeTogether;

  /// Jobs: web apply 'Interview availability (optional)'
  ///
  /// In en, this message translates to:
  /// **'Interview availability (optional)'**
  String get jobApplyAvailability;

  /// Jobs: web apply availability placeholder
  ///
  /// In en, this message translates to:
  /// **'Dates and times that generally work — one per line.'**
  String get jobApplyAvailabilityHint;

  /// Jobs: web apply availability help
  ///
  /// In en, this message translates to:
  /// **'Helps HR suggest slots without back-and-forth emails.'**
  String get jobApplyAvailabilityHelp;

  /// Jobs: web apply 'Review application'
  ///
  /// In en, this message translates to:
  /// **'Review application'**
  String get jobApplyReviewApplication;

  /// Jobs: web apply review 'Name'
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get jobApplyName;

  /// Jobs: web apply review 'CV'
  ///
  /// In en, this message translates to:
  /// **'CV'**
  String get jobApplyCv;

  /// Jobs: web apply review 'Cover letter'
  ///
  /// In en, this message translates to:
  /// **'Cover letter'**
  String get jobApplyCoverLetterLabel;

  /// Jobs: web apply GDPR consent, verbatim
  ///
  /// In en, this message translates to:
  /// **'I consent to BISO processing my application data for this recruitment process. Data is retained for 180 days. An AI tool may help screen applications, with your name and contact details removed first; all decisions are made by people.'**
  String get jobApplyConsent;

  /// Jobs: web apply 'Submit application'
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get jobApplySubmit;

  /// Jobs: web apply 'Submitting…'
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get jobApplySubmitting;

  /// Jobs: the application got no answer
  ///
  /// In en, this message translates to:
  /// **'We could not reach BISO. Check your connection and try again.'**
  String get jobApplyNetworkError;

  /// Jobs: the application was refused because the session has ended
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Sign in again to send your application.'**
  String get jobApplySessionExpired;

  /// Jobs: the file picker failed to open or return a file
  ///
  /// In en, this message translates to:
  /// **'We could not open your files. Please try again.'**
  String get jobApplyPickFailed;

  /// Jobs: web apply 'Application submitted!'
  ///
  /// In en, this message translates to:
  /// **'Application submitted!'**
  String get jobApplySuccessTitle;

  /// Jobs: web apply success message
  ///
  /// In en, this message translates to:
  /// **'We\'ll review your application and be in touch at {email}.'**
  String jobApplySuccessBody(String email);

  /// Jobs: web apply 'View my applications'
  ///
  /// In en, this message translates to:
  /// **'View my applications'**
  String get jobApplyViewMyApplications;

  /// My applications: title; no from common.navigation.account.myApplications
  ///
  /// In en, this message translates to:
  /// **'My applications'**
  String get myApplicationsTitle;

  /// My applications: web intro
  ///
  /// In en, this message translates to:
  /// **'See the status of every BISO position you\'ve applied for, plus any upcoming interview details.'**
  String get myApplicationsIntro;

  /// My applications: web empty state title
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get myApplicationsEmptyTitle;

  /// My applications: web empty state body
  ///
  /// In en, this message translates to:
  /// **'When you apply for a BISO vacancy, it\'ll show up here so you can track its progress and interview times.'**
  String get myApplicationsEmptyBody;

  /// My applications: signed out
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your applications'**
  String get myApplicationsSignIn;

  /// My applications: load failed
  ///
  /// In en, this message translates to:
  /// **'We could not load your applications.'**
  String get myApplicationsLoadFailed;

  /// My applications: the session has ended
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Sign in again to see your applications.'**
  String get myApplicationsSessionExpired;

  /// My applications: status submitted
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get applicationStatusSubmitted;

  /// My applications: status reviewed
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get applicationStatusReviewed;

  /// My applications: status interview
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get applicationStatusInterview;

  /// My applications: status accepted
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get applicationStatusAccepted;

  /// My applications: status rejected (web 'Not selected')
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get applicationStatusRejected;

  /// My applications: title when the vacancy is gone
  ///
  /// In en, this message translates to:
  /// **'Vacancy'**
  String get myApplicationsVacancy;

  /// My applications: web 'Applied {date}'
  ///
  /// In en, this message translates to:
  /// **'Applied {date}'**
  String myApplicationsApplied(String date);

  /// My applications: web 'Reviewer: {name}'
  ///
  /// In en, this message translates to:
  /// **'Reviewer: {name}'**
  String myApplicationsReviewer(String name);

  /// My applications: web 'View vacancy'
  ///
  /// In en, this message translates to:
  /// **'View vacancy'**
  String get myApplicationsViewVacancy;

  /// My applications: web 'Upcoming interview · {title}'
  ///
  /// In en, this message translates to:
  /// **'Upcoming interview · {title}'**
  String myApplicationsUpcomingInterview(String title);

  /// My applications: web interview time not set
  ///
  /// In en, this message translates to:
  /// **'TBD'**
  String get myApplicationsTbd;

  /// My applications: web 'Join meeting'
  ///
  /// In en, this message translates to:
  /// **'Join meeting'**
  String get myApplicationsJoinMeeting;

  /// My applications: web 'Your answers ({count})'
  ///
  /// In en, this message translates to:
  /// **'Your answers ({count})'**
  String myApplicationsYourAnswers(String count);

  /// My applications: web 'Stored until {date}'
  ///
  /// In en, this message translates to:
  /// **'Stored until {date}'**
  String myApplicationsStoredUntil(String date);

  /// Expense form
  ///
  /// In en, this message translates to:
  /// **'Cost type'**
  String get expenseCostTypeLabel;

  /// Expense form banner title when the expense types could not be read
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load expense types'**
  String get expenseTypesLoadFailedTitle;

  /// Expense form banner text: drafts still save, submit waits for the types
  ///
  /// In en, this message translates to:
  /// **'Saved types are kept. Submit once they load.'**
  String get expenseTypesLoadFailedBody;

  /// Button that reads the expense types again
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get expenseTypesRetry;

  /// Title of the expense type picker sheet
  ///
  /// In en, this message translates to:
  /// **'Expense type'**
  String get expenseTypePickerTitle;

  /// Hint in the expense type search field
  ///
  /// In en, this message translates to:
  /// **'Search or type your own'**
  String get expenseTypeSearchHint;

  /// Screen reader label of the expense type search field
  ///
  /// In en, this message translates to:
  /// **'Search expense types'**
  String get expenseTypeSearchLabel;

  /// Last row of the type picker: use the typed words as the expense type
  ///
  /// In en, this message translates to:
  /// **'Use \"{text}\"'**
  String expenseTypeUseOwn(String text);

  /// Hint under the use-what-I-typed row
  ///
  /// In en, this message translates to:
  /// **'Finance will place it under the right type.'**
  String get expenseTypeUseOwnHint;

  /// Type picker when the list is empty
  ///
  /// In en, this message translates to:
  /// **'No expense types available.'**
  String get expenseTypePickerEmpty;

  /// Receipt chip when the receipt still needs an expense type
  ///
  /// In en, this message translates to:
  /// **'Choose a type'**
  String get expenseTypeChoose;

  /// Tooltip on the receipt chip when the AI picked the type
  ///
  /// In en, this message translates to:
  /// **'Picked by AI — tap to change'**
  String get expenseTypeAiPickedTooltip;

  /// Screen reader label of the receipt type chip
  ///
  /// In en, this message translates to:
  /// **'Expense type: {type}. Tap to change.'**
  String expenseTypeSemantics(String type);

  /// Screen reader label of the receipt type chip when no type is set
  ///
  /// In en, this message translates to:
  /// **'Expense type needed. Tap to choose.'**
  String get expenseTypeSemanticsChoose;

  /// A student's own-words expense type, in quotes, on the receipt type chip
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String expenseTypeOwnTextQuoted(String text);

  /// Screen reader label of the receipt type chip when the AI picked the type
  ///
  /// In en, this message translates to:
  /// **'Expense type: {type}, picked by AI. Tap to change.'**
  String expenseTypeSemanticsAi(String type);

  /// Expense form: label of the switch shown on ordinary Oslo departments, for a submitter who is the department financial manager
  ///
  /// In en, this message translates to:
  /// **'I\'m this department\'s financial manager'**
  String get expenseFinancialManagerLabel;

  /// Expense form: hint under the financial-manager switch, saying who approves when it is on
  ///
  /// In en, this message translates to:
  /// **'Your department manager approves instead'**
  String get expenseFinancialManagerHint;

  /// Expense form: label of the switch shown on Drift Campus and Ledelsen departments, for a submitter who is the campus controller
  ///
  /// In en, this message translates to:
  /// **'I\'m the campus controller'**
  String get expenseControllerLabel;

  /// Expense form: hint under the controller switch, saying who approves when it is on
  ///
  /// In en, this message translates to:
  /// **'The campus president approves instead'**
  String get expenseControllerHint;

  /// Expense form: label of the controller switch on National's Drift BISO and Operations Unit, for a submitter who is the National controller
  ///
  /// In en, this message translates to:
  /// **'I\'m the controller'**
  String get expenseNationalControllerLabel;

  /// Expense form: hint under the National controller switch, saying the general manager approves when it is on
  ///
  /// In en, this message translates to:
  /// **'The general manager approves instead'**
  String get expenseNationalControllerHint;

  /// Notification settings: row shown while the OS has notifications off for the app
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notificationsTurnOnTitle;

  /// Notification settings: subtitle of the turn-on row
  ///
  /// In en, this message translates to:
  /// **'Notifications are off on this device'**
  String get notificationsTurnOnSubtitle;

  /// Notification settings: snackbar when a permission request leaves notifications off
  ///
  /// In en, this message translates to:
  /// **'Notifications are still off. You can turn them on in your device settings.'**
  String get notificationsStillOffMessage;

  /// Notification settings: snackbar action that opens the system settings for the app
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notificationsOpenSettingsAction;

  /// Notification settings: the general topic, which every device gets
  ///
  /// In en, this message translates to:
  /// **'Important announcements'**
  String get notificationsImportantTitle;

  /// Notification settings: subtitle of the important announcements row
  ///
  /// In en, this message translates to:
  /// **'Included whenever notifications are on'**
  String get notificationsImportantSubtitle;

  /// Notification topics prompt: important announcements are not a choice
  ///
  /// In en, this message translates to:
  /// **'You will always get important announcements from BISO.'**
  String get notificationsImportantAlwaysIncluded;

  /// Members-only event: the locked ticket button's label
  ///
  /// In en, this message translates to:
  /// **'Members only'**
  String get membersOnlyTitle;

  /// Event detail: the event does not exist
  ///
  /// In en, this message translates to:
  /// **'This event isn\'t available'**
  String get eventNotAvailable;

  /// Event detail: who organizes it
  ///
  /// In en, this message translates to:
  /// **'Organized by {name}'**
  String eventOrganizedBy(String name);

  /// Event detail: button to the ticket page
  ///
  /// In en, this message translates to:
  /// **'Get tickets'**
  String get eventGetTickets;

  /// Event detail: why the ticket button is locked for a non-member
  ///
  /// In en, this message translates to:
  /// **'This event is for BISO members. If you are a member, check your membership under Profile → Membership.'**
  String get eventTicketsMembersHint;

  /// Event price line: the member price, e.g. Members NOK 250
  ///
  /// In en, this message translates to:
  /// **'Members {price}'**
  String eventMembersPrice(String price);

  /// News list/detail title and Explore entry
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// Explore entry subtitle for News
  ///
  /// In en, this message translates to:
  /// **'Stories and updates from BISO'**
  String get newsSubtitle;

  /// Home section heading
  ///
  /// In en, this message translates to:
  /// **'Latest news'**
  String get latestNewsTitle;

  /// Button opening the article on the website
  ///
  /// In en, this message translates to:
  /// **'Read on biso.no'**
  String get readOnBisoNo;

  /// News detail: the article does not exist
  ///
  /// In en, this message translates to:
  /// **'This article isn\'t available'**
  String get newsNotAvailable;

  /// Inbox filter chip: messages sent by BISO itself
  ///
  /// In en, this message translates to:
  /// **'From BISO'**
  String get inboxFilterFromBiso;

  /// Inbox day group
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inboxDayToday;

  /// Inbox day group
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get inboxDayYesterday;

  /// Inbox day group
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get inboxDayThisWeek;

  /// Inbox day group
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get inboxDayEarlier;

  /// Inbox burst: link to every item
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String inboxSeeAll(int count);

  /// Inbox burst row subtitle
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String inboxNewCount(int count);

  /// Announcement detail: screen-reader label for a burst item the student has already opened
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get inboxItemOpened;

  /// Inbox empty state title
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get inboxEmptyTitle;

  /// Inbox empty state message
  ///
  /// In en, this message translates to:
  /// **'Updates from BISO will appear here.'**
  String get inboxEmptyMessage;

  /// Inbox link that clears every notification shown under the current filter
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get inboxClearAll;

  /// Clears one inbox notification: the swipe background, the screen reader action and the confirm button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get inboxClear;

  /// Title of the sheet that confirms Clear all
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Clear 1 notification?} other{Clear {count} notifications?}}'**
  String inboxClearConfirmTitle(int count);

  /// Explains in the Clear all sheet that clearing is permanent and synced
  ///
  /// In en, this message translates to:
  /// **'They\'re removed from your inbox on all your devices.'**
  String get inboxClearConfirmMessage;

  /// Shown when notifications could not be cleared and came back
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear. Try again.'**
  String get inboxClearFailed;

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get inboxJustNow;

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String inboxMinutesAgo(int count);

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String inboxHoursAgo(int count);

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String inboxDaysAgo(int count);

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}w ago'**
  String inboxWeeksAgo(int count);

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}mo ago'**
  String inboxMonthsAgo(int count);

  /// Relative time
  ///
  /// In en, this message translates to:
  /// **'{count}y ago'**
  String inboxYearsAgo(int count);

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get inboxCategoryUrgent;

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get inboxCategoryTrip;

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get inboxCategoryEvent;

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get inboxCategoryNews;

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get inboxCategoryJob;

  /// Screen-reader category of an inbox row
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get inboxCategoryGeneral;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get inboxFilterJobs;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get announcementTitle;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'Announcement not found'**
  String get announcementNotFoundTitle;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'It may have been removed.'**
  String get announcementNotFoundMessage;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'No content.'**
  String get announcementNoContent;

  /// Notifications screens
  ///
  /// In en, this message translates to:
  /// **'View event'**
  String get announcementViewEvent;

  /// Android notification channel name for ordinary pushes
  ///
  /// In en, this message translates to:
  /// **'BISO'**
  String get notificationChannelDefault;

  /// Android notification channel name for urgent pushes
  ///
  /// In en, this message translates to:
  /// **'Urgent from BISO'**
  String get notificationChannelUrgent;

  /// Full-screen block shown when the installed app is below BISO's minimum version
  ///
  /// In en, this message translates to:
  /// **'Time to update'**
  String get updateRequiredTitle;

  /// Full-screen block shown when the installed app is below BISO's minimum version
  ///
  /// In en, this message translates to:
  /// **'This version of the BISO app is no longer supported. Update to keep using the app.'**
  String get updateRequiredBody;

  /// Dismissible popup shown when the installed app is below BISO's recommended version
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateRecommendedTitle;

  /// Dismissible popup shown when the installed app is below BISO's recommended version
  ///
  /// In en, this message translates to:
  /// **'Update the BISO app to get the latest improvements.'**
  String get updateRecommendedBody;

  /// Opens the store to update the app, on the update block and the update popup
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateButton;

  /// Dismisses the update popup for a few days
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get updateNotNow;

  /// No description provided for @benefitsYourBenefits.
  ///
  /// In en, this message translates to:
  /// **'Your benefits'**
  String get benefitsYourBenefits;

  /// No description provided for @benefitsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get benefitsCopy;

  /// No description provided for @benefitsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get benefitsCopied;

  /// No description provided for @benefitsBecomeMember.
  ///
  /// In en, this message translates to:
  /// **'Become a member'**
  String get benefitsBecomeMember;

  /// No description provided for @benefitsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We can\'t check your membership right now. Try again in a moment.'**
  String get benefitsUnavailable;

  /// No description provided for @benefitsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This benefit is no longer available.'**
  String get benefitsNotFound;

  /// No description provided for @benefitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No benefits here yet.'**
  String get benefitsEmpty;

  /// No description provided for @benefitsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get benefitsTerms;

  /// No description provided for @benefitsLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link. Try again.'**
  String get benefitsLinkFailed;

  /// No description provided for @benefitsShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String benefitsShowMore(int count);

  /// No description provided for @benefitsShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get benefitsShowLess;

  /// No description provided for @benefitSectionMember.
  ///
  /// In en, this message translates to:
  /// **'Member benefits'**
  String get benefitSectionMember;

  /// No description provided for @benefitSectionCareer.
  ///
  /// In en, this message translates to:
  /// **'Career benefits'**
  String get benefitSectionCareer;

  /// No description provided for @benefitSectionSocial.
  ///
  /// In en, this message translates to:
  /// **'Social network'**
  String get benefitSectionSocial;

  /// No description provided for @benefitSectionSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety and support'**
  String get benefitSectionSafety;

  /// No description provided for @benefitSectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'For businesses'**
  String get benefitSectionBusiness;

  /// No description provided for @eventRsvpTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you going?'**
  String get eventRsvpTitle;

  /// No description provided for @eventRsvpGoing.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get eventRsvpGoing;

  /// No description provided for @eventRsvpMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get eventRsvpMaybe;

  /// No description provided for @eventRsvpNotGoing.
  ///
  /// In en, this message translates to:
  /// **'Not going'**
  String get eventRsvpNotGoing;

  /// No description provided for @eventRsvpGoingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} going'**
  String eventRsvpGoingCount(int count);

  /// No description provided for @eventRsvpMaybeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} maybe'**
  String eventRsvpMaybeCount(int count);

  /// No description provided for @eventRsvpSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to respond'**
  String get eventRsvpSignIn;

  /// No description provided for @eventRsvpTicketHint.
  ///
  /// In en, this message translates to:
  /// **'Saying you\'re going doesn\'t get you a ticket.'**
  String get eventRsvpTicketHint;

  /// No description provided for @eventRsvpSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your answer. Try again.'**
  String get eventRsvpSaveFailed;

  /// No description provided for @benefitsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get benefitsScreenTitle;

  /// No description provided for @benefitsCampusLine.
  ///
  /// In en, this message translates to:
  /// **'For BISO members in {campus}'**
  String benefitsCampusLine(String campus);

  /// No description provided for @benefitsAllOfBiso.
  ///
  /// In en, this message translates to:
  /// **'All of BISO'**
  String get benefitsAllOfBiso;

  /// No description provided for @benefitsTopNonMember.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{benefit is waiting for you as a BISO member in {campus}} other{benefits are waiting for you as a BISO member in {campus}}}'**
  String benefitsTopNonMember(int count, String campus);

  /// No description provided for @benefitsTopMember.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{benefit is yours in {campus}} other{benefits are yours in {campus}}}'**
  String benefitsTopMember(int count, String campus);

  /// No description provided for @benefitsTopNeutral.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{benefit for BISO members in {campus}} other{benefits for BISO members in {campus}}}'**
  String benefitsTopNeutral(int count, String campus);

  /// No description provided for @benefitsMoreLogos.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String benefitsMoreLogos(int count);

  /// No description provided for @benefitsYouAreMember.
  ///
  /// In en, this message translates to:
  /// **'You\'re a member'**
  String get benefitsYouAreMember;

  /// No description provided for @benefitsMemberValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String benefitsMemberValidUntil(String date);

  /// No description provided for @benefitsShowCardShort.
  ///
  /// In en, this message translates to:
  /// **'Show card'**
  String get benefitsShowCardShort;

  /// No description provided for @benefitsSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get benefitsSignInAction;

  /// No description provided for @benefitsFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get benefitsFeatured;

  /// No description provided for @benefitsReasonPicked.
  ///
  /// In en, this message translates to:
  /// **'Picked by BISO'**
  String get benefitsReasonPicked;

  /// No description provided for @benefitsReasonEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String benefitsReasonEnds(String date);

  /// No description provided for @benefitsReasonNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get benefitsReasonNew;

  /// No description provided for @benefitsAllDeals.
  ///
  /// In en, this message translates to:
  /// **'All deals'**
  String get benefitsAllDeals;

  /// No description provided for @benefitsCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get benefitsCategoryAll;

  /// No description provided for @benefitsCategoryFoodDrink.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get benefitsCategoryFoodDrink;

  /// No description provided for @benefitsCategoryHealthFitness.
  ///
  /// In en, this message translates to:
  /// **'Health & fitness'**
  String get benefitsCategoryHealthFitness;

  /// No description provided for @benefitsCategoryNightlife.
  ///
  /// In en, this message translates to:
  /// **'Nightlife'**
  String get benefitsCategoryNightlife;

  /// No description provided for @benefitsCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get benefitsCategoryShopping;

  /// No description provided for @benefitsCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get benefitsCategoryTravel;

  /// No description provided for @benefitsCategorySoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get benefitsCategorySoftware;

  /// No description provided for @benefitsCategoryEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get benefitsCategoryEvents;

  /// No description provided for @benefitsCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get benefitsCategoryOther;

  /// No description provided for @benefitsClaimCard.
  ///
  /// In en, this message translates to:
  /// **'Show your card'**
  String get benefitsClaimCard;

  /// No description provided for @benefitsClaimCode.
  ///
  /// In en, this message translates to:
  /// **'Discount code'**
  String get benefitsClaimCode;

  /// No description provided for @benefitsClaimLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get benefitsClaimLink;

  /// No description provided for @benefitsMembersOnlyShort.
  ///
  /// In en, this message translates to:
  /// **'Members only'**
  String get benefitsMembersOnlyShort;

  /// No description provided for @benefitsMoreThanDiscounts.
  ///
  /// In en, this message translates to:
  /// **'More than discounts'**
  String get benefitsMoreThanDiscounts;

  /// No description provided for @benefitsSectionCareer.
  ///
  /// In en, this message translates to:
  /// **'Career advantages'**
  String get benefitsSectionCareer;

  /// No description provided for @benefitsSectionSocial.
  ///
  /// In en, this message translates to:
  /// **'Social network'**
  String get benefitsSectionSocial;

  /// No description provided for @benefitsSectionSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety & support'**
  String get benefitsSectionSafety;

  /// No description provided for @benefitsStickyTitle.
  ///
  /// In en, this message translates to:
  /// **'All this comes with membership'**
  String get benefitsStickyTitle;

  /// No description provided for @benefitsCountInCampus.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} benefit in {campus}} other{{count} benefits in {campus}}}'**
  String benefitsCountInCampus(int count, String campus);

  /// No description provided for @benefitsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'BISO members only'**
  String get benefitsLockedTitle;

  /// No description provided for @benefitsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Join to use this deal.} =1{Join to use this deal and 1 other benefit in {campus}.} other{Join to use this deal and {count} other benefits in {campus}.}}'**
  String benefitsLockedBody(int count, String campus);

  /// No description provided for @benefitsLockedSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use this deal as a member.'**
  String get benefitsLockedSignedOutBody;

  /// No description provided for @benefitsUseAtTillTitle.
  ///
  /// In en, this message translates to:
  /// **'Show your membership card at the till'**
  String get benefitsUseAtTillTitle;

  /// No description provided for @benefitsUseAtTillBody.
  ///
  /// In en, this message translates to:
  /// **'Show the card before you pay to get the discount.'**
  String get benefitsUseAtTillBody;

  /// No description provided for @benefitsShowMemberCard.
  ///
  /// In en, this message translates to:
  /// **'Show membership card'**
  String get benefitsShowMemberCard;

  /// No description provided for @benefitsRevealCode.
  ///
  /// In en, this message translates to:
  /// **'Show discount code'**
  String get benefitsRevealCode;

  /// No description provided for @benefitsOpenDeal.
  ///
  /// In en, this message translates to:
  /// **'Open the deal'**
  String get benefitsOpenDeal;

  /// No description provided for @benefitsYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your discount code'**
  String get benefitsYourCode;

  /// No description provided for @benefitsCodeNote.
  ///
  /// In en, this message translates to:
  /// **'The code is for BISO members only.'**
  String get benefitsCodeNote;

  /// No description provided for @benefitsToShop.
  ///
  /// In en, this message translates to:
  /// **'Go to shop'**
  String get benefitsToShop;

  /// No description provided for @benefitsMemberHasIt.
  ///
  /// In en, this message translates to:
  /// **'You have this benefit as a member.'**
  String get benefitsMemberHasIt;

  /// No description provided for @benefitsUpcomingPanel.
  ///
  /// In en, this message translates to:
  /// **'Your membership starts {date}. You can use the deal from then.'**
  String benefitsUpcomingPanel(String date);

  /// No description provided for @benefitsDiscountForMembers.
  ///
  /// In en, this message translates to:
  /// **'member discount'**
  String get benefitsDiscountForMembers;

  /// No description provided for @benefitsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get benefitsFree;

  /// No description provided for @benefitsAboutDeal.
  ///
  /// In en, this message translates to:
  /// **'About the deal'**
  String get benefitsAboutDeal;

  /// No description provided for @benefitsValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get benefitsValid;

  /// No description provided for @benefitsUntilDate.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String benefitsUntilDate(String date);

  /// No description provided for @benefitsUntilFurther.
  ///
  /// In en, this message translates to:
  /// **'Until further notice'**
  String get benefitsUntilFurther;

  /// No description provided for @benefitsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get benefitsWebsite;

  /// No description provided for @benefitsMoreInCategory.
  ///
  /// In en, this message translates to:
  /// **'More in {category}'**
  String benefitsMoreInCategory(String category);

  /// No description provided for @benefitsMoreDeals.
  ///
  /// In en, this message translates to:
  /// **'More deals'**
  String get benefitsMoreDeals;

  /// No description provided for @benefitsForYou.
  ///
  /// In en, this message translates to:
  /// **'Benefits for you'**
  String get benefitsForYou;

  /// No description provided for @benefitsMemberBenefits.
  ///
  /// In en, this message translates to:
  /// **'Member benefits'**
  String get benefitsMemberBenefits;

  /// No description provided for @benefitsMemberBenefitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discounts and deals for members'**
  String get benefitsMemberBenefitsSubtitle;

  /// No description provided for @benefitsSeeWhatYouGet.
  ///
  /// In en, this message translates to:
  /// **'See what you get'**
  String get benefitsSeeWhatYouGet;

  /// Label of the occasion field on the expense report
  ///
  /// In en, this message translates to:
  /// **'What was the occasion, and who attended?'**
  String get expenseOccasionLabel;

  /// Shown under the occasion field when it is required and empty
  ///
  /// In en, this message translates to:
  /// **'Answer this before you submit'**
  String get expenseOccasionError;

  /// Message when submit is blocked because receipts have no expense type
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose a type for 1 receipt} other{Choose a type for {count} receipts}}'**
  String expenseTypesMissing(int count);

  /// Receipt notice: the scan says the file is not a receipt
  ///
  /// In en, this message translates to:
  /// **'Looks like an order confirmation, not a receipt'**
  String get expenseReceiptIssueNotAReceipt;

  /// Receipt notice: no items found
  ///
  /// In en, this message translates to:
  /// **'No items on the receipt'**
  String get expenseReceiptIssueNoItems;

  /// Receipt notice: the scan could not read the file well
  ///
  /// In en, this message translates to:
  /// **'Hard to read. A clearer photo helps'**
  String get expenseReceiptIssueUnreadable;

  /// Receipt notice: no seller found
  ///
  /// In en, this message translates to:
  /// **'No seller on the receipt'**
  String get expenseReceiptIssueMissingSeller;

  /// Receipt notice: no date found
  ///
  /// In en, this message translates to:
  /// **'No date on the receipt'**
  String get expenseReceiptIssueMissingDate;

  /// Receipt notice: no total found
  ///
  /// In en, this message translates to:
  /// **'No total on the receipt'**
  String get expenseReceiptIssueMissingTotal;

  /// Receipt notice for a scan issue code the app does not know
  ///
  /// In en, this message translates to:
  /// **'Something looks wrong with this receipt'**
  String get expenseReceiptIssueGeneric;

  /// Receipt notice: possible duplicate of an earlier submission
  ///
  /// In en, this message translates to:
  /// **'Looks like a receipt already submitted'**
  String get expenseReceiptDuplicate;

  /// Receipt notice: the amount read from the receipt differs from the entered amount
  ///
  /// In en, this message translates to:
  /// **'The receipt says {scanned} kr; you entered {entered} kr'**
  String expenseReceiptAmountDiffers(String scanned, String entered);

  /// Big event trip screen: title for an event without travel whose name is unknown
  ///
  /// In en, this message translates to:
  /// **'The event'**
  String get bigEventEventTitle;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your trip'**
  String get bigEventTripTitle;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Starts today} =1{1 day to go} other{{count} days to go}}'**
  String bigEventDaysToGo(int count);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {days}'**
  String bigEventDayOf(int day, int days);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Going home'**
  String get bigEventGoingHome;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Thanks for coming!'**
  String get bigEventThanks;

  /// Big event card on Home
  ///
  /// In en, this message translates to:
  /// **'Going home today'**
  String get bigEventHomeGoingHome;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'This trip is over'**
  String get bigEventOver;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'This event is over'**
  String get bigEventOverEvent;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Last updated {time}'**
  String bigEventLastUpdated(String time);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get bigEventUpdating;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your bus out'**
  String get bigEventBusOut;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your bus home'**
  String get bigEventBusHome;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Leaves {time}'**
  String bigEventDeparts(String time);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Meet at {place}'**
  String bigEventMeetingPoint(String place);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get bigEventOpenMap;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Bus contact: {name}'**
  String bigEventBusContact(String name);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Show my pass'**
  String get bigEventShowPass;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your room'**
  String get bigEventRoom;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Room {number}'**
  String bigEventRoomNumber(String number);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Room number at check-in'**
  String get bigEventRoomNumberLater;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'With {names}'**
  String bigEventRoommates(String names);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'{names} and {last}'**
  String bigEventNameList(String names, String last);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your groups'**
  String get bigEventGroups;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Buddy group'**
  String get bigEventGroupBuddy;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get bigEventGroupTeam;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get bigEventGroupOther;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get bigEventImportant;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Latest update'**
  String get bigEventLatestUpdate;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get bigEventUpdates;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'See all updates'**
  String get bigEventSeeAllUpdates;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get bigEventChecklist;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String bigEventChecklistProgress(int done, int total);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get bigEventChecklistAutomatic;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get bigEventNow;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get bigEventNext;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String bigEventUntil(String time);

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get bigEventToday;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get bigEventProgramme;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Practical info'**
  String get bigEventInfo;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get bigEventContacts;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get bigEventEmergency;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get bigEventLinks;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your trip'**
  String get bigEventSignInTitle;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Your bus, room and programme are here once you\'re signed in.'**
  String get bigEventSignInBody;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'No ticket is connected to this account'**
  String get bigEventNotOnListTitle;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'If you got an email about the event, use its link to connect your ticket. Didn\'t get it? We can send it again.'**
  String get bigEventNotOnListBody;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Connect your ticket'**
  String get bigEventConnectTicket;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Phone number copied'**
  String get bigEventCopiedPhone;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get bigEventCopiedEmail;

  /// Big event trip screen
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get bigEventCopiedLink;

  /// Big event trip pages
  ///
  /// In en, this message translates to:
  /// **'The programme is coming soon'**
  String get bigEventProgrammeEmpty;

  /// Big event trip pages
  ///
  /// In en, this message translates to:
  /// **'No updates yet'**
  String get bigEventUpdatesEmpty;

  /// Big event trip pages
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get bigEventInfoNotFound;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Bus check-in'**
  String get busCheckinTitle;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Scan member passes at the bus door'**
  String get busCheckinSubtitle;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Choose an event'**
  String get busCheckinChooseEvent;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bus} other{{count} buses}}'**
  String busCheckinBusCount(int count);

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get busCheckinLeg;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get busCheckinLegOut;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get busCheckinLegHome;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Choose a bus'**
  String get busCheckinChooseBus;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Out: {time}'**
  String busCheckinDepartsOut(String time);

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Home: {time}'**
  String busCheckinDepartsHome(String time);

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to bus check-in'**
  String get busCheckinNoAccess;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Sign in to check people in'**
  String get busCheckinSignedOut;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Check-in isn\'t ready'**
  String get busCheckinNotReady;

  /// Bus check-in
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check your access'**
  String get busCheckinCheckFailed;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get busCheckinList;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'Change bus'**
  String get busCheckinChangeBus;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'{onBoard} of {total} on board'**
  String busCheckinOnBoard(int onBoard, int total);

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'{name} · {bus} ✓'**
  String busCheckinOk(String name, String bus);

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'{name} is already on board'**
  String busCheckinAlready(String name);

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'Wrong bus. {name} should be on {bus}'**
  String busCheckinWrongBus(String name, String bus);

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'{name} has no seat on a bus'**
  String busCheckinNoBus(String name);

  /// Bus check-in scanner: no participant row carries the pass holder's account, as with a ticket never connected (R8)
  ///
  /// In en, this message translates to:
  /// **'No ticket connected to this account. Find them in the list and check them in by hand.'**
  String get busCheckinNotOnList;

  /// Bus check-in scanner: action on the not-on-the-list answer that opens the bus list
  ///
  /// In en, this message translates to:
  /// **'Open list'**
  String get busCheckinOpenList;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'Invalid member pass'**
  String get busCheckinInvalidPass;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'Member pass expired, ask them to open it again'**
  String get busCheckinExpiredPass;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'No connection, try again'**
  String get busCheckinNoConnection;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'A bit too fast, wait a moment'**
  String get busCheckinRateLimited;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check, try again'**
  String get busCheckinScanFailed;

  /// Bus check-in scanner
  ///
  /// In en, this message translates to:
  /// **'You no longer have access'**
  String get busCheckinAccessLost;

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Missing ({count})'**
  String busCheckinMissing(int count);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'On board ({count})'**
  String busCheckinOnBoardSection(int count);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get busCheckinCheckIn;

  /// Bus check-in list: screen reader label for a person's Check in button
  ///
  /// In en, this message translates to:
  /// **'Check in {name}'**
  String busCheckinCheckInPerson(String name);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get busCheckinUndo;

  /// Bus check-in list: screen reader label for a person's Undo button
  ///
  /// In en, this message translates to:
  /// **'Undo the check-in for {name}'**
  String busCheckinUndoPerson(String name);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String busCheckinCall(String name);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Rode out'**
  String get busCheckinRodeOut;

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Scanned {time}'**
  String busCheckinScannedAt(String time);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Checked in by hand {time}'**
  String busCheckinManualAt(String time);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check in {name}. Try again.'**
  String busCheckinTickFailed(String name);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo the check-in for {name}'**
  String busCheckinUndoFailed(String name);

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get busCheckinShow;

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get busCheckinHide;

  /// Bus check-in list
  ///
  /// In en, this message translates to:
  /// **'No one is on this bus\'s list'**
  String get busCheckinListEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'no'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'no':
      return AppLocalizationsNo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
