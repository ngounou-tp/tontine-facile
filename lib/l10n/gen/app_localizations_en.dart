// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get relativeToday => 'today';

  @override
  String get relativeTomorrow => 'tomorrow';

  @override
  String get relativeYesterday => 'yesterday';

  @override
  String relativeInDays(int days) {
    return 'in $days days';
  }

  @override
  String relativeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'The connection timed out. Check your connection and try again.';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorEmailAlreadyInUse =>
      'An account already exists with this email.';

  @override
  String get errorWeakPassword =>
      'The password is too weak (6 characters minimum).';

  @override
  String get errorInvalidEmail => 'The email address is invalid.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get errorSignInRequired => 'Sign in to continue.';

  @override
  String get errorExternalSignIn =>
      'Signing in with this account failed. Please try again.';

  @override
  String get errorAuthUnknown => 'Authentication error. Please try again.';

  @override
  String get errorInvitationNotFound => 'This invitation code was not found.';

  @override
  String get errorInvitationAlreadyUsed =>
      'This invitation has already been used.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonComingSoon => 'This feature is coming soon.';

  @override
  String get amountFieldLabel => 'Contribution amount';

  @override
  String get amountFieldHint => '25,000 FCFA';

  @override
  String get navHome => 'Home';

  @override
  String get navMembers => 'Members';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navDeclarations => 'Declarations';

  @override
  String get navSettings => 'Settings';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusLate => 'Late';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusException => 'Exception';

  @override
  String get statusToCollect => 'To collect';

  @override
  String get memberCardRecordPayment => 'Record a payment';

  @override
  String get memberCardMoreOptions => 'More options';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authTogglePasswordVisibility => 'Show or hide password';

  @override
  String get authPasswordsDoNotMatch => 'Passwords do not match.';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authPasswordTooShort =>
      'The password must be at least 6 characters.';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to find your tontines and shops.';

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get signupSubtitle =>
      'An email and a password are all it takes. You\'ll create or join a group right after.';

  @override
  String get signupAccountCreated =>
      'Account created. Sign in with your email and password.';

  @override
  String get loginEnterEmailForReset =>
      'Enter your email to receive the reset link.';

  @override
  String get loginResetLinkSent =>
      'A reset link has been sent to your email address.';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get commonOr => 'or';

  @override
  String get loginContinueWithGoogle => 'Continue with Google';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get signupTitle => 'Create an account';

  @override
  String get signupSubmit => 'Create my account';

  @override
  String get signupHaveAccount => 'I already have an account';

  @override
  String welcomeTitle(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get welcomeSubtitle => 'How would you like to start?';

  @override
  String get welcomeCreateTitle => 'Create a tontine';

  @override
  String get welcomeCreateDescription =>
      'Create the group, invite members, track every contribution.';

  @override
  String get welcomeJoinTitle => 'Join a tontine';

  @override
  String get welcomeJoinDescription =>
      'Got a code from your treasurer? Join their group.';

  @override
  String get commonSignOut => 'Sign out';

  @override
  String get joinEnterSixChars =>
      'Enter the 6 characters of the invitation code.';

  @override
  String get joinSuccess => 'You have joined the tontine.';

  @override
  String get joinTitle => 'Enter your invitation code';

  @override
  String get joinSubtitle => 'Six characters, given by the group\'s treasurer.';

  @override
  String get joinPasteHint => 'You can paste the code';

  @override
  String get joinSubmit => 'Join';

  @override
  String get joinSearching => 'Looking up the tontine…';

  @override
  String joinMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'no members',
    );
    return ' · $_temp0';
  }

  @override
  String get verifyEmailResent => 'Verification email sent again.';

  @override
  String get verifyYourAddressFallback => 'your address';

  @override
  String get verifyTitle => 'Verify your email address';

  @override
  String verifyResendIn(int seconds) {
    return 'Resend email ($seconds s)';
  }

  @override
  String get verifyResend => 'Resend email';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get occurrenceFirst => 'First';

  @override
  String get occurrenceSecond => 'Second';

  @override
  String get occurrenceThird => 'Third';

  @override
  String get occurrenceFourth => 'Fourth';

  @override
  String get occurrenceLast => 'Last';

  @override
  String get sharesModeFixed => 'Fixed amount per share';

  @override
  String get sharesModeProportional => 'Proportional split';

  @override
  String get sharesModeEqual => 'Equal shares';

  @override
  String get sharesModeFixedDescription =>
      'Each shareholder pays the same fixed amount, whatever their fraction.';

  @override
  String get sharesModeProportionalDescription =>
      'Each holder pays an amount proportional to their fraction of the name.';

  @override
  String get sharesModeEqualDescription =>
      'The name\'s amount is split equally among its holders.';

  @override
  String get penaltyNone => 'No penalty';

  @override
  String get penaltyFlat => 'Flat penalty (fixed amount)';

  @override
  String get penaltyProportional => 'Proportional penalty (% of amount due)';

  @override
  String periodEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String periodWeekly(String day) {
    return 'Every $day';
  }

  @override
  String periodBiweekly(String day) {
    return 'Every other week, on $day';
  }

  @override
  String periodMonthlyDay(int day) {
    return 'Every month, on day $day';
  }

  @override
  String periodMonthlyWeekday(String occurrence, String day) {
    return '$occurrence $day of the month';
  }

  @override
  String get periodTypeEveryNDays => 'Every N days';

  @override
  String get periodTypeWeekly => 'Every week';

  @override
  String get periodTypeBiweekly => 'Every two weeks';

  @override
  String get periodTypeMonthlyDay => 'Every month, fixed day';

  @override
  String get periodTypeMonthlyWeekday => 'Every month, Nth weekday';

  @override
  String get fieldFrequency => 'Frequency';

  @override
  String get fieldDaysBetweenDueDates => 'Number of days between due dates';

  @override
  String get fieldDayOfMonth => 'Day of the month (1 to 31)';

  @override
  String get fieldWeekday => 'Day of the week';

  @override
  String get fieldOccurrenceInMonth => 'Occurrence in the month';

  @override
  String get fieldPenaltyRule => 'Penalty rule';

  @override
  String get fieldPenaltyAmount => 'Penalty amount (FCFA)';

  @override
  String get fieldPenaltyPercent => 'Penalty percentage (%)';

  @override
  String get fieldGraceDays => 'Grace period (days, 0 to 30)';

  @override
  String get createStepGroup => 'The group';

  @override
  String get createStepFrequency => 'Due date frequency';

  @override
  String get createStepPenalty => 'Penalty and grace period';

  @override
  String get createStepShares => 'Share split';

  @override
  String get createStepConfirm => 'Confirmation';

  @override
  String get createErrorGroupName =>
      'The group name must be at least 2 characters.';

  @override
  String get createErrorFullName => 'Enter your full name.';

  @override
  String get createErrorAmount => 'Enter a valid amount per name.';

  @override
  String get createErrorNamesCount =>
      'Enter how many names the tontine will have.';

  @override
  String get createErrorFirstDueDate => 'Choose the first due date.';

  @override
  String get createErrorPenaltyValue =>
      'Enter a penalty value greater than zero.';

  @override
  String get createErrorGraceDays =>
      'The grace period must be between 0 and 30 days.';

  @override
  String get createSuccess => 'Tontine created. Add your first members.';

  @override
  String get createPreviousStep => 'Previous step';

  @override
  String get createTitle => 'Create a tontine';

  @override
  String createStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get createSubmit => 'Create the tontine';

  @override
  String get commonNext => 'Next';

  @override
  String get fieldGroupName => 'Group name';

  @override
  String get fieldGroupNameHint => 'Ladies\' Njangi';

  @override
  String get fieldYourFullName => 'Your full name';

  @override
  String get fieldFullNameHint => 'Adèle Tchoumi';

  @override
  String get fieldAmountPerName => 'Amount per name';

  @override
  String get fieldAmountHint => '25,000';

  @override
  String get fieldNamesCount => 'Number of names';

  @override
  String get fieldNamesCountHelp =>
      'How many names (shares) will the tontine have in total? You\'ll assign them to members as they join.';

  @override
  String get fieldFirstDueDate => 'First due date';

  @override
  String get fieldChooseDate => 'Choose a date';

  @override
  String get recapGroup => 'Group';

  @override
  String get recapAdmin => 'Administrator';

  @override
  String get recapFirstDueDate => 'First due date';

  @override
  String get recapPenalty => 'Penalty';

  @override
  String get recapPenaltyValue => 'Penalty value';

  @override
  String get recapGraceDays => 'Grace period';

  @override
  String recapGraceDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String editErrorNamesBelowExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count names already exist: the number of names can\'t go below that.',
      one: '1 name already exists: the number of names can\'t go below that.',
    );
    return '$_temp0';
  }

  @override
  String get editSuccess => 'Tontine updated.';

  @override
  String get editTitleAdmin => 'Edit the tontine';

  @override
  String get editTitleMember => 'Tontine settings';

  @override
  String get errorLoadTontine => 'Couldn\'t load the tontine.';

  @override
  String get errorNoTontine => 'No tontine is linked to this account.';

  @override
  String get editSave => 'Save changes';

  @override
  String get editFrozenStarted => 'Locked — the schedule has started';

  @override
  String get editReadOnlyAdminOnly => 'Read-only — administrator only';

  @override
  String get editFrozenExplanation =>
      'Any change would invalidate amounts due and turns already calculated. This information can\'t change once collection has started.';

  @override
  String get editAdminOnlyExplanation =>
      'Only the tontine\'s administrator can change this information.';

  @override
  String get homeLoading => 'Loading your tontine…';

  @override
  String get homeLoadError => 'Couldn\'t load your tontine.';

  @override
  String homeHelloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get unknownName => 'Unknown name';

  @override
  String get tourScheduleToPrepare => 'Schedule to prepare';

  @override
  String get tourScheduleToPrepareMessage =>
      'The schedule hasn\'t been generated yet. Assign the names, then generate it from Members.';

  @override
  String get tourGoToMembers => 'Go to members';

  @override
  String get tourTontineFinished => 'Tontine finished';

  @override
  String get tourTontineFinishedMessage =>
      'Every turn has been paid out. Well done!';

  @override
  String tourCurrentOverline(int position) {
    return 'TURN $position · IN PROGRESS';
  }

  @override
  String tourReceives(String amount, String date, String relative) {
    return 'Receives $amount · $date ($relative)';
  }

  @override
  String tourCollectedOf(String amount) {
    return 'collected out of $amount';
  }

  @override
  String get tourSeeCollection => 'View collection';

  @override
  String get tourCollect => 'Collect contributions';

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String statsActiveMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Active members',
      one: 'Active member',
      zero: 'Active member',
    );
    return '$_temp0';
  }

  @override
  String get statsNamesAssigned => 'Names assigned';

  @override
  String get statsTurnsPaid => 'Turns paid out';

  @override
  String get statsOnTimeLate => 'On time / late';

  @override
  String bannerPendingDeclarations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payment declarations to review',
      one: '1 payment declaration to review',
    );
    return '$_temp0';
  }

  @override
  String get bannerCheckProofs => 'Check the proofs to approve the payments.';

  @override
  String get settingsSignOutTitle => 'Sign out?';

  @override
  String get settingsSignOutMessage =>
      'You\'ll need to sign in again to access your tontine.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGroup => 'Group';

  @override
  String get settingsTontineSettings => 'Tontine settings';

  @override
  String get settingsTontineSettingsAdmin =>
      'Name, amount, penalty, number of names';

  @override
  String get settingsTontineSettingsMember => 'View (read-only)';

  @override
  String get settingsMyProfile => 'My profile';

  @override
  String get settingsMyProfileAdmin =>
      'Your contact details and invitation code';

  @override
  String get settingsMyProfileMember =>
      'Your names, contributions and declarations';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Phone language';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String namesCountWhole(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names',
      one: '1 name',
      zero: '0 names',
    );
    return '$_temp0';
  }

  @override
  String get namesCountHalfOnly => '½ name';

  @override
  String namesCountWithHalf(int count) {
    return '$count½ names';
  }

  @override
  String get namesRemoveHalf => 'Remove a half';

  @override
  String get namesAddHalf => 'Add a half';

  @override
  String get membersTitle => 'Members';

  @override
  String get membersLoadError => 'Couldn\'t load the members.';

  @override
  String get membersSectionNames => 'Names';

  @override
  String get membersAssign => 'Assign';

  @override
  String get membersNoNamesYet =>
      'No names have been created yet. Assign the first one to get started.';

  @override
  String get membersAssignName => 'Assign a name';

  @override
  String get membersGenerateSchedule => 'Generate the schedule';

  @override
  String membersNamesLeftBeforeSchedule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count more names to assign before you can generate the schedule.',
      one: '1 more name to assign before you can generate the schedule.',
    );
    return '$_temp0';
  }

  @override
  String membersActiveSection(int count) {
    return 'Active members ($count)';
  }

  @override
  String get membersNoActive => 'No active members yet.';

  @override
  String membersInactiveSection(int count) {
    return 'Deactivated members ($count)';
  }

  @override
  String get unknownMember => 'Unknown member';

  @override
  String get membersNoHolder => 'No holder';

  @override
  String get membersToComplete => 'Incomplete';

  @override
  String get membersNoContact => 'No contact';

  @override
  String get membersPending => 'Pending';

  @override
  String membersNamesAssignedOf(int total) {
    return '/$total names assigned';
  }

  @override
  String get membersComplete => 'Complete';

  @override
  String get addMemberCodeCopied => 'Code copied.';

  @override
  String get addMemberTitle => 'Add a member';

  @override
  String get addMemberSubmit => 'Add and generate the code';

  @override
  String addMemberAddedFlash(String name) {
    return '$name has been added to the tontine.';
  }

  @override
  String addMemberAddedTitle(String name) {
    return '$name has been added';
  }

  @override
  String get addMemberNoNamesYet => 'No name assigned yet.';

  @override
  String addMemberWithNames(String names) {
    return 'With $names.';
  }

  @override
  String get addMemberShareCode =>
      'Share this code with them so they can join the tontine.';

  @override
  String get addMemberInviteCodeOverline => 'INVITATION CODE';

  @override
  String addMemberInviteCodeSemantics(String code) {
    return 'Invitation code $code';
  }

  @override
  String get addMemberCopyCode => 'Copy the code';

  @override
  String get commonDone => 'Done';

  @override
  String get profileContactUpdated => 'Contact details updated.';

  @override
  String profileDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get profileDeactivateMessage =>
      'This member will no longer appear among active members. You can reactivate them at any time.';

  @override
  String get profileDeactivate => 'Deactivate';

  @override
  String profileDeactivated(String name) {
    return '$name has been deactivated.';
  }

  @override
  String profileReactivated(String name) {
    return '$name has been reactivated.';
  }

  @override
  String profileNamesAssigned(String names, String name) {
    return '$names assigned to $name.';
  }

  @override
  String get profileLoadError => 'Couldn\'t load this member.';

  @override
  String get profileNotFound => 'This member can\'t be found.';

  @override
  String get profileEditContact => 'Edit contact details';

  @override
  String get commonSave => 'Save';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get profileNamesHeld => 'Names held';

  @override
  String get profileNoNamesYet => 'No names assigned yet.';

  @override
  String get profileDeactivateMember => 'Deactivate this member';

  @override
  String get profileReactivateMember => 'Reactivate this member';

  @override
  String get profileInviteCodeUsed => 'Invitation code (used)';

  @override
  String get profileInviteCode => 'Invitation code';

  @override
  String get profileRegistered => 'Registered';

  @override
  String profileShareCodeWith(String name) {
    return 'Share with $name so they can join the tontine.';
  }

  @override
  String get profileDuePerDueDate => 'DUE PER DUE DATE';

  @override
  String profileNamesHeldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names held',
      one: '1 name held',
    );
    return '$_temp0';
  }

  @override
  String get statusDeactivated => 'Deactivated';

  @override
  String get statusAwaitingSignup => 'Awaiting sign-up';

  @override
  String get statusActive => 'Active';

  @override
  String get profileAssignNamesTitle => 'Assign names';

  @override
  String profileAssignNamesQuestion(String name) {
    return 'How many more names for $name?';
  }

  @override
  String get memberFormContactRequired =>
      'Enter at least an email or a WhatsApp number.';

  @override
  String get memberFormFullName => 'Full name';

  @override
  String get memberFormNameTooShort =>
      'The name must be at least 2 characters.';

  @override
  String get memberFormWhatsApp => 'WhatsApp number';

  @override
  String get memberFormEmail => 'Email';

  @override
  String get memberFormOneContactRequired =>
      'At least one of the two contact methods is required.';

  @override
  String get memberFormHalfNamesHelp =>
      'A name can be split in halves between two members; a whole name belongs to them alone.';

  @override
  String errorNamesQuotaExceeded(int total) {
    return 'This would exceed the number of names planned for the tontine ($total).';
  }

  @override
  String defaultNameLabel(int position) {
    return 'Name $position';
  }

  @override
  String get assignSharesMustTotal100 => 'Shares must add up to 100%.';

  @override
  String get assignSharesSaved => 'Shares saved.';

  @override
  String get assignLoadNamesError => 'Couldn\'t load the names.';

  @override
  String get assignNameNotFound => 'This name can\'t be found.';

  @override
  String get assignNewName => 'New name';

  @override
  String get assignEditShares => 'Edit shares';

  @override
  String get assignAddActiveMembersFirst =>
      'Add active members first so you can assign them this name.';

  @override
  String get assignFrozen =>
      'Locked — the schedule has already started. Changing these shares would distort amounts already calculated.';

  @override
  String get partsHolders => 'Shareholders';

  @override
  String get partsSplitEqually => 'Split equally';

  @override
  String partsTotal(int percent) {
    return 'Total: $percent%';
  }

  @override
  String scheduleTabUpcoming(int count) {
    return 'Upcoming ($count)';
  }

  @override
  String scheduleTabHistory(int count) {
    return 'History ($count)';
  }

  @override
  String get scheduleLoadError => 'Couldn\'t load the schedule.';

  @override
  String get scheduleNoCalendarYet => 'No calendar yet';

  @override
  String get scheduleNoTurnPaid =>
      'No turns paid out yet. Turns will appear here once the pot is handed over.';

  @override
  String get reorderReasonRequired => 'Give the reason for this change.';

  @override
  String get reorderTitle => 'Move this turn';

  @override
  String get reorderExplanation =>
      'The following turns\' dates will be recalculated. Explain why the order is changing.';

  @override
  String get reorderHint => 'E.g. exceptional absence, member\'s request…';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get turnStatusUpcoming => 'Upcoming';

  @override
  String get turnStatusInProgress => 'In progress';

  @override
  String get turnStatusPaid => 'Paid out';

  @override
  String get turnStatusPostponed => 'Postponed';

  @override
  String get turnHistoryTitle => 'Turn history';

  @override
  String turnPositionChange(int from, int to) {
    return 'Position $from → $to';
  }

  @override
  String turnPaidOn(String date) {
    return 'Paid out on $date';
  }

  @override
  String turnPlannedOn(String date) {
    return 'Planned for $date';
  }

  @override
  String turnChangesSeeHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes — see history',
      one: 'Moved — see history',
    );
    return '$_temp0';
  }

  @override
  String turnsPaidOf(int total) {
    return ' / $total turns paid out';
  }

  @override
  String get collectLoadError => 'Couldn\'t load the collection.';

  @override
  String get collectTurnNotFound => 'This turn can\'t be found.';

  @override
  String collectRecorded(String name) {
    return '$name\'s contribution recorded.';
  }

  @override
  String collectTitleAdmin(int position) {
    return 'Collection — Turn $position';
  }

  @override
  String collectTitleMember(int position) {
    return 'Turn $position — Contributions';
  }

  @override
  String collectTabToCollect(int count) {
    return 'To collect ($count)';
  }

  @override
  String collectTabSettled(int count) {
    return 'Settled ($count)';
  }

  @override
  String get collectNoHolders => 'No shareholders for this turn.';

  @override
  String get collectEveryonePaid => 'Everyone has paid for this turn.';

  @override
  String get collectNoPaymentsYet => 'No payments recorded yet.';

  @override
  String collectDueOverline(String date) {
    return 'DUE · $date';
  }

  @override
  String get collectComplete => 'Collection complete';

  @override
  String collectPeopleLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people left to collect',
      one: '1 person left to collect',
    );
    return '$_temp0';
  }

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String collectRemainingOf(String amount) {
    return 'balance on $amount';
  }

  @override
  String get contribInvalidAmount => 'Enter a valid amount paid.';

  @override
  String get contribAmountExceedsDue =>
      'The amount paid can\'t exceed the amount due.';

  @override
  String get contribMarkedOnTimeReason =>
      'Marked as on time by the administrator.';

  @override
  String contribAmountDue(String amount) {
    return 'Amount due: $amount';
  }

  @override
  String get contribAmountPaid => 'Amount paid';

  @override
  String get contribPaymentDate => 'Payment date';

  @override
  String get contribIsLate => 'Is this payment late?';

  @override
  String get contribOnTime => 'On time';

  @override
  String get contribPenaltyWaived => 'Penalty waived';

  @override
  String get contribPenaltyComputed => 'Calculated penalty';

  @override
  String get contribCancelWaiver => 'Undo waiver';

  @override
  String get contribWaivePenalty => 'Waive the penalty';

  @override
  String get contribSubmit => 'Record the contribution';

  @override
  String get declValidated => 'Declaration approved.';

  @override
  String get declRejected => 'Declaration rejected.';

  @override
  String get declTitle => 'Declaration';

  @override
  String get declLoadError => 'Couldn\'t load this declaration.';

  @override
  String get declNotFound => 'This declaration can\'t be found.';

  @override
  String turnLabel(int position) {
    return 'Turn $position';
  }

  @override
  String get declAmountDeclared => 'Amount declared';

  @override
  String declPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String declRejectionReason(String reason) {
    return 'Reason for rejection: $reason';
  }

  @override
  String get declProofOfPayment => 'Proof of payment';

  @override
  String get declApprove => 'Approve the declaration';

  @override
  String get declReject => 'Reject';

  @override
  String get declNewDeclaration => 'Make a new declaration';

  @override
  String get declStatusPending => 'Pending';

  @override
  String get declStatusApproved => 'Approved';

  @override
  String get declStatusDisputed => 'Disputed';

  @override
  String get declProofLoadError => 'Couldn\'t load the proof.';

  @override
  String get declNoProof => 'No proof available.';

  @override
  String get declEnlargeProof => 'Enlarge the proof';

  @override
  String get declRejectReasonRequired => 'Give the reason for rejection.';

  @override
  String get declRejectTitle => 'Reject this declaration';

  @override
  String get declRejectHint => 'E.g. unreadable proof, wrong amount…';

  @override
  String get declListLoadError => 'Couldn\'t load the declarations.';

  @override
  String get declNone => 'No declarations';

  @override
  String get declNoneMessage =>
      'When a member reports a payment, their declaration and proof appear here.';

  @override
  String get unknownTurn => 'Unknown turn';

  @override
  String declGroupTitle(int position, String beneficiaries) {
    return 'Turn $position — $beneficiaries';
  }

  @override
  String declPendingOf(int pending, int total) {
    return '$pending pending of $total';
  }

  @override
  String declCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declarations',
      one: '1 declaration',
    );
    return '$_temp0';
  }

  @override
  String get waiverReasonRequired => 'Give the reason for this exception.';

  @override
  String get waiverExplanation =>
      'The calculated late penalty won\'t be applied to this contribution. Explain why.';

  @override
  String get waiverHint => 'E.g. network outage reported in advance';

  @override
  String get proofImageError => 'Couldn\'t get the image. Please try again.';

  @override
  String get proofTakePhoto => 'Take a photo';

  @override
  String get proofChooseFromGallery => 'Choose from gallery';

  @override
  String get proofRequired => 'Proof (required)';

  @override
  String get proofOptional => 'Proof (optional)';

  @override
  String get proofRemove => 'Remove the proof';

  @override
  String get proofCompressing => 'Compressing…';

  @override
  String get proofAdd => 'Add a proof';

  @override
  String get memberSpaceTitle => 'My space';

  @override
  String get memberSpaceLoadError => 'Couldn\'t load your space.';

  @override
  String get memberSpaceNoMember =>
      'No member profile is linked to this account.';

  @override
  String get memberSpaceScheduleNotGenerated =>
      'The administrator hasn\'t generated the schedule yet.';

  @override
  String get memberSpaceAllTurnsPaid => 'Every turn has been paid out.';

  @override
  String get memberSpaceToPayThisTurn => 'To pay for this turn';

  @override
  String get memberSpaceMyDeclarations => 'My declarations';

  @override
  String memberSpaceDeclaredOn(String date) {
    return 'Declared on $date';
  }

  @override
  String get memberSpaceContributionHistory => 'Contribution history';

  @override
  String get declareInvalidAmount => 'Enter a valid amount.';

  @override
  String get declareAmountExceedsRemaining =>
      'The amount can\'t exceed what\'s still owed.';

  @override
  String get declareProofRequired =>
      'A proof is required to declare a payment.';

  @override
  String get declareSent =>
      'Declaration sent. Waiting for the administrator\'s approval.';

  @override
  String get declareTitle => 'I\'ve paid';

  @override
  String get declareNotAllowed =>
      'This name can no longer be declared for the current turn.';

  @override
  String declareRemaining(String amount) {
    return 'Still owed: $amount';
  }

  @override
  String get declareSubmit => 'Send the declaration';

  @override
  String get myNamesNoCurrentTurn => 'No turn in progress for your names.';

  @override
  String get myNamesDeclarationPending => 'Declaration pending';

  @override
  String get myNamesDeclarationDisputed => 'Declaration disputed';

  @override
  String myNamesShare(String fraction) {
    return 'Share: $fraction';
  }

  @override
  String get situationNoUpcomingTurn => 'No upcoming turn for your names.';

  @override
  String get situationYourNextTurn => 'Your next turn';

  @override
  String situationTurnLine(String name, int position, String relative) {
    return '$name · turn $position · $relative';
  }

  @override
  String get onboarding1Title => 'Your tontine,\nno notebook, no maths';

  @override
  String onboarding1Text(String appName) {
    return 'Members, names, shares and turn order: set the circle up once, then $appName keeps the calendar for you.';
  }

  @override
  String get onboarding2Title => 'Every franc,\ntracked live';

  @override
  String get onboarding2Text =>
      'See who has paid, who is late and how much is left to collect for the current turn. Penalties are calculated automatically.';

  @override
  String get onboarding3Title => 'Members declare,\nyou approve';

  @override
  String get onboarding3Text =>
      'Each member reports their payment with a proof, from their phone. The administrator checks and approves in one tap.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingHaveCode => 'I received an invitation code';

  @override
  String get onboardingCircleCaption => 'Turn 5 · Aïcha receives the pot';

  @override
  String get onboardingCollectOverline => 'COLLECTION · TURN 3';

  @override
  String get onboardingDeclaredPayment => 'declared a payment';

  @override
  String get onboardingMobileMoneyReceipt => 'Mobile Money receipt attached';

  @override
  String get errorAlreadyMember => 'You\'re already a member of this group.';

  @override
  String get errorForbidden =>
      'This action is reserved for the group\'s committee.';

  @override
  String get errorDeclarationNotPending =>
      'This declaration has already been handled.';

  @override
  String get errorTurnAlreadyPaid =>
      'A turn that\'s already been paid out can\'t be moved.';

  @override
  String get errorLastOwner => 'The group must keep at least one owner.';

  @override
  String get errorNamesQuotaReached =>
      'All the names planned for the tontine are already assigned.';

  @override
  String get errorServerNotConfigured =>
      'The app isn\'t connected to its server. Please contact support.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirm your address first: open the link we emailed you.';

  @override
  String verifyBodyLink(String email) {
    return 'A confirmation link has been sent to $email. Open it on this phone to go straight into the app, or sign in afterwards.';
  }

  @override
  String get verifyDoneSignIn => 'I\'ve confirmed, sign me in';

  @override
  String get roleOwner => 'Owner';

  @override
  String get rolePresident => 'President';

  @override
  String get roleTreasurer => 'Treasurer';

  @override
  String get roleAuditor => 'Auditor';

  @override
  String get roleMember => 'Member';

  @override
  String get groupsTitle => 'My groups';

  @override
  String get groupsSubtitle => 'Tap a group to open it.';

  @override
  String get groupsCurrent => 'Current';

  @override
  String get groupsJoinWithCode => 'Join with a code';

  @override
  String get groupsSwitch => 'Switch group';

  @override
  String get settingsMyGroups => 'My groups';

  @override
  String settingsMyGroupsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups · switch, create or join',
      one: '1 group · create or join another',
    );
    return '$_temp0';
  }

  @override
  String get loginContinueWithApple => 'Continue with Apple';

  @override
  String get newPasswordTitle => 'Choose a new password';

  @override
  String get newPasswordSubmit => 'Save the password';

  @override
  String get newPasswordSaved => 'Password changed.';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Permanent. Your records stay in the groups, anonymised.';

  @override
  String get settingsDeleteAccountTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountMessage =>
      'Your account and contact details will be erased. Contributions and history stay in your groups, without your account, so the other members\' records stay correct. A group where you\'re the only member will be deleted. This can\'t be undone.';

  @override
  String get settingsDeleteAccountConfirm => 'Delete permanently';

  @override
  String get errorTransferOwnershipRequired =>
      'You\'re the only owner of a group: make someone else an owner before deleting your account.';

  @override
  String get errorInvalidPhone =>
      'This isn\'t a valid Cameroonian mobile number.';

  @override
  String get errorNotAShop => 'This group isn\'t a shop.';

  @override
  String get commonEdit => 'Edit';

  @override
  String get groupTypeTontine => 'Tontine';

  @override
  String get groupTypeSavings => 'Savings fund';

  @override
  String get groupTypeShop => 'Shop';

  @override
  String get groupsOpenShop => 'Open a shop';

  @override
  String get welcomeShopTitle => 'Open my shop';

  @override
  String get welcomeShopDescription =>
      'Sell on instalments, get paid on Mobile Money.';

  @override
  String get categoryAppliances => 'Appliances';

  @override
  String get categoryPhones => 'Phones';

  @override
  String get categoryFashion => 'Fashion & beauty';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryBuilding => 'Building materials';

  @override
  String get categoryServices => 'Services';

  @override
  String get categoryOther => 'Other';

  @override
  String get operatorMtn => 'MTN MoMo';

  @override
  String get operatorOrange => 'Orange Money';

  @override
  String get shopCreateTitle => 'Open my shop';

  @override
  String get shopStepIdentity => 'Your shop';

  @override
  String get shopStepIdentitySubtitle =>
      'Its name and what you sell: this is what your customers will see.';

  @override
  String get shopStepContact => 'Where to find you';

  @override
  String get shopStepContactSubtitle =>
      'Customers will know where you are and who to call.';

  @override
  String get shopStepPayout => 'Getting paid';

  @override
  String get shopStepPayoutSubtitle =>
      'The Mobile Money account where your customers\' payments arrive.';

  @override
  String get shopStepReview => 'All set?';

  @override
  String get shopStepReviewSubtitle =>
      'Check before opening. You can change everything later.';

  @override
  String get shopFieldName => 'Shop name';

  @override
  String get shopFieldNameHint => 'e.g. Akwa Electronics';

  @override
  String get shopFieldCategory => 'What you sell';

  @override
  String get shopFieldTown => 'Town';

  @override
  String get shopFieldTownHint => 'e.g. Douala';

  @override
  String get shopFieldContactPhone => 'Shop phone number';

  @override
  String get shopFieldContactPhoneHelp => 'The number your customers can call.';

  @override
  String get shopFieldDescription => 'Description (optional)';

  @override
  String get shopFieldDescriptionHint =>
      'e.g. TVs and fridges, delivery anywhere in Douala.';

  @override
  String get shopFieldOperator => 'Operator';

  @override
  String get shopFieldPayoutPhone => 'Mobile Money number';

  @override
  String get shopFieldHolder => 'Account holder name';

  @override
  String get shopFieldHolderHelp =>
      'As registered with the operator: customers see it when they pay.';

  @override
  String get shopUseContactPhone => 'Use the shop\'s number';

  @override
  String shopOperatorDetected(String operator) {
    return '$operator recognised from the number';
  }

  @override
  String get shopPayoutSkip => 'Add later';

  @override
  String get shopPayoutSkipHint =>
      'Without a payout account, customers can\'t pay online yet.';

  @override
  String get shopPayoutSecurity =>
      'Only the shop owner can change this account.';

  @override
  String get shopReviewPayoutLater => 'To add later';

  @override
  String get shopSubmit => 'Open my shop';

  @override
  String get shopErrorName => 'Use a name of at least 2 letters.';

  @override
  String get shopErrorCategory => 'Choose what you sell.';

  @override
  String get shopErrorTown => 'Enter your town.';

  @override
  String get shopErrorPhone =>
      '9 digits starting with 6, for example 677 12 34 56.';

  @override
  String get shopErrorHolder => 'Enter the account holder\'s name.';

  @override
  String get shopErrorOperator => 'Choose the operator.';

  @override
  String get shopSuccessTitle => 'Your shop is open';

  @override
  String shopSuccessMessage(String name) {
    return '$name is ready. A few more steps and your first customers can pay.';
  }

  @override
  String get shopSuccessCta => 'Go to my shop';

  @override
  String get shopHomeFirstSteps => 'First steps';

  @override
  String shopHomeProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get shopTaskOpened => 'Shop opened';

  @override
  String get shopTaskOpenedDescription =>
      'Your storefront exists: name, town and contact.';

  @override
  String get shopTaskPayout => 'Add your payout account';

  @override
  String get shopTaskPayoutDescription => 'To receive Mobile Money payments.';

  @override
  String get shopTaskProducts => 'Add your products';

  @override
  String get shopTaskProductsDescription =>
      'With their price and payment plan.';

  @override
  String get shopTaskCustomers => 'Invite your first customers';

  @override
  String get shopTaskCustomersDescription =>
      'They\'ll track their payments from their phone.';

  @override
  String get shopHomePayoutSection => 'Payouts';

  @override
  String get shopHomePayoutMissing => 'No payout account';

  @override
  String get shopHomePayoutMissingOwner => 'Add it so your customers can pay.';

  @override
  String get shopHomePayoutMissingOther => 'The owner needs to add it.';

  @override
  String get shopHomePayoutAdd => 'Add the account';

  @override
  String get shopHomeAboutSection => 'The shop';

  @override
  String get shopHomeContact => 'Contact';

  @override
  String get shopHomeNotFound => 'This shop is no longer available.';

  @override
  String get payoutTitle => 'Payout account';

  @override
  String get payoutSubtitle =>
      'Your customers\' payments arrive in this account.';

  @override
  String get payoutSave => 'Save account';

  @override
  String get payoutSaved => 'Payout account saved.';

  @override
  String get commonCopyNumber => 'Copy number';

  @override
  String get commonNumberCopied => 'Number copied.';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonLess => 'Less';

  @override
  String get commonMore => 'More';

  @override
  String get reasonRequired => 'Please give a reason.';

  @override
  String get welcomeBuyTitle => 'Buy on credit';

  @override
  String get welcomeBuyDescription =>
      'Pick a product from a shop and pay for it bit by bit.';

  @override
  String get groupsMarketSection => 'Shop';

  @override
  String get groupsExploreMarket => 'Explore the marketplace';

  @override
  String get marketTitle => 'Marketplace';

  @override
  String get marketHeadline => 'Buy now, pay bit by bit';

  @override
  String get marketSearchHint => 'Shop, city…';

  @override
  String get marketAllCategories => 'All';

  @override
  String get marketEmpty => 'No shop sells on credit yet.';

  @override
  String get marketNoResult => 'No shop matches your search.';

  @override
  String marketShopSummary(int count, String minPrice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0 · from $minPrice';
  }

  @override
  String marketProductsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get marketNoProducts => 'This shop has no products on sale right now.';

  @override
  String get marketBuyOnCredit => 'Buy on credit';

  @override
  String get escrowTitle => 'Protected payment';

  @override
  String get escrowExplanation =>
      'When you pay in the app, your money is held until you confirm you received the product. If the order is cancelled, you get it back.';

  @override
  String get paymentModeApp => 'In the app';

  @override
  String get paymentModeOffApp => 'Directly to the shop';

  @override
  String get periodicityWeekly => 'Weekly';

  @override
  String get periodicityMonthly => 'Monthly';

  @override
  String planWeekly(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks × $amount',
      one: '1 payment of $amount',
    );
    return '$_temp0';
  }

  @override
  String planMonthly(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months × $amount',
      one: '1 payment of $amount',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusRejected => 'Declined';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusActive => 'In progress';

  @override
  String get orderStatusPaid => 'Paid';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusDisputed => 'Problem reported';

  @override
  String get paymentStatusPending => 'To check';

  @override
  String get paymentStatusConfirmed => 'Confirmed';

  @override
  String get paymentStatusContested => 'Disputed';

  @override
  String get paymentStatusEscrow => 'Held';

  @override
  String get paymentStatusReleased => 'Paid out';

  @override
  String get paymentStatusRefunded => 'Refunded';

  @override
  String get purchaseSchedulePreview => 'Your payment plan';

  @override
  String purchaseInstallmentNumber(int number) {
    return 'Installment $number';
  }

  @override
  String purchaseInstallmentPartial(String amount) {
    return '$amount already paid';
  }

  @override
  String get purchaseFirstDueOnAcceptance => 'When accepted';

  @override
  String purchaseMoreInstallments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more installments',
      one: '+ 1 more installment',
    );
    return '$_temp0';
  }

  @override
  String get purchaseYourDetails => 'Your details';

  @override
  String get purchaseFullName => 'Full name';

  @override
  String get purchaseNameRequired => 'Enter your name (at least 2 characters).';

  @override
  String get purchasePhone => 'Phone';

  @override
  String get purchasePhoneHelp => 'The shop will call you on this number.';

  @override
  String get purchaseMessage => 'Message to the shop (optional)';

  @override
  String get purchaseMessageHint => 'Colour, size, preferred pick-up date…';

  @override
  String get purchaseSendRequest => 'Send request';

  @override
  String get purchaseRequestSent => 'Request sent to the shop.';

  @override
  String get purchasesTitle => 'My purchases';

  @override
  String get purchasesEmptyTitle => 'No purchases yet';

  @override
  String get purchasesEmpty =>
      'Find a product on the marketplace and pay for it in installments.';

  @override
  String get purchasesExplore => 'Explore the marketplace';

  @override
  String get purchasesToPay => 'To pay';

  @override
  String get purchasesWaiting => 'Waiting';

  @override
  String get purchasesDone => 'Finished';

  @override
  String get purchasesLeftToPay => 'Left to pay';

  @override
  String purchasesNextDue(String amount, String when, String product) {
    return 'Next installment: $amount $when · $product';
  }

  @override
  String get purchasesPaidTotal => 'Paid so far';

  @override
  String get purchasesInEscrow => 'Held for you';

  @override
  String get purchaseTitle => 'My purchase';

  @override
  String get purchaseNotFound => 'This order could not be found.';

  @override
  String purchasePaidOf(String paid, String total) {
    return '$paid of $total';
  }

  @override
  String purchaseRemaining(String amount) {
    return '$amount left';
  }

  @override
  String purchaseLate(String amount) {
    return 'Overdue: $amount';
  }

  @override
  String purchaseNextInstallment(String amount, String when) {
    return 'Next installment: $amount $when';
  }

  @override
  String get purchaseConfirmReceptionHint =>
      'Fully paid: confirm receipt once you have the product.';

  @override
  String get purchaseViewProof => 'View proof';

  @override
  String purchaseHeldInEscrow(String amount) {
    return '$amount held';
  }

  @override
  String purchaseBeingChecked(String amount) {
    return '$amount being checked';
  }

  @override
  String get purchasePlanSection => 'Payment plan';

  @override
  String purchasePaymentsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get purchaseShopContact => 'Shop';

  @override
  String purchaseRequestedOn(String date) {
    return 'Requested on $date';
  }

  @override
  String get purchasePendingTitle => 'Request sent';

  @override
  String purchasePendingMessage(String shop) {
    return '$shop needs to accept it before you start paying.';
  }

  @override
  String get purchaseWithdraw => 'Withdraw my request';

  @override
  String get purchaseWithdrawTitle => 'Withdraw the request?';

  @override
  String get purchaseWithdrawMessage =>
      'The shop will no longer see it. You can send another one.';

  @override
  String get purchaseWithdrawn => 'Request withdrawn.';

  @override
  String get purchaseRejectedTitle => 'Request declined';

  @override
  String get purchaseRejectedNoReason => 'The shop gave no reason.';

  @override
  String get purchaseCancelledTitle => 'Order cancelled';

  @override
  String get purchaseCancelledMessage => 'This order is no longer active.';

  @override
  String get purchaseRefunded =>
      'Payments made in the app have been refunded to you.';

  @override
  String get purchaseActiveMessage =>
      'Pay at your own pace: every payment, even partial, reduces what is left.';

  @override
  String get purchasePay => 'Pay an installment';

  @override
  String get purchaseAllDeclared =>
      'Everything left is already declared: the shop is checking your payments.';

  @override
  String get purchasePaidTitle => 'Fully paid';

  @override
  String purchasePaidWaitingHandover(String shop) {
    return '$shop is getting your product ready. Confirm receipt as soon as you have it: the held payment will then be released to the shop.';
  }

  @override
  String purchaseHandedOver(String date, String releaseDate) {
    return 'The shop says it handed you the product on $date. Unless you report a problem, the payment will be released to it from $releaseDate.';
  }

  @override
  String get purchaseConfirmReception => 'I received my product';

  @override
  String get purchaseConfirmReceptionTitle => 'Confirm receipt?';

  @override
  String purchaseConfirmReceptionMessage(String shop) {
    return 'The held payment will be released to $shop. Only confirm once you have the product in good condition.';
  }

  @override
  String get purchaseReceptionConfirmed => 'Receipt confirmed. Thank you.';

  @override
  String get purchaseDeliveredTitle => 'Product received';

  @override
  String purchaseDeliveredMessage(String date) {
    return 'Purchase completed on $date.';
  }

  @override
  String get purchaseReport => 'Report a problem';

  @override
  String get purchaseReportTitle => 'Report a problem';

  @override
  String get purchaseReportHint =>
      'Describe the problem: product missing, damaged, different…';

  @override
  String get purchaseReported =>
      'Problem reported: the held payment is frozen until it is resolved.';

  @override
  String get purchaseDisputeTitle => 'Problem reported';

  @override
  String get purchaseDisputeMessage =>
      'The held payment is frozen. Contact the shop; once the problem is solved, say so here.';

  @override
  String get purchaseResolveProblem => 'The problem is solved';

  @override
  String get purchaseProblemResolved => 'Noted: the order is back on track.';

  @override
  String get purchasePayTitle => 'Pay';

  @override
  String get purchaseNothingToPay => 'Nothing to pay on this order right now.';

  @override
  String purchaseRemainingToPay(String amount, String shop) {
    return 'Left to pay: $amount to $shop';
  }

  @override
  String get purchasePaymentMode => 'How are you paying?';

  @override
  String get purchaseRecommended => 'Recommended';

  @override
  String get purchaseModeAppDetail =>
      'Mobile Money from the app. The money stays protected until you receive the product.';

  @override
  String get purchaseModeOffAppDetail =>
      'You already paid in person or by transfer: attach the proof, the shop checks it.';

  @override
  String get purchaseAmount => 'Amount';

  @override
  String purchaseAmountTooHigh(String amount) {
    return 'At most $amount.';
  }

  @override
  String get purchasePayingNumber => 'Mobile Money number to charge';

  @override
  String get purchaseOperatorRequired => 'Choose the operator.';

  @override
  String get purchasePayNow => 'Pay now';

  @override
  String get purchasePayNowFootnote =>
      'You will approve the payment on your phone. It is held until you receive the product.';

  @override
  String get purchaseDeclarePayment => 'Send proof';

  @override
  String get purchaseDeclareFootnote =>
      'This payment counts as soon as the shop confirms it.';

  @override
  String purchasePaidInApp(String amount) {
    return '$amount paid and held.';
  }

  @override
  String get purchasePaymentDeclared =>
      'Payment sent to the shop for checking.';

  @override
  String get purchaseInAppUnavailable =>
      'In-app payment is not available yet. Pay the shop directly and send the proof.';

  @override
  String get shopHomeAllHandled => 'All clear';

  @override
  String shopHomeToHandle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to handle',
      one: '1 to handle',
    );
    return '$_temp0';
  }

  @override
  String get shopHomeListedTitle => 'Listed on the marketplace';

  @override
  String get shopHomeListedHint =>
      'Customers see your products on sale and can ask to buy them on credit.';

  @override
  String get shopHomeListed => 'Your shop is listed on the marketplace.';

  @override
  String get shopHomeUnlisted => 'Your shop is no longer listed.';

  @override
  String get shopProductsTitle => 'Products';

  @override
  String get shopProductsEmptyTitle => 'No products';

  @override
  String get shopProductsEmpty =>
      'Add what you sell on credit: customers can request it from the marketplace.';

  @override
  String get shopProductAdd => 'Add a product';

  @override
  String get shopProductHidden => 'Hidden';

  @override
  String get shopProductNew => 'New product';

  @override
  String get shopProductEdit => 'Edit product';

  @override
  String get shopProductName => 'Name';

  @override
  String get shopProductNameHint => 'E.g. 180 L fridge';

  @override
  String get shopProductNameRequired => 'Enter a name (at least 2 characters).';

  @override
  String get shopProductDescription => 'Description (optional)';

  @override
  String get shopProductPrice => 'Total price';

  @override
  String shopProductPriceRange(String min, String max) {
    return 'Between $min and $max.';
  }

  @override
  String get shopProductRhythm => 'Payment rhythm';

  @override
  String get shopProductInstallments => 'Number of installments';

  @override
  String get shopProductPlanPreviewEmpty => 'Enter the price to see the plan.';

  @override
  String get shopProductOnSale => 'On sale';

  @override
  String get shopProductOnSaleHint =>
      'When hidden, it no longer shows on the marketplace; ongoing orders continue.';

  @override
  String get shopProductCreate => 'Add product';

  @override
  String get shopProductCreated => 'Product added.';

  @override
  String get shopProductSaved => 'Product saved.';

  @override
  String get shopProductDeleteTitle => 'Delete this product?';

  @override
  String get shopProductDeleteMessage =>
      'It disappears from your catalogue. A product that has orders cannot be deleted: hide it instead.';

  @override
  String get shopProductDeleted => 'Product deleted.';

  @override
  String get shopOrdersTitle => 'Orders';

  @override
  String shopOrdersToHandle(int count) {
    return 'To handle ($count)';
  }

  @override
  String get shopOrdersActive => 'Active';

  @override
  String get shopOrdersClosed => 'Closed';

  @override
  String get shopOrdersNothingToHandle =>
      'Nothing to handle. New requests and payments to check show up here.';

  @override
  String get shopOrdersNoneActive => 'No active orders.';

  @override
  String get shopOrdersNoneClosed => 'No closed orders.';

  @override
  String get shopOrderReasonNew => 'New request: accept or decline';

  @override
  String get shopOrderReasonDispute => 'Problem reported by the customer';

  @override
  String shopOrderReasonCheck(String amount) {
    return '$amount to check';
  }

  @override
  String get shopOrderReasonHandover => 'Paid: hand over the product';

  @override
  String shopOrderLate(String amount) {
    return 'Overdue: $amount';
  }

  @override
  String get shopOrderTitle => 'Order';

  @override
  String get shopOrderCustomer => 'Customer';

  @override
  String shopOrderEscrowHeld(String amount) {
    return '$amount held, released on receipt.';
  }

  @override
  String get shopOrderNewTitle => 'New request';

  @override
  String get shopOrderNewMessage =>
      'Accepting starts the payment plan today. First check that the product is available.';

  @override
  String get shopOrderAccept => 'Accept';

  @override
  String get shopOrderAcceptTitle => 'Accept the request?';

  @override
  String shopOrderAcceptMessage(String customer, String plan) {
    return '$customer can start paying: $plan.';
  }

  @override
  String get shopOrderAccepted => 'Request accepted.';

  @override
  String get shopOrderReject => 'Decline';

  @override
  String get shopOrderRejectTitle => 'Decline the request';

  @override
  String get shopOrderRejectHint => 'Tell the customer why (out of stock…).';

  @override
  String get shopOrderRejected => 'Request declined.';

  @override
  String shopOrderNextDue(String amount, String when) {
    return 'Next installment: $amount $when';
  }

  @override
  String get shopOrderActiveMessage =>
      'The customer is paying installments. Payments to check will show up here.';

  @override
  String get shopOrderCheckBelow =>
      'A declared payment is waiting for your check, below.';

  @override
  String get shopOrderPaidTitle => 'Order paid';

  @override
  String get shopOrderPaidMessage =>
      'Hand the product to the customer, then record it here.';

  @override
  String get shopOrderHandover => 'I handed over the product';

  @override
  String get shopOrderHandoverTitle => 'Product handed over?';

  @override
  String shopOrderHandoverMessage(String customer) {
    return '$customer will be asked to confirm receipt. With no complaint within 7 days, you can release the held payment.';
  }

  @override
  String get shopOrderHandedOver => 'Handover recorded.';

  @override
  String get shopOrderWaitingConfirmationTitle =>
      'Waiting for the customer to confirm';

  @override
  String get shopOrderReleaseAllowed =>
      '7 days have passed with no complaint: you can release the payment.';

  @override
  String shopOrderReleaseFrom(String date) {
    return 'With no complaint, you can release the payment from $date.';
  }

  @override
  String get shopOrderRelease => 'Release the payment';

  @override
  String get shopOrderReleased => 'Payment released to your account.';

  @override
  String get shopOrderDisputeTitle => 'Problem reported';

  @override
  String get shopOrderDisputeMessage =>
      'The held payment is frozen. Contact the customer; they will lift the report once it is solved.';

  @override
  String get shopOrderDeliveredMessage => 'The customer confirmed receipt.';

  @override
  String get shopOrderClosedMessage => 'This order is closed.';

  @override
  String get shopOrderCancel => 'Cancel the order';

  @override
  String get shopOrderCancelTitle => 'Cancel the order';

  @override
  String get shopOrderCancelReasonHint => 'Reason shown to the customer';

  @override
  String get shopOrderCancelHint => 'The customer will be notified.';

  @override
  String shopOrderCancelRefundHint(String amount) {
    return '$amount paid in the app will be refunded to the customer.';
  }

  @override
  String get shopOrderCancelled => 'Order cancelled.';

  @override
  String get shopPaymentConfirm => 'Confirm';

  @override
  String shopPaymentConfirmed(String amount) {
    return '$amount confirmed.';
  }

  @override
  String get shopPaymentContest => 'Dispute';

  @override
  String get shopPaymentContestTitle => 'Dispute this payment';

  @override
  String get shopPaymentContestHint =>
      'E.g. nothing received, different amount…';

  @override
  String get shopPaymentContested => 'Payment disputed.';

  @override
  String get shopStatsTitle => 'Statistics';

  @override
  String get shopStatsThisMonth => 'Collected this month';

  @override
  String shopStatsVsLastMonth(String delta) {
    return '$delta vs last month';
  }

  @override
  String get shopStatsEscrow => 'Held';

  @override
  String get shopStatsPaidOut => 'Paid out';

  @override
  String get shopStatsOutstanding => 'Still to collect';

  @override
  String get shopStatsToCheck => 'Payments to check';

  @override
  String get shopStatsOrders => 'Active orders';

  @override
  String shopStatsOrdersDetail(int pending, int delivered) {
    return '$pending pending · $delivered delivered';
  }

  @override
  String get shopStatsAcceptance => 'Requests accepted';

  @override
  String shopStatsInAppShare(String share) {
    return '$share paid in the app';
  }

  @override
  String get shopStatsMonthly => 'Collections over 6 months';

  @override
  String get shopStatsChartLabel =>
      'Monthly collections, in the app and off the app';

  @override
  String get shopStatsMonth => 'Month';

  @override
  String get shopStatsTotal => 'Total';

  @override
  String get shopStatsTopProducts => 'Best-selling products';

  @override
  String shopStatsOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0';
  }

  @override
  String get errorAmountExceedsRemaining =>
      'This amount is more than what is left to pay.';

  @override
  String get errorDemoDisabled => 'Demo data is not enabled on this server.';

  @override
  String get errorInvalidAmount => 'Invalid amount.';

  @override
  String get errorInvalidOperator => 'Unsupported operator.';

  @override
  String get errorInvalidPaymentDate =>
      'The payment date cannot be in the future.';

  @override
  String get errorOpenOrders =>
      'You have ongoing purchases or orders: finish or cancel them first.';

  @override
  String get errorOrderAlreadyOpen =>
      'You already have an open order for this product.';

  @override
  String get errorOrderNotActive => 'This order is not being paid.';

  @override
  String get errorOrderNotDisputed => 'No problem is reported on this order.';

  @override
  String get errorOrderNotFound => 'This order could not be found.';

  @override
  String get errorOrderNotPaid => 'The order is not fully paid yet.';

  @override
  String get errorOrderNotPending => 'This request has already been answered.';

  @override
  String get errorOwnShop => 'You cannot buy from your own shop.';

  @override
  String get errorPaymentDeclined =>
      'The operator declined the payment. Check your balance and try again.';

  @override
  String get errorPaymentNotFound => 'This payment could not be found.';

  @override
  String get errorPaymentNotPending => 'This payment has already been checked.';

  @override
  String get errorPayoutAccountMissing => 'The shop has no payout account yet.';

  @override
  String get errorProductUnavailable => 'This product is no longer on sale.';

  @override
  String get errorProofRequired => 'Add a proof of payment.';

  @override
  String get errorProviderNotConfigured =>
      'In-app payment is not available yet.';

  @override
  String get errorRefundIncomplete =>
      'A refund did not go through. The cancellation is on hold; try again shortly.';

  @override
  String get errorReleaseNotYetAllowed => 'The payment cannot be released yet.';

  @override
  String get errorTooManyOpenOrders =>
      'You have too many ongoing purchases. Finish one before starting another.';

  @override
  String get errorProductHasOrders =>
      'This product already has orders: hide it instead of deleting it.';

  @override
  String get errorSecondApprovalRequired =>
      'A second committee member, or the beneficiary, must approve this payout.';

  @override
  String get errorTermsRequired => 'Accept the plan terms to continue.';

  @override
  String get errorAbandonNotAllowed =>
      'The order can only be abandoned after 3 unpaid installments.';

  @override
  String get errorPaymentPending =>
      'A payment is still being confirmed. Try again in a few minutes.';

  @override
  String get errorFeeNotDue => 'This late fee has already been handled.';

  @override
  String get errorInvalidPlan =>
      'This plan is not valid: at least 500 FCFA per installment, between 1 and 52 installments.';

  @override
  String get errorRescheduleNotPending => 'This proposal is no longer pending.';

  @override
  String get errorTurnClosed => 'This round is already closed.';

  @override
  String get errorPotEmpty =>
      'This round’s pot is empty: no contribution was paid in the app.';

  @override
  String get errorPayoutPending =>
      'A payout to your number is pending: you can change it afterwards.';

  @override
  String get errorPayoutNotPending => 'This payout is no longer pending.';

  @override
  String get errorPayoutAccountChanged =>
      'The beneficiary’s number changed since the payout was prepared. Cancel it and prepare it again.';

  @override
  String get errorTurnWithoutBeneficiary => 'This round has no beneficiary.';

  @override
  String get errorProviderUnavailable =>
      'The Mobile Money service is not responding. Try again shortly.';

  @override
  String get errorPayoutFailed =>
      'Sending the money failed. Nothing was debited; try again.';

  @override
  String get errorInvalidRequest =>
      'Invalid request. Reload the page and try again.';

  @override
  String get paymentModeCash => 'Cash';

  @override
  String receiptNumber(String numero) {
    return 'Receipt no. $numero';
  }

  @override
  String get receiptShare => 'Share the receipt';

  @override
  String get photoAdd => 'Add a photo';

  @override
  String get planTermsTitle => 'Plan terms';

  @override
  String get planTermsDeposit => 'Deposit';

  @override
  String planTermsDepositText(String montant) {
    return '$montant to pay first, on the plan’s first date.';
  }

  @override
  String get planTermsLateFee => 'Late payment';

  @override
  String planTermsLateFeeValue(String montant, int jours) {
    return 'A $montant fee per installment paid more than $jours days after its date.';
  }

  @override
  String get planTermsNoLateFee => 'No late fee.';

  @override
  String get planTermsCancellation => 'If the purchase is abandoned';

  @override
  String planTermsAcceptedOn(String date) {
    return 'Terms accepted on $date';
  }

  @override
  String get policyFullRefund => 'Full refund';

  @override
  String get policyRefundMinusFee => 'Refund minus a fee';

  @override
  String get policyCredit => 'Store credit';

  @override
  String get policyFullRefundText => 'Everything paid is returned.';

  @override
  String policyRefundMinusFeeText(int pourcentage) {
    return 'What was paid is returned, minus a $pourcentage% fee kept by the shop.';
  }

  @override
  String get policyCreditText =>
      'No money is returned: the amount paid becomes store credit at the shop.';

  @override
  String get feeStatusDue => 'Due';

  @override
  String get feeStatusContested => 'Contested';

  @override
  String get feeStatusWaived => 'Waived';

  @override
  String feeInstallment(int numero) {
    return 'Late on installment $numero';
  }

  @override
  String feeClientReason(String motif) {
    return 'Customer: $motif';
  }

  @override
  String feeShopAnswer(String reponse) {
    return 'Shop: $reponse';
  }

  @override
  String get shopProductPhoto => 'Photo (optional)';

  @override
  String shopProductInstallmentTooSmall(String montant) {
    return 'The deposit must leave at least $montant per installment.';
  }

  @override
  String planWithDeposit(String acompte, String plan) {
    return '$acompte deposit, then $plan';
  }

  @override
  String get shopProductTermsHint =>
      'Customers see and accept them before buying. They then apply to their order, even if you change them later.';

  @override
  String get shopProductDeposit => 'Deposit (optional)';

  @override
  String get shopProductDepositHint =>
      'Paid first; the rest is spread over the installments.';

  @override
  String get shopProductLateFee => 'Late fee (optional)';

  @override
  String get shopProductLateFeeHint =>
      'Per late installment. The customer can contest it.';

  @override
  String get shopProductGraceDays => 'Grace period';

  @override
  String get shopProductCancellationFee => 'Fee kept';

  @override
  String get purchaseAcceptTerms =>
      'I have read and accept these terms and the payment plan.';

  @override
  String get docShop => 'Shop';

  @override
  String get docCustomer => 'Customer';

  @override
  String get docProduct => 'Product';

  @override
  String get docAmount => 'Amount';

  @override
  String get docDate => 'Date';

  @override
  String get docMode => 'Payment method';

  @override
  String get docReference => 'Reference';

  @override
  String get docNote => 'Note';

  @override
  String get docTotalPaid => 'Paid to date';

  @override
  String get docReceipt => 'Payment receipt';

  @override
  String get docReceiptShort => 'Receipt';

  @override
  String get docPrice => 'Price';

  @override
  String get docLateFees => 'Late fees';

  @override
  String get docTermsAccepted => 'Terms accepted on';

  @override
  String get docStatus => 'Status';

  @override
  String get docRemaining => 'Remaining';

  @override
  String get docAttestation => 'Payment certificate';

  @override
  String docAttestationText(String client, String montant, String produit) {
    return '$client has paid $montant for “$produit”.';
  }

  @override
  String docMonthlyStatement(String mois) {
    return 'Statement for $mois';
  }

  @override
  String get docCollectedApp => 'Collected in the app';

  @override
  String get docCollectedDeclared => 'Paid directly (proof confirmed)';

  @override
  String get docCollectedCash => 'Cash recorded';

  @override
  String get docTotal => 'Total collected';

  @override
  String get docStillInEscrow => 'Of which still in escrow';

  @override
  String get docRefunded => 'Refunded to customers';

  @override
  String get docPaymentsCount => 'Number of payments';

  @override
  String get docFingerprint => 'SHA-256 fingerprint of the content';

  @override
  String get docFingerprintHelp =>
      'Recomputed from DjanguiBook, it proves this document has not been altered.';

  @override
  String get docAttestationButton => 'Payment certificate (PDF)';

  @override
  String get docError => 'The document could not be created. Try again.';

  @override
  String get rescheduleAccepted => 'New plan accepted.';

  @override
  String get rescheduleRefused =>
      'Proposal declined: the current plan continues.';

  @override
  String get rescheduleProposedTitle => 'The shop proposes a new plan';

  @override
  String rescheduleProposedText(String reste, String plan, String date) {
    return '$reste is left to pay: $plan, starting $date.';
  }

  @override
  String get rescheduleAccept => 'Accept';

  @override
  String get rescheduleRefuse => 'Decline';

  @override
  String get feesSection => 'Late fees';

  @override
  String get feeContest => 'Contest';

  @override
  String get feeContestTitle => 'Contest this late fee?';

  @override
  String get feeContestHint =>
      'Explain why (paid on time, agreement with the shop…)';

  @override
  String get feeContested => 'Your objection was sent to the shop.';

  @override
  String purchaseProviderPending(String montant) {
    return '$montant being confirmed on your phone';
  }

  @override
  String get purchaseProviderPendingHint =>
      'A payment is waiting for your Mobile Money approval. It will appear as soon as it is confirmed.';

  @override
  String purchaseFeesIncluded(String montant) {
    return 'Including $montant in late fees';
  }

  @override
  String get saleAcceptTitle => 'Accept this purchase?';

  @override
  String saleAcceptMessage(String boutique) {
    return 'You accept $boutique’s plan and terms. You can then pay your installments here.';
  }

  @override
  String get saleAccept => 'Accept the purchase';

  @override
  String get saleAccepted =>
      'Purchase accepted. Your payment plan starts today.';

  @override
  String get saleDecline => 'Decline';

  @override
  String saleProposedTitle(String boutique) {
    return '$boutique offers you this purchase on credit';
  }

  @override
  String get saleProposedMessage =>
      'Read the plan and terms, then accept to start paying.';

  @override
  String get abandonTitle => 'Abandon the purchase?';

  @override
  String get abandonHint => 'Tell the shop why';

  @override
  String get abandonConfirm => 'Abandon';

  @override
  String get abandonDone =>
      'Purchase abandoned. The accepted terms were applied.';

  @override
  String get abandonButton => 'Abandon the purchase';

  @override
  String get abandonedTitle => 'Purchase abandoned';

  @override
  String get abandonPreviewIntro => 'Under the accepted terms:';

  @override
  String abandonRefundApp(String montant) {
    return '$montant is returned to your Mobile Money number.';
  }

  @override
  String abandonShopRefundApp(String montant) {
    return '$montant is returned to the customer’s number.';
  }

  @override
  String abandonFeeKept(String montant) {
    return '$montant in fees goes to the shop.';
  }

  @override
  String abandonRefundByShop(String montant) {
    return '$montant, paid directly, must be returned to you by the shop.';
  }

  @override
  String abandonShopMustRefund(String montant) {
    return 'You must return $montant (paid directly) to the customer.';
  }

  @override
  String abandonCredit(String montant) {
    return '$montant becomes store credit at the shop.';
  }

  @override
  String get abandonNothingPaid =>
      'Nothing has been paid yet: the purchase simply stops.';

  @override
  String get handoverViewPhoto => 'See the handover photo';

  @override
  String disputeShopAnswer(String reponse) {
    return 'Shop’s answer: $reponse';
  }

  @override
  String paymentApproveOnPhone(String montant) {
    return 'Approve the $montant payment on your phone: it will appear as soon as it is confirmed.';
  }

  @override
  String payChipNext(String montant) {
    return 'Installment · $montant';
  }

  @override
  String payChipPayOff(String montant) {
    return 'Pay it all off · $montant';
  }

  @override
  String get receiptSendWhatsapp => 'Send via WhatsApp';

  @override
  String receiptWhatsappText(
    String numero,
    String boutique,
    String montant,
    String date,
    String produit,
    String paye,
    String du,
  ) {
    return 'Receipt no. $numero — $boutique\nAmount received: $montant, on $date\nPurchase: $produit\nPaid to date: $paye of $du\nThank you!';
  }

  @override
  String get whatsappUnavailable =>
      'WhatsApp could not be opened on this device.';

  @override
  String saleLinkWhatsappText(String boutique, String produit, String url) {
    return 'Hello, $boutique offers you “$produit” on credit. See the plan and accept it here: $url';
  }

  @override
  String payLinkWhatsappText(String produit, String reste, String url) {
    return 'Hello, $reste is left to pay for “$produit”. Pay with Mobile Money here: $url';
  }

  @override
  String get saleLinkCopied =>
      'Link copied: paste it into a message to the customer.';

  @override
  String saleCreatedOn(String date) {
    return 'Sale created on $date';
  }

  @override
  String get saleWithdrawTitle => 'Withdraw this sale?';

  @override
  String saleWithdrawMessage(String client) {
    return '$client will no longer be able to accept it.';
  }

  @override
  String get saleWithdraw => 'Withdraw the sale';

  @override
  String get saleWithdrawn => 'Sale withdrawn.';

  @override
  String saleWaitingTitle(String client) {
    return 'Waiting for $client to accept';
  }

  @override
  String get saleWaitingMessage =>
      'Send them the link: they see the plan and terms, accept them, then pay their installments — with or without the app.';

  @override
  String get saleSendLink => 'Send the link via WhatsApp';

  @override
  String get disputeAnswerTitle => 'Answer the customer';

  @override
  String get disputeAnswerHint => 'What you propose to fix the problem';

  @override
  String get disputeAnswer => 'Answer';

  @override
  String get disputeAnswerAgain => 'Add to your answer';

  @override
  String get disputeAnswered => 'Answer sent to the customer.';

  @override
  String disputeYourAnswer(String reponse) {
    return 'Your answer: $reponse';
  }

  @override
  String cashRecorded(String montant) {
    return '$montant in cash recorded.';
  }

  @override
  String get rescheduleSent => 'New plan proposed to the customer.';

  @override
  String get shopAbandonTitle => 'Record the abandonment?';

  @override
  String get shopAbandonHint => 'What happened (reminders, messages…)';

  @override
  String get shopAbandonConfirm => 'Record the abandonment';

  @override
  String get shopAbandonDone =>
      'Abandonment recorded. The accepted terms were applied.';

  @override
  String shopAbandonButton(int nombre) {
    return 'Record abandonment ($nombre unpaid installments)';
  }

  @override
  String get shopAbandonedByShop => 'Abandonment recorded by the shop';

  @override
  String get shopAbandonedByClient => 'Abandoned by the customer';

  @override
  String rescheduleWaiting(String plan) {
    return 'New plan proposed ($plan): waiting for the customer’s answer.';
  }

  @override
  String get cashRecord => 'Record a cash payment';

  @override
  String get payLinkSend => 'Payment link';

  @override
  String get rescheduleButton => 'New plan';

  @override
  String get feeKeepTitle => 'Keep the late fee?';

  @override
  String get feeKeepHint => 'Tell the customer why it stands';

  @override
  String get feeKeep => 'Keep';

  @override
  String get feeKept => 'Late fee kept.';

  @override
  String get feeWaive => 'Waive';

  @override
  String get feeWaived => 'Late fee waived.';

  @override
  String cashRecordTitle(String client) {
    return 'Cash received from $client';
  }

  @override
  String get cashNote => 'Note (optional)';

  @override
  String get cashNoteHint => 'E.g.: paid by her brother';

  @override
  String get cashReceiptHint =>
      'A numbered receipt is created: you can send it via WhatsApp.';

  @override
  String get rescheduleTitle => 'Propose a new plan';

  @override
  String get rescheduleSend => 'Propose to the customer';

  @override
  String rescheduleIntro(String reste) {
    return 'The remaining $reste is spread again. The customer accepts or declines; if they decline, the current plan continues.';
  }

  @override
  String get rescheduleFirstDate => 'First installment';

  @override
  String get rescheduleNote => 'Message to the customer (optional)';

  @override
  String get rescheduleNoteHint => 'E.g.: as agreed on the phone';

  @override
  String get rescheduleHint => 'No deposit; late fees already due remain due.';

  @override
  String get handoverPhoto => 'Handover photo (optional)';

  @override
  String get handoverPhotoHint =>
      'The customer will see it: it protects both sides if there is a disagreement.';

  @override
  String get saleNew => 'New sale';

  @override
  String get saleProductRequired => 'Choose the product sold.';

  @override
  String get saleNoProduct =>
      'First add a product to your catalogue: the sale uses its price, plan and terms.';

  @override
  String get saleIntro =>
      'For a customer in your shop, with or without the app. They get a link via WhatsApp: they accept the plan there, then pay their installments with Mobile Money.';

  @override
  String get saleProduct => 'Product';

  @override
  String get saleCustomer => 'Customer';

  @override
  String get salePhoneHelp =>
      'The payment link is sent to this WhatsApp number.';

  @override
  String get saleCreate => 'Create the sale and send the link';

  @override
  String get saleCreateFootnote =>
      'Nothing is owed until the customer accepts.';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get linkNotFound =>
      'This payment link does not exist or is no longer valid. Ask the shop for a new link.';

  @override
  String get linkPaidOff =>
      'Everything is paid. The shop will hand over the product.';

  @override
  String get linkClosed => 'This purchase is closed.';

  @override
  String linkGreeting(String client) {
    return 'Hello $client';
  }

  @override
  String get linkRemaining => 'left to pay';

  @override
  String get linkPayTitle => 'Pay with Mobile Money';

  @override
  String get linkPayUnavailable =>
      'Online payment is not open yet. Pay the shop directly: they will record your payment.';

  @override
  String get linkCreateAccountHint =>
      'With a DjanguiBook account, you get due-date reminders, your receipts and your payment certificate.';

  @override
  String get linkCreateAccount => 'Create my account';

  @override
  String get linkFollowInApp => 'Add to my purchases';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmptyTitle => 'Nothing new';

  @override
  String get notificationsEmpty =>
      'Due-date reminders, payments and shop replies show up here.';

  @override
  String get notifRequestAccepted => 'Your purchase request was accepted';

  @override
  String get notifRequestRejected => 'Your purchase request was declined';

  @override
  String get notifOrderCancelled => 'Purchase cancelled';

  @override
  String get notifPurchasePaidOff => 'Purchase fully paid';

  @override
  String get notifHandedOver => 'The shop handed over the product';

  @override
  String get notifProblemAnswered => 'The shop answered your complaint';

  @override
  String get notifPaymentRecorded => 'Payment recorded by the shop';

  @override
  String get notifPaymentContested => 'Payment contested by the shop';

  @override
  String get notifPaymentConfirmed => 'Payment confirmed';

  @override
  String get notifLateFee => 'Late fee applied';

  @override
  String get notifLateFeeWaived => 'Late fee waived';

  @override
  String get notifLateFeeKept => 'Late fee kept';

  @override
  String get notifRescheduleProposed => 'New plan proposed';

  @override
  String get notifDueSoon => 'Installment due in 3 days';

  @override
  String get notifDueToday => 'Installment due today';

  @override
  String get notifLate => 'Installment overdue';

  @override
  String get notifNewRequest => 'New purchase request';

  @override
  String get notifSaleAccepted => 'Sale accepted by the customer';

  @override
  String get notifCustomerAbandoned => 'Purchase abandoned by the customer';

  @override
  String get notifProblemReported => 'Problem reported by a customer';

  @override
  String get notifOrderPaidOff => 'Order paid off: hand over the product';

  @override
  String get notifReceptionConfirmed => 'Receipt confirmed: money released';

  @override
  String get notifPaymentToCheck => 'Payment to check';

  @override
  String get notifPaymentReceived => 'Payment received in the app';

  @override
  String get notifLateFeeContested => 'Late fee contested by a customer';

  @override
  String get notifRescheduleAccepted => 'New plan accepted by the customer';

  @override
  String get notifRescheduleRefused => 'New plan declined by the customer';

  @override
  String get notifCustomerLate => 'Customer behind on payments';

  @override
  String get notifPayoutPrepared => 'Pot payout to approve';

  @override
  String get notifPayoutDone => 'Pot paid out';

  @override
  String get notifGeneric => 'New activity';

  @override
  String get contribPayMobileMoney => 'Pay with Mobile Money';

  @override
  String get contribMobileMoneyUnavailable =>
      'Mobile Money payment is not open yet for this tontine. Declare your payment with a proof.';

  @override
  String get contribNothingToPay =>
      'Nothing to pay for this name in the current round.';

  @override
  String get potTitle => 'Pot';

  @override
  String get potEmpty => 'No contribution has been paid in the app yet.';

  @override
  String get potPayouts => 'Payouts';

  @override
  String get potNoPayout => 'No payout yet.';

  @override
  String get potTwoApprovalsRule =>
      'A committee member prepares the payout; a second committee member, or the beneficiary, approves it. The money then goes to the beneficiary’s number.';

  @override
  String potTurn(int position, String nom) {
    return 'Round $position · $nom';
  }

  @override
  String get potCurrentTurn => 'Current';

  @override
  String get potAvailable => 'available to pay out';

  @override
  String potCollected(String montant) {
    return 'Collected: $montant';
  }

  @override
  String potPending(String montant) {
    return 'To approve: $montant';
  }

  @override
  String get potPreparePayout => 'Prepare the payout';

  @override
  String get potPrepareTitle => 'Prepare the payout?';

  @override
  String potPrepareMessage(String montant, String nom) {
    return '$montant will be paid to the holders of “$nom”, on their payout number, after a second approval.';
  }

  @override
  String get potPrepared => 'Payout prepared: it awaits a second approval.';

  @override
  String get potPayoutPending => 'To approve';

  @override
  String get potPayoutDone => 'Paid out';

  @override
  String get potPayoutCancelled => 'Cancelled';

  @override
  String get potPayoutCancelledDone => 'Payout cancelled.';

  @override
  String get potApproveTitle => 'Approve and send?';

  @override
  String potApproveMessage(String montant, String beneficiaire, String numero) {
    return '$montant goes now to $beneficiaire ($numero). This cannot be undone.';
  }

  @override
  String get potApprove => 'Approve and send';

  @override
  String get potApproved => 'Money sent to the beneficiary.';

  @override
  String get potWaitingSecondApproval =>
      'Waiting for another committee member or the beneficiary to approve.';

  @override
  String get potMyNumber => 'My payout number';

  @override
  String get potMyNumberMissing =>
      'Add the Mobile Money number to receive your pot.';

  @override
  String get potMyNumberHint =>
      'When your round comes, the pot is paid to this number.';

  @override
  String get potMyNumberSaved => 'Payout number saved.';

  @override
  String get potMyNumberRemove => 'Remove my number';

  @override
  String potToApprove(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre payouts to approve',
      one: '1 payout to approve',
    );
    return '$_temp0';
  }

  @override
  String get shopStatementButton => 'Monthly statement (PDF)';

  @override
  String get shopStatementPickMonth => 'Which month?';

  @override
  String get shopStatementHelp =>
      'Payments collected that month, by method, with a SHA-256 fingerprint.';

  @override
  String get navSectionGroup => 'This group';

  @override
  String get navSwitchGroup => 'Switch group';

  @override
  String get navNoGroup => 'Marketplace customer';

  @override
  String get navAccount => 'My account';

  @override
  String get landingNavTontines => 'Tontines';

  @override
  String get landingNavShops => 'Shops';

  @override
  String get landingNavSecurity => 'Security';

  @override
  String get landingSignIn => 'Sign in';

  @override
  String get landingCreateAccount => 'Create an account';

  @override
  String get landingEyebrow => 'Tontines · Credit sales · Mobile Money';

  @override
  String get landingHeroTitle =>
      'Your tontine and your credit sales, tracked to the last franc.';

  @override
  String get landingHeroText =>
      'Contributions, turns, payment claims, your customers’ instalment plans: the whole group sees the same thing, and money paid in the app waits in escrow until it is handed over.';

  @override
  String get landingHaveCode => 'I have an invitation code';

  @override
  String get landingTrustMomo => 'MTN MoMo and Orange Money';

  @override
  String get landingTrustEscrow => 'Money held in escrow until handover';

  @override
  String get landingTrustReceipt => 'A numbered receipt for every payment';

  @override
  String get landingTontineOverline => 'For tontines';

  @override
  String get landingTontineTitle =>
      'The circle turns, and everyone knows where they stand.';

  @override
  String get landingTontineText =>
      'The committee follows each turn’s collection live; every member sees what they owe, and when they receive.';

  @override
  String get landingTontinePoint1 =>
      'Schedule generated, turns assigned by name';

  @override
  String get landingTontinePoint2 =>
      '“I’ve paid” with proof, approved by the committee';

  @override
  String get landingTontinePoint3 =>
      'Mobile Money pot, payout with two approvals';

  @override
  String get landingShopOverline => 'For shops';

  @override
  String get landingShopTitle =>
      'Sell on credit, without a notebook or awkward reminders.';

  @override
  String get landingShopText =>
      'Set the deposit and instalments, send the payment link on WhatsApp: the customer accepts the plan and pays from their phone, even without an account.';

  @override
  String get landingShopPoint1 => 'Payment plan accepted by the customer';

  @override
  String get landingShopPoint2 =>
      'Disputable late fees, rescheduling in one step';

  @override
  String get landingShopPoint3 => 'Monthly PDF statement for your books';

  @override
  String get landingStepsOverline => 'How it works';

  @override
  String get landingStepsTitle => 'Three steps, no training.';

  @override
  String get landingStep1Title => 'Create your group';

  @override
  String get landingStep1Text => 'A tontine or a shop, in two minutes.';

  @override
  String get landingStep2Title => 'Invite with a code';

  @override
  String get landingStep2Text =>
      'Share the code on WhatsApp; everyone joins from their phone or the web.';

  @override
  String get landingStep3Title => 'Track every franc';

  @override
  String get landingStep3Text =>
      'Contributions, payments and receipts in one place, for everyone.';

  @override
  String get landingSecurityOverline => 'Security';

  @override
  String get landingSecurityTitle =>
      'Other people’s money deserves strict rules.';

  @override
  String get landingSecurity1Title => 'Escrow';

  @override
  String get landingSecurity1Text =>
      'A payment made in the app waits for handover confirmation before it reaches the shop.';

  @override
  String get landingSecurity2Title => 'Proof required';

  @override
  String get landingSecurity2Text =>
      'A cash or off-app payment needs proof and the committee’s approval.';

  @override
  String get landingSecurity3Title => 'Isolated data';

  @override
  String get landingSecurity3Text =>
      'Each group only sees its own members, orders and payments.';

  @override
  String get landingSecurity4Title => 'Never twice';

  @override
  String get landingSecurity4Text =>
      'Every payment carries a unique key: a double click never charges twice.';

  @override
  String get landingCtaTitle => 'Set up your group before the next meeting.';

  @override
  String get landingCtaText =>
      'Create an account, invite the committee, and the next collection happens in the app.';

  @override
  String get landingFooterTagline =>
      'Tontines and credit sales, in Cameroon and beyond.';

  @override
  String landingFooterRights(int annee) {
    return '© $annee DjanguiBook';
  }

  @override
  String get landingOtherLanguage => 'Français';

  @override
  String get landingMockPlan => 'Two-door fridge';

  @override
  String get landingMockDeposit => 'Deposit';

  @override
  String landingMockInstalment(int numero) {
    return 'Instalment $numero';
  }

  @override
  String get landingMockLinkSent => 'Link sent on WhatsApp';

  @override
  String get landingMockAccepted => 'Plan accepted';

  @override
  String get paymentModeSimulatedTitle => 'Simulated payments';

  @override
  String get paymentModeSimulatedBody =>
      'No money moves. A number ending in 0000 is declined; one ending in 1111 stays pending, then succeeds.';

  @override
  String get paymentModeLiveTitle => 'Real Mobile Money';

  @override
  String get paymentModeLiveBody =>
      'MeSomb in production: the paying account is really charged. Test with a small amount.';

  @override
  String get paymentModeTestAppTitle => 'MeSomb, test application';

  @override
  String get paymentModeTestAppBody =>
      'Payments go through MeSomb, whose application is not in production yet.';

  @override
  String get paymentModeMisconfiguredTitle => 'MeSomb keys rejected';

  @override
  String get paymentModeMisconfiguredBody =>
      'Check the Edge Function\'s MESOMB_* secrets.';

  @override
  String get paymentModeUnreachableTitle => 'MeSomb is not responding';

  @override
  String get paymentModeUnreachableBody => 'Payments may fail for now.';

  @override
  String get paymentModeNoneTitle => 'No payment provider';

  @override
  String get paymentModeNoneBody =>
      'Neither PAIEMENTS_SIMULES nor the MeSomb keys are set: payment will be refused.';

  @override
  String get homeQuickDeclare => 'Declare';

  @override
  String get homeQuickInvite => 'Invite';

  @override
  String get homeToValidate => 'To approve';

  @override
  String get homeUpcomingTours => 'Upcoming rounds';

  @override
  String homeDueOn(String date) {
    return 'Payout on $date';
  }

  @override
  String homePotLine(String montant) {
    return 'Pot: $montant';
  }

  @override
  String get homeNextTour => 'Next round';

  @override
  String homePendingCount(int count) {
    return '$count pending';
  }

  @override
  String homeTourLine(int numero, String date) {
    return 'Round $numero · $date';
  }

  @override
  String homePlannedOn(String date) {
    return 'Planned for $date';
  }

  @override
  String get homeToursDone => 'rounds paid out';

  @override
  String homeTourOf(int numero, int total) {
    return 'ROUND $numero OF $total';
  }

  @override
  String homeBeneficiaryDue(String date) {
    return 'Beneficiary · payout planned on $date';
  }

  @override
  String get homeAvailablePot => 'Available pot';

  @override
  String get homeDeclarationsStat => 'Declarations';

  @override
  String get homeDeclareMine => 'Declare my contribution';

  @override
  String get homeInviteMember => 'Invite a member';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get commonValidate => 'Approve';

  @override
  String get commonRefuse => 'Decline';

  @override
  String get scheduleEdit => 'Edit';

  @override
  String get scheduleEditDone => 'Done';

  @override
  String scheduleNextPayout(String date, String nom) {
    return 'Next payout: $date to $nom';
  }

  @override
  String get scheduleHintIos =>
      'Tap “Edit”, then drag a round to change the order. Every member is notified of the change.';

  @override
  String get scheduleHintAndroid =>
      'Long-press, then drag to reorder the upcoming rounds.';

  @override
  String get scheduleHintDesktop =>
      'Drag an upcoming round\'s handle to change the order. Rounds already paid out are locked and every member is notified.';

  @override
  String get scheduleReorder => 'Reorder';

  @override
  String get scheduleExportPdf => 'Export PDF';

  @override
  String scheduleSurtitle(String groupe, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$groupe · $_temp0';
  }

  @override
  String get scheduleProgress => 'Progress';

  @override
  String scheduleProgressLine(int remis, int total, int pourcent) {
    return '$remis / $total rounds paid out · $pourcent%';
  }

  @override
  String scheduleTurnShort(int numero) {
    return 'R$numero';
  }

  @override
  String scheduleTurnShortCurrent(int numero) {
    return 'R$numero · current';
  }

  @override
  String get scheduleColTurn => 'Round';

  @override
  String get scheduleColBeneficiary => 'Beneficiary';

  @override
  String get scheduleColDate => 'Payout date';

  @override
  String get scheduleColContributions => 'Contributions';

  @override
  String get scheduleColStatus => 'Status';

  @override
  String get scheduleColOrder => 'Order';

  @override
  String get scheduleClosed => 'Closed';

  @override
  String scheduleDeclaredOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declared of $total',
      one: '1 declared of $total',
      zero: 'None declared of $total',
    );
    return '$_temp0';
  }

  @override
  String get docSchedule => 'Schedule';

  @override
  String get potCollectedLabel => 'Collected';

  @override
  String get potDeclaredLabel => 'Declared, pending';

  @override
  String get potPaidOutLabel => 'Paid out';

  @override
  String potAvailableOn(String date) {
    return 'available to pay out · $date';
  }

  @override
  String get potMyNumberWhere => 'Where to receive your pot';

  @override
  String get potSaveNumber => 'Save number';

  @override
  String get potHowTitle => 'How the money is paid out';

  @override
  String get potDoubleValidation => 'Two-step approval';

  @override
  String get potStep1Title => 'Approved contributions';

  @override
  String get potStep1Text => 'Approved declarations fill the pot';

  @override
  String get potStep2Title => 'Prepared by the committee';

  @override
  String get potStep2Text => 'A committee member prepares the payout';

  @override
  String get potStep3Title => 'Approved by a second person';

  @override
  String get potStep3Text =>
      'A second committee member, or the beneficiary, approves it';

  @override
  String get potStep4Title => 'Sent';

  @override
  String get potStep4Text =>
      'The money goes to the beneficiary\'s Mobile Money number';

  @override
  String get potOtherTurns => 'Other rounds to pay out';

  @override
  String marketTabProducts(int count) {
    return 'Equipment ($count)';
  }

  @override
  String marketTabShops(int count) {
    return 'Shops ($count)';
  }

  @override
  String marketProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No equipment',
    );
    return '$_temp0 · protected payment';
  }

  @override
  String get marketSortPriceUp => 'Price ↑';

  @override
  String get marketSortPriceDown => 'Price ↓';

  @override
  String get marketSortBy => 'Sort by';

  @override
  String marketCreditMonthly(int count, String amount) {
    return 'or $count × $amount/month';
  }

  @override
  String marketCreditWeekly(int count, String amount) {
    return 'or $count × $amount/wk';
  }

  @override
  String get marketPerMonth => 'per month';

  @override
  String get marketPerWeek => 'per week';

  @override
  String get marketSearchProductsHint => 'Equipment, shop, town…';

  @override
  String get marketColProduct => 'Equipment';

  @override
  String get marketColShop => 'Shop';

  @override
  String get marketColCash => 'Cash';

  @override
  String get marketColCredit => 'On credit';

  @override
  String get marketView => 'View';

  @override
  String get marketTry => 'Try:';

  @override
  String get marketProtected => 'Protected payment';

  @override
  String get marketNoProductResult => 'No equipment matches your search.';

  @override
  String get marketBannerText =>
      'All the equipment from partner shops, with a clear payment plan.';

  @override
  String settingsAppliesTo(String groupe) {
    return 'Applies to “$groupe”';
  }

  @override
  String get settingsAccountPayments => 'Account and payments';

  @override
  String get settingsPayoutNumber => 'Payout number';

  @override
  String get settingsPayoutNumberSubtitle =>
      'Mobile Money number to receive your pot';

  @override
  String get settingsToAdd => 'To add';

  @override
  String get settingsSession => 'Session and account';

  @override
  String settingsSignOutSubtitle(String email) {
    return 'You can sign back in with $email';
  }

  @override
  String get settingsLanguageAuto => 'Auto';

  @override
  String membersStatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'active members',
      one: 'active member',
    );
    return '$_temp0';
  }

  @override
  String get membersStatDeclared => 'have declared';

  @override
  String get membersStatReceived => 'have received';

  @override
  String membersFilterAll(int count) {
    return 'All · $count';
  }

  @override
  String membersFilterToRemind(int count) {
    return 'To remind · $count';
  }

  @override
  String get membersCurrentTurnSection => 'Current round';

  @override
  String get membersNextSection => 'Next beneficiaries';

  @override
  String get membersUpcomingSection => 'Upcoming';

  @override
  String get membersPastSection => 'Already paid out';

  @override
  String get membersWithoutTurn => 'No round';

  @override
  String membersTurnLine(int numero, String date) {
    return 'Round $numero · $date';
  }

  @override
  String get membersHasDeclared => 'has declared';

  @override
  String get membersBeneficiaryWord => 'beneficiary';

  @override
  String get membersReceived => 'Received';

  @override
  String membersTurnReceived(int numero) {
    return 'Round $numero · received';
  }

  @override
  String get membersRemind => 'Remind';

  @override
  String membersRemindMessage(String nom, int tour, String groupe) {
    return 'Hello $nom, a quick reminder: your contribution for round $tour of “$groupe” is due. You can declare it in DjanguiBook. Thank you!';
  }

  @override
  String get membersRemindNoWhatsapp => 'This member has no WhatsApp number.';

  @override
  String get membersRemindHint =>
      '“Remind” opens WhatsApp with a reminder ready to send.';

  @override
  String get membersStatActive => 'Active members';

  @override
  String membersStatContributions(int numero) {
    return 'Round $numero contributions';
  }

  @override
  String get membersStatDeclaredWord => 'declared';

  @override
  String membersStatToursPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds paid out',
      one: '1 round paid out',
      zero: 'no round paid out',
    );
    return '$_temp0';
  }

  @override
  String membersNamesPerMember(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names in total',
      one: '1 name in total',
    );
    return '$_temp0';
  }

  @override
  String get membersColTurn => 'Round';

  @override
  String get membersColMember => 'Member';

  @override
  String get membersColBenefit => 'Payout';

  @override
  String membersColContribution(int numero) {
    return 'Round $numero contribution';
  }

  @override
  String get membersColActions => 'Actions';

  @override
  String membersDeclaredPending(String montant) {
    return '$montant · pending';
  }

  @override
  String get membersNotDeclared => 'Not declared';

  @override
  String get membersContributionPaid => 'Paid';

  @override
  String get membersContributionPartial => 'Partial';

  @override
  String get membersNobodyToRemind => 'Everyone has paid for this turn.';

  @override
  String get declSurtitle => 'Payments members say they have made';

  @override
  String declTabPending(int count) {
    return 'Pending · $count';
  }

  @override
  String get declTabApproved => 'Approved';

  @override
  String get declTabRejected => 'Rejected';

  @override
  String declDeclaredOn(String date) {
    return 'Declared on $date';
  }

  @override
  String get declStepDeclared => 'Declared';

  @override
  String get declStepReview => 'Review';

  @override
  String get declStepPot => 'Pot';

  @override
  String declNotYetDeclared(int count, int numero) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members have not declared for round $numero yet.',
      one: '1 member has not declared for round $numero yet.',
    );
    return '$_temp0';
  }

  @override
  String get declRemindMembers => 'Remind members';

  @override
  String get declNoneInTab => 'Nothing here for now.';

  @override
  String declPanelTitle(int numero) {
    return 'Declaration · Round $numero';
  }

  @override
  String get declAwaitingReview => 'Awaiting review';

  @override
  String get declDeclaredBy => 'Declared by';

  @override
  String get declDateLabel => 'Payment date';

  @override
  String get declNameLabel => 'Name';

  @override
  String declTimelineDeclared(String nom) {
    return 'Declared by $nom';
  }

  @override
  String get declTimelineReview => 'Review by an office member';

  @override
  String declTimelinePot(int numero) {
    return 'Added to the round $numero pot';
  }

  @override
  String get declRejectNoteLabel => 'Reason, if you reject';

  @override
  String declRejectNoteHint(String nom) {
    return '$nom will see this message';
  }

  @override
  String get declApprovePayment => 'Approve the payment';

  @override
  String get declRejectEllipsis => 'Reject…';

  @override
  String get notifSectionNew => 'New';

  @override
  String get notifSectionEarlier => 'Earlier';

  @override
  String get notifSectionToHandle => 'To handle';

  @override
  String get notifSectionOlder => 'Older';

  @override
  String get notifSurtitle => 'All your groups and purchases';

  @override
  String get notifFilterAll => 'All';

  @override
  String notifFilterUnread(int count) {
    return 'Unread · $count';
  }

  @override
  String get notifFilterTontine => 'Savings group';

  @override
  String get notifFilterPurchases => 'Purchases';

  @override
  String get notifMarkAllReadLong => 'Mark all as read';

  @override
  String get notifNoneInFilter => 'Nothing in this filter.';

  @override
  String notifDaysAgo(int count) {
    return '$count d';
  }

  @override
  String get purchasesSurtitle => 'Everywhere · credit purchases';

  @override
  String get purchasesGoToMarket => 'Go to the market';

  @override
  String get purchasesExportPdf => 'Export PDF';

  @override
  String get purchasesLateTag => 'Late';

  @override
  String purchasesLateBy(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$amount late by $_temp0';
  }

  @override
  String purchasesPaidAcross(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Across $count purchases',
      one: 'Across 1 purchase',
    );
    return '$_temp0';
  }

  @override
  String get purchasesEscrowHint => 'Covered by protected payment';

  @override
  String purchasesFilterAll(int count) {
    return 'All · $count';
  }

  @override
  String purchasesFilterToPay(int count) {
    return 'To pay · $count';
  }

  @override
  String purchasesFilterWaiting(int count) {
    return 'Pending · $count';
  }

  @override
  String purchasesFilterDone(int count) {
    return 'Done · $count';
  }

  @override
  String get purchasesColItem => 'Item';

  @override
  String get purchasesColShop => 'Shop';

  @override
  String get purchasesColPaid => 'Paid';

  @override
  String get purchasesColLeft => 'Left';

  @override
  String get purchasesColStatus => 'Status';

  @override
  String get purchasesColAction => 'Action';

  @override
  String purchasesPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get purchasesView => 'View';

  @override
  String purchasesShopPaidOf(String shop, String paid, String total) {
    return '$shop · $paid of $total';
  }

  @override
  String get docPurchases => 'My purchases statement';

  @override
  String purchaseInstallmentsTitle(int count, String amount) {
    return 'Installments · $count × $amount';
  }

  @override
  String get purchaseStatusPaid => 'Paid';

  @override
  String purchaseStatusLateDays(int count) {
    return 'Late · $count d';
  }

  @override
  String get purchaseStatusUpcoming => 'Upcoming';

  @override
  String get purchaseStatusPartial => 'Partial';

  @override
  String purchasePaidOfShort(String paid, String total) {
    return '$paid paid of $total';
  }

  @override
  String get purchaseColNumber => 'No.';

  @override
  String get purchaseColDue => 'Due date';

  @override
  String get purchaseColAmount => 'Amount';

  @override
  String get purchaseTotalPrice => 'Total price';

  @override
  String get purchaseTotalRow => 'Total';

  @override
  String purchaseLateSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get groupsSurtitle => 'Switch, create or join';

  @override
  String get groupsActiveSection => 'Active group';

  @override
  String get groupsOthersSection => 'Other groups';

  @override
  String get groupsCodeLabel => 'Invitation code';

  @override
  String get groupsJoin => 'Join';

  @override
  String get groupsCodeHint => 'Ask the group owner for the code.';

  @override
  String get groupsCreate => 'Create';

  @override
  String get groupsCreateGroup => 'Create a group';

  @override
  String groupsToursProgress(int done, int total) {
    return '$done/$total rounds';
  }

  @override
  String groupsCurrentTurn(int numero, String nom) {
    return 'Round $numero · $nom';
  }

  @override
  String groupsToValidate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declarations to review',
      one: '1 declaration to review',
    );
    return '$_temp0';
  }

  @override
  String get groupsOpen => 'Open the group';

  @override
  String get tontineSettingsIntro => 'Name, amount, penalty, number of names.';

  @override
  String get tontineSectionIdentity => 'Identity';

  @override
  String get tontineSectionContribution => 'Contribution';

  @override
  String get tontineSectionFrequency => 'Frequency';

  @override
  String get tontineSectionPenalty => 'Late penalty';

  @override
  String get tontineAmountHelp => 'Per round, for each name';

  @override
  String get tontineNamesHelp => 'A member can hold several names';

  @override
  String get tontinePreviewTitle => 'Live preview';

  @override
  String get tontinePotPerTurn => 'Pot per round';

  @override
  String tontinePotFormula(String montant, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count names',
      one: '1 name',
    );
    return '$montant × $_temp0';
  }

  @override
  String get tontineCycleLength => 'Cycle length';

  @override
  String tontineCycleValue(int count, String frequence) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0 · $frequence';
  }

  @override
  String get tontineTotalPerName => 'Total paid per name';

  @override
  String get tontineFewerName => 'One name fewer';

  @override
  String get tontineMoreName => 'One name more';

  @override
  String get productAsk => 'Request';

  @override
  String productPlanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String productPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String productPerMonthShort(String amount) {
    return '$amount / month';
  }

  @override
  String productPerWeekShort(String amount) {
    return '$amount / week';
  }

  @override
  String productPlanSetByShop(String total) {
    return 'Plan set by the shop, interest-free: the total stays $total.';
  }

  @override
  String get productDescription => 'Description';

  @override
  String productShopProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String get productQuestionTitle => 'Ask a question';

  @override
  String get productQuestionHint =>
      'The question opens in WhatsApp, already written, addressed to the shop.';

  @override
  String get productQuestionAvailability => 'Availability';

  @override
  String get productQuestionDelivery => 'Delivery';

  @override
  String get productQuestionPrice => 'Price';

  @override
  String productQuestionMessageAvailability(String produit) {
    return 'Hello, is “$produit” available at the moment?';
  }

  @override
  String productQuestionMessageDelivery(String produit) {
    return 'Hello, do you deliver “$produit”? How soon?';
  }

  @override
  String productQuestionMessagePrice(String produit) {
    return 'Hello, a question about the price of “$produit”:';
  }

  @override
  String productQuestionNoWhatsapp(String telephone) {
    return 'WhatsApp couldn\'t open. Call the shop on $telephone.';
  }

  @override
  String get productRequestTitle => 'Credit purchase request';

  @override
  String get productCreditTitle => 'Credit purchase';

  @override
  String get productStepPlan => 'Plan';

  @override
  String get productStepInfo => 'Details';

  @override
  String get productStepSend => 'Send';

  @override
  String productPlanLine(String plan, String total) {
    return '$plan · total $total';
  }

  @override
  String get productTotalToPay => 'Total to pay';

  @override
  String get productSend => 'Send';

  @override
  String get productNoChargeWithdraw =>
      'Nothing is charged before the shop agrees. You can withdraw the request while it is under review.';

  @override
  String get requestTitle => 'My request';

  @override
  String get requestStepsTitle => 'Steps';

  @override
  String get requestStepSent => 'Request sent';

  @override
  String get requestStepReview => 'Reviewed by the shop';

  @override
  String get requestStepReviewing => 'Under review';

  @override
  String get requestStepDecision => 'Shop\'s decision';

  @override
  String get requestStepRefused => 'Refused';

  @override
  String get requestStepFirstPayment => 'First payment';

  @override
  String get requestStepDepositPaid => 'Deposit paid';

  @override
  String get requestStepInstallments => 'Installments paid, then settled';

  @override
  String get requestStepHandover => 'Handover, receipt confirmed';

  @override
  String get declarePaymentTitle => 'Declare a payment';

  @override
  String get declareGroup => 'Group';

  @override
  String get declareTurn => 'Round';

  @override
  String declareTurnValue(int numero, String beneficiaire) {
    return '$numero · $beneficiaire';
  }

  @override
  String get declareNameRow => 'Declared name';

  @override
  String get declareSendShort => 'Send';

  @override
  String get declareValidationNote =>
      'A committee member will validate your declaration. You\'ll be told as soon as it\'s added to the pot.';

  @override
  String get welcomeReady => 'Your account is ready';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get wizardSteps => 'Steps';

  @override
  String get wizardStepDone => 'Done';

  @override
  String get wizardStepToComplete => 'To complete';

  @override
  String get wizardStepTodo => 'To fill in';

  @override
  String get wizardPrevious => 'Previous';

  @override
  String get wizardMissing => 'To complete';

  @override
  String get createStepGroupSubtitle =>
      'Group name, amount and first due date.';

  @override
  String get createStepFrequencySubtitle => 'How often members contribute.';

  @override
  String get createStepPenaltySubtitle =>
      'What applies when a member pays late.';

  @override
  String get createStepSharesSubtitle =>
      'How a name is shared between several members.';

  @override
  String get createStepConfirmSubtitle =>
      'Check everything before creating the tontine.';

  @override
  String get wizardIncompleteLead => 'To finish, complete:';

  @override
  String get periodErrorDays => 'Enter a number of days (1 or more).';

  @override
  String get periodErrorDayOfMonth => 'Enter a day between 1 and 31.';

  @override
  String get landingPhotoMeetingAlt =>
      'Three women chat over coffee at their tontine meeting.';

  @override
  String get landingPhotoPaymentAlt =>
      'Two customers smile as they pay on their phones.';

  @override
  String get shopCategoriesHelp =>
      'Pick everything you sell; the first one is your main category.';

  @override
  String get shopCategoryMain => 'Main';

  @override
  String get shopFieldNeighborhood => 'Neighbourhood or landmark (optional)';

  @override
  String get shopFieldNeighborhoodHint => 'E.g. Akwa, opposite the pharmacy';

  @override
  String get productFieldCategory => 'Category';

  @override
  String get productFieldAvailability => 'Availability';

  @override
  String get productAvailabilityInStock => 'In stock';

  @override
  String get productAvailabilityOnOrder => 'Made to order';

  @override
  String get productFieldWarranty => 'Warranty (months)';

  @override
  String get productFieldWarrantyHelp =>
      'Leave empty if not specified; 0 for “no warranty”.';

  @override
  String get productFieldDelivery => 'Delivery (optional)';

  @override
  String get productFieldDeliveryHint => 'E.g. Douala, within 48 h';

  @override
  String productWarrantyValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
      zero: 'No warranty',
    );
    return '$_temp0';
  }

  @override
  String get productSpecsTitle => 'Details';

  @override
  String get productSpecWarranty => 'Warranty';

  @override
  String get productSpecDelivery => 'Delivery';

  @override
  String get demoAccounts => 'Demo accounts';

  @override
  String get demoAccountsIntro =>
      'Fake data, simulated payments. Pick the journey to test — you\'re signed in right away.';

  @override
  String get demoReset => 'Reset the demo';

  @override
  String get demoResetDone => 'Demo reset.';

  @override
  String demoPassword(String motDePasse) {
    return 'Shared password: $motDePasse';
  }

  @override
  String get demoProfilePresident => 'Tontine president';

  @override
  String get demoProfilePresidentText =>
      'Validate a declaration, manage members, the schedule and the pot.';

  @override
  String get demoProfileTreasurer => 'Treasurer (committee)';

  @override
  String get demoProfileTreasurerText =>
      'Contributions and payouts, two groups and two shops to switch between.';

  @override
  String get demoProfileMember => 'Tontine member';

  @override
  String get demoProfileMemberText =>
      'A pending declaration, their turn, a pot to receive.';

  @override
  String get demoProfileShop => 'Shop owner';

  @override
  String get demoProfileShopText =>
      'Multi-category shop, requests to handle, payments, statistics.';

  @override
  String get demoProfileCustomer => 'Market customer';

  @override
  String get demoProfileCustomerText =>
      'One order in every state: pay, confirm receipt, report a problem.';

  @override
  String get demoProfileNew => 'New account';

  @override
  String demoProfileNewText(String code) {
    return 'Welcome page, create a tontine or a shop, or join with code $code.';
  }

  @override
  String get googleSimTitle => 'Choose an account';

  @override
  String get googleSimSubtitle => 'to continue to DjanguiBook';

  @override
  String get googleSimFirstTime => 'First sign-in';

  @override
  String get googleSimReal => 'Use a real Google account';

  @override
  String get googleSimNote =>
      'Development project simulation: nothing is sent to Google. The \"First sign-in\" account starts from scratch each time the demo is reset.';

  @override
  String get settingsDeleteTypeWord => 'DELETE';

  @override
  String settingsDeleteTypeHint(String mot) {
    return 'To confirm, type $mot';
  }

  @override
  String get settingsShopPayout => 'Shop payout account';

  @override
  String tablePageRange(int debut, int fin, int total) {
    return '$debut–$fin of $total';
  }

  @override
  String get tablePrevious => 'Previous page';

  @override
  String get tableNext => 'Next page';

  @override
  String get ordersColClient => 'Customer';

  @override
  String get ordersColProduct => 'Product';

  @override
  String get ordersColTotal => 'Amount';

  @override
  String get ordersColPaid => 'Paid';

  @override
  String get ordersColStatus => 'Status';

  @override
  String get ordersSearch => 'Customer or product…';

  @override
  String get ordersKpiToHandle => 'To handle';

  @override
  String get ordersKpiActive => 'In progress';

  @override
  String get ordersKpiToCollect => 'Left to collect';

  @override
  String get ordersKpiCollected => 'Collected';

  @override
  String get productsColPrice => 'Price';

  @override
  String get productsColAvailability => 'Availability';

  @override
  String get productsOnSale => 'On sale';

  @override
  String get productsSearch => 'Search a product…';

  @override
  String get productSectionInfo => 'Details';

  @override
  String get productSectionPrice => 'Price and payment plan';

  @override
  String get productPreviewTitle => 'Market preview';

  @override
  String productWarrantyBadge(int mois) {
    return '$mois-month warranty';
  }

  @override
  String get declColMember => 'Member';

  @override
  String get declColTurn => 'Turn';

  @override
  String get declColDate => 'Paid on';

  @override
  String get declKpiToRemind => 'Not declared yet';

  @override
  String get potColBeneficiary => 'Beneficiary';

  @override
  String get potColNumber => 'Payout number';

  @override
  String get potColDate => 'Date';

  @override
  String get marketSortMonthly => 'Instalment ↑';

  @override
  String get marketViewGrid => 'Grid';

  @override
  String get marketViewList => 'List';

  @override
  String get demoBannerTitle => 'Demo mode';

  @override
  String get demoBannerText => 'Try every journey with a sample account.';

  @override
  String get demoBannerAction => 'See accounts';

  @override
  String get panelClose => 'Close';

  @override
  String get filterAll => 'All';

  @override
  String filterSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get filterStatus => 'Status';

  @override
  String get filterCategories => 'Categories';

  @override
  String get filterPrice => 'Price';

  @override
  String priceRangeUnder(String montant) {
    return 'Under $montant';
  }

  @override
  String priceRangeBetween(String min, String max) {
    return '$min to $max';
  }

  @override
  String priceRangeOver(String montant) {
    return 'Over $montant';
  }

  @override
  String get ordersColPayment => 'Payment';

  @override
  String get ordersColDate => 'Date';

  @override
  String get ordersOpen => 'Open the order';

  @override
  String get saleSummary => 'Summary';

  @override
  String get salePickProduct => 'Pick a product on the left.';

  @override
  String get navSectionExplore => 'Explore';

  @override
  String get payStepNumber => 'Your number';

  @override
  String get payStepApprove => 'Approve on your phone';

  @override
  String get payStepDone => 'Contribution confirmed';

  @override
  String payHeroLabel(int position) {
    return 'Your share for turn $position';
  }

  @override
  String payAlreadyPaid(String paye, String du) {
    return '$paye already paid of $du';
  }

  @override
  String payButton(String montant) {
    return 'Pay $montant';
  }

  @override
  String get payDeclareInstead => 'Paid another way? Declare it with proof';

  @override
  String get payWaitTitle => 'Approve on your phone';

  @override
  String payWaitBody(String operateur, String montant, String numero) {
    return '$operateur is asking you to confirm $montant on $numero. Enter your PIN to approve.';
  }

  @override
  String payWaitHint(String code) {
    return 'Nothing received? Dial $code to see payments waiting for approval.';
  }

  @override
  String get payWaitLive => 'Waiting for your approval…';

  @override
  String get payWaitClose =>
      'Close: the contribution will show as soon as it is confirmed';

  @override
  String get paySlowTitle => 'Still waiting';

  @override
  String get paySlowBody =>
      'As soon as you approve on your phone, the contribution appears in the app on its own.';

  @override
  String get payCheckAgain => 'Check now';

  @override
  String get paySuccessTitle => 'Contribution paid';

  @override
  String paySuccessBody(int position) {
    return 'Confirmed straight away and added to the pot for turn $position.';
  }

  @override
  String get payDone => 'Done';

  @override
  String get payFailedTitle => 'Payment not completed';

  @override
  String get payFailedBody =>
      'The payment was declined or cancelled on the phone. Check your balance, then try again.';

  @override
  String get payRetry => 'Try again';

  @override
  String get homeMyContribution => 'My contribution';

  @override
  String get homePayMine => 'Pay my contribution';

  @override
  String homeMyShareLeft(String montant, int position) {
    return '$montant left to pay for turn $position';
  }

  @override
  String get homeDeclareOther => 'Declare a payment';

  @override
  String get shopStatsColApp => 'In app';

  @override
  String get shopStatsColShop => 'In shop';

  @override
  String get productSectionStock => 'Stock and delivery';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get paymentsMineTitle => 'My payments';

  @override
  String get paymentsShopIntro =>
      'Every payment received for your orders: in the app, outside it with proof, or in cash. Check the proofs and confirm.';

  @override
  String get paymentsMineIntro =>
      'Everything you have paid, in the app or directly to the shop, with the proof and status of each payment.';

  @override
  String get paymentsKpiToCheck => 'To check';

  @override
  String get paymentsKpiInApp => 'Received in the app';

  @override
  String get paymentsKpiOutside => 'Confirmed outside the app';

  @override
  String get paymentsKpiContested => 'Disputed';

  @override
  String get paymentsKpiPaid => 'Paid in total';

  @override
  String get paymentsKpiPending => 'Being checked';

  @override
  String get paymentsKpiProtected => 'Protected';

  @override
  String get paymentsFilterMode => 'Method';

  @override
  String get paymentsColPayer => 'Paid by';

  @override
  String get paymentsColShop => 'Shop';

  @override
  String get paymentsColAmount => 'Amount';

  @override
  String get paymentsColMode => 'Method';

  @override
  String get paymentsColProof => 'Proof / reference';

  @override
  String get paymentsSearch => 'Customer, product or reference…';

  @override
  String get paymentsSearchMine => 'Shop, product or reference…';

  @override
  String get paymentsEmpty => 'No payments yet.';

  @override
  String get paymentsEmptyFiltered => 'No payment matches these filters.';

  @override
  String get paymentsAll => 'All';

  @override
  String get paymentsProof => 'Proof';

  @override
  String get paymentsDetailTitle => 'Payment';

  @override
  String get paymentsPaidOn => 'Paid on';

  @override
  String get paymentsDeclaredOn => 'Recorded on';

  @override
  String get paymentsReference => 'Reference';

  @override
  String get paymentsOperator => 'Operator';

  @override
  String get paymentsNoProof => 'No proof attached.';

  @override
  String get paymentsOpenOrder => 'Open the order';

  @override
  String get paymentsOpenPurchase => 'Open the purchase';

  @override
  String get paymentsRedeclare => 'Declare again';

  @override
  String get paymentsExplainPendingShop =>
      'Check the proof: has the money arrived? Confirm or dispute; the customer is told straight away.';

  @override
  String get paymentsExplainPendingMine =>
      'The shop is checking your proof. You will be told as soon as it confirms.';

  @override
  String get paymentsExplainEscrowShop =>
      'Paid in the app: the money is protected and paid to you once the product is handed over.';

  @override
  String get paymentsExplainEscrowMine =>
      'Paid in the app: the money stays protected until you confirm you received the product.';

  @override
  String get paymentsExplainContestedMine =>
      'The shop disputed this payment. Declare it again with a clear proof, or contact the shop.';

  @override
  String get paymentsExplainContestedShop =>
      'You disputed this payment: it does not count towards what the customer has paid.';

  @override
  String get paymentsExplainDone =>
      'Payment validated: it counts towards what has been paid.';

  @override
  String get paymentsExplainRefunded => 'Payment returned to the customer.';

  @override
  String paymentsToCheckBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments are waiting for your check',
      one: '1 payment is waiting for your check',
    );
    return '$_temp0';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody =>
      'This address leads nowhere: the link may be incomplete, or the page has moved.';

  @override
  String get notFoundHome => 'Back to home';

  @override
  String get legalPrivacyLink => 'Privacy';

  @override
  String get legalTermsLink => 'Terms of use';

  @override
  String get legalPrivacyTitle => 'Privacy policy';

  @override
  String get legalTermsTitle => 'Terms of use';

  @override
  String legalUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalSignupConsent =>
      'By creating an account, you accept the terms of use and the privacy policy.';

  @override
  String get legalPrivacyIntro =>
      'DjanguiBook helps keep a savings group’s accounts and buy or sell on credit. This page explains which data the app uses, why, who can see it and how to delete it.';

  @override
  String get legalPrivacy1Title => 'What you give us';

  @override
  String get legalPrivacy1Body =>
      'Your email address and name for the account; the phone number you enter for a payment or a shop; your groups’ information (members, turns, contributions); your orders and payments, and the proof or product photos you add.';

  @override
  String get legalPrivacy2Title => 'Why';

  @override
  String get legalPrivacy2Body =>
      'Only to run the service: keep the group’s accounts, track orders, check a payment and tell you about what concerns you. No advertising, no selling of data.';

  @override
  String get legalPrivacy3Title => 'Who sees them';

  @override
  String get legalPrivacy3Body =>
      'Members of a savings group see what concerns their group. A shop sees its customers’ orders and payments; a customer sees their own. These rules are enforced by the database itself, not only by the app.';

  @override
  String get legalPrivacy4Title => 'Our providers';

  @override
  String get legalPrivacy4Body =>
      'Database and storage: Supabase. Web version: Vercel. Mobile Money payments: MeSomb, which passes the request to MTN or Orange. Sign-in with Google, if you choose it. Each one only receives what its role requires.';

  @override
  String get legalPrivacy5Title => 'Security';

  @override
  String get legalPrivacy5Body =>
      'Traffic is encrypted, access to data is limited by server-side rules, and payment proofs are kept in private storage.';

  @override
  String get legalPrivacy6Title => 'Your choices';

  @override
  String get legalPrivacy6Body =>
      'You can see and correct your information in the app. You can delete your account from Settings; if an order or payment still involves you, it must be closed first, so nobody is wronged.';

  @override
  String get legalTermsIntro =>
      'By using DjanguiBook, you accept the terms below.';

  @override
  String get legalTerms1Title => 'The service';

  @override
  String get legalTerms1Body =>
      'DjanguiBook keeps savings groups’ accounts and connects shops and customers for purchases on credit. DjanguiBook is not a bank.';

  @override
  String get legalTerms2Title => 'Your account';

  @override
  String get legalTerms2Body =>
      'You are responsible for the information you enter and for keeping your password secret.';

  @override
  String get legalTerms3Title => 'Savings groups';

  @override
  String get legalTerms3Body =>
      'A group’s rules (amount, frequency, order of turns, penalties) are set by its committee. The app records and applies them; the commitments remain between members.';

  @override
  String get legalTerms4Title => 'Purchases on credit';

  @override
  String get legalTerms4Body =>
      'Every order shows its price, its schedule and its terms (deposit, penalties, what happens if it is abandoned) before it is accepted. The customer and the shop agree to respect them.';

  @override
  String get legalTerms5Title => 'Payments in the app';

  @override
  String get legalTerms5Body =>
      'A payment made in the app is held, then paid to the shop once the product is handed over. If the shop cancels, it is returned according to the order’s terms.';

  @override
  String get legalTerms6Title => 'Payments outside the app';

  @override
  String get legalTerms6Body =>
      'A payment made directly to the shop is declared with a proof. The shop confirms or disputes it; a disputed payment does not count until it is settled.';

  @override
  String get legalTerms7Title => 'Problems and disputes';

  @override
  String get legalTerms7Body =>
      'A problem is reported from the order. The shop answers, and protected money is not paid out until the problem is settled.';

  @override
  String get legalTerms8Title => 'Forbidden uses';

  @override
  String get legalTerms8Body =>
      'Selling an illegal product, providing a false proof or pretending to be someone else is forbidden.';

  @override
  String get legalTerms9Title => 'Changes';

  @override
  String get legalTerms9Body =>
      'These terms may change; the date of the last update is shown on this page.';

  @override
  String get legalSection => 'About';

  @override
  String get receiptButton => 'Receipt';

  @override
  String get receiptDownload => 'Download the receipt (PDF)';

  @override
  String get receiptReadyShop =>
      'The shop\'s official receipt: send it to the customer on WhatsApp or share the PDF.';

  @override
  String get receiptReadyMine =>
      'Your official receipt, issued by the shop: keep it as proof of payment.';

  @override
  String get receiptPendingHint =>
      'The receipt is created as soon as the payment is confirmed.';

  @override
  String get navAlerts => 'Alerts';
}
