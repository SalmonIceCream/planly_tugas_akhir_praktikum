// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Try again';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get checkConnection => 'Check your internet connection.';

  @override
  String get pullToRetry =>
      'Check your internet connection, then pull down to try again.';

  @override
  String get genericError =>
      'Something went wrong. Check your internet connection.';

  @override
  String get genericErrorRetry => 'Something went wrong. Try again.';

  @override
  String get saveFailed => 'Couldn\'t save. Check your internet connection.';

  @override
  String get userFallback => 'User';

  @override
  String get noTime => 'No time set';

  @override
  String nDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String comingSoon(Object phase) {
    return 'Coming soon ($phase).';
  }

  @override
  String get aiLanguageName => 'English';

  @override
  String fieldRequired(Object label) {
    return '$label is required';
  }

  @override
  String get invalidEmail => 'Invalid email format';

  @override
  String get min6Chars => 'At least 6 characters';

  @override
  String get bioUnsupported =>
      'This device doesn\'t support biometrics or a screen lock.';

  @override
  String get bioCancelled => 'Authentication cancelled.';

  @override
  String get bioNotEnrolled =>
      'No fingerprint or face is enrolled on this device.';

  @override
  String get bioPasscodeNotSet =>
      'Set up a screen lock (PIN/pattern) on this device first.';

  @override
  String get bioLockedOut => 'Too many attempts. Try again later.';

  @override
  String get bioFailed => 'Authentication failed. Try again.';

  @override
  String get bioEnableReason => 'Enable biometric lock';

  @override
  String get unlockPlanlyReason => 'Unlock Planly';

  @override
  String get planlyLocked => 'Planly is locked';

  @override
  String get useBiometricToUnlock => 'Use your fingerprint or face to unlock.';

  @override
  String get unlock => 'Unlock';

  @override
  String get signOutAccount => 'Sign out';

  @override
  String get loginSubtitle => 'Sign in to continue your campaigns.';

  @override
  String get signIn => 'Sign in';

  @override
  String get noAccountRegister => 'Don\'t have an account? Sign up';

  @override
  String get accountCreated =>
      'Account created. Check your email to verify, then sign in.';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerSubtitle => 'Start planning your first campaign.';

  @override
  String get fullName => 'Full name';

  @override
  String get name => 'Name';

  @override
  String get passwordMinHint => 'Password (min. 6 characters)';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get passwordMismatch => 'Passwords don\'t match';

  @override
  String get signUp => 'Sign up';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get homeLoadError =>
      'Couldn\'t load content. Check your internet connection, then pull down to try again.';

  @override
  String get noContentToday => 'No content scheduled for today.';

  @override
  String remTomorrowTitle(Object title) {
    return 'Tomorrow: $title';
  }

  @override
  String remTomorrowBody(Object status) {
    return 'Make sure the content is ready. Current status: $status.';
  }

  @override
  String get remReviewTitle => 'Review deadline in 2 days';

  @override
  String remReviewBody(Object title, Object status) {
    return '$title is still $status.';
  }

  @override
  String get remOverdueTitle => 'Content overdue';

  @override
  String remOverdueBody(Object title) {
    return '$title hasn\'t been published. Publish or reschedule it.';
  }

  @override
  String get remPublishTitle => 'Time to publish';

  @override
  String get remCampaignEndsTitle => 'Campaign ends tomorrow';

  @override
  String get notifChannelDescription =>
      'Reminders for content production and publish schedules';

  @override
  String get notifTestBody => 'Reminder notifications are working 🎉';

  @override
  String get locServiceOff =>
      'Location services are off. Turn on GPS in settings.';

  @override
  String get locDenied => 'Location permission denied.';

  @override
  String get locDeniedForever =>
      'Location permission permanently denied. Enable it in the app settings.';

  @override
  String get locTimeout =>
      'Couldn\'t get your location. Try again in an open area.';

  @override
  String get campaignName => 'Campaign name';

  @override
  String get objectiveHint => 'Objective (e.g. Recruitment, Awareness)';

  @override
  String get audienceHint => 'Target audience (e.g. Students aged 18–24)';

  @override
  String get pickCampaignPeriod => 'Select campaign period';

  @override
  String get periodRequired => 'Period is required';

  @override
  String get budgetOptional => 'Budget (optional)';

  @override
  String get locationOptional => 'Location (optional)';

  @override
  String get locationNameHint => 'Location name (e.g. UPN Veteran Yogyakarta)';

  @override
  String get createCampaign => 'Create campaign';

  @override
  String get archiveCampaignQ => 'Archive campaign?';

  @override
  String get archiveCampaignBody =>
      'The campaign will be hidden from the list.';

  @override
  String get archive => 'Archive';

  @override
  String get archiveFailed =>
      'Couldn\'t archive. Check your internet connection.';

  @override
  String get campaignNotFound => 'Campaign not found';

  @override
  String get spentActual => 'Spent (actual)';

  @override
  String get mapPinHint => 'Tap the map to drop a pin, or use your location.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String metersFromYou(Object m) {
    return '$m m from your location';
  }

  @override
  String kmFromYou(Object km) {
    return '$km km from your location';
  }

  @override
  String get campaignLocation => 'Campaign location';

  @override
  String get calcDistance => 'Calculate distance from my location';

  @override
  String get searchHint => 'Search campaigns or content';

  @override
  String get campaignsLoadFailed => 'Couldn\'t load campaigns';

  @override
  String get notFound => 'No results';

  @override
  String get tryOtherKeyword => 'Try a different keyword.';

  @override
  String get noCampaignsYet => 'No campaigns yet';

  @override
  String get noCampaignsBody =>
      'Tap \"New campaign\" to start planning your first campaign.';

  @override
  String get content => 'Content';

  @override
  String get moveToDate => 'Move to date';

  @override
  String get moveContentQ => 'Move content?';

  @override
  String moveConflictBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other content items',
      one: '1 other content item',
    );
    return 'Moving this content skips past $_temp0 in the same campaign and may change the campaign timeline.';
  }

  @override
  String movedTo(Object date) {
    return 'Moved to $date';
  }

  @override
  String get moveFailed => 'Couldn\'t move. Check your internet connection.';

  @override
  String get noContent => 'No content';

  @override
  String nContents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count content items',
      one: '1 content item',
    );
    return '$_temp0';
  }

  @override
  String get contentLoadFailed => 'Couldn\'t load content';

  @override
  String get noContentYet => 'No content yet';

  @override
  String get addContentFromCampaign =>
      'Add content from the campaign detail page.';

  @override
  String get deleteContentQ => 'Delete content?';

  @override
  String get deleteContentBody =>
      'The content and its brief will be permanently deleted.';

  @override
  String get deleteFailed =>
      'Couldn\'t delete. Check your internet connection.';

  @override
  String get contentNotFound => 'Content not found';

  @override
  String get briefEmpty =>
      'The brief is empty. Tap the edit icon to fill in the hook, copy, and CTA.';

  @override
  String get photoUploadFailed =>
      'Couldn\'t upload the photo. Check your internet connection.';

  @override
  String get contentTitle => 'Content title';

  @override
  String get title => 'Title';

  @override
  String get schedule => 'Schedule';

  @override
  String get setTimeOptional => 'Set time (optional)';

  @override
  String savedAsWib(Object time) {
    return 'Saved as $time WIB';
  }

  @override
  String get pillarHint => 'Pick a suggestion below or type your own';

  @override
  String get ctaHint => 'CTA (e.g. Learn More, Sign up now)';

  @override
  String get hashtagHint => '#hashtag #more';

  @override
  String get internalNotes => 'Internal notes';

  @override
  String get visualAsset => 'Visual asset';

  @override
  String get saveContent => 'Save content';

  @override
  String get timelineEmpty => 'The timeline is empty';

  @override
  String get timelineEmptyBody =>
      'Tap \"Add content\" to schedule your first content.';

  @override
  String get noScheduledContent => 'No content scheduled yet';

  @override
  String publishedOfTotal(Object published, Object total) {
    return '$published of $total content items published';
  }

  @override
  String get timezones => 'Time zones';

  @override
  String get scheduleReadAsWib => 'Schedule is read as WIB';

  @override
  String get statusChangeFailed =>
      'Couldn\'t change the status. Check your internet connection.';

  @override
  String get contentProgress => 'Content progress';

  @override
  String get contentPublished => 'Content has been published 🎉';

  @override
  String nextStatus(Object status) {
    return 'Next: $status';
  }

  @override
  String backToStatus(Object status) {
    return 'Back to $status';
  }

  @override
  String advanceToStatus(Object status) {
    return 'Move to $status';
  }

  @override
  String followersCount(Object count) {
    return '$count followers';
  }

  @override
  String reachTotalPeak(Object total, Object peak, Object date) {
    return 'Total $total · Peak $peak on $date';
  }

  @override
  String get accountOverview => 'Account overview';

  @override
  String accountOverviewNote(Object count) {
    return 'All account activity in the last $count days, including from older posts.';
  }

  @override
  String get postPerformance => 'Post performance';

  @override
  String get accountsEngaged => 'Accounts engaged';

  @override
  String get interactions => 'Interactions';

  @override
  String get topPost => 'Top post';

  @override
  String get tapStageToChange => 'Tap a stage to change the status.';

  @override
  String get current => 'Current';

  @override
  String get photoLoadFailed => 'Photo couldn\'t be loaded';

  @override
  String get noPhotoYet => 'No photo yet';

  @override
  String get retakePhoto => 'Retake photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get gallery => 'Gallery';

  @override
  String get cameraOpenFailed =>
      'Couldn\'t open the camera. Check the camera permission in device settings.';

  @override
  String get retake => 'Retake';

  @override
  String get chooseAnother => 'Choose another';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get messageSendFailed =>
      'Message couldn\'t be sent. Check your internet connection.';

  @override
  String get addMember => 'Add member';

  @override
  String get planlyAccountEmail => 'Planly account email';

  @override
  String get add => 'Add';

  @override
  String get memberAdded => 'Member added.';

  @override
  String get addMemberFailed =>
      'Couldn\'t add the member. Check your internet connection.';

  @override
  String get chatLoadFailed =>
      'Couldn\'t load the chat. Check your internet connection.';

  @override
  String get noMessagesYet =>
      'No messages yet.\nStart the discussion for this campaign.';

  @override
  String get writeMessage => 'Write a message';

  @override
  String get feedbackEmpty =>
      'Please write your impressions or suggestions first.';

  @override
  String get sendFailed => 'Couldn\'t send. Check your internet connection.';

  @override
  String get feedbackThanks => 'Thanks for your feedback!';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackSubtitle =>
      'Tell us about your experience with the course and this app.';

  @override
  String get rating => 'Rating';

  @override
  String nStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get pickRatingFirst => 'Pick a rating first';

  @override
  String get impressions => 'Impressions';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get send => 'Send';

  @override
  String get signOutQ => 'Sign out?';

  @override
  String get signOutBody =>
      'You\'ll need to sign in again to open your campaigns.';

  @override
  String get signOut => 'Sign out';

  @override
  String get testNotifScheduled =>
      'Test notification scheduled; it will appear in about 10 seconds.';

  @override
  String get testNotifFailed => 'Couldn\'t schedule the test notification.';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get changeName => 'Change name';

  @override
  String get brickBreakerSubtitle =>
      'Break all the bricks and chase your best score';

  @override
  String get feedbackTileSubtitle => 'Feedback for the course and the app';

  @override
  String get testNotif => 'Test notification';

  @override
  String get testNotifSubtitle => 'Send a sample reminder in 10 seconds';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkModeSubtitle => 'Easier on the eyes in low light';

  @override
  String get biometricLock => 'Biometric lock';

  @override
  String get biometricLockSubtitle =>
      'Unlock the app with your fingerprint or face';

  @override
  String get connectInstagram => 'Connect Instagram';

  @override
  String get igConnectIntro =>
      'Insight data is fetched directly from your Instagram Business / Creator account through the Instagram API.';

  @override
  String get igConnectSteps =>
      '1. Open developers.facebook.com → My Apps → create an app (Business type).\n2. Add the \"Instagram\" product → API setup with Instagram login.\n3. Add your Instagram account (must be Professional) and grant instagram_business_basic + instagram_business_manage_insights.\n4. Click \"Generate token\" for your account, copy it, then paste it below.';

  @override
  String get tokenStoredNote =>
      'The token is stored encrypted on this device and never goes into the app code.';

  @override
  String get connect => 'Connect';

  @override
  String get igNotConnected => 'Instagram isn\'t connected yet.';

  @override
  String get igConnectFailed =>
      'Couldn\'t connect to Instagram. Check your internet connection.';

  @override
  String get connStatusFailed => 'Couldn\'t read the connection status';

  @override
  String get igConnectPitch =>
      'See your campaign posts\' reach and engagement straight from Instagram.';

  @override
  String get adsRecSubtitle => 'Promotion suggestions based on performance';

  @override
  String noPostsInRange(Object range) {
    return 'No posts in the last $range days.';
  }

  @override
  String get posts => 'Posts';

  @override
  String get disconnectInstagram => 'Disconnect Instagram';

  @override
  String get noReachData => 'No reach data yet.';

  @override
  String get dailyReach => 'Daily reach';

  @override
  String avgPerDay(Object value) {
    return '$value average / day';
  }

  @override
  String get noCaption => '(no caption)';

  @override
  String get adsNoPosts =>
      'No Instagram posts within this campaign period (last 30 days).';

  @override
  String get aiKeyTitle => 'AI API key (Gemini)';

  @override
  String get aiKeyBody =>
      'Create a free key at aistudio.google.com/apikey, then paste it here. It is stored encrypted on this device, not in the app code.';

  @override
  String get changeAiKey => 'Change AI API key';

  @override
  String get adsRecIntro =>
      'AI-generated paid promotion suggestions, based on Instagram performance and remaining budget.';

  @override
  String get createCampaignFirst =>
      'Create a campaign first to use this feature.';

  @override
  String get connectIgFirst =>
      'Connect Instagram first so the AI has performance data.';

  @override
  String get analyzing => 'Analyzing...';

  @override
  String get analyzeWithAi => 'Analyze with AI';

  @override
  String get adsDisclaimer =>
      'This recommendation is AI-generated from the available data and is only a planning suggestion. It is not actual spend, and no ads are run automatically.';

  @override
  String get usedActual => 'Spent (actual)';

  @override
  String get remaining => 'Remaining';

  @override
  String get loadingRates => 'Loading exchange rates...';

  @override
  String shownInIdr(Object error) {
    return '$error (shown in IDR)';
  }

  @override
  String ratesAsOf(Object date) {
    return 'Rates as of $date';
  }

  @override
  String get promoteThis => '🔥 Promote this content';

  @override
  String get noAdsNeeded => '⏸ No ads needed yet';

  @override
  String get why => 'Why';

  @override
  String get suggestedBudget => 'Suggested budget';

  @override
  String get duration => 'Duration';

  @override
  String get ratesFetchFailed =>
      'Couldn\'t fetch exchange rates. Check your internet connection.';

  @override
  String get aiKeyMissing => 'The AI API key is not set in .env (LLM_API_KEY).';

  @override
  String get aiNoAnswer => 'The AI didn\'t return an answer. Try again.';

  @override
  String get aiUnreadable => 'The AI\'s answer couldn\'t be read. Try again.';

  @override
  String get aiQuota => 'AI quota exceeded. Try again in a moment.';

  @override
  String get aiRejected =>
      'Google rejected the request. Check the API key and model access.';

  @override
  String get aiModelNotFound => 'AI model not found.';

  @override
  String get aiServerError =>
      'The AI server is having problems. Try again later.';

  @override
  String get aiTimeout => 'The AI took too long to respond. Try again.';

  @override
  String get aiUnreachable =>
      'Couldn\'t reach the AI. Check your internet connection.';

  @override
  String aiCallFailed(Object type) {
    return 'AI call failed ($type).';
  }

  @override
  String get aiNoIdeas => 'The AI hasn\'t found any ideas. Try shaking again.';

  @override
  String get yourCampaign => 'your campaign';

  @override
  String ideaWhy(Object angle, Object stage) {
    return 'The $angle angle fits the $stage stage.';
  }

  @override
  String get ideaStepContext => 'Reading campaign context…';

  @override
  String get ideaStepTrends => 'Searching Google for the latest trends…';

  @override
  String get ideaStepCompose => 'Putting together content ideas…';

  @override
  String ideaNotes(Object angle, Object trend, Object why) {
    return 'Planly idea ($angle). Trend: $trend\nReason: $why';
  }

  @override
  String addedToTimeline(Object date) {
    return 'Added to timeline: $date';
  }

  @override
  String get addFailed => 'Couldn\'t add. Check your internet connection.';

  @override
  String angleLabel(Object angle) {
    return 'Angle: $angle';
  }

  @override
  String get fillGeminiKey =>
      'Enter your Gemini key on the Ads Recommendation page, then try again.';

  @override
  String get shakeYourPhone => 'Shake your phone';

  @override
  String get shakeBody =>
      'One shake, one idea. The shake direction decides the idea\'s angle.';

  @override
  String get shuffleNoShake => 'Shuffle without shaking';

  @override
  String get ideasForYou => 'Ideas for you';

  @override
  String get ideaGeneric => 'No campaign yet, so this idea is general.';

  @override
  String forCampaign(Object title) {
    return 'For $title';
  }

  @override
  String get shakeAgain => 'Shake again for a new idea';

  @override
  String get builtinIdeaNote =>
      'Built-in Planly idea (random), not AI-generated.';

  @override
  String get aiIdeaNote =>
      'AI-generated idea (Gemini). Review it before using.';

  @override
  String get alreadyAdded => 'Already added';

  @override
  String get addToTimeline => 'Add to timeline';

  @override
  String get shuffleAgain => 'Shuffle again';

  @override
  String get trendCaps => 'TREND';

  @override
  String get whyFitsCaps => 'WHY IT FITS';

  @override
  String get reload => 'Reload';

  @override
  String get ledgerLoadFailed =>
      'Couldn\'t load the ledger. Check your internet connection.';

  @override
  String get ledgerSubtitle =>
      'A tamper-evident record of content changes and approvals.';

  @override
  String get ledgerEmpty =>
      'No records yet. Create or edit content and the actions will be recorded here.';

  @override
  String get chainValid => 'Chain valid';

  @override
  String get chainBroken => 'Chain broken';

  @override
  String chainValidBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocks',
      one: '1 block',
    );
    return '$_temp0, all hashes match.';
  }

  @override
  String chainBrokenBody(Object index) {
    return 'Mismatch starts at block #$index. The data was likely changed outside the app.';
  }

  @override
  String get untitled => '(untitled)';

  @override
  String get gameIntro =>
      'Slide the paddle to bounce the ball and break all the bricks. You have 3 lives.';

  @override
  String get totalScore => 'Total score';

  @override
  String get bricksBroken => 'Bricks broken';

  @override
  String get played => 'Played';

  @override
  String bestScore(Object score) {
    return 'Best score: $score';
  }

  @override
  String get start => 'Start';

  @override
  String get tapToLaunch => 'Tap to launch the ball';

  @override
  String get newRecord => 'New record! This is your best score.';

  @override
  String reachedLevel(Object level) {
    return 'Nice! You reached level $level.';
  }

  @override
  String get keepGoing => 'Keep it up. Try again for a higher score.';

  @override
  String nPoints(Object score) {
    return '$score points';
  }

  @override
  String nBricksBroken(Object count) {
    return '$count bricks broken';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get done => 'Done';
}
