import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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
    Locale('en'),
    Locale('id')
  ];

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

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get checkConnection;

  /// No description provided for @pullToRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection, then pull down to try again.'**
  String get pullToRetry;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your internet connection.'**
  String get genericError;

  /// No description provided for @genericErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get genericErrorRetry;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your internet connection.'**
  String get saveFailed;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @noTime.
  ///
  /// In en, this message translates to:
  /// **'No time set'**
  String get noTime;

  /// No description provided for @nDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String nDays(int count);

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon ({phase}).'**
  String comingSoon(Object phase);

  /// No description provided for @aiLanguageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get aiLanguageName;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{label} is required'**
  String fieldRequired(Object label);

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get invalidEmail;

  /// No description provided for @min6Chars.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get min6Chars;

  /// No description provided for @bioUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t support biometrics or a screen lock.'**
  String get bioUnsupported;

  /// No description provided for @bioCancelled.
  ///
  /// In en, this message translates to:
  /// **'Authentication cancelled.'**
  String get bioCancelled;

  /// No description provided for @bioNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or face is enrolled on this device.'**
  String get bioNotEnrolled;

  /// No description provided for @bioPasscodeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock (PIN/pattern) on this device first.'**
  String get bioPasscodeNotSet;

  /// No description provided for @bioLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get bioLockedOut;

  /// No description provided for @bioFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Try again.'**
  String get bioFailed;

  /// No description provided for @bioEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Enable biometric lock'**
  String get bioEnableReason;

  /// No description provided for @unlockPlanlyReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Planly'**
  String get unlockPlanlyReason;

  /// No description provided for @planlyLocked.
  ///
  /// In en, this message translates to:
  /// **'Planly is locked'**
  String get planlyLocked;

  /// No description provided for @useBiometricToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to unlock.'**
  String get useBiometricToUnlock;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @signOutAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutAccount;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your campaigns.'**
  String get loginSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get noAccountRegister;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. Check your email to verify, then sign in.'**
  String get accountCreated;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start planning your first campaign.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @passwordMinHint.
  ///
  /// In en, this message translates to:
  /// **'Password (min. 6 characters)'**
  String get passwordMinHint;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordMismatch;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountSignIn;

  /// No description provided for @homeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load content. Check your internet connection, then pull down to try again.'**
  String get homeLoadError;

  /// No description provided for @noContentToday.
  ///
  /// In en, this message translates to:
  /// **'No content scheduled for today.'**
  String get noContentToday;

  /// No description provided for @remTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {title}'**
  String remTomorrowTitle(Object title);

  /// No description provided for @remTomorrowBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure the content is ready. Current status: {status}.'**
  String remTomorrowBody(Object status);

  /// No description provided for @remReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review deadline in 2 days'**
  String get remReviewTitle;

  /// No description provided for @remReviewBody.
  ///
  /// In en, this message translates to:
  /// **'{title} is still {status}.'**
  String remReviewBody(Object title, Object status);

  /// No description provided for @remOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Content overdue'**
  String get remOverdueTitle;

  /// No description provided for @remOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'{title} hasn\'t been published. Publish or reschedule it.'**
  String remOverdueBody(Object title);

  /// No description provided for @remPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to publish'**
  String get remPublishTitle;

  /// No description provided for @remCampaignEndsTitle.
  ///
  /// In en, this message translates to:
  /// **'Campaign ends tomorrow'**
  String get remCampaignEndsTitle;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for content production and publish schedules'**
  String get notifChannelDescription;

  /// No description provided for @notifTestBody.
  ///
  /// In en, this message translates to:
  /// **'Reminder notifications are working 🎉'**
  String get notifTestBody;

  /// No description provided for @locServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Turn on GPS in settings.'**
  String get locServiceOff;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locDenied;

  /// No description provided for @locDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied. Enable it in the app settings.'**
  String get locDeniedForever;

  /// No description provided for @locTimeout.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again in an open area.'**
  String get locTimeout;

  /// No description provided for @campaignName.
  ///
  /// In en, this message translates to:
  /// **'Campaign name'**
  String get campaignName;

  /// No description provided for @objectiveHint.
  ///
  /// In en, this message translates to:
  /// **'Objective (e.g. Recruitment, Awareness)'**
  String get objectiveHint;

  /// No description provided for @audienceHint.
  ///
  /// In en, this message translates to:
  /// **'Target audience (e.g. Students aged 18–24)'**
  String get audienceHint;

  /// No description provided for @pickCampaignPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select campaign period'**
  String get pickCampaignPeriod;

  /// No description provided for @periodRequired.
  ///
  /// In en, this message translates to:
  /// **'Period is required'**
  String get periodRequired;

  /// No description provided for @budgetOptional.
  ///
  /// In en, this message translates to:
  /// **'Budget (optional)'**
  String get budgetOptional;

  /// No description provided for @locationOptional.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get locationOptional;

  /// No description provided for @locationNameHint.
  ///
  /// In en, this message translates to:
  /// **'Location name (e.g. UPN Veteran Yogyakarta)'**
  String get locationNameHint;

  /// No description provided for @createCampaign.
  ///
  /// In en, this message translates to:
  /// **'Create campaign'**
  String get createCampaign;

  /// No description provided for @archiveCampaignQ.
  ///
  /// In en, this message translates to:
  /// **'Archive campaign?'**
  String get archiveCampaignQ;

  /// No description provided for @archiveCampaignBody.
  ///
  /// In en, this message translates to:
  /// **'The campaign will be hidden from the list.'**
  String get archiveCampaignBody;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archiveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t archive. Check your internet connection.'**
  String get archiveFailed;

  /// No description provided for @campaignNotFound.
  ///
  /// In en, this message translates to:
  /// **'Campaign not found'**
  String get campaignNotFound;

  /// No description provided for @spentActual.
  ///
  /// In en, this message translates to:
  /// **'Spent (actual)'**
  String get spentActual;

  /// No description provided for @mapPinHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin, or use your location.'**
  String get mapPinHint;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @metersFromYou.
  ///
  /// In en, this message translates to:
  /// **'{m} m from your location'**
  String metersFromYou(Object m);

  /// No description provided for @kmFromYou.
  ///
  /// In en, this message translates to:
  /// **'{km} km from your location'**
  String kmFromYou(Object km);

  /// No description provided for @campaignLocation.
  ///
  /// In en, this message translates to:
  /// **'Campaign location'**
  String get campaignLocation;

  /// No description provided for @calcDistance.
  ///
  /// In en, this message translates to:
  /// **'Calculate distance from my location'**
  String get calcDistance;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search campaigns or content'**
  String get searchHint;

  /// No description provided for @campaignsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load campaigns'**
  String get campaignsLoadFailed;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get notFound;

  /// No description provided for @tryOtherKeyword.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword.'**
  String get tryOtherKeyword;

  /// No description provided for @noCampaignsYet.
  ///
  /// In en, this message translates to:
  /// **'No campaigns yet'**
  String get noCampaignsYet;

  /// No description provided for @noCampaignsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New campaign\" to start planning your first campaign.'**
  String get noCampaignsBody;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @moveToDate.
  ///
  /// In en, this message translates to:
  /// **'Move to date'**
  String get moveToDate;

  /// No description provided for @moveContentQ.
  ///
  /// In en, this message translates to:
  /// **'Move content?'**
  String get moveContentQ;

  /// No description provided for @moveConflictBody.
  ///
  /// In en, this message translates to:
  /// **'Moving this content skips past {count, plural, =1{1 other content item} other{{count} other content items}} in the same campaign and may change the campaign timeline.'**
  String moveConflictBody(int count);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {date}'**
  String movedTo(Object date);

  /// No description provided for @moveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t move. Check your internet connection.'**
  String get moveFailed;

  /// No description provided for @noContent.
  ///
  /// In en, this message translates to:
  /// **'No content'**
  String get noContent;

  /// No description provided for @nContents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 content item} other{{count} content items}}'**
  String nContents(int count);

  /// No description provided for @contentLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load content'**
  String get contentLoadFailed;

  /// No description provided for @noContentYet.
  ///
  /// In en, this message translates to:
  /// **'No content yet'**
  String get noContentYet;

  /// No description provided for @addContentFromCampaign.
  ///
  /// In en, this message translates to:
  /// **'Add content from the campaign detail page.'**
  String get addContentFromCampaign;

  /// No description provided for @deleteContentQ.
  ///
  /// In en, this message translates to:
  /// **'Delete content?'**
  String get deleteContentQ;

  /// No description provided for @deleteContentBody.
  ///
  /// In en, this message translates to:
  /// **'The content and its brief will be permanently deleted.'**
  String get deleteContentBody;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Check your internet connection.'**
  String get deleteFailed;

  /// No description provided for @contentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Content not found'**
  String get contentNotFound;

  /// No description provided for @briefEmpty.
  ///
  /// In en, this message translates to:
  /// **'The brief is empty. Tap the edit icon to fill in the hook, copy, and CTA.'**
  String get briefEmpty;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo. Check your internet connection.'**
  String get photoUploadFailed;

  /// No description provided for @contentTitle.
  ///
  /// In en, this message translates to:
  /// **'Content title'**
  String get contentTitle;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @setTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'Set time (optional)'**
  String get setTimeOptional;

  /// No description provided for @savedAsWib.
  ///
  /// In en, this message translates to:
  /// **'Saved as {time} WIB'**
  String savedAsWib(Object time);

  /// No description provided for @pillarHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a suggestion below or type your own'**
  String get pillarHint;

  /// No description provided for @ctaHint.
  ///
  /// In en, this message translates to:
  /// **'CTA (e.g. Learn More, Sign up now)'**
  String get ctaHint;

  /// No description provided for @hashtagHint.
  ///
  /// In en, this message translates to:
  /// **'#hashtag #more'**
  String get hashtagHint;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotes;

  /// No description provided for @visualAsset.
  ///
  /// In en, this message translates to:
  /// **'Visual asset'**
  String get visualAsset;

  /// No description provided for @saveContent.
  ///
  /// In en, this message translates to:
  /// **'Save content'**
  String get saveContent;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'The timeline is empty'**
  String get timelineEmpty;

  /// No description provided for @timelineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add content\" to schedule your first content.'**
  String get timelineEmptyBody;

  /// No description provided for @noScheduledContent.
  ///
  /// In en, this message translates to:
  /// **'No content scheduled yet'**
  String get noScheduledContent;

  /// No description provided for @publishedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{published} of {total} content items published'**
  String publishedOfTotal(Object published, Object total);

  /// No description provided for @timezones.
  ///
  /// In en, this message translates to:
  /// **'Time zones'**
  String get timezones;

  /// No description provided for @scheduleReadAsWib.
  ///
  /// In en, this message translates to:
  /// **'Schedule is read as WIB'**
  String get scheduleReadAsWib;

  /// No description provided for @statusChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the status. Check your internet connection.'**
  String get statusChangeFailed;

  /// No description provided for @contentProgress.
  ///
  /// In en, this message translates to:
  /// **'Content progress'**
  String get contentProgress;

  /// No description provided for @contentPublished.
  ///
  /// In en, this message translates to:
  /// **'Content has been published 🎉'**
  String get contentPublished;

  /// No description provided for @nextStatus.
  ///
  /// In en, this message translates to:
  /// **'Next: {status}'**
  String nextStatus(Object status);

  /// No description provided for @backToStatus.
  ///
  /// In en, this message translates to:
  /// **'Back to {status}'**
  String backToStatus(Object status);

  /// No description provided for @advanceToStatus.
  ///
  /// In en, this message translates to:
  /// **'Move to {status}'**
  String advanceToStatus(Object status);

  /// No description provided for @followersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String followersCount(Object count);

  /// No description provided for @reachTotalPeak.
  ///
  /// In en, this message translates to:
  /// **'Total {total} · Peak {peak} on {date}'**
  String reachTotalPeak(Object total, Object peak, Object date);

  /// No description provided for @accountOverview.
  ///
  /// In en, this message translates to:
  /// **'Account overview'**
  String get accountOverview;

  /// No description provided for @accountOverviewNote.
  ///
  /// In en, this message translates to:
  /// **'All account activity in the last {count} days, including from older posts.'**
  String accountOverviewNote(Object count);

  /// No description provided for @postPerformance.
  ///
  /// In en, this message translates to:
  /// **'Post performance'**
  String get postPerformance;

  /// No description provided for @accountsEngaged.
  ///
  /// In en, this message translates to:
  /// **'Accounts engaged'**
  String get accountsEngaged;

  /// No description provided for @interactions.
  ///
  /// In en, this message translates to:
  /// **'Interactions'**
  String get interactions;

  /// No description provided for @topPost.
  ///
  /// In en, this message translates to:
  /// **'Top post'**
  String get topPost;

  /// No description provided for @tapStageToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap a stage to change the status.'**
  String get tapStageToChange;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @photoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo couldn\'t be loaded'**
  String get photoLoadFailed;

  /// No description provided for @noPhotoYet.
  ///
  /// In en, this message translates to:
  /// **'No photo yet'**
  String get noPhotoYet;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get retakePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @cameraOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera. Check the camera permission in device settings.'**
  String get cameraOpenFailed;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get chooseAnother;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get usePhoto;

  /// No description provided for @messageSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Message couldn\'t be sent. Check your internet connection.'**
  String get messageSendFailed;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @planlyAccountEmail.
  ///
  /// In en, this message translates to:
  /// **'Planly account email'**
  String get planlyAccountEmail;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @memberAdded.
  ///
  /// In en, this message translates to:
  /// **'Member added.'**
  String get memberAdded;

  /// No description provided for @addMemberFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the member. Check your internet connection.'**
  String get addMemberFailed;

  /// No description provided for @chatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the chat. Check your internet connection.'**
  String get chatLoadFailed;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.\nStart the discussion for this campaign.'**
  String get noMessagesYet;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// No description provided for @feedbackEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please write your impressions or suggestions first.'**
  String get feedbackEmpty;

  /// No description provided for @sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Check your internet connection.'**
  String get sendFailed;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback!'**
  String get feedbackThanks;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your experience with the course and this app.'**
  String get feedbackSubtitle;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @nStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String nStars(int count);

  /// No description provided for @pickRatingFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a rating first'**
  String get pickRatingFirst;

  /// No description provided for @impressions.
  ///
  /// In en, this message translates to:
  /// **'Impressions'**
  String get impressions;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @signOutQ.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQ;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to open your campaigns.'**
  String get signOutBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @testNotifScheduled.
  ///
  /// In en, this message translates to:
  /// **'Test notification scheduled; it will appear in about 10 seconds.'**
  String get testNotifScheduled;

  /// No description provided for @testNotifFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t schedule the test notification.'**
  String get testNotifFailed;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @changeName.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get changeName;

  /// No description provided for @brickBreakerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Break all the bricks and chase your best score'**
  String get brickBreakerSubtitle;

  /// No description provided for @feedbackTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback for the course and the app'**
  String get feedbackTileSubtitle;

  /// No description provided for @testNotif.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get testNotif;

  /// No description provided for @testNotifSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send a sample reminder in 10 seconds'**
  String get testNotifSubtitle;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @darkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easier on the eyes in low light'**
  String get darkModeSubtitle;

  /// No description provided for @biometricLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric lock'**
  String get biometricLock;

  /// No description provided for @biometricLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app with your fingerprint or face'**
  String get biometricLockSubtitle;

  /// No description provided for @connectInstagram.
  ///
  /// In en, this message translates to:
  /// **'Connect Instagram'**
  String get connectInstagram;

  /// No description provided for @igConnectIntro.
  ///
  /// In en, this message translates to:
  /// **'Insight data is fetched directly from your Instagram Business / Creator account through the Instagram API.'**
  String get igConnectIntro;

  /// No description provided for @igConnectSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open developers.facebook.com → My Apps → create an app (Business type).\n2. Add the \"Instagram\" product → API setup with Instagram login.\n3. Add your Instagram account (must be Professional) and grant instagram_business_basic + instagram_business_manage_insights.\n4. Click \"Generate token\" for your account, copy it, then paste it below.'**
  String get igConnectSteps;

  /// No description provided for @tokenStoredNote.
  ///
  /// In en, this message translates to:
  /// **'The token is stored encrypted on this device and never goes into the app code.'**
  String get tokenStoredNote;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @igNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Instagram isn\'t connected yet.'**
  String get igNotConnected;

  /// No description provided for @igConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to Instagram. Check your internet connection.'**
  String get igConnectFailed;

  /// No description provided for @connStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the connection status'**
  String get connStatusFailed;

  /// No description provided for @igConnectPitch.
  ///
  /// In en, this message translates to:
  /// **'See your campaign posts\' reach and engagement straight from Instagram.'**
  String get igConnectPitch;

  /// No description provided for @adsRecSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion suggestions based on performance'**
  String get adsRecSubtitle;

  /// No description provided for @noPostsInRange.
  ///
  /// In en, this message translates to:
  /// **'No posts in the last {range} days.'**
  String noPostsInRange(Object range);

  /// No description provided for @posts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get posts;

  /// No description provided for @disconnectInstagram.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Instagram'**
  String get disconnectInstagram;

  /// No description provided for @noReachData.
  ///
  /// In en, this message translates to:
  /// **'No reach data yet.'**
  String get noReachData;

  /// No description provided for @dailyReach.
  ///
  /// In en, this message translates to:
  /// **'Daily reach'**
  String get dailyReach;

  /// No description provided for @avgPerDay.
  ///
  /// In en, this message translates to:
  /// **'{value} average / day'**
  String avgPerDay(Object value);

  /// No description provided for @noCaption.
  ///
  /// In en, this message translates to:
  /// **'(no caption)'**
  String get noCaption;

  /// No description provided for @adsNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No Instagram posts within this campaign period (last 30 days).'**
  String get adsNoPosts;

  /// No description provided for @aiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI API key (Gemini)'**
  String get aiKeyTitle;

  /// No description provided for @aiKeyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a free key at aistudio.google.com/apikey, then paste it here. It is stored encrypted on this device, not in the app code.'**
  String get aiKeyBody;

  /// No description provided for @changeAiKey.
  ///
  /// In en, this message translates to:
  /// **'Change AI API key'**
  String get changeAiKey;

  /// No description provided for @adsRecIntro.
  ///
  /// In en, this message translates to:
  /// **'AI-generated paid promotion suggestions, based on Instagram performance and remaining budget.'**
  String get adsRecIntro;

  /// No description provided for @createCampaignFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a campaign first to use this feature.'**
  String get createCampaignFirst;

  /// No description provided for @connectIgFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect Instagram first so the AI has performance data.'**
  String get connectIgFirst;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzing;

  /// No description provided for @analyzeWithAi.
  ///
  /// In en, this message translates to:
  /// **'Analyze with AI'**
  String get analyzeWithAi;

  /// No description provided for @adsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This recommendation is AI-generated from the available data and is only a planning suggestion. It is not actual spend, and no ads are run automatically.'**
  String get adsDisclaimer;

  /// No description provided for @usedActual.
  ///
  /// In en, this message translates to:
  /// **'Spent (actual)'**
  String get usedActual;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @loadingRates.
  ///
  /// In en, this message translates to:
  /// **'Loading exchange rates...'**
  String get loadingRates;

  /// No description provided for @shownInIdr.
  ///
  /// In en, this message translates to:
  /// **'{error} (shown in IDR)'**
  String shownInIdr(Object error);

  /// No description provided for @ratesAsOf.
  ///
  /// In en, this message translates to:
  /// **'Rates as of {date}'**
  String ratesAsOf(Object date);

  /// No description provided for @promoteThis.
  ///
  /// In en, this message translates to:
  /// **'🔥 Promote this content'**
  String get promoteThis;

  /// No description provided for @noAdsNeeded.
  ///
  /// In en, this message translates to:
  /// **'⏸ No ads needed yet'**
  String get noAdsNeeded;

  /// No description provided for @why.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get why;

  /// No description provided for @suggestedBudget.
  ///
  /// In en, this message translates to:
  /// **'Suggested budget'**
  String get suggestedBudget;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @ratesFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t fetch exchange rates. Check your internet connection.'**
  String get ratesFetchFailed;

  /// No description provided for @aiKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The AI API key is not set in .env (LLM_API_KEY).'**
  String get aiKeyMissing;

  /// No description provided for @aiNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t return an answer. Try again.'**
  String get aiNoAnswer;

  /// No description provided for @aiUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The AI\'s answer couldn\'t be read. Try again.'**
  String get aiUnreadable;

  /// No description provided for @aiQuota.
  ///
  /// In en, this message translates to:
  /// **'AI quota exceeded. Try again in a moment.'**
  String get aiQuota;

  /// No description provided for @aiRejected.
  ///
  /// In en, this message translates to:
  /// **'Google rejected the request. Check the API key and model access.'**
  String get aiRejected;

  /// No description provided for @aiModelNotFound.
  ///
  /// In en, this message translates to:
  /// **'AI model not found.'**
  String get aiModelNotFound;

  /// No description provided for @aiServerError.
  ///
  /// In en, this message translates to:
  /// **'The AI server is having problems. Try again later.'**
  String get aiServerError;

  /// No description provided for @aiTimeout.
  ///
  /// In en, this message translates to:
  /// **'The AI took too long to respond. Try again.'**
  String get aiTimeout;

  /// No description provided for @aiUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the AI. Check your internet connection.'**
  String get aiUnreachable;

  /// No description provided for @aiCallFailed.
  ///
  /// In en, this message translates to:
  /// **'AI call failed ({type}).'**
  String aiCallFailed(Object type);

  /// No description provided for @aiNoIdeas.
  ///
  /// In en, this message translates to:
  /// **'The AI hasn\'t found any ideas. Try shaking again.'**
  String get aiNoIdeas;

  /// No description provided for @yourCampaign.
  ///
  /// In en, this message translates to:
  /// **'your campaign'**
  String get yourCampaign;

  /// No description provided for @ideaWhy.
  ///
  /// In en, this message translates to:
  /// **'The {angle} angle fits the {stage} stage.'**
  String ideaWhy(Object angle, Object stage);

  /// No description provided for @ideaStepContext.
  ///
  /// In en, this message translates to:
  /// **'Reading campaign context…'**
  String get ideaStepContext;

  /// No description provided for @ideaStepTrends.
  ///
  /// In en, this message translates to:
  /// **'Searching Google for the latest trends…'**
  String get ideaStepTrends;

  /// No description provided for @ideaStepCompose.
  ///
  /// In en, this message translates to:
  /// **'Putting together content ideas…'**
  String get ideaStepCompose;

  /// No description provided for @ideaNotes.
  ///
  /// In en, this message translates to:
  /// **'Planly idea ({angle}). Trend: {trend}\nReason: {why}'**
  String ideaNotes(Object angle, Object trend, Object why);

  /// No description provided for @addedToTimeline.
  ///
  /// In en, this message translates to:
  /// **'Added to timeline: {date}'**
  String addedToTimeline(Object date);

  /// No description provided for @addFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add. Check your internet connection.'**
  String get addFailed;

  /// No description provided for @angleLabel.
  ///
  /// In en, this message translates to:
  /// **'Angle: {angle}'**
  String angleLabel(Object angle);

  /// No description provided for @fillGeminiKey.
  ///
  /// In en, this message translates to:
  /// **'Enter your Gemini key on the Ads Recommendation page, then try again.'**
  String get fillGeminiKey;

  /// No description provided for @shakeYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get shakeYourPhone;

  /// No description provided for @shakeBody.
  ///
  /// In en, this message translates to:
  /// **'One shake, one idea. The shake direction decides the idea\'s angle.'**
  String get shakeBody;

  /// No description provided for @shuffleNoShake.
  ///
  /// In en, this message translates to:
  /// **'Shuffle without shaking'**
  String get shuffleNoShake;

  /// No description provided for @ideasForYou.
  ///
  /// In en, this message translates to:
  /// **'Ideas for you'**
  String get ideasForYou;

  /// No description provided for @ideaGeneric.
  ///
  /// In en, this message translates to:
  /// **'No campaign yet, so this idea is general.'**
  String get ideaGeneric;

  /// No description provided for @forCampaign.
  ///
  /// In en, this message translates to:
  /// **'For {title}'**
  String forCampaign(Object title);

  /// No description provided for @shakeAgain.
  ///
  /// In en, this message translates to:
  /// **'Shake again for a new idea'**
  String get shakeAgain;

  /// No description provided for @builtinIdeaNote.
  ///
  /// In en, this message translates to:
  /// **'Built-in Planly idea (random), not AI-generated.'**
  String get builtinIdeaNote;

  /// No description provided for @aiIdeaNote.
  ///
  /// In en, this message translates to:
  /// **'AI-generated idea (Gemini). Review it before using.'**
  String get aiIdeaNote;

  /// No description provided for @alreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get alreadyAdded;

  /// No description provided for @addToTimeline.
  ///
  /// In en, this message translates to:
  /// **'Add to timeline'**
  String get addToTimeline;

  /// No description provided for @shuffleAgain.
  ///
  /// In en, this message translates to:
  /// **'Shuffle again'**
  String get shuffleAgain;

  /// No description provided for @trendCaps.
  ///
  /// In en, this message translates to:
  /// **'TREND'**
  String get trendCaps;

  /// No description provided for @whyFitsCaps.
  ///
  /// In en, this message translates to:
  /// **'WHY IT FITS'**
  String get whyFitsCaps;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @ledgerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the ledger. Check your internet connection.'**
  String get ledgerLoadFailed;

  /// No description provided for @ledgerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A tamper-evident record of content changes and approvals.'**
  String get ledgerSubtitle;

  /// No description provided for @ledgerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Create or edit content and the actions will be recorded here.'**
  String get ledgerEmpty;

  /// No description provided for @chainValid.
  ///
  /// In en, this message translates to:
  /// **'Chain valid'**
  String get chainValid;

  /// No description provided for @chainBroken.
  ///
  /// In en, this message translates to:
  /// **'Chain broken'**
  String get chainBroken;

  /// No description provided for @chainValidBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 block} other{{count} blocks}}, all hashes match.'**
  String chainValidBody(int count);

  /// No description provided for @chainBrokenBody.
  ///
  /// In en, this message translates to:
  /// **'Mismatch starts at block #{index}. The data was likely changed outside the app.'**
  String chainBrokenBody(Object index);

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'(untitled)'**
  String get untitled;

  /// No description provided for @gameIntro.
  ///
  /// In en, this message translates to:
  /// **'Slide the paddle to bounce the ball and break all the bricks. You have 3 lives.'**
  String get gameIntro;

  /// No description provided for @totalScore.
  ///
  /// In en, this message translates to:
  /// **'Total score'**
  String get totalScore;

  /// No description provided for @bricksBroken.
  ///
  /// In en, this message translates to:
  /// **'Bricks broken'**
  String get bricksBroken;

  /// No description provided for @played.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get played;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score: {score}'**
  String bestScore(Object score);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @tapToLaunch.
  ///
  /// In en, this message translates to:
  /// **'Tap to launch the ball'**
  String get tapToLaunch;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record! This is your best score.'**
  String get newRecord;

  /// No description provided for @reachedLevel.
  ///
  /// In en, this message translates to:
  /// **'Nice! You reached level {level}.'**
  String reachedLevel(Object level);

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep it up. Try again for a higher score.'**
  String get keepGoing;

  /// No description provided for @nPoints.
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String nPoints(Object score);

  /// No description provided for @nBricksBroken.
  ///
  /// In en, this message translates to:
  /// **'{count} bricks broken'**
  String nBricksBroken(Object count);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
