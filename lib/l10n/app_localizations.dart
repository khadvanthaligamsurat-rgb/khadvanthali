import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';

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
    Locale('gu'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Khadvanthali Family'**
  String get appTitle;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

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

  /// No description provided for @saveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save Details'**
  String get saveDetails;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @familyHead.
  ///
  /// In en, this message translates to:
  /// **'Family Head'**
  String get familyHead;

  /// No description provided for @familyHeadDesc.
  ///
  /// In en, this message translates to:
  /// **'You have administrative rights for your family.'**
  String get familyHeadDesc;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @manageFamily.
  ///
  /// In en, this message translates to:
  /// **'Manage Family'**
  String get manageFamily;

  /// No description provided for @manageFamilyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, or view family members'**
  String get manageFamilyDesc;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutApp;

  /// No description provided for @aboutAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Developer credits and details'**
  String get aboutAppDesc;

  /// No description provided for @downloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download App'**
  String get downloadApp;

  /// No description provided for @downloadAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Get the latest Android APK'**
  String get downloadAppDesc;

  /// No description provided for @safetyAndSos.
  ///
  /// In en, this message translates to:
  /// **'Safety & SOS'**
  String get safetyAndSos;

  /// No description provided for @safetyAndSosDesc.
  ///
  /// In en, this message translates to:
  /// **'Gam Guardian system and emergency help'**
  String get safetyAndSosDesc;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageDesc.
  ///
  /// In en, this message translates to:
  /// **'Change app language'**
  String get languageDesc;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications'**
  String get noNewNotifications;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @communityNetwork.
  ///
  /// In en, this message translates to:
  /// **'Community Network'**
  String get communityNetwork;

  /// No description provided for @communityNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect with family members, join groups, and share updates across the GAM community.'**
  String get communityNetworkDesc;

  /// No description provided for @academicRankings.
  ///
  /// In en, this message translates to:
  /// **'Academic Rankings'**
  String get academicRankings;

  /// No description provided for @academicRankingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Celebrate achievements and track academic excellence within your community.'**
  String get academicRankingsDesc;

  /// No description provided for @communityPosts.
  ///
  /// In en, this message translates to:
  /// **'Community Posts'**
  String get communityPosts;

  /// No description provided for @communityPostsDesc.
  ///
  /// In en, this message translates to:
  /// **'Post and discover announcements, services, and opportunities from members.'**
  String get communityPostsDesc;

  /// No description provided for @aboutTheCommunity.
  ///
  /// In en, this message translates to:
  /// **'About the Community'**
  String get aboutTheCommunity;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @heroSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Connect, Celebrate & Grow'**
  String get heroSubtitle1;

  /// No description provided for @heroSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Aangan — the digital courtyard of the GAM Community.'**
  String get heroSubtitle2;

  /// No description provided for @celebrations.
  ///
  /// In en, this message translates to:
  /// **'Celebrations'**
  String get celebrations;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @gamGuardian.
  ///
  /// In en, this message translates to:
  /// **'Gam Guardian'**
  String get gamGuardian;

  /// No description provided for @sosActive.
  ///
  /// In en, this message translates to:
  /// **'SOS ACTIVE'**
  String get sosActive;

  /// No description provided for @sosActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Help is being notified. Stay calm.'**
  String get sosActiveDesc;

  /// No description provided for @emergencyAssistance.
  ///
  /// In en, this message translates to:
  /// **'Emergency Assistance'**
  String get emergencyAssistance;

  /// No description provided for @emergencyAssistanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Slide below if you are in immediate danger.'**
  String get emergencyAssistanceDesc;

  /// No description provided for @sosSent.
  ///
  /// In en, this message translates to:
  /// **'SOS SENT'**
  String get sosSent;

  /// No description provided for @slideTotriggerSos.
  ///
  /// In en, this message translates to:
  /// **'Slide to trigger SOS'**
  String get slideTotriggerSos;

  /// No description provided for @otherAssistance.
  ///
  /// In en, this message translates to:
  /// **'Other Assistance'**
  String get otherAssistance;

  /// No description provided for @localAmbassadors.
  ///
  /// In en, this message translates to:
  /// **'Local Ambassadors'**
  String get localAmbassadors;

  /// No description provided for @localAmbassadorsDesc.
  ///
  /// In en, this message translates to:
  /// **'Find community members in your current city'**
  String get localAmbassadorsDesc;

  /// No description provided for @requestHelp.
  ///
  /// In en, this message translates to:
  /// **'Request Help'**
  String get requestHelp;

  /// No description provided for @requestHelpDesc.
  ///
  /// In en, this message translates to:
  /// **'Non-emergency requests (e.g. advice)'**
  String get requestHelpDesc;

  /// No description provided for @requestAssistance.
  ///
  /// In en, this message translates to:
  /// **'Request Assistance'**
  String get requestAssistance;

  /// No description provided for @whatKindHelp.
  ///
  /// In en, this message translates to:
  /// **'What kind of help do you need?'**
  String get whatKindHelp;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @provideDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Provide details about your situation...'**
  String get provideDetailsHint;

  /// No description provided for @enterDescriptionError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description'**
  String get enterDescriptionError;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @requestHelpNote.
  ///
  /// In en, this message translates to:
  /// **'Note: This is for non-emergencies. For immediate life-threatening situations, use the main SOS button or call local authorities.'**
  String get requestHelpNote;

  /// No description provided for @helpSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Help request submitted! Local members will see it shortly.'**
  String get helpSubmitted;

  /// No description provided for @failedSubmit.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit: '**
  String get failedSubmit;

  /// No description provided for @youAreIn.
  ///
  /// In en, this message translates to:
  /// **'You are in '**
  String get youAreIn;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searching;

  /// No description provided for @membersNearby.
  ///
  /// In en, this message translates to:
  /// **' Gam members nearby'**
  String get membersNearby;

  /// No description provided for @noAmbassadorsFound.
  ///
  /// In en, this message translates to:
  /// **'No local ambassadors found in '**
  String get noAmbassadorsFound;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location disabled'**
  String get locationDisabled;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get unknownLocation;

  /// No description provided for @unknownCity.
  ///
  /// In en, this message translates to:
  /// **'Unknown City'**
  String get unknownCity;

  /// No description provided for @unknownMember.
  ///
  /// In en, this message translates to:
  /// **'Unknown Member'**
  String get unknownMember;

  /// No description provided for @errorFetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Error fetching location data'**
  String get errorFetchingLocation;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed: '**
  String get registrationFailed;

  /// No description provided for @sosRegistration.
  ///
  /// In en, this message translates to:
  /// **'SOS Registration'**
  String get sosRegistration;

  /// No description provided for @sosRegistrationDesc.
  ///
  /// In en, this message translates to:
  /// **'To use the Gam Guardian SOS features, please provide an emergency contact. This person may be notified if you trigger an SOS.'**
  String get sosRegistrationDesc;

  /// No description provided for @emergencyContactName.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Name'**
  String get emergencyContactName;

  /// No description provided for @emergencyContactNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., John Doe'**
  String get emergencyContactNameHint;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @emergencyContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Phone'**
  String get emergencyContactPhone;

  /// No description provided for @emergencyContactPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., +91 9876543210'**
  String get emergencyContactPhoneHint;

  /// No description provided for @completeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// No description provided for @khadvanthaliFamilyEn.
  ///
  /// In en, this message translates to:
  /// **'Khadvanthali\nFamily'**
  String get khadvanthaliFamilyEn;

  /// No description provided for @khadvanthaliFamilyGu.
  ///
  /// In en, this message translates to:
  /// **'ખડવંથલી પરિવાર'**
  String get khadvanthaliFamilyGu;

  /// No description provided for @loginDesc.
  ///
  /// In en, this message translates to:
  /// **'A unified platform to connect families,\nmanage communities, and stay in touch\nwith your roots.'**
  String get loginDesc;

  /// No description provided for @feature1.
  ///
  /// In en, this message translates to:
  /// **'Family tree & member management'**
  String get feature1;

  /// No description provided for @feature2.
  ///
  /// In en, this message translates to:
  /// **'Community groups & chat'**
  String get feature2;

  /// No description provided for @feature3.
  ///
  /// In en, this message translates to:
  /// **'Announcements & updates'**
  String get feature3;

  /// No description provided for @feature4.
  ///
  /// In en, this message translates to:
  /// **'Secure admin approval system'**
  String get feature4;

  /// No description provided for @signInTitleDesktop.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get signInTitleDesktop;

  /// No description provided for @signInTitleMobile.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get signInTitleMobile;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Khadvanthali Family\nand stay connected with your family.'**
  String get signInSubtitle;

  /// No description provided for @communityLogin.
  ///
  /// In en, this message translates to:
  /// **'Community Login'**
  String get communityLogin;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @loginWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Login with Google'**
  String get loginWithGoogle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signedInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully signed in!'**
  String get signedInSuccess;

  /// No description provided for @tosAgreement.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of Service and Privacy Policy.'**
  String get tosAgreement;

  /// No description provided for @accountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account Status'**
  String get accountStatus;

  /// No description provided for @awaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Review'**
  String get awaitingReview;

  /// No description provided for @approvalPending.
  ///
  /// In en, this message translates to:
  /// **'Approval Pending'**
  String get approvalPending;

  /// No description provided for @approvalPendingGu.
  ///
  /// In en, this message translates to:
  /// **'મંજૂરી બાકી'**
  String get approvalPendingGu;

  /// No description provided for @approvalPendingDesc.
  ///
  /// In en, this message translates to:
  /// **'Your account is currently being reviewed by our administrators. You will be able to access the community once your request is approved.'**
  String get approvalPendingDesc;

  /// No description provided for @wantToCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Want to check again?'**
  String get wantToCheckAgain;

  /// No description provided for @refreshStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap below to refresh your approval status.'**
  String get refreshStatusDesc;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing…'**
  String get refreshing;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @contactSupportText.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact support@khadvanthali.com'**
  String get contactSupportText;

  /// No description provided for @accessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Access Restricted'**
  String get accessRestricted;

  /// No description provided for @requestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request Declined'**
  String get requestDeclined;

  /// No description provided for @accountRejected.
  ///
  /// In en, this message translates to:
  /// **'Account Rejected'**
  String get accountRejected;

  /// No description provided for @accountRejectedGu.
  ///
  /// In en, this message translates to:
  /// **'ખાતું નકારવામાં આવ્યું'**
  String get accountRejectedGu;

  /// No description provided for @accountRejectedDesc.
  ///
  /// In en, this message translates to:
  /// **'Unfortunately, your application for joining the community has been rejected at this time. If you believe this is a mistake, please reach out to our support team for assistance.'**
  String get accountRejectedDesc;

  /// No description provided for @needClarification.
  ///
  /// In en, this message translates to:
  /// **'Need Clarification?'**
  String get needClarification;

  /// No description provided for @contactSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'If you believe this is a mistake, please reach out to our support team and we will review your case.'**
  String get contactSupportDesc;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;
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
      <String>['en', 'gu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
