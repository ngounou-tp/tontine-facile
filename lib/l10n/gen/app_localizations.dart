import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('fr'),
    Locale('en'),
  ];

  /// No description provided for @relativeToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd\'hui'**
  String get relativeToday;

  /// No description provided for @relativeTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'demain'**
  String get relativeTomorrow;

  /// No description provided for @relativeYesterday.
  ///
  /// In fr, this message translates to:
  /// **'hier'**
  String get relativeYesterday;

  /// No description provided for @relativeInDays.
  ///
  /// In fr, this message translates to:
  /// **'dans {days} jours'**
  String relativeInDays(int days);

  /// No description provided for @relativeDaysAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {days} jours'**
  String relativeDaysAgo(int days);

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'La connexion a expiré. Vérifiez votre connexion et réessayez.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailAlreadyInUse.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet email.'**
  String get errorEmailAlreadyInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est trop faible (6 caractères minimum).'**
  String get errorWeakPassword;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'L\'adresse email est invalide.'**
  String get errorInvalidEmail;

  /// No description provided for @errorUserDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé.'**
  String get errorUserDisabled;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessaie plus tard.'**
  String get errorTooManyRequests;

  /// No description provided for @errorSignInRequired.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour continuer.'**
  String get errorSignInRequired;

  /// No description provided for @errorExternalSignIn.
  ///
  /// In fr, this message translates to:
  /// **'La connexion avec ce compte a échoué. Réessayez.'**
  String get errorExternalSignIn;

  /// No description provided for @errorAuthUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Erreur d\'authentification. Réessayez.'**
  String get errorAuthUnknown;

  /// No description provided for @errorInvitationNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce code d\'invitation est introuvable.'**
  String get errorInvitationNotFound;

  /// No description provided for @errorInvitationAlreadyUsed.
  ///
  /// In fr, this message translates to:
  /// **'Cette invitation a déjà été utilisée.'**
  String get errorInvitationAlreadyUsed;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement en cours'**
  String get commonLoading;

  /// No description provided for @commonComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité arrive bientôt.'**
  String get commonComingSoon;

  /// No description provided for @amountFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Montant de la cotisation'**
  String get amountFieldLabel;

  /// No description provided for @amountFieldHint.
  ///
  /// In fr, this message translates to:
  /// **'25 000 FCFA'**
  String get amountFieldHint;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navMembers.
  ///
  /// In fr, this message translates to:
  /// **'Membres'**
  String get navMembers;

  /// No description provided for @navSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Échéancier'**
  String get navSchedule;

  /// No description provided for @navDeclarations.
  ///
  /// In fr, this message translates to:
  /// **'Déclarations'**
  String get navDeclarations;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// No description provided for @statusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get statusPaid;

  /// No description provided for @statusLate.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get statusLate;

  /// No description provided for @statusPartial.
  ///
  /// In fr, this message translates to:
  /// **'Partiel'**
  String get statusPartial;

  /// No description provided for @statusException.
  ///
  /// In fr, this message translates to:
  /// **'Exception'**
  String get statusException;

  /// No description provided for @statusToCollect.
  ///
  /// In fr, this message translates to:
  /// **'À encaisser'**
  String get statusToCollect;

  /// No description provided for @memberCardRecordPayment.
  ///
  /// In fr, this message translates to:
  /// **'Noter un paiement'**
  String get memberCardRecordPayment;

  /// No description provided for @memberCardMoreOptions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d’options'**
  String get memberCardMoreOptions;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authTogglePasswordVisibility.
  ///
  /// In fr, this message translates to:
  /// **'Afficher ou masquer le mot de passe'**
  String get authTogglePasswordVisibility;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une adresse e-mail valide.'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 6 caractères.'**
  String get authPasswordTooShort;

  /// No description provided for @authEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get authEmailHint;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour parmi nous'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos tontines et vos boutiques.'**
  String get loginSubtitle;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get loginNoAccount;

  /// No description provided for @signupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Un e-mail et un mot de passe suffisent. Vous créerez ou rejoindrez un groupe juste après.'**
  String get signupSubtitle;

  /// No description provided for @signupAccountCreated.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé. Connectez-vous avec votre e-mail et votre mot de passe.'**
  String get signupAccountCreated;

  /// No description provided for @loginEnterEmailForReset.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre e-mail pour recevoir le lien de réinitialisation.'**
  String get loginEnterEmailForReset;

  /// No description provided for @loginResetLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Un lien de réinitialisation a été envoyé à votre adresse e-mail.'**
  String get loginResetLinkSent;

  /// No description provided for @loginSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginSubmit;

  /// No description provided for @loginForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgotPassword;

  /// No description provided for @commonOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get commonOr;

  /// No description provided for @loginContinueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get loginContinueWithGoogle;

  /// No description provided for @loginCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get loginCreateAccount;

  /// No description provided for @signupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signupTitle;

  /// No description provided for @signupSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get signupSubmit;

  /// No description provided for @signupHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà un compte'**
  String get signupHaveAccount;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur {appName}'**
  String welcomeTitle(String appName);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment souhaitez-vous commencer ?'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer une tontine'**
  String get welcomeCreateTitle;

  /// No description provided for @welcomeCreateDescription.
  ///
  /// In fr, this message translates to:
  /// **'Créez le groupe, invitez les membres, suivez chaque cotisation.'**
  String get welcomeCreateDescription;

  /// No description provided for @welcomeJoinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre une tontine'**
  String get welcomeJoinTitle;

  /// No description provided for @welcomeJoinDescription.
  ///
  /// In fr, this message translates to:
  /// **'Un code reçu de votre trésorier ? Rejoignez son groupe.'**
  String get welcomeJoinDescription;

  /// No description provided for @commonSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get commonSignOut;

  /// No description provided for @joinEnterSixChars.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez les 6 caractères du code d’invitation.'**
  String get joinEnterSixChars;

  /// No description provided for @joinSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez rejoint la tontine.'**
  String get joinSuccess;

  /// No description provided for @joinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre code d’invitation'**
  String get joinTitle;

  /// No description provided for @joinSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Six caractères, remis par la trésorière du groupe.'**
  String get joinSubtitle;

  /// No description provided for @joinPasteHint.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez coller le code'**
  String get joinPasteHint;

  /// No description provided for @joinSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get joinSubmit;

  /// No description provided for @joinSearching.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de la tontine…'**
  String get joinSearching;

  /// No description provided for @joinMembersCount.
  ///
  /// In fr, this message translates to:
  /// **' · {count, plural, =0{aucun membre} =1{1 membre} other{{count} membres}}'**
  String joinMembersCount(int count);

  /// No description provided for @verifyEmailResent.
  ///
  /// In fr, this message translates to:
  /// **'Email de vérification renvoyé.'**
  String get verifyEmailResent;

  /// No description provided for @verifyYourAddressFallback.
  ///
  /// In fr, this message translates to:
  /// **'votre adresse'**
  String get verifyYourAddressFallback;

  /// No description provided for @verifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre adresse email'**
  String get verifyTitle;

  /// No description provided for @verifyResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer l\'email ({seconds} s)'**
  String verifyResendIn(int seconds);

  /// No description provided for @verifyResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer l\'email'**
  String get verifyResend;

  /// No description provided for @weekdayMonday.
  ///
  /// In fr, this message translates to:
  /// **'Lundi'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In fr, this message translates to:
  /// **'Mardi'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In fr, this message translates to:
  /// **'Mercredi'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In fr, this message translates to:
  /// **'Jeudi'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In fr, this message translates to:
  /// **'Vendredi'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In fr, this message translates to:
  /// **'Samedi'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In fr, this message translates to:
  /// **'Dimanche'**
  String get weekdaySunday;

  /// No description provided for @occurrenceFirst.
  ///
  /// In fr, this message translates to:
  /// **'Premier'**
  String get occurrenceFirst;

  /// No description provided for @occurrenceSecond.
  ///
  /// In fr, this message translates to:
  /// **'Deuxième'**
  String get occurrenceSecond;

  /// No description provided for @occurrenceThird.
  ///
  /// In fr, this message translates to:
  /// **'Troisième'**
  String get occurrenceThird;

  /// No description provided for @occurrenceFourth.
  ///
  /// In fr, this message translates to:
  /// **'Quatrième'**
  String get occurrenceFourth;

  /// No description provided for @occurrenceLast.
  ///
  /// In fr, this message translates to:
  /// **'Dernier'**
  String get occurrenceLast;

  /// No description provided for @sharesModeFixed.
  ///
  /// In fr, this message translates to:
  /// **'Montant fixe par part'**
  String get sharesModeFixed;

  /// No description provided for @sharesModeProportional.
  ///
  /// In fr, this message translates to:
  /// **'Répartition proportionnelle'**
  String get sharesModeProportional;

  /// No description provided for @sharesModeEqual.
  ///
  /// In fr, this message translates to:
  /// **'Parts égales'**
  String get sharesModeEqual;

  /// No description provided for @sharesModeFixedDescription.
  ///
  /// In fr, this message translates to:
  /// **'Chaque détenteur de part verse le même montant fixe, quelle que soit sa fraction.'**
  String get sharesModeFixedDescription;

  /// No description provided for @sharesModeProportionalDescription.
  ///
  /// In fr, this message translates to:
  /// **'Chaque détenteur verse un montant proportionnel à sa fraction du nom.'**
  String get sharesModeProportionalDescription;

  /// No description provided for @sharesModeEqualDescription.
  ///
  /// In fr, this message translates to:
  /// **'Le montant du nom est réparti à parts égales entre ses détenteurs.'**
  String get sharesModeEqualDescription;

  /// No description provided for @penaltyNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pénalité'**
  String get penaltyNone;

  /// No description provided for @penaltyFlat.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité forfaitaire (montant fixe)'**
  String get penaltyFlat;

  /// No description provided for @penaltyProportional.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité proportionnelle (% du montant dû)'**
  String get penaltyProportional;

  /// No description provided for @periodEveryNDays.
  ///
  /// In fr, this message translates to:
  /// **'Tous les {days} jours'**
  String periodEveryNDays(int days);

  /// No description provided for @periodWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Chaque {day}'**
  String periodWeekly(String day);

  /// No description provided for @periodBiweekly.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les deux semaines, le {day}'**
  String periodBiweekly(String day);

  /// No description provided for @periodMonthlyDay.
  ///
  /// In fr, this message translates to:
  /// **'Chaque mois, le {day}'**
  String periodMonthlyDay(int day);

  /// No description provided for @periodMonthlyWeekday.
  ///
  /// In fr, this message translates to:
  /// **'{occurrence} {day} du mois'**
  String periodMonthlyWeekday(String occurrence, String day);

  /// No description provided for @periodTypeEveryNDays.
  ///
  /// In fr, this message translates to:
  /// **'Tous les N jours'**
  String get periodTypeEveryNDays;

  /// No description provided for @periodTypeWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Chaque semaine'**
  String get periodTypeWeekly;

  /// No description provided for @periodTypeBiweekly.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les deux semaines'**
  String get periodTypeBiweekly;

  /// No description provided for @periodTypeMonthlyDay.
  ///
  /// In fr, this message translates to:
  /// **'Chaque mois, jour fixe'**
  String get periodTypeMonthlyDay;

  /// No description provided for @periodTypeMonthlyWeekday.
  ///
  /// In fr, this message translates to:
  /// **'Chaque mois, Nième jour de semaine'**
  String get periodTypeMonthlyWeekday;

  /// No description provided for @fieldFrequency.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence'**
  String get fieldFrequency;

  /// No description provided for @fieldDaysBetweenDueDates.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de jours entre deux échéances'**
  String get fieldDaysBetweenDueDates;

  /// No description provided for @fieldDayOfMonth.
  ///
  /// In fr, this message translates to:
  /// **'Jour du mois (1 à 31)'**
  String get fieldDayOfMonth;

  /// No description provided for @fieldWeekday.
  ///
  /// In fr, this message translates to:
  /// **'Jour de la semaine'**
  String get fieldWeekday;

  /// No description provided for @fieldOccurrenceInMonth.
  ///
  /// In fr, this message translates to:
  /// **'Occurrence dans le mois'**
  String get fieldOccurrenceInMonth;

  /// No description provided for @fieldPenaltyRule.
  ///
  /// In fr, this message translates to:
  /// **'Règle de pénalité'**
  String get fieldPenaltyRule;

  /// No description provided for @fieldPenaltyAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant de la pénalité (FCFA)'**
  String get fieldPenaltyAmount;

  /// No description provided for @fieldPenaltyPercent.
  ///
  /// In fr, this message translates to:
  /// **'Pourcentage de pénalité (%)'**
  String get fieldPenaltyPercent;

  /// No description provided for @fieldGraceDays.
  ///
  /// In fr, this message translates to:
  /// **'Délai de grâce (jours, 0 à 30)'**
  String get fieldGraceDays;

  /// No description provided for @createStepGroup.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe'**
  String get createStepGroup;

  /// No description provided for @createStepFrequency.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence des échéances'**
  String get createStepFrequency;

  /// No description provided for @createStepPenalty.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité et délai de grâce'**
  String get createStepPenalty;

  /// No description provided for @createStepShares.
  ///
  /// In fr, this message translates to:
  /// **'Répartition des parts'**
  String get createStepShares;

  /// No description provided for @createStepConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get createStepConfirm;

  /// No description provided for @createErrorGroupName.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du groupe doit contenir au moins 2 caractères.'**
  String get createErrorGroupName;

  /// No description provided for @createErrorFullName.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre nom complet.'**
  String get createErrorFullName;

  /// No description provided for @createErrorAmount.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un montant par nom valide.'**
  String get createErrorAmount;

  /// No description provided for @createErrorNamesCount.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le nombre de noms que comptera la tontine.'**
  String get createErrorNamesCount;

  /// No description provided for @createErrorFirstDueDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la date de la première échéance.'**
  String get createErrorFirstDueDate;

  /// No description provided for @createErrorPenaltyValue.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez une valeur de pénalité supérieure à zéro.'**
  String get createErrorPenaltyValue;

  /// No description provided for @createErrorGraceDays.
  ///
  /// In fr, this message translates to:
  /// **'Le délai de grâce doit être compris entre 0 et 30 jours.'**
  String get createErrorGraceDays;

  /// No description provided for @createSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Tontine créée avec succès. Ajoutez vos premiers membres.'**
  String get createSuccess;

  /// No description provided for @createPreviousStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get createPreviousStep;

  /// No description provided for @createTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer une tontine'**
  String get createTitle;

  /// No description provided for @createStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur {total}'**
  String createStepOf(int step, int total);

  /// No description provided for @createSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Créer la tontine'**
  String get createSubmit;

  /// No description provided for @commonNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get commonNext;

  /// No description provided for @fieldGroupName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du groupe'**
  String get fieldGroupName;

  /// No description provided for @fieldGroupNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Tontine des Dames'**
  String get fieldGroupNameHint;

  /// No description provided for @fieldYourFullName.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom complet'**
  String get fieldYourFullName;

  /// No description provided for @fieldFullNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Adèle Tchoumi'**
  String get fieldFullNameHint;

  /// No description provided for @fieldAmountPerName.
  ///
  /// In fr, this message translates to:
  /// **'Montant par nom'**
  String get fieldAmountPerName;

  /// No description provided for @fieldAmountHint.
  ///
  /// In fr, this message translates to:
  /// **'25 000'**
  String get fieldAmountHint;

  /// No description provided for @fieldNamesCount.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de noms'**
  String get fieldNamesCount;

  /// No description provided for @fieldNamesCountHelp.
  ///
  /// In fr, this message translates to:
  /// **'Combien de noms (parts) comptera la tontine au total ? Vous les attribuerez aux membres au fil des inscriptions.'**
  String get fieldNamesCountHelp;

  /// No description provided for @fieldFirstDueDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de la première échéance'**
  String get fieldFirstDueDate;

  /// No description provided for @fieldChooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get fieldChooseDate;

  /// No description provided for @recapGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get recapGroup;

  /// No description provided for @recapAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administratrice'**
  String get recapAdmin;

  /// No description provided for @recapFirstDueDate.
  ///
  /// In fr, this message translates to:
  /// **'Première échéance'**
  String get recapFirstDueDate;

  /// No description provided for @recapPenalty.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité'**
  String get recapPenalty;

  /// No description provided for @recapPenaltyValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur de la pénalité'**
  String get recapPenaltyValue;

  /// No description provided for @recapGraceDays.
  ///
  /// In fr, this message translates to:
  /// **'Délai de grâce'**
  String get recapGraceDays;

  /// No description provided for @recapGraceDaysValue.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =0{0 jour} =1{1 jour} other{{days} jours}}'**
  String recapGraceDaysValue(int days);

  /// No description provided for @editErrorNamesBelowExisting.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nom existe déjà : le nombre de noms ne peut pas être réduit en dessous de ce total.} other{{count} noms existent déjà : le nombre de noms ne peut pas être réduit en dessous de ce total.}}'**
  String editErrorNamesBelowExisting(int count);

  /// No description provided for @editSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Tontine mise à jour.'**
  String get editSuccess;

  /// No description provided for @editTitleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la tontine'**
  String get editTitleAdmin;

  /// No description provided for @editTitleMember.
  ///
  /// In fr, this message translates to:
  /// **'Réglages de la tontine'**
  String get editTitleMember;

  /// No description provided for @errorLoadTontine.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la tontine.'**
  String get errorLoadTontine;

  /// No description provided for @errorNoTontine.
  ///
  /// In fr, this message translates to:
  /// **'Aucune tontine associée à ce compte.'**
  String get errorNoTontine;

  /// No description provided for @editSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get editSave;

  /// No description provided for @editFrozenStarted.
  ///
  /// In fr, this message translates to:
  /// **'Figée — l\'échéancier a démarré'**
  String get editFrozenStarted;

  /// No description provided for @editReadOnlyAdminOnly.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule — réservé à l\'administratrice'**
  String get editReadOnlyAdminOnly;

  /// No description provided for @editFrozenExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Toute modification invaliderait les montants dus et les tours déjà calculés. Ces informations ne peuvent plus changer une fois la collecte commencée.'**
  String get editFrozenExplanation;

  /// No description provided for @editAdminOnlyExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Seule l\'administratrice de la tontine peut modifier ces informations.'**
  String get editAdminOnlyExplanation;

  /// No description provided for @homeLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de votre tontine…'**
  String get homeLoading;

  /// No description provided for @homeLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger votre tontine.'**
  String get homeLoadError;

  /// No description provided for @homeHelloName.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, {name}'**
  String homeHelloName(String name);

  /// No description provided for @unknownName.
  ///
  /// In fr, this message translates to:
  /// **'Nom inconnu'**
  String get unknownName;

  /// No description provided for @tourScheduleToPrepare.
  ///
  /// In fr, this message translates to:
  /// **'Échéancier à préparer'**
  String get tourScheduleToPrepare;

  /// No description provided for @tourScheduleToPrepareMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'échéancier n\'a pas encore été généré. Attribuez les noms puis générez-le depuis Membres.'**
  String get tourScheduleToPrepareMessage;

  /// No description provided for @tourGoToMembers.
  ///
  /// In fr, this message translates to:
  /// **'Aller aux membres'**
  String get tourGoToMembers;

  /// No description provided for @tourTontineFinished.
  ///
  /// In fr, this message translates to:
  /// **'Tontine terminée'**
  String get tourTontineFinished;

  /// No description provided for @tourTontineFinishedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Tous les tours ont été remis. Bravo !'**
  String get tourTontineFinishedMessage;

  /// No description provided for @tourCurrentOverline.
  ///
  /// In fr, this message translates to:
  /// **'TOUR {position} · EN COURS'**
  String tourCurrentOverline(int position);

  /// No description provided for @tourReceives.
  ///
  /// In fr, this message translates to:
  /// **'Reçoit {amount} · {date} ({relative})'**
  String tourReceives(String amount, String date, String relative);

  /// No description provided for @tourCollectedOf.
  ///
  /// In fr, this message translates to:
  /// **'collectés sur {amount}'**
  String tourCollectedOf(String amount);

  /// No description provided for @tourSeeCollection.
  ///
  /// In fr, this message translates to:
  /// **'Voir la collecte'**
  String get tourSeeCollection;

  /// No description provided for @tourCollect.
  ///
  /// In fr, this message translates to:
  /// **'Collecter les cotisations'**
  String get tourCollect;

  /// No description provided for @percentValue.
  ///
  /// In fr, this message translates to:
  /// **'{value} %'**
  String percentValue(int value);

  /// No description provided for @statsActiveMembers.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Membre actif} =1{Membre actif} other{Membres actifs}}'**
  String statsActiveMembers(int count);

  /// No description provided for @statsNamesAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Noms attribués'**
  String get statsNamesAssigned;

  /// No description provided for @statsTurnsPaid.
  ///
  /// In fr, this message translates to:
  /// **'Tours remis'**
  String get statsTurnsPaid;

  /// No description provided for @statsOnTimeLate.
  ///
  /// In fr, this message translates to:
  /// **'À temps / en retard'**
  String get statsOnTimeLate;

  /// No description provided for @bannerPendingDeclarations.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 déclaration de paiement à traiter} other{{count} déclarations de paiement à traiter}}'**
  String bannerPendingDeclarations(int count);

  /// No description provided for @bannerCheckProofs.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les preuves pour valider les paiements.'**
  String get bannerCheckProofs;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous devrez vous reconnecter pour accéder à votre tontine.'**
  String get settingsSignOutMessage;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsSectionGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get settingsSectionGroup;

  /// No description provided for @settingsTontineSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages de la tontine'**
  String get settingsTontineSettings;

  /// No description provided for @settingsTontineSettingsAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Nom, montant, pénalité, nombre de noms'**
  String get settingsTontineSettingsAdmin;

  /// No description provided for @settingsTontineSettingsMember.
  ///
  /// In fr, this message translates to:
  /// **'Consulter (lecture seule)'**
  String get settingsTontineSettingsMember;

  /// No description provided for @settingsMyProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get settingsMyProfile;

  /// No description provided for @settingsMyProfileAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Vos coordonnées et votre code d\'invitation'**
  String get settingsMyProfileAdmin;

  /// No description provided for @settingsMyProfileMember.
  ///
  /// In fr, this message translates to:
  /// **'Vos noms, vos cotisations et vos déclarations'**
  String get settingsMyProfileMember;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get settingsLanguageSystem;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @namesCountWhole.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 nom} =1{1 nom} other{{count} noms}}'**
  String namesCountWhole(int count);

  /// No description provided for @namesCountHalfOnly.
  ///
  /// In fr, this message translates to:
  /// **'½ nom'**
  String get namesCountHalfOnly;

  /// No description provided for @namesCountWithHalf.
  ///
  /// In fr, this message translates to:
  /// **'{count}½ noms'**
  String namesCountWithHalf(int count);

  /// No description provided for @namesRemoveHalf.
  ///
  /// In fr, this message translates to:
  /// **'Retirer une demie'**
  String get namesRemoveHalf;

  /// No description provided for @namesAddHalf.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une demie'**
  String get namesAddHalf;

  /// No description provided for @membersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Membres'**
  String get membersTitle;

  /// No description provided for @membersLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les membres.'**
  String get membersLoadError;

  /// No description provided for @membersSectionNames.
  ///
  /// In fr, this message translates to:
  /// **'Noms'**
  String get membersSectionNames;

  /// No description provided for @membersAssign.
  ///
  /// In fr, this message translates to:
  /// **'Attribuer'**
  String get membersAssign;

  /// No description provided for @membersNoNamesYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun nom n\'a encore été créé. Attribuez le premier pour commencer.'**
  String get membersNoNamesYet;

  /// No description provided for @membersAssignName.
  ///
  /// In fr, this message translates to:
  /// **'Attribuer un nom'**
  String get membersAssignName;

  /// No description provided for @membersGenerateSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Générer l\'échéancier'**
  String get membersGenerateSchedule;

  /// No description provided for @membersNamesLeftBeforeSchedule.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Encore 1 nom à attribuer avant de pouvoir générer l\'échéancier.} other{Encore {count} noms à attribuer avant de pouvoir générer l\'échéancier.}}'**
  String membersNamesLeftBeforeSchedule(int count);

  /// No description provided for @membersActiveSection.
  ///
  /// In fr, this message translates to:
  /// **'Membres actifs ({count})'**
  String membersActiveSection(int count);

  /// No description provided for @membersNoActive.
  ///
  /// In fr, this message translates to:
  /// **'Aucun membre actif pour le moment.'**
  String get membersNoActive;

  /// No description provided for @membersInactiveSection.
  ///
  /// In fr, this message translates to:
  /// **'Membres désactivés ({count})'**
  String membersInactiveSection(int count);

  /// No description provided for @unknownMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre inconnu'**
  String get unknownMember;

  /// No description provided for @membersNoHolder.
  ///
  /// In fr, this message translates to:
  /// **'Aucun détenteur'**
  String get membersNoHolder;

  /// No description provided for @membersToComplete.
  ///
  /// In fr, this message translates to:
  /// **'À compléter'**
  String get membersToComplete;

  /// No description provided for @membersNoContact.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact'**
  String get membersNoContact;

  /// No description provided for @membersPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get membersPending;

  /// No description provided for @membersNamesAssignedOf.
  ///
  /// In fr, this message translates to:
  /// **'/{total} noms attribués'**
  String membersNamesAssignedOf(int total);

  /// No description provided for @membersComplete.
  ///
  /// In fr, this message translates to:
  /// **'Complet'**
  String get membersComplete;

  /// No description provided for @addMemberCodeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié.'**
  String get addMemberCodeCopied;

  /// No description provided for @addMemberTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un membre'**
  String get addMemberTitle;

  /// No description provided for @addMemberSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter et générer le code'**
  String get addMemberSubmit;

  /// No description provided for @addMemberAddedFlash.
  ///
  /// In fr, this message translates to:
  /// **'{name} a été ajouté(e) à la tontine.'**
  String addMemberAddedFlash(String name);

  /// No description provided for @addMemberAddedTitle.
  ///
  /// In fr, this message translates to:
  /// **'{name} a été ajouté(e)'**
  String addMemberAddedTitle(String name);

  /// No description provided for @addMemberNoNamesYet.
  ///
  /// In fr, this message translates to:
  /// **'Sans nom attribué pour le moment.'**
  String get addMemberNoNamesYet;

  /// No description provided for @addMemberWithNames.
  ///
  /// In fr, this message translates to:
  /// **'Avec {names}.'**
  String addMemberWithNames(String names);

  /// No description provided for @addMemberShareCode.
  ///
  /// In fr, this message translates to:
  /// **'Transmettez-lui ce code pour qu\'il ou elle rejoigne la tontine.'**
  String get addMemberShareCode;

  /// No description provided for @addMemberInviteCodeOverline.
  ///
  /// In fr, this message translates to:
  /// **'CODE D\'INVITATION'**
  String get addMemberInviteCodeOverline;

  /// No description provided for @addMemberInviteCodeSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation {code}'**
  String addMemberInviteCodeSemantics(String code);

  /// No description provided for @addMemberCopyCode.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get addMemberCopyCode;

  /// No description provided for @commonDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get commonDone;

  /// No description provided for @profileContactUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées mises à jour.'**
  String get profileContactUpdated;

  /// No description provided for @profileDeactivateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver {name} ?'**
  String profileDeactivateTitle(String name);

  /// No description provided for @profileDeactivateMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce membre n\'apparaîtra plus dans les membres actifs. Vous pourrez le réactiver à tout moment.'**
  String get profileDeactivateMessage;

  /// No description provided for @profileDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get profileDeactivate;

  /// No description provided for @profileDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'{name} a été désactivé(e).'**
  String profileDeactivated(String name);

  /// No description provided for @profileReactivated.
  ///
  /// In fr, this message translates to:
  /// **'{name} a été réactivé(e).'**
  String profileReactivated(String name);

  /// No description provided for @profileNamesAssigned.
  ///
  /// In fr, this message translates to:
  /// **'{names} attribué(s) à {name}.'**
  String profileNamesAssigned(String names, String name);

  /// No description provided for @profileLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger ce membre.'**
  String get profileLoadError;

  /// No description provided for @profileNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce membre est introuvable.'**
  String get profileNotFound;

  /// No description provided for @profileEditContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les coordonnées'**
  String get profileEditContact;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @contactWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsApp;

  /// No description provided for @profileNamesHeld.
  ///
  /// In fr, this message translates to:
  /// **'Noms détenus'**
  String get profileNamesHeld;

  /// No description provided for @profileNoNamesYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun nom attribué pour le moment.'**
  String get profileNoNamesYet;

  /// No description provided for @profileDeactivateMember.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver ce membre'**
  String get profileDeactivateMember;

  /// No description provided for @profileReactivateMember.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver ce membre'**
  String get profileReactivateMember;

  /// No description provided for @profileInviteCodeUsed.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation (utilisé)'**
  String get profileInviteCodeUsed;

  /// No description provided for @profileInviteCode.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation'**
  String get profileInviteCode;

  /// No description provided for @profileRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Inscrit'**
  String get profileRegistered;

  /// No description provided for @profileShareCodeWith.
  ///
  /// In fr, this message translates to:
  /// **'À transmettre à {name} pour qu\'il ou elle rejoigne la tontine.'**
  String profileShareCodeWith(String name);

  /// No description provided for @profileDuePerDueDate.
  ///
  /// In fr, this message translates to:
  /// **'DÛ PAR ÉCHÉANCE'**
  String get profileDuePerDueDate;

  /// No description provided for @profileNamesHeldCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nom détenu} other{{count} noms détenus}}'**
  String profileNamesHeldCount(int count);

  /// No description provided for @statusDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get statusDeactivated;

  /// No description provided for @statusAwaitingSignup.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'inscription'**
  String get statusAwaitingSignup;

  /// No description provided for @statusActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get statusActive;

  /// No description provided for @profileAssignNamesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Attribuer des noms'**
  String get profileAssignNamesTitle;

  /// No description provided for @profileAssignNamesQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Combien de noms supplémentaires pour {name} ?'**
  String profileAssignNamesQuestion(String name);

  /// No description provided for @memberFormContactRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez au moins un email ou un numéro WhatsApp.'**
  String get memberFormContactRequired;

  /// No description provided for @memberFormFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get memberFormFullName;

  /// No description provided for @memberFormNameTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit contenir au moins 2 caractères.'**
  String get memberFormNameTooShort;

  /// No description provided for @memberFormWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'Numéro WhatsApp'**
  String get memberFormWhatsApp;

  /// No description provided for @memberFormEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get memberFormEmail;

  /// No description provided for @memberFormOneContactRequired.
  ///
  /// In fr, this message translates to:
  /// **'Au moins un des deux moyens de contact est requis.'**
  String get memberFormOneContactRequired;

  /// No description provided for @memberFormHalfNamesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Un nom peut être partagé en demies entre deux membres ; le nom entier lui appartient exclusivement.'**
  String get memberFormHalfNamesHelp;

  /// No description provided for @errorNamesQuotaExceeded.
  ///
  /// In fr, this message translates to:
  /// **'Cette attribution dépasserait le nombre de noms prévu pour la tontine ({total}).'**
  String errorNamesQuotaExceeded(int total);

  /// No description provided for @defaultNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom {position}'**
  String defaultNameLabel(int position);

  /// No description provided for @assignSharesMustTotal100.
  ///
  /// In fr, this message translates to:
  /// **'La somme des parts doit être égale à 100 %.'**
  String get assignSharesMustTotal100;

  /// No description provided for @assignSharesSaved.
  ///
  /// In fr, this message translates to:
  /// **'Parts enregistrées.'**
  String get assignSharesSaved;

  /// No description provided for @assignLoadNamesError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les noms.'**
  String get assignLoadNamesError;

  /// No description provided for @assignNameNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est introuvable.'**
  String get assignNameNotFound;

  /// No description provided for @assignNewName.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau nom'**
  String get assignNewName;

  /// No description provided for @assignEditShares.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les parts'**
  String get assignEditShares;

  /// No description provided for @assignAddActiveMembersFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d\'abord des membres actifs pour pouvoir leur attribuer ce nom.'**
  String get assignAddActiveMembersFirst;

  /// No description provided for @assignFrozen.
  ///
  /// In fr, this message translates to:
  /// **'Figé — l\'échéancier a déjà démarré. Modifier ces parts fausserait les montants dus déjà calculés.'**
  String get assignFrozen;

  /// No description provided for @partsHolders.
  ///
  /// In fr, this message translates to:
  /// **'Détenteurs de part'**
  String get partsHolders;

  /// No description provided for @partsSplitEqually.
  ///
  /// In fr, this message translates to:
  /// **'Répartir également'**
  String get partsSplitEqually;

  /// No description provided for @partsTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {percent} %'**
  String partsTotal(int percent);

  /// No description provided for @scheduleTabUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir ({count})'**
  String scheduleTabUpcoming(int count);

  /// No description provided for @scheduleTabHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique ({count})'**
  String scheduleTabHistory(int count);

  /// No description provided for @scheduleLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger l\'échéancier.'**
  String get scheduleLoadError;

  /// No description provided for @scheduleNoCalendarYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de calendrier'**
  String get scheduleNoCalendarYet;

  /// No description provided for @scheduleNoTurnPaid.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour remis pour le moment. Les tours apparaîtront ici une fois la cagnotte remise.'**
  String get scheduleNoTurnPaid;

  /// No description provided for @reorderReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la raison de ce changement.'**
  String get reorderReasonRequired;

  /// No description provided for @reorderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer ce tour'**
  String get reorderTitle;

  /// No description provided for @reorderExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Les dates des tours suivants seront recalculées. Expliquez pourquoi l\'ordre change.'**
  String get reorderExplanation;

  /// No description provided for @reorderHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. absence exceptionnelle, demande du membre…'**
  String get reorderHint;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @turnStatusUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get turnStatusUpcoming;

  /// No description provided for @turnStatusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get turnStatusInProgress;

  /// No description provided for @turnStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Remis'**
  String get turnStatusPaid;

  /// No description provided for @turnStatusPostponed.
  ///
  /// In fr, this message translates to:
  /// **'Reporté'**
  String get turnStatusPostponed;

  /// No description provided for @turnHistoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Historique du tour'**
  String get turnHistoryTitle;

  /// No description provided for @turnPositionChange.
  ///
  /// In fr, this message translates to:
  /// **'Position {from} → {to}'**
  String turnPositionChange(int from, int to);

  /// No description provided for @turnPaidOn.
  ///
  /// In fr, this message translates to:
  /// **'Remis le {date}'**
  String turnPaidOn(String date);

  /// No description provided for @turnPlannedOn.
  ///
  /// In fr, this message translates to:
  /// **'Prévu le {date}'**
  String turnPlannedOn(String date);

  /// No description provided for @turnChangesSeeHistory.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Repositionné — voir l\'historique} other{{count} changements — voir l\'historique}}'**
  String turnChangesSeeHistory(int count);

  /// No description provided for @turnsPaidOf.
  ///
  /// In fr, this message translates to:
  /// **' / {total} tours remis'**
  String turnsPaidOf(int total);

  /// No description provided for @collectLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la collecte.'**
  String get collectLoadError;

  /// No description provided for @collectTurnNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce tour est introuvable.'**
  String get collectTurnNotFound;

  /// No description provided for @collectRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation de {name} enregistrée.'**
  String collectRecorded(String name);

  /// No description provided for @collectTitleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Collecte — Tour {position}'**
  String collectTitleAdmin(int position);

  /// No description provided for @collectTitleMember.
  ///
  /// In fr, this message translates to:
  /// **'Tour {position} — Contributions'**
  String collectTitleMember(int position);

  /// No description provided for @collectTabToCollect.
  ///
  /// In fr, this message translates to:
  /// **'À collecter ({count})'**
  String collectTabToCollect(int count);

  /// No description provided for @collectTabSettled.
  ///
  /// In fr, this message translates to:
  /// **'Réglé ({count})'**
  String collectTabSettled(int count);

  /// No description provided for @collectNoHolders.
  ///
  /// In fr, this message translates to:
  /// **'Aucun détenteur de part pour ce tour.'**
  String get collectNoHolders;

  /// No description provided for @collectEveryonePaid.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde a réglé ce tour.'**
  String get collectEveryonePaid;

  /// No description provided for @collectNoPaymentsYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun règlement enregistré pour le moment.'**
  String get collectNoPaymentsYet;

  /// No description provided for @collectDueOverline.
  ///
  /// In fr, this message translates to:
  /// **'ÉCHÉANCE · {date}'**
  String collectDueOverline(String date);

  /// No description provided for @collectComplete.
  ///
  /// In fr, this message translates to:
  /// **'Collecte complète'**
  String get collectComplete;

  /// No description provided for @collectPeopleLeft.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personne à encaisser} other{{count} personnes à encaisser}}'**
  String collectPeopleLeft(int count);

  /// No description provided for @statusUnpaid.
  ///
  /// In fr, this message translates to:
  /// **'Impayé'**
  String get statusUnpaid;

  /// No description provided for @collectRemainingOf.
  ///
  /// In fr, this message translates to:
  /// **'reste sur {amount}'**
  String collectRemainingOf(String amount);

  /// No description provided for @contribInvalidAmount.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un montant versé valide.'**
  String get contribInvalidAmount;

  /// No description provided for @contribAmountExceedsDue.
  ///
  /// In fr, this message translates to:
  /// **'Le montant versé ne peut pas dépasser le montant dû.'**
  String get contribAmountExceedsDue;

  /// No description provided for @contribMarkedOnTimeReason.
  ///
  /// In fr, this message translates to:
  /// **'Marqué comme à temps par l’administratrice.'**
  String get contribMarkedOnTimeReason;

  /// No description provided for @contribAmountDue.
  ///
  /// In fr, this message translates to:
  /// **'Montant dû : {amount}'**
  String contribAmountDue(String amount);

  /// No description provided for @contribAmountPaid.
  ///
  /// In fr, this message translates to:
  /// **'Montant versé'**
  String get contribAmountPaid;

  /// No description provided for @contribPaymentDate.
  ///
  /// In fr, this message translates to:
  /// **'Date du paiement'**
  String get contribPaymentDate;

  /// No description provided for @contribIsLate.
  ///
  /// In fr, this message translates to:
  /// **'Ce paiement est-il en retard ?'**
  String get contribIsLate;

  /// No description provided for @contribOnTime.
  ///
  /// In fr, this message translates to:
  /// **'À temps'**
  String get contribOnTime;

  /// No description provided for @contribPenaltyWaived.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité levée'**
  String get contribPenaltyWaived;

  /// No description provided for @contribPenaltyComputed.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité calculée'**
  String get contribPenaltyComputed;

  /// No description provided for @contribCancelWaiver.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la levée'**
  String get contribCancelWaiver;

  /// No description provided for @contribWaivePenalty.
  ///
  /// In fr, this message translates to:
  /// **'Lever la pénalité'**
  String get contribWaivePenalty;

  /// No description provided for @contribSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la cotisation'**
  String get contribSubmit;

  /// No description provided for @declValidated.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration validée.'**
  String get declValidated;

  /// No description provided for @declRejected.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration refusée.'**
  String get declRejected;

  /// No description provided for @declTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration'**
  String get declTitle;

  /// No description provided for @declLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger cette déclaration.'**
  String get declLoadError;

  /// No description provided for @declNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette déclaration est introuvable.'**
  String get declNotFound;

  /// No description provided for @turnLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tour {position}'**
  String turnLabel(int position);

  /// No description provided for @declAmountDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Montant déclaré'**
  String get declAmountDeclared;

  /// No description provided for @declPaidOn.
  ///
  /// In fr, this message translates to:
  /// **'Payé le {date}'**
  String declPaidOn(String date);

  /// No description provided for @declRejectionReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus : {reason}'**
  String declRejectionReason(String reason);

  /// No description provided for @declProofOfPayment.
  ///
  /// In fr, this message translates to:
  /// **'Preuve de paiement'**
  String get declProofOfPayment;

  /// No description provided for @declApprove.
  ///
  /// In fr, this message translates to:
  /// **'Valider la déclaration'**
  String get declApprove;

  /// No description provided for @declReject.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get declReject;

  /// No description provided for @declNewDeclaration.
  ///
  /// In fr, this message translates to:
  /// **'Faire une nouvelle déclaration'**
  String get declNewDeclaration;

  /// No description provided for @declStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get declStatusPending;

  /// No description provided for @declStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get declStatusApproved;

  /// No description provided for @declStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contestée'**
  String get declStatusDisputed;

  /// No description provided for @declProofLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la preuve.'**
  String get declProofLoadError;

  /// No description provided for @declNoProof.
  ///
  /// In fr, this message translates to:
  /// **'Aucune preuve disponible.'**
  String get declNoProof;

  /// No description provided for @declEnlargeProof.
  ///
  /// In fr, this message translates to:
  /// **'Agrandir la preuve'**
  String get declEnlargeProof;

  /// No description provided for @declRejectReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la raison du refus.'**
  String get declRejectReasonRequired;

  /// No description provided for @declRejectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette déclaration'**
  String get declRejectTitle;

  /// No description provided for @declRejectHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. preuve illisible, montant incorrect…'**
  String get declRejectHint;

  /// No description provided for @declListLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les déclarations.'**
  String get declListLoadError;

  /// No description provided for @declNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune déclaration'**
  String get declNone;

  /// No description provided for @declNoneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Quand un membre signale avoir payé, sa déclaration et sa preuve apparaissent ici.'**
  String get declNoneMessage;

  /// No description provided for @unknownTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour inconnu'**
  String get unknownTurn;

  /// No description provided for @declGroupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tour {position} — {beneficiaries}'**
  String declGroupTitle(int position, String beneficiaries);

  /// No description provided for @declPendingOf.
  ///
  /// In fr, this message translates to:
  /// **'{pending} en attente sur {total}'**
  String declPendingOf(int pending, int total);

  /// No description provided for @declCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 déclaration} other{{count} déclarations}}'**
  String declCount(int count);

  /// No description provided for @waiverReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la raison de cette exception.'**
  String get waiverReasonRequired;

  /// No description provided for @waiverExplanation.
  ///
  /// In fr, this message translates to:
  /// **'La pénalité de retard calculée ne sera pas appliquée à cette cotisation. Expliquez pourquoi.'**
  String get waiverExplanation;

  /// No description provided for @waiverHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. panne réseau signalée à l’avance'**
  String get waiverHint;

  /// No description provided for @proofImageError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de récupérer l\'image. Réessayez.'**
  String get proofImageError;

  /// No description provided for @proofTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get proofTakePhoto;

  /// No description provided for @proofChooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get proofChooseFromGallery;

  /// No description provided for @proofRequired.
  ///
  /// In fr, this message translates to:
  /// **'Preuve (obligatoire)'**
  String get proofRequired;

  /// No description provided for @proofOptional.
  ///
  /// In fr, this message translates to:
  /// **'Preuve (optionnelle)'**
  String get proofOptional;

  /// No description provided for @proofRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la preuve'**
  String get proofRemove;

  /// No description provided for @proofCompressing.
  ///
  /// In fr, this message translates to:
  /// **'Compression en cours…'**
  String get proofCompressing;

  /// No description provided for @proofAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une preuve'**
  String get proofAdd;

  /// No description provided for @memberSpaceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon espace'**
  String get memberSpaceTitle;

  /// No description provided for @memberSpaceLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger votre espace.'**
  String get memberSpaceLoadError;

  /// No description provided for @memberSpaceNoMember.
  ///
  /// In fr, this message translates to:
  /// **'Aucune fiche membre associée à ce compte.'**
  String get memberSpaceNoMember;

  /// No description provided for @memberSpaceScheduleNotGenerated.
  ///
  /// In fr, this message translates to:
  /// **'L\'échéancier n\'a pas encore été généré par l\'administratrice.'**
  String get memberSpaceScheduleNotGenerated;

  /// No description provided for @memberSpaceAllTurnsPaid.
  ///
  /// In fr, this message translates to:
  /// **'Tous les tours ont été remis.'**
  String get memberSpaceAllTurnsPaid;

  /// No description provided for @memberSpaceToPayThisTurn.
  ///
  /// In fr, this message translates to:
  /// **'À régler pour ce tour'**
  String get memberSpaceToPayThisTurn;

  /// No description provided for @memberSpaceMyDeclarations.
  ///
  /// In fr, this message translates to:
  /// **'Mes déclarations'**
  String get memberSpaceMyDeclarations;

  /// No description provided for @memberSpaceDeclaredOn.
  ///
  /// In fr, this message translates to:
  /// **'Déclaré le {date}'**
  String memberSpaceDeclaredOn(String date);

  /// No description provided for @memberSpaceContributionHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des cotisations'**
  String get memberSpaceContributionHistory;

  /// No description provided for @declareInvalidAmount.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un montant valide.'**
  String get declareInvalidAmount;

  /// No description provided for @declareAmountExceedsRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Le montant ne peut pas dépasser le reste à devoir.'**
  String get declareAmountExceedsRemaining;

  /// No description provided for @declareProofRequired.
  ///
  /// In fr, this message translates to:
  /// **'Une preuve est obligatoire pour déclarer un paiement.'**
  String get declareProofRequired;

  /// No description provided for @declareSent.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration envoyée. En attente de validation par l\'administratrice.'**
  String get declareSent;

  /// No description provided for @declareTitle.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai payé'**
  String get declareTitle;

  /// No description provided for @declareNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom ne peut plus être déclaré pour le tour en cours.'**
  String get declareNotAllowed;

  /// No description provided for @declareRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste à devoir : {amount}'**
  String declareRemaining(String amount);

  /// No description provided for @declareSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la déclaration'**
  String get declareSubmit;

  /// No description provided for @myNamesNoCurrentTurn.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour en cours pour vos noms.'**
  String get myNamesNoCurrentTurn;

  /// No description provided for @myNamesDeclarationPending.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration en attente'**
  String get myNamesDeclarationPending;

  /// No description provided for @myNamesDeclarationDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration contestée'**
  String get myNamesDeclarationDisputed;

  /// No description provided for @myNamesShare.
  ///
  /// In fr, this message translates to:
  /// **'Part : {fraction}'**
  String myNamesShare(String fraction);

  /// No description provided for @situationNoUpcomingTurn.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour à venir pour vos noms.'**
  String get situationNoUpcomingTurn;

  /// No description provided for @situationYourNextTurn.
  ///
  /// In fr, this message translates to:
  /// **'Votre prochain tour'**
  String get situationYourNextTurn;

  /// No description provided for @situationTurnLine.
  ///
  /// In fr, this message translates to:
  /// **'{name} · tour {position} · {relative}'**
  String situationTurnLine(String name, int position, String relative);

  /// No description provided for @onboarding1Title.
  ///
  /// In fr, this message translates to:
  /// **'Votre tontine,\nsans cahier ni calculs'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Text.
  ///
  /// In fr, this message translates to:
  /// **'Membres, noms, parts et ordre des tours : tout le cercle est réglé une fois, puis {appName} tient le calendrier pour vous.'**
  String onboarding1Text(String appName);

  /// No description provided for @onboarding2Title.
  ///
  /// In fr, this message translates to:
  /// **'Chaque franc,\nsuivi en direct'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Text.
  ///
  /// In fr, this message translates to:
  /// **'Voyez qui a payé, qui est en retard et combien il reste à collecter pour le tour en cours. Les pénalités se calculent toutes seules.'**
  String get onboarding2Text;

  /// No description provided for @onboarding3Title.
  ///
  /// In fr, this message translates to:
  /// **'Les membres déclarent,\nvous validez'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Text.
  ///
  /// In fr, this message translates to:
  /// **'Chaque membre signale son paiement avec une preuve, depuis son téléphone. L\'administratrice vérifie et valide en un geste.'**
  String get onboarding3Text;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStart;

  /// No description provided for @onboardingHaveCode.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai reçu un code d\'invitation'**
  String get onboardingHaveCode;

  /// No description provided for @onboardingCircleCaption.
  ///
  /// In fr, this message translates to:
  /// **'Tour 5 · Aïcha reçoit la cagnotte'**
  String get onboardingCircleCaption;

  /// No description provided for @onboardingCollectOverline.
  ///
  /// In fr, this message translates to:
  /// **'COLLECTE · TOUR 3'**
  String get onboardingCollectOverline;

  /// No description provided for @onboardingDeclaredPayment.
  ///
  /// In fr, this message translates to:
  /// **'a déclaré un paiement'**
  String get onboardingDeclaredPayment;

  /// No description provided for @onboardingMobileMoneyReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Reçu Mobile Money joint'**
  String get onboardingMobileMoneyReceipt;

  /// No description provided for @errorAlreadyMember.
  ///
  /// In fr, this message translates to:
  /// **'Vous faites déjà partie de ce groupe.'**
  String get errorAlreadyMember;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est réservée au bureau du groupe.'**
  String get errorForbidden;

  /// No description provided for @errorDeclarationNotPending.
  ///
  /// In fr, this message translates to:
  /// **'Cette déclaration a déjà été traitée.'**
  String get errorDeclarationNotPending;

  /// No description provided for @errorTurnAlreadyPaid.
  ///
  /// In fr, this message translates to:
  /// **'Un tour déjà remis ne peut pas être déplacé.'**
  String get errorTurnAlreadyPaid;

  /// No description provided for @errorLastOwner.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe doit garder au moins un propriétaire.'**
  String get errorLastOwner;

  /// No description provided for @errorNamesQuotaReached.
  ///
  /// In fr, this message translates to:
  /// **'Tous les noms prévus pour la tontine sont déjà attribués.'**
  String get errorNamesQuotaReached;

  /// No description provided for @errorServerNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'L\'application n\'est pas reliée à son serveur. Contactez le support.'**
  String get errorServerNotConfigured;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez d\'abord votre adresse : ouvrez le lien reçu par email.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @verifyBodyLink.
  ///
  /// In fr, this message translates to:
  /// **'Un lien de confirmation a été envoyé à {email}. Ouvrez-le depuis ce téléphone pour entrer directement dans l\'application, ou connectez-vous ensuite.'**
  String verifyBodyLink(String email);

  /// No description provided for @verifyDoneSignIn.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai confirmé, me connecter'**
  String get verifyDoneSignIn;

  /// No description provided for @roleOwner.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get roleOwner;

  /// No description provided for @rolePresident.
  ///
  /// In fr, this message translates to:
  /// **'Président(e)'**
  String get rolePresident;

  /// No description provided for @roleTreasurer.
  ///
  /// In fr, this message translates to:
  /// **'Trésorier(ère)'**
  String get roleTreasurer;

  /// No description provided for @roleAuditor.
  ///
  /// In fr, this message translates to:
  /// **'Commissaire aux comptes'**
  String get roleAuditor;

  /// No description provided for @roleMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre'**
  String get roleMember;

  /// No description provided for @groupsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes groupes'**
  String get groupsTitle;

  /// No description provided for @groupsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Touchez un groupe pour l\'afficher.'**
  String get groupsSubtitle;

  /// No description provided for @groupsCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Affiché'**
  String get groupsCurrent;

  /// No description provided for @groupsJoinWithCode.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec un code'**
  String get groupsJoinWithCode;

  /// No description provided for @groupsSwitch.
  ///
  /// In fr, this message translates to:
  /// **'Changer de groupe'**
  String get groupsSwitch;

  /// No description provided for @settingsMyGroups.
  ///
  /// In fr, this message translates to:
  /// **'Mes groupes'**
  String get settingsMyGroups;

  /// No description provided for @settingsMyGroupsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 groupe · créer ou rejoindre un autre} other{{count} groupes · changer, créer ou rejoindre}}'**
  String settingsMyGroupsSubtitle(int count);

  /// No description provided for @loginContinueWithApple.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get loginContinueWithApple;

  /// No description provided for @newPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un nouveau mot de passe'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le mot de passe'**
  String get newPasswordSubmit;

  /// No description provided for @newPasswordSaved.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié.'**
  String get newPasswordSaved;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Définitif. Vos fiches restent dans les groupes, anonymisées.'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte et vos coordonnées seront effacés. Les cotisations et l\'historique restent dans vos groupes, sans votre nom de compte, pour ne pas fausser les comptes des autres membres. Un groupe dont vous êtes le seul membre sera supprimé. Cette action est irréversible.'**
  String get settingsDeleteAccountMessage;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @errorTransferOwnershipRequired.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes le seul propriétaire d\'un groupe : nommez d\'abord un autre propriétaire avant de supprimer votre compte.'**
  String get errorTransferOwnershipRequired;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est pas un numéro mobile camerounais valide.'**
  String get errorInvalidPhone;

  /// No description provided for @errorNotAShop.
  ///
  /// In fr, this message translates to:
  /// **'Ce groupe n\'est pas une boutique.'**
  String get errorNotAShop;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @groupTypeTontine.
  ///
  /// In fr, this message translates to:
  /// **'Tontine'**
  String get groupTypeTontine;

  /// No description provided for @groupTypeSavings.
  ///
  /// In fr, this message translates to:
  /// **'Caisse'**
  String get groupTypeSavings;

  /// No description provided for @groupTypeShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get groupTypeShop;

  /// No description provided for @groupsOpenShop.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir une boutique'**
  String get groupsOpenShop;

  /// No description provided for @welcomeShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ma boutique'**
  String get welcomeShopTitle;

  /// No description provided for @welcomeShopDescription.
  ///
  /// In fr, this message translates to:
  /// **'Vendez en paiements échelonnés, encaissez sur Mobile Money.'**
  String get welcomeShopDescription;

  /// No description provided for @categoryAppliances.
  ///
  /// In fr, this message translates to:
  /// **'Électroménager'**
  String get categoryAppliances;

  /// No description provided for @categoryPhones.
  ///
  /// In fr, this message translates to:
  /// **'Téléphonie'**
  String get categoryPhones;

  /// No description provided for @categoryFashion.
  ///
  /// In fr, this message translates to:
  /// **'Mode & beauté'**
  String get categoryFashion;

  /// No description provided for @categoryHome.
  ///
  /// In fr, this message translates to:
  /// **'Maison'**
  String get categoryHome;

  /// No description provided for @categoryFood.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation'**
  String get categoryFood;

  /// No description provided for @categoryBuilding.
  ///
  /// In fr, this message translates to:
  /// **'Matériaux'**
  String get categoryBuilding;

  /// No description provided for @categoryServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get categoryServices;

  /// No description provided for @categoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get categoryOther;

  /// No description provided for @operatorMtn.
  ///
  /// In fr, this message translates to:
  /// **'MTN MoMo'**
  String get operatorMtn;

  /// No description provided for @operatorOrange.
  ///
  /// In fr, this message translates to:
  /// **'Orange Money'**
  String get operatorOrange;

  /// No description provided for @shopCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ma boutique'**
  String get shopCreateTitle;

  /// No description provided for @shopStepIdentity.
  ///
  /// In fr, this message translates to:
  /// **'Votre boutique'**
  String get shopStepIdentity;

  /// No description provided for @shopStepIdentitySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Son nom et ce que vous vendez : c\'est ce que vos clients verront.'**
  String get shopStepIdentitySubtitle;

  /// No description provided for @shopStepContact.
  ///
  /// In fr, this message translates to:
  /// **'Où vous trouver'**
  String get shopStepContact;

  /// No description provided for @shopStepContactSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients sauront où vous êtes et qui appeler.'**
  String get shopStepContactSubtitle;

  /// No description provided for @shopStepPayout.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir l\'argent'**
  String get shopStepPayout;

  /// No description provided for @shopStepPayoutSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le compte Mobile Money où arrivent les paiements de vos clients.'**
  String get shopStepPayoutSubtitle;

  /// No description provided for @shopStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Tout est prêt ?'**
  String get shopStepReview;

  /// No description provided for @shopStepReviewSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez avant d\'ouvrir. Tout reste modifiable ensuite.'**
  String get shopStepReviewSubtitle;

  /// No description provided for @shopFieldName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la boutique'**
  String get shopFieldName;

  /// No description provided for @shopFieldNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Électro Akwa'**
  String get shopFieldNameHint;

  /// No description provided for @shopFieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous vendez'**
  String get shopFieldCategory;

  /// No description provided for @shopFieldTown.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get shopFieldTown;

  /// No description provided for @shopFieldTownHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Douala'**
  String get shopFieldTownHint;

  /// No description provided for @shopFieldContactPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone de la boutique'**
  String get shopFieldContactPhone;

  /// No description provided for @shopFieldContactPhoneHelp.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro que vos clients peuvent appeler.'**
  String get shopFieldContactPhoneHelp;

  /// No description provided for @shopFieldDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get shopFieldDescription;

  /// No description provided for @shopFieldDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Téléviseurs et réfrigérateurs, livraison dans tout Douala.'**
  String get shopFieldDescriptionHint;

  /// No description provided for @shopFieldOperator.
  ///
  /// In fr, this message translates to:
  /// **'Opérateur'**
  String get shopFieldOperator;

  /// No description provided for @shopFieldPayoutPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro Mobile Money'**
  String get shopFieldPayoutPhone;

  /// No description provided for @shopFieldHolder.
  ///
  /// In fr, this message translates to:
  /// **'Nom du titulaire'**
  String get shopFieldHolder;

  /// No description provided for @shopFieldHolderHelp.
  ///
  /// In fr, this message translates to:
  /// **'Tel qu\'enregistré chez l\'opérateur : vos clients le voient au moment de payer.'**
  String get shopFieldHolderHelp;

  /// No description provided for @shopUseContactPhone.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser le numéro de la boutique'**
  String get shopUseContactPhone;

  /// No description provided for @shopOperatorDetected.
  ///
  /// In fr, this message translates to:
  /// **'{operator} reconnu d\'après le numéro'**
  String shopOperatorDetected(String operator);

  /// No description provided for @shopPayoutSkip.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter plus tard'**
  String get shopPayoutSkip;

  /// No description provided for @shopPayoutSkipHint.
  ///
  /// In fr, this message translates to:
  /// **'Sans compte de versement, vos clients ne pourront pas encore payer en ligne.'**
  String get shopPayoutSkipHint;

  /// No description provided for @shopPayoutSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire de la boutique peut modifier ce compte.'**
  String get shopPayoutSecurity;

  /// No description provided for @shopReviewPayoutLater.
  ///
  /// In fr, this message translates to:
  /// **'À ajouter plus tard'**
  String get shopReviewPayoutLater;

  /// No description provided for @shopSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ma boutique'**
  String get shopSubmit;

  /// No description provided for @shopErrorName.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom d\'au moins 2 lettres.'**
  String get shopErrorName;

  /// No description provided for @shopErrorCategory.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ce que vous vendez.'**
  String get shopErrorCategory;

  /// No description provided for @shopErrorTown.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre ville.'**
  String get shopErrorTown;

  /// No description provided for @shopErrorPhone.
  ///
  /// In fr, this message translates to:
  /// **'9 chiffres commençant par 6, par exemple 677 12 34 56.'**
  String get shopErrorPhone;

  /// No description provided for @shopErrorHolder.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le nom du titulaire.'**
  String get shopErrorHolder;

  /// No description provided for @shopErrorOperator.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l\'opérateur.'**
  String get shopErrorOperator;

  /// No description provided for @shopSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre boutique est ouverte'**
  String get shopSuccessTitle;

  /// No description provided for @shopSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} est prête. Encore quelques pas et vos premiers clients pourront payer.'**
  String shopSuccessMessage(String name);

  /// No description provided for @shopSuccessCta.
  ///
  /// In fr, this message translates to:
  /// **'Aller à ma boutique'**
  String get shopSuccessCta;

  /// No description provided for @shopHomeFirstSteps.
  ///
  /// In fr, this message translates to:
  /// **'Premiers pas'**
  String get shopHomeFirstSteps;

  /// No description provided for @shopHomeProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total}'**
  String shopHomeProgress(int done, int total);

  /// No description provided for @shopTaskOpened.
  ///
  /// In fr, this message translates to:
  /// **'Boutique ouverte'**
  String get shopTaskOpened;

  /// No description provided for @shopTaskOpenedDescription.
  ///
  /// In fr, this message translates to:
  /// **'Votre vitrine existe : nom, ville et contact.'**
  String get shopTaskOpenedDescription;

  /// No description provided for @shopTaskPayout.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le compte de versement'**
  String get shopTaskPayout;

  /// No description provided for @shopTaskPayoutDescription.
  ///
  /// In fr, this message translates to:
  /// **'Pour recevoir les paiements Mobile Money.'**
  String get shopTaskPayoutDescription;

  /// No description provided for @shopTaskProducts.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter vos produits'**
  String get shopTaskProducts;

  /// No description provided for @shopTaskProductsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Avec leur prix et leur plan de paiement.'**
  String get shopTaskProductsDescription;

  /// No description provided for @shopTaskCustomers.
  ///
  /// In fr, this message translates to:
  /// **'Inviter vos premiers clients'**
  String get shopTaskCustomers;

  /// No description provided for @shopTaskCustomersDescription.
  ///
  /// In fr, this message translates to:
  /// **'Ils suivront leurs paiements depuis leur téléphone.'**
  String get shopTaskCustomersDescription;

  /// No description provided for @shopHomePayoutSection.
  ///
  /// In fr, this message translates to:
  /// **'Encaissement'**
  String get shopHomePayoutSection;

  /// No description provided for @shopHomePayoutMissing.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte de versement'**
  String get shopHomePayoutMissing;

  /// No description provided for @shopHomePayoutMissingOwner.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez-le pour que vos clients puissent payer.'**
  String get shopHomePayoutMissingOwner;

  /// No description provided for @shopHomePayoutMissingOther.
  ///
  /// In fr, this message translates to:
  /// **'Le propriétaire doit l\'ajouter.'**
  String get shopHomePayoutMissingOther;

  /// No description provided for @shopHomePayoutAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le compte'**
  String get shopHomePayoutAdd;

  /// No description provided for @shopHomeAboutSection.
  ///
  /// In fr, this message translates to:
  /// **'La boutique'**
  String get shopHomeAboutSection;

  /// No description provided for @shopHomeContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get shopHomeContact;

  /// No description provided for @shopHomeNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette boutique n\'est plus accessible.'**
  String get shopHomeNotFound;

  /// No description provided for @payoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte de versement'**
  String get payoutTitle;

  /// No description provided for @payoutSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les paiements de vos clients arrivent sur ce compte.'**
  String get payoutSubtitle;

  /// No description provided for @payoutSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le compte'**
  String get payoutSave;

  /// No description provided for @payoutSaved.
  ///
  /// In fr, this message translates to:
  /// **'Compte de versement enregistré.'**
  String get payoutSaved;

  /// No description provided for @commonCopyNumber.
  ///
  /// In fr, this message translates to:
  /// **'Copier le numéro'**
  String get commonCopyNumber;

  /// No description provided for @commonNumberCopied.
  ///
  /// In fr, this message translates to:
  /// **'Numéro copié.'**
  String get commonNumberCopied;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonLess.
  ///
  /// In fr, this message translates to:
  /// **'Moins'**
  String get commonLess;

  /// No description provided for @commonMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get commonMore;

  /// No description provided for @reasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un motif.'**
  String get reasonRequired;

  /// No description provided for @welcomeBuyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Acheter à crédit'**
  String get welcomeBuyTitle;

  /// No description provided for @welcomeBuyDescription.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un produit dans une boutique et payez-le petit à petit.'**
  String get welcomeBuyDescription;

  /// No description provided for @groupsMarketSection.
  ///
  /// In fr, this message translates to:
  /// **'Acheter'**
  String get groupsMarketSection;

  /// No description provided for @groupsExploreMarket.
  ///
  /// In fr, this message translates to:
  /// **'Explorer le marché'**
  String get groupsExploreMarket;

  /// No description provided for @marketTitle.
  ///
  /// In fr, this message translates to:
  /// **'Marché'**
  String get marketTitle;

  /// No description provided for @marketHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Achetez maintenant, payez petit à petit'**
  String get marketHeadline;

  /// No description provided for @marketSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Boutique, ville…'**
  String get marketSearchHint;

  /// No description provided for @marketAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get marketAllCategories;

  /// No description provided for @marketEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune boutique ne vend encore à crédit.'**
  String get marketEmpty;

  /// No description provided for @marketNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune boutique ne correspond à votre recherche.'**
  String get marketNoResult;

  /// No description provided for @marketShopSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 produit} other{{count} produits}} · dès {minPrice}'**
  String marketShopSummary(int count, String minPrice);

  /// No description provided for @marketProductsSection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 produit} other{{count} produits}}'**
  String marketProductsSection(int count);

  /// No description provided for @marketNoProducts.
  ///
  /// In fr, this message translates to:
  /// **'Cette boutique n’a aucun produit en vente pour le moment.'**
  String get marketNoProducts;

  /// No description provided for @marketBuyOnCredit.
  ///
  /// In fr, this message translates to:
  /// **'Acheter à crédit'**
  String get marketBuyOnCredit;

  /// No description provided for @escrowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement protégé'**
  String get escrowTitle;

  /// No description provided for @escrowExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Payé dans l’application, votre argent est retenu jusqu’à ce que vous confirmiez avoir reçu le produit. En cas d’annulation, il vous est remboursé.'**
  String get escrowExplanation;

  /// No description provided for @paymentModeApp.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’application'**
  String get paymentModeApp;

  /// No description provided for @paymentModeOffApp.
  ///
  /// In fr, this message translates to:
  /// **'Directement à la boutique'**
  String get paymentModeOffApp;

  /// No description provided for @periodicityWeekly.
  ///
  /// In fr, this message translates to:
  /// **'Chaque semaine'**
  String get periodicityWeekly;

  /// No description provided for @periodicityMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Chaque mois'**
  String get periodicityMonthly;

  /// No description provided for @planWeekly.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 paiement de {amount}} other{{count} semaines × {amount}}}'**
  String planWeekly(int count, String amount);

  /// No description provided for @planMonthly.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 paiement de {amount}} other{{count} mois × {amount}}}'**
  String planMonthly(int count, String amount);

  /// No description provided for @orderStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get orderStatusPending;

  /// No description provided for @orderStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get orderStatusRejected;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get orderStatusActive;

  /// No description provided for @orderStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get orderStatusPaid;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé'**
  String get orderStatusDisputed;

  /// No description provided for @paymentStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get paymentStatusConfirmed;

  /// No description provided for @paymentStatusContested.
  ///
  /// In fr, this message translates to:
  /// **'Contesté'**
  String get paymentStatusContested;

  /// No description provided for @paymentStatusEscrow.
  ///
  /// In fr, this message translates to:
  /// **'Protégé'**
  String get paymentStatusEscrow;

  /// No description provided for @paymentStatusReleased.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get paymentStatusReleased;

  /// No description provided for @paymentStatusRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get paymentStatusRefunded;

  /// No description provided for @purchaseSchedulePreview.
  ///
  /// In fr, this message translates to:
  /// **'Votre plan de paiement'**
  String get purchaseSchedulePreview;

  /// No description provided for @purchaseInstallmentNumber.
  ///
  /// In fr, this message translates to:
  /// **'Échéance {number}'**
  String purchaseInstallmentNumber(int number);

  /// No description provided for @purchaseInstallmentPartial.
  ///
  /// In fr, this message translates to:
  /// **'{amount} déjà payés'**
  String purchaseInstallmentPartial(String amount);

  /// No description provided for @purchaseFirstDueOnAcceptance.
  ///
  /// In fr, this message translates to:
  /// **'À l’acceptation'**
  String get purchaseFirstDueOnAcceptance;

  /// No description provided for @purchaseMoreInstallments.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{+ 1 autre échéance} other{+ {count} autres échéances}}'**
  String purchaseMoreInstallments(int count);

  /// No description provided for @purchaseYourDetails.
  ///
  /// In fr, this message translates to:
  /// **'Vos coordonnées'**
  String get purchaseYourDetails;

  /// No description provided for @purchaseFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get purchaseFullName;

  /// No description provided for @purchaseNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre nom (2 caractères au moins).'**
  String get purchaseNameRequired;

  /// No description provided for @purchasePhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get purchasePhone;

  /// No description provided for @purchasePhoneHelp.
  ///
  /// In fr, this message translates to:
  /// **'La boutique vous appellera à ce numéro.'**
  String get purchasePhoneHelp;

  /// No description provided for @purchaseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message à la boutique (facultatif)'**
  String get purchaseMessage;

  /// No description provided for @purchaseMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Couleur, taille, date de retrait souhaitée…'**
  String get purchaseMessageHint;

  /// No description provided for @purchaseSendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get purchaseSendRequest;

  /// No description provided for @purchaseRequestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée à la boutique.'**
  String get purchaseRequestSent;

  /// No description provided for @purchasesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes achats'**
  String get purchasesTitle;

  /// No description provided for @purchasesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun achat pour l’instant'**
  String get purchasesEmptyTitle;

  /// No description provided for @purchasesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez un produit sur le marché et payez-le en plusieurs fois.'**
  String get purchasesEmpty;

  /// No description provided for @purchasesExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer le marché'**
  String get purchasesExplore;

  /// No description provided for @purchasesToPay.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get purchasesToPay;

  /// No description provided for @purchasesWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get purchasesWaiting;

  /// No description provided for @purchasesDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminés'**
  String get purchasesDone;

  /// No description provided for @purchasesLeftToPay.
  ///
  /// In fr, this message translates to:
  /// **'Reste à payer'**
  String get purchasesLeftToPay;

  /// No description provided for @purchasesNextDue.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine échéance : {amount} {when} · {product}'**
  String purchasesNextDue(String amount, String when, String product);

  /// No description provided for @purchasesPaidTotal.
  ///
  /// In fr, this message translates to:
  /// **'Déjà payé'**
  String get purchasesPaidTotal;

  /// No description provided for @purchasesInEscrow.
  ///
  /// In fr, this message translates to:
  /// **'Protégé'**
  String get purchasesInEscrow;

  /// No description provided for @purchaseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon achat'**
  String get purchaseTitle;

  /// No description provided for @purchaseNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande est introuvable.'**
  String get purchaseNotFound;

  /// No description provided for @purchasePaidOf.
  ///
  /// In fr, this message translates to:
  /// **'{paid} sur {total}'**
  String purchasePaidOf(String paid, String total);

  /// No description provided for @purchaseRemaining.
  ///
  /// In fr, this message translates to:
  /// **'reste {amount}'**
  String purchaseRemaining(String amount);

  /// No description provided for @purchaseLate.
  ///
  /// In fr, this message translates to:
  /// **'En retard : {amount}'**
  String purchaseLate(String amount);

  /// No description provided for @purchaseNextInstallment.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine échéance : {amount} {when}'**
  String purchaseNextInstallment(String amount, String when);

  /// No description provided for @purchaseConfirmReceptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Tout est payé : confirmez la réception une fois le produit en main.'**
  String get purchaseConfirmReceptionHint;

  /// No description provided for @purchaseViewProof.
  ///
  /// In fr, this message translates to:
  /// **'Voir la preuve'**
  String get purchaseViewProof;

  /// No description provided for @purchaseHeldInEscrow.
  ///
  /// In fr, this message translates to:
  /// **'{amount} protégés'**
  String purchaseHeldInEscrow(String amount);

  /// No description provided for @purchaseBeingChecked.
  ///
  /// In fr, this message translates to:
  /// **'{amount} en vérification'**
  String purchaseBeingChecked(String amount);

  /// No description provided for @purchasePlanSection.
  ///
  /// In fr, this message translates to:
  /// **'Plan de paiement'**
  String get purchasePlanSection;

  /// No description provided for @purchasePaymentsSection.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 paiement} other{{count} paiements}}'**
  String purchasePaymentsSection(int count);

  /// No description provided for @purchaseShopContact.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get purchaseShopContact;

  /// No description provided for @purchaseRequestedOn.
  ///
  /// In fr, this message translates to:
  /// **'Demande du {date}'**
  String purchaseRequestedOn(String date);

  /// No description provided for @purchasePendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get purchasePendingTitle;

  /// No description provided for @purchasePendingMessage.
  ///
  /// In fr, this message translates to:
  /// **'{shop} doit l’accepter avant que vous ne commenciez à payer.'**
  String purchasePendingMessage(String shop);

  /// No description provided for @purchaseWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ma demande'**
  String get purchaseWithdraw;

  /// No description provided for @purchaseWithdrawTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la demande ?'**
  String get purchaseWithdrawTitle;

  /// No description provided for @purchaseWithdrawMessage.
  ///
  /// In fr, this message translates to:
  /// **'La boutique ne la verra plus. Vous pourrez en envoyer une autre.'**
  String get purchaseWithdrawMessage;

  /// No description provided for @purchaseWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Demande retirée.'**
  String get purchaseWithdrawn;

  /// No description provided for @purchaseRejectedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get purchaseRejectedTitle;

  /// No description provided for @purchaseRejectedNoReason.
  ///
  /// In fr, this message translates to:
  /// **'La boutique n’a pas donné de motif.'**
  String get purchaseRejectedNoReason;

  /// No description provided for @purchaseCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get purchaseCancelledTitle;

  /// No description provided for @purchaseCancelledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande n’est plus active.'**
  String get purchaseCancelledMessage;

  /// No description provided for @purchaseRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Les paiements faits dans l’application vous ont été remboursés.'**
  String get purchaseRefunded;

  /// No description provided for @purchaseActiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Payez à votre rythme : chaque paiement réduit le reste, même partiel.'**
  String get purchaseActiveMessage;

  /// No description provided for @purchasePay.
  ///
  /// In fr, this message translates to:
  /// **'Payer une échéance'**
  String get purchasePay;

  /// No description provided for @purchaseAllDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Tout le reste est déjà déclaré : la boutique vérifie vos paiements.'**
  String get purchaseAllDeclared;

  /// No description provided for @purchasePaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout est payé'**
  String get purchasePaidTitle;

  /// No description provided for @purchasePaidWaitingHandover.
  ///
  /// In fr, this message translates to:
  /// **'{shop} prépare votre produit. Confirmez la réception dès que vous l’avez : le paiement protégé lui sera alors versé.'**
  String purchasePaidWaitingHandover(String shop);

  /// No description provided for @purchaseHandedOver.
  ///
  /// In fr, this message translates to:
  /// **'La boutique indique vous avoir remis le produit le {date}. Sans réclamation de votre part, le paiement lui sera versé à partir du {releaseDate}.'**
  String purchaseHandedOver(String date, String releaseDate);

  /// No description provided for @purchaseConfirmReception.
  ///
  /// In fr, this message translates to:
  /// **'J’ai reçu mon produit'**
  String get purchaseConfirmReception;

  /// No description provided for @purchaseConfirmReceptionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la réception ?'**
  String get purchaseConfirmReceptionTitle;

  /// No description provided for @purchaseConfirmReceptionMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement protégé sera versé à {shop}. Ne confirmez qu’une fois le produit en main et en bon état.'**
  String purchaseConfirmReceptionMessage(String shop);

  /// No description provided for @purchaseReceptionConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Réception confirmée. Merci !'**
  String get purchaseReceptionConfirmed;

  /// No description provided for @purchaseDeliveredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Produit reçu'**
  String get purchaseDeliveredTitle;

  /// No description provided for @purchaseDeliveredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Achat terminé le {date}.'**
  String purchaseDeliveredMessage(String date);

  /// No description provided for @purchaseReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get purchaseReport;

  /// No description provided for @purchaseReportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get purchaseReportTitle;

  /// No description provided for @purchaseReportHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème : produit absent, abîmé, différent…'**
  String get purchaseReportHint;

  /// No description provided for @purchaseReported.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé : le paiement protégé est gelé jusqu’à ce qu’il soit réglé.'**
  String get purchaseReported;

  /// No description provided for @purchaseDisputeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé'**
  String get purchaseDisputeTitle;

  /// No description provided for @purchaseDisputeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement protégé est gelé. Contactez la boutique ; une fois le problème réglé, indiquez-le ici.'**
  String get purchaseDisputeMessage;

  /// No description provided for @purchaseResolveProblem.
  ///
  /// In fr, this message translates to:
  /// **'Le problème est réglé'**
  String get purchaseResolveProblem;

  /// No description provided for @purchaseProblemResolved.
  ///
  /// In fr, this message translates to:
  /// **'C’est noté : la commande reprend son cours.'**
  String get purchaseProblemResolved;

  /// No description provided for @purchasePayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get purchasePayTitle;

  /// No description provided for @purchaseNothingToPay.
  ///
  /// In fr, this message translates to:
  /// **'Rien à payer sur cette commande pour le moment.'**
  String get purchaseNothingToPay;

  /// No description provided for @purchaseRemainingToPay.
  ///
  /// In fr, this message translates to:
  /// **'Reste à payer : {amount} à {shop}'**
  String purchaseRemainingToPay(String amount, String shop);

  /// No description provided for @purchasePaymentMode.
  ///
  /// In fr, this message translates to:
  /// **'Comment payez-vous ?'**
  String get purchasePaymentMode;

  /// No description provided for @purchaseRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandé'**
  String get purchaseRecommended;

  /// No description provided for @purchaseModeAppDetail.
  ///
  /// In fr, this message translates to:
  /// **'Mobile Money depuis l’application. L’argent reste protégé jusqu’à la réception du produit.'**
  String get purchaseModeAppDetail;

  /// No description provided for @purchaseModeOffAppDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà payé en main propre ou par transfert : joignez la preuve, la boutique la vérifie.'**
  String get purchaseModeOffAppDetail;

  /// No description provided for @purchaseAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get purchaseAmount;

  /// No description provided for @purchaseAmountTooHigh.
  ///
  /// In fr, this message translates to:
  /// **'Au plus {amount}.'**
  String purchaseAmountTooHigh(String amount);

  /// No description provided for @purchasePayingNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro Mobile Money à débiter'**
  String get purchasePayingNumber;

  /// No description provided for @purchaseOperatorRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l’opérateur.'**
  String get purchaseOperatorRequired;

  /// No description provided for @purchasePayNow.
  ///
  /// In fr, this message translates to:
  /// **'Payer maintenant'**
  String get purchasePayNow;

  /// No description provided for @purchasePayNowFootnote.
  ///
  /// In fr, this message translates to:
  /// **'Vous validerez le paiement sur votre téléphone. Il est retenu jusqu’à la réception du produit.'**
  String get purchasePayNowFootnote;

  /// No description provided for @purchaseDeclarePayment.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la preuve'**
  String get purchaseDeclarePayment;

  /// No description provided for @purchaseDeclareFootnote.
  ///
  /// In fr, this message translates to:
  /// **'Ce paiement compte dès que la boutique le confirme.'**
  String get purchaseDeclareFootnote;

  /// No description provided for @purchasePaidInApp.
  ///
  /// In fr, this message translates to:
  /// **'{amount} payés et protégés.'**
  String purchasePaidInApp(String amount);

  /// No description provided for @purchasePaymentDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Paiement envoyé à la boutique pour vérification.'**
  String get purchasePaymentDeclared;

  /// No description provided for @purchaseInAppUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement dans l’application n’est pas encore disponible. Payez la boutique directement et envoyez la preuve.'**
  String get purchaseInAppUnavailable;

  /// No description provided for @shopHomeAllHandled.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get shopHomeAllHandled;

  /// No description provided for @shopHomeToHandle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 à traiter} other{{count} à traiter}}'**
  String shopHomeToHandle(int count);

  /// No description provided for @shopHomeListedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Visible sur le marché'**
  String get shopHomeListedTitle;

  /// No description provided for @shopHomeListedHint.
  ///
  /// In fr, this message translates to:
  /// **'Les clients voient vos produits en vente et peuvent demander à les acheter à crédit.'**
  String get shopHomeListedHint;

  /// No description provided for @shopHomeListed.
  ///
  /// In fr, this message translates to:
  /// **'Votre boutique est visible sur le marché.'**
  String get shopHomeListed;

  /// No description provided for @shopHomeUnlisted.
  ///
  /// In fr, this message translates to:
  /// **'Votre boutique n’est plus visible sur le marché.'**
  String get shopHomeUnlisted;

  /// No description provided for @shopProductsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get shopProductsTitle;

  /// No description provided for @shopProductsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit'**
  String get shopProductsEmptyTitle;

  /// No description provided for @shopProductsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez ce que vous vendez à crédit : vos clients pourront le demander depuis le marché.'**
  String get shopProductsEmpty;

  /// No description provided for @shopProductAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un produit'**
  String get shopProductAdd;

  /// No description provided for @shopProductHidden.
  ///
  /// In fr, this message translates to:
  /// **'Retiré'**
  String get shopProductHidden;

  /// No description provided for @shopProductNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get shopProductNew;

  /// No description provided for @shopProductEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get shopProductEdit;

  /// No description provided for @shopProductName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get shopProductName;

  /// No description provided for @shopProductNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : Réfrigérateur 180 L'**
  String get shopProductNameHint;

  /// No description provided for @shopProductNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un nom (2 caractères au moins).'**
  String get shopProductNameRequired;

  /// No description provided for @shopProductDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get shopProductDescription;

  /// No description provided for @shopProductPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix total'**
  String get shopProductPrice;

  /// No description provided for @shopProductPriceRange.
  ///
  /// In fr, this message translates to:
  /// **'Entre {min} et {max}.'**
  String shopProductPriceRange(String min, String max);

  /// No description provided for @shopProductRhythm.
  ///
  /// In fr, this message translates to:
  /// **'Rythme des paiements'**
  String get shopProductRhythm;

  /// No description provided for @shopProductInstallments.
  ///
  /// In fr, this message translates to:
  /// **'Nombre d’échéances'**
  String get shopProductInstallments;

  /// No description provided for @shopProductPlanPreviewEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le prix pour voir le plan.'**
  String get shopProductPlanPreviewEmpty;

  /// No description provided for @shopProductOnSale.
  ///
  /// In fr, this message translates to:
  /// **'En vente'**
  String get shopProductOnSale;

  /// No description provided for @shopProductOnSaleHint.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de la vente, il n’apparaît plus sur le marché ; les commandes en cours continuent.'**
  String get shopProductOnSaleHint;

  /// No description provided for @shopProductCreate.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le produit'**
  String get shopProductCreate;

  /// No description provided for @shopProductCreated.
  ///
  /// In fr, this message translates to:
  /// **'Produit ajouté.'**
  String get shopProductCreated;

  /// No description provided for @shopProductSaved.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré.'**
  String get shopProductSaved;

  /// No description provided for @shopProductDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce produit ?'**
  String get shopProductDeleteTitle;

  /// No description provided for @shopProductDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il disparaît de votre catalogue. Un produit déjà commandé ne peut pas être supprimé : retirez-le de la vente.'**
  String get shopProductDeleteMessage;

  /// No description provided for @shopProductDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Produit supprimé.'**
  String get shopProductDeleted;

  /// No description provided for @shopOrdersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get shopOrdersTitle;

  /// No description provided for @shopOrdersToHandle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter ({count})'**
  String shopOrdersToHandle(int count);

  /// No description provided for @shopOrdersActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get shopOrdersActive;

  /// No description provided for @shopOrdersClosed.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get shopOrdersClosed;

  /// No description provided for @shopOrdersNothingToHandle.
  ///
  /// In fr, this message translates to:
  /// **'Rien à traiter. Les nouvelles demandes et les paiements à vérifier arrivent ici.'**
  String get shopOrdersNothingToHandle;

  /// No description provided for @shopOrdersNoneActive.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande en cours.'**
  String get shopOrdersNoneActive;

  /// No description provided for @shopOrdersNoneClosed.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande terminée.'**
  String get shopOrdersNoneClosed;

  /// No description provided for @shopOrderReasonNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande : acceptez ou refusez'**
  String get shopOrderReasonNew;

  /// No description provided for @shopOrderReasonDispute.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé par le client'**
  String get shopOrderReasonDispute;

  /// No description provided for @shopOrderReasonCheck.
  ///
  /// In fr, this message translates to:
  /// **'{amount} à vérifier'**
  String shopOrderReasonCheck(String amount);

  /// No description provided for @shopOrderReasonHandover.
  ///
  /// In fr, this message translates to:
  /// **'Payée : remettez le produit'**
  String get shopOrderReasonHandover;

  /// No description provided for @shopOrderLate.
  ///
  /// In fr, this message translates to:
  /// **'Retard : {amount}'**
  String shopOrderLate(String amount);

  /// No description provided for @shopOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get shopOrderTitle;

  /// No description provided for @shopOrderCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get shopOrderCustomer;

  /// No description provided for @shopOrderEscrowHeld.
  ///
  /// In fr, this message translates to:
  /// **'{amount} protégés, versés à la réception.'**
  String shopOrderEscrowHeld(String amount);

  /// No description provided for @shopOrderNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande'**
  String get shopOrderNewTitle;

  /// No description provided for @shopOrderNewMessage.
  ///
  /// In fr, this message translates to:
  /// **'En acceptant, le plan de paiement démarre aujourd’hui. Vérifiez d’abord que le produit est disponible.'**
  String get shopOrderNewMessage;

  /// No description provided for @shopOrderAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get shopOrderAccept;

  /// No description provided for @shopOrderAcceptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accepter la demande ?'**
  String get shopOrderAcceptTitle;

  /// No description provided for @shopOrderAcceptMessage.
  ///
  /// In fr, this message translates to:
  /// **'{customer} pourra commencer à payer : {plan}.'**
  String shopOrderAcceptMessage(String customer, String plan);

  /// No description provided for @shopOrderAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Demande acceptée.'**
  String get shopOrderAccepted;

  /// No description provided for @shopOrderReject.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get shopOrderReject;

  /// No description provided for @shopOrderRejectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande'**
  String get shopOrderRejectTitle;

  /// No description provided for @shopOrderRejectHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez au client pourquoi (rupture de stock…).'**
  String get shopOrderRejectHint;

  /// No description provided for @shopOrderRejected.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée.'**
  String get shopOrderRejected;

  /// No description provided for @shopOrderNextDue.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine échéance : {amount} {when}'**
  String shopOrderNextDue(String amount, String when);

  /// No description provided for @shopOrderActiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client paie ses échéances. Vous serez prévenu des paiements à vérifier.'**
  String get shopOrderActiveMessage;

  /// No description provided for @shopOrderCheckBelow.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement déclaré attend votre vérification, plus bas.'**
  String get shopOrderCheckBelow;

  /// No description provided for @shopOrderPaidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande payée'**
  String get shopOrderPaidTitle;

  /// No description provided for @shopOrderPaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'Remettez le produit au client, puis indiquez-le ici.'**
  String get shopOrderPaidMessage;

  /// No description provided for @shopOrderHandover.
  ///
  /// In fr, this message translates to:
  /// **'J’ai remis le produit'**
  String get shopOrderHandover;

  /// No description provided for @shopOrderHandoverTitle.
  ///
  /// In fr, this message translates to:
  /// **'Produit remis ?'**
  String get shopOrderHandoverTitle;

  /// No description provided for @shopOrderHandoverMessage.
  ///
  /// In fr, this message translates to:
  /// **'{customer} sera invité à confirmer la réception. Sans réclamation sous 7 jours, vous pourrez débloquer le paiement protégé.'**
  String shopOrderHandoverMessage(String customer);

  /// No description provided for @shopOrderHandedOver.
  ///
  /// In fr, this message translates to:
  /// **'Remise enregistrée.'**
  String get shopOrderHandedOver;

  /// No description provided for @shopOrderWaitingConfirmationTitle.
  ///
  /// In fr, this message translates to:
  /// **'En attente de la confirmation du client'**
  String get shopOrderWaitingConfirmationTitle;

  /// No description provided for @shopOrderReleaseAllowed.
  ///
  /// In fr, this message translates to:
  /// **'7 jours sont passés sans réclamation : vous pouvez débloquer le paiement.'**
  String get shopOrderReleaseAllowed;

  /// No description provided for @shopOrderReleaseFrom.
  ///
  /// In fr, this message translates to:
  /// **'Sans réclamation, vous pourrez débloquer le paiement à partir du {date}.'**
  String shopOrderReleaseFrom(String date);

  /// No description provided for @shopOrderRelease.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer le paiement'**
  String get shopOrderRelease;

  /// No description provided for @shopOrderReleased.
  ///
  /// In fr, this message translates to:
  /// **'Paiement débloqué : il est versé sur votre compte.'**
  String get shopOrderReleased;

  /// No description provided for @shopOrderDisputeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé'**
  String get shopOrderDisputeTitle;

  /// No description provided for @shopOrderDisputeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement protégé est gelé. Contactez le client ; il lèvera le signalement une fois le problème réglé.'**
  String get shopOrderDisputeMessage;

  /// No description provided for @shopOrderDeliveredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le client a confirmé la réception.'**
  String get shopOrderDeliveredMessage;

  /// No description provided for @shopOrderClosedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande est close.'**
  String get shopOrderClosedMessage;

  /// No description provided for @shopOrderCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get shopOrderCancel;

  /// No description provided for @shopOrderCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get shopOrderCancelTitle;

  /// No description provided for @shopOrderCancelReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Motif communiqué au client'**
  String get shopOrderCancelReasonHint;

  /// No description provided for @shopOrderCancelHint.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera prévenu.'**
  String get shopOrderCancelHint;

  /// No description provided for @shopOrderCancelRefundHint.
  ///
  /// In fr, this message translates to:
  /// **'{amount} payés dans l’application seront remboursés au client.'**
  String shopOrderCancelRefundHint(String amount);

  /// No description provided for @shopOrderCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée.'**
  String get shopOrderCancelled;

  /// No description provided for @shopPaymentConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get shopPaymentConfirm;

  /// No description provided for @shopPaymentConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'{amount} confirmés.'**
  String shopPaymentConfirmed(String amount);

  /// No description provided for @shopPaymentContest.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get shopPaymentContest;

  /// No description provided for @shopPaymentContestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contester ce paiement'**
  String get shopPaymentContestTitle;

  /// No description provided for @shopPaymentContestHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : rien reçu sur le compte, montant différent…'**
  String get shopPaymentContestHint;

  /// No description provided for @shopPaymentContested.
  ///
  /// In fr, this message translates to:
  /// **'Paiement contesté.'**
  String get shopPaymentContested;

  /// No description provided for @shopStatsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get shopStatsTitle;

  /// No description provided for @shopStatsThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé ce mois-ci'**
  String get shopStatsThisMonth;

  /// No description provided for @shopStatsVsLastMonth.
  ///
  /// In fr, this message translates to:
  /// **'{delta} par rapport au mois dernier'**
  String shopStatsVsLastMonth(String delta);

  /// No description provided for @shopStatsEscrow.
  ///
  /// In fr, this message translates to:
  /// **'Protégé'**
  String get shopStatsEscrow;

  /// No description provided for @shopStatsPaidOut.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get shopStatsPaidOut;

  /// No description provided for @shopStatsOutstanding.
  ///
  /// In fr, this message translates to:
  /// **'Reste à encaisser'**
  String get shopStatsOutstanding;

  /// No description provided for @shopStatsToCheck.
  ///
  /// In fr, this message translates to:
  /// **'Paiements à vérifier'**
  String get shopStatsToCheck;

  /// No description provided for @shopStatsOrders.
  ///
  /// In fr, this message translates to:
  /// **'Commandes en cours'**
  String get shopStatsOrders;

  /// No description provided for @shopStatsOrdersDetail.
  ///
  /// In fr, this message translates to:
  /// **'{pending} en attente · {delivered} livrées'**
  String shopStatsOrdersDetail(int pending, int delivered);

  /// No description provided for @shopStatsAcceptance.
  ///
  /// In fr, this message translates to:
  /// **'Demandes acceptées'**
  String get shopStatsAcceptance;

  /// No description provided for @shopStatsInAppShare.
  ///
  /// In fr, this message translates to:
  /// **'{share} payé dans l’app'**
  String shopStatsInAppShare(String share);

  /// No description provided for @shopStatsMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Encaissements sur 6 mois'**
  String get shopStatsMonthly;

  /// No description provided for @shopStatsChartLabel.
  ///
  /// In fr, this message translates to:
  /// **'Encaissements par mois, dans l’application et hors application'**
  String get shopStatsChartLabel;

  /// No description provided for @shopStatsMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get shopStatsMonth;

  /// No description provided for @shopStatsTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get shopStatsTotal;

  /// No description provided for @shopStatsTopProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits qui vendent'**
  String get shopStatsTopProducts;

  /// No description provided for @shopStatsOrderCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 commande} other{{count} commandes}}'**
  String shopStatsOrderCount(int count);

  /// No description provided for @errorAmountExceedsRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Ce montant dépasse ce qu’il reste à payer.'**
  String get errorAmountExceedsRemaining;

  /// No description provided for @errorDemoDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Les données de démonstration ne sont pas activées sur ce serveur.'**
  String get errorDemoDisabled;

  /// No description provided for @errorInvalidAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant invalide.'**
  String get errorInvalidAmount;

  /// No description provided for @errorInvalidOperator.
  ///
  /// In fr, this message translates to:
  /// **'Opérateur non pris en charge.'**
  String get errorInvalidOperator;

  /// No description provided for @errorInvalidPaymentDate.
  ///
  /// In fr, this message translates to:
  /// **'La date du paiement ne peut pas être dans le futur.'**
  String get errorInvalidPaymentDate;

  /// No description provided for @errorOpenOrders.
  ///
  /// In fr, this message translates to:
  /// **'Des achats ou des commandes sont en cours : terminez-les ou annulez-les d’abord.'**
  String get errorOpenOrders;

  /// No description provided for @errorOrderAlreadyOpen.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà une commande en cours pour ce produit.'**
  String get errorOrderAlreadyOpen;

  /// No description provided for @errorOrderNotActive.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande n’est pas en cours de paiement.'**
  String get errorOrderNotActive;

  /// No description provided for @errorOrderNotDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Aucun problème n’est signalé sur cette commande.'**
  String get errorOrderNotDisputed;

  /// No description provided for @errorOrderNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette commande est introuvable.'**
  String get errorOrderNotFound;

  /// No description provided for @errorOrderNotPaid.
  ///
  /// In fr, this message translates to:
  /// **'La commande n’est pas encore entièrement payée.'**
  String get errorOrderNotPaid;

  /// No description provided for @errorOrderNotPending.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande a déjà reçu une réponse.'**
  String get errorOrderNotPending;

  /// No description provided for @errorOwnShop.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas acheter dans votre propre boutique.'**
  String get errorOwnShop;

  /// No description provided for @errorPaymentDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a été refusé par l’opérateur. Vérifiez votre solde et réessayez.'**
  String get errorPaymentDeclined;

  /// No description provided for @errorPaymentNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce paiement est introuvable.'**
  String get errorPaymentNotFound;

  /// No description provided for @errorPaymentNotPending.
  ///
  /// In fr, this message translates to:
  /// **'Ce paiement a déjà été vérifié.'**
  String get errorPaymentNotPending;

  /// No description provided for @errorPayoutAccountMissing.
  ///
  /// In fr, this message translates to:
  /// **'La boutique n’a pas encore de compte de versement.'**
  String get errorPayoutAccountMissing;

  /// No description provided for @errorProductUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n’est plus en vente.'**
  String get errorProductUnavailable;

  /// No description provided for @errorProofRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une preuve de paiement.'**
  String get errorProofRequired;

  /// No description provided for @errorProviderNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement dans l’application n’est pas encore disponible.'**
  String get errorProviderNotConfigured;

  /// No description provided for @errorRefundIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Un remboursement n’a pas abouti. L’annulation est suspendue ; réessayez dans un instant.'**
  String get errorRefundIncomplete;

  /// No description provided for @errorReleaseNotYetAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement ne peut pas encore être débloqué.'**
  String get errorReleaseNotYetAllowed;

  /// No description provided for @errorTooManyOpenOrders.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez trop d’achats en cours. Terminez-en un avant d’en commencer un autre.'**
  String get errorTooManyOpenOrders;

  /// No description provided for @errorProductHasOrders.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit a déjà été commandé : retirez-le de la vente plutôt que de le supprimer.'**
  String get errorProductHasOrders;

  /// No description provided for @errorSecondApprovalRequired.
  ///
  /// In fr, this message translates to:
  /// **'Un second membre du bureau, ou le bénéficiaire, doit valider ce versement.'**
  String get errorSecondApprovalRequired;

  /// No description provided for @errorTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez les conditions du plan pour continuer.'**
  String get errorTermsRequired;

  /// No description provided for @errorAbandonNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'L’abandon n’est possible qu’après 3 échéances impayées.'**
  String get errorAbandonNotAllowed;

  /// No description provided for @errorPaymentPending.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement est encore en cours de validation. Réessayez dans quelques minutes.'**
  String get errorPaymentPending;

  /// No description provided for @errorFeeNotDue.
  ///
  /// In fr, this message translates to:
  /// **'Cette pénalité a déjà été traitée.'**
  String get errorFeeNotDue;

  /// No description provided for @errorInvalidPlan.
  ///
  /// In fr, this message translates to:
  /// **'Ce plan n’est pas valable : au moins 500 FCFA par échéance, entre 1 et 52 échéances.'**
  String get errorInvalidPlan;

  /// No description provided for @errorRescheduleNotPending.
  ///
  /// In fr, this message translates to:
  /// **'Cette proposition n’est plus en attente.'**
  String get errorRescheduleNotPending;

  /// No description provided for @errorTurnClosed.
  ///
  /// In fr, this message translates to:
  /// **'Ce tour est déjà clos.'**
  String get errorTurnClosed;

  /// No description provided for @errorPotEmpty.
  ///
  /// In fr, this message translates to:
  /// **'La cagnotte de ce tour est vide : aucune cotisation payée dans l’application.'**
  String get errorPotEmpty;

  /// No description provided for @errorPayoutPending.
  ///
  /// In fr, this message translates to:
  /// **'Un versement est en attente sur votre numéro : vous pourrez le changer après.'**
  String get errorPayoutPending;

  /// No description provided for @errorPayoutNotPending.
  ///
  /// In fr, this message translates to:
  /// **'Ce versement n’est plus en attente.'**
  String get errorPayoutNotPending;

  /// No description provided for @errorPayoutAccountChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro du bénéficiaire a changé depuis la préparation. Annulez et préparez à nouveau le versement.'**
  String get errorPayoutAccountChanged;

  /// No description provided for @errorTurnWithoutBeneficiary.
  ///
  /// In fr, this message translates to:
  /// **'Ce tour n’a pas de bénéficiaire.'**
  String get errorTurnWithoutBeneficiary;

  /// No description provided for @errorProviderUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service Mobile Money ne répond pas. Réessayez dans un instant.'**
  String get errorProviderUnavailable;

  /// No description provided for @errorPayoutFailed.
  ///
  /// In fr, this message translates to:
  /// **'L’envoi de l’argent a échoué. Rien n’a été débité ; réessayez.'**
  String get errorPayoutFailed;

  /// No description provided for @errorInvalidRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demande invalide. Rechargez la page et réessayez.'**
  String get errorInvalidRequest;

  /// No description provided for @paymentModeCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get paymentModeCash;

  /// No description provided for @receiptNumber.
  ///
  /// In fr, this message translates to:
  /// **'Reçu n° {numero}'**
  String receiptNumber(String numero);

  /// No description provided for @receiptShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager le reçu'**
  String get receiptShare;

  /// No description provided for @photoAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get photoAdd;

  /// No description provided for @planTermsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions du plan'**
  String get planTermsTitle;

  /// No description provided for @planTermsDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Acompte'**
  String get planTermsDeposit;

  /// No description provided for @planTermsDepositText.
  ///
  /// In fr, this message translates to:
  /// **'{montant} à payer d’abord, à la première date du plan.'**
  String planTermsDepositText(String montant);

  /// No description provided for @planTermsLateFee.
  ///
  /// In fr, this message translates to:
  /// **'Retard'**
  String get planTermsLateFee;

  /// No description provided for @planTermsLateFeeValue.
  ///
  /// In fr, this message translates to:
  /// **'{montant} de pénalité par échéance payée plus de {jours} jours après sa date.'**
  String planTermsLateFeeValue(String montant, int jours);

  /// No description provided for @planTermsNoLateFee.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pénalité de retard.'**
  String get planTermsNoLateFee;

  /// No description provided for @planTermsCancellation.
  ///
  /// In fr, this message translates to:
  /// **'En cas d’abandon'**
  String get planTermsCancellation;

  /// No description provided for @planTermsAcceptedOn.
  ///
  /// In fr, this message translates to:
  /// **'Conditions acceptées le {date}'**
  String planTermsAcceptedOn(String date);

  /// No description provided for @policyFullRefund.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement intégral'**
  String get policyFullRefund;

  /// No description provided for @policyRefundMinusFee.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement moins des frais'**
  String get policyRefundMinusFee;

  /// No description provided for @policyCredit.
  ///
  /// In fr, this message translates to:
  /// **'Avoir chez la boutique'**
  String get policyCredit;

  /// No description provided for @policyFullRefundText.
  ///
  /// In fr, this message translates to:
  /// **'Tout ce qui a été payé est rendu.'**
  String get policyFullRefundText;

  /// No description provided for @policyRefundMinusFeeText.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui a été payé est rendu, moins {pourcentage} % de frais gardés par la boutique.'**
  String policyRefundMinusFeeText(int pourcentage);

  /// No description provided for @policyCreditText.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’est rendu en argent : le montant payé devient un avoir chez la boutique.'**
  String get policyCreditText;

  /// No description provided for @feeStatusDue.
  ///
  /// In fr, this message translates to:
  /// **'Due'**
  String get feeStatusDue;

  /// No description provided for @feeStatusContested.
  ///
  /// In fr, this message translates to:
  /// **'Contestée'**
  String get feeStatusContested;

  /// No description provided for @feeStatusWaived.
  ///
  /// In fr, this message translates to:
  /// **'Levée'**
  String get feeStatusWaived;

  /// No description provided for @feeInstallment.
  ///
  /// In fr, this message translates to:
  /// **'Retard sur l’échéance {numero}'**
  String feeInstallment(int numero);

  /// No description provided for @feeClientReason.
  ///
  /// In fr, this message translates to:
  /// **'Client : {motif}'**
  String feeClientReason(String motif);

  /// No description provided for @feeShopAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Boutique : {reponse}'**
  String feeShopAnswer(String reponse);

  /// No description provided for @shopProductPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo (facultatif)'**
  String get shopProductPhoto;

  /// No description provided for @shopProductInstallmentTooSmall.
  ///
  /// In fr, this message translates to:
  /// **'L’acompte doit laisser au moins {montant} par échéance.'**
  String shopProductInstallmentTooSmall(String montant);

  /// No description provided for @planWithDeposit.
  ///
  /// In fr, this message translates to:
  /// **'{acompte} d’acompte, puis {plan}'**
  String planWithDeposit(String acompte, String plan);

  /// No description provided for @shopProductTermsHint.
  ///
  /// In fr, this message translates to:
  /// **'Le client les voit et les accepte avant d’acheter. Elles s’appliquent ensuite à sa commande, même si vous les changez.'**
  String get shopProductTermsHint;

  /// No description provided for @shopProductDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Acompte (facultatif)'**
  String get shopProductDeposit;

  /// No description provided for @shopProductDepositHint.
  ///
  /// In fr, this message translates to:
  /// **'Payé d’abord ; le reste est réparti sur les échéances.'**
  String get shopProductDepositHint;

  /// No description provided for @shopProductLateFee.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité de retard (facultatif)'**
  String get shopProductLateFee;

  /// No description provided for @shopProductLateFeeHint.
  ///
  /// In fr, this message translates to:
  /// **'Par échéance en retard. Le client peut la contester.'**
  String get shopProductLateFeeHint;

  /// No description provided for @shopProductGraceDays.
  ///
  /// In fr, this message translates to:
  /// **'Délai de grâce'**
  String get shopProductGraceDays;

  /// No description provided for @shopProductCancellationFee.
  ///
  /// In fr, this message translates to:
  /// **'Frais gardés'**
  String get shopProductCancellationFee;

  /// No description provided for @purchaseAcceptTerms.
  ///
  /// In fr, this message translates to:
  /// **'J’ai lu et j’accepte ces conditions et le plan de paiement.'**
  String get purchaseAcceptTerms;

  /// No description provided for @docShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get docShop;

  /// No description provided for @docCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get docCustomer;

  /// No description provided for @docProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get docProduct;

  /// No description provided for @docAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get docAmount;

  /// No description provided for @docDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get docDate;

  /// No description provided for @docMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get docMode;

  /// No description provided for @docReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get docReference;

  /// No description provided for @docNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get docNote;

  /// No description provided for @docTotalPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé à ce jour'**
  String get docTotalPaid;

  /// No description provided for @docReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Reçu de paiement'**
  String get docReceipt;

  /// No description provided for @docReceiptShort.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get docReceiptShort;

  /// No description provided for @docPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get docPrice;

  /// No description provided for @docLateFees.
  ///
  /// In fr, this message translates to:
  /// **'Pénalités de retard'**
  String get docLateFees;

  /// No description provided for @docTermsAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Conditions acceptées le'**
  String get docTermsAccepted;

  /// No description provided for @docStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get docStatus;

  /// No description provided for @docRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste à payer'**
  String get docRemaining;

  /// No description provided for @docAttestation.
  ///
  /// In fr, this message translates to:
  /// **'Attestation de paiement'**
  String get docAttestation;

  /// No description provided for @docAttestationText.
  ///
  /// In fr, this message translates to:
  /// **'{client} a payé {montant} pour « {produit} ».'**
  String docAttestationText(String client, String montant, String produit);

  /// No description provided for @docMonthlyStatement.
  ///
  /// In fr, this message translates to:
  /// **'Relevé de {mois}'**
  String docMonthlyStatement(String mois);

  /// No description provided for @docCollectedApp.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé dans l’application'**
  String get docCollectedApp;

  /// No description provided for @docCollectedDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Payé directement (preuve confirmée)'**
  String get docCollectedDeclared;

  /// No description provided for @docCollectedCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces enregistrées'**
  String get docCollectedCash;

  /// No description provided for @docTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total encaissé'**
  String get docTotal;

  /// No description provided for @docStillInEscrow.
  ///
  /// In fr, this message translates to:
  /// **'Dont encore en séquestre'**
  String get docStillInEscrow;

  /// No description provided for @docRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé aux clients'**
  String get docRefunded;

  /// No description provided for @docPaymentsCount.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de paiements'**
  String get docPaymentsCount;

  /// No description provided for @docFingerprint.
  ///
  /// In fr, this message translates to:
  /// **'Empreinte SHA-256 du contenu'**
  String get docFingerprint;

  /// No description provided for @docFingerprintHelp.
  ///
  /// In fr, this message translates to:
  /// **'Recalculée depuis DjanguiBook, elle prouve que ce document n’a pas été modifié.'**
  String get docFingerprintHelp;

  /// No description provided for @docAttestationButton.
  ///
  /// In fr, this message translates to:
  /// **'Attestation de paiement (PDF)'**
  String get docAttestationButton;

  /// No description provided for @docError.
  ///
  /// In fr, this message translates to:
  /// **'Le document n’a pas pu être créé. Réessayez.'**
  String get docError;

  /// No description provided for @rescheduleAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan accepté.'**
  String get rescheduleAccepted;

  /// No description provided for @rescheduleRefused.
  ///
  /// In fr, this message translates to:
  /// **'Proposition refusée : le plan actuel continue.'**
  String get rescheduleRefused;

  /// No description provided for @rescheduleProposedTitle.
  ///
  /// In fr, this message translates to:
  /// **'La boutique propose un nouveau plan'**
  String get rescheduleProposedTitle;

  /// No description provided for @rescheduleProposedText.
  ///
  /// In fr, this message translates to:
  /// **'Il reste {reste} à payer : {plan}, à partir du {date}.'**
  String rescheduleProposedText(String reste, String plan, String date);

  /// No description provided for @rescheduleAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get rescheduleAccept;

  /// No description provided for @rescheduleRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get rescheduleRefuse;

  /// No description provided for @feesSection.
  ///
  /// In fr, this message translates to:
  /// **'Pénalités de retard'**
  String get feesSection;

  /// No description provided for @feeContest.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get feeContest;

  /// No description provided for @feeContestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contester la pénalité ?'**
  String get feeContestTitle;

  /// No description provided for @feeContestHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez pourquoi (paiement fait à temps, accord avec la boutique…)'**
  String get feeContestHint;

  /// No description provided for @feeContested.
  ///
  /// In fr, this message translates to:
  /// **'Contestation envoyée à la boutique.'**
  String get feeContested;

  /// No description provided for @purchaseProviderPending.
  ///
  /// In fr, this message translates to:
  /// **'{montant} en cours de validation sur votre téléphone'**
  String purchaseProviderPending(String montant);

  /// No description provided for @purchaseProviderPendingHint.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement attend votre validation Mobile Money. Il apparaîtra dès qu’il sera confirmé.'**
  String get purchaseProviderPendingHint;

  /// No description provided for @purchaseFeesIncluded.
  ///
  /// In fr, this message translates to:
  /// **'Dont {montant} de pénalités'**
  String purchaseFeesIncluded(String montant);

  /// No description provided for @saleAcceptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accepter cet achat ?'**
  String get saleAcceptTitle;

  /// No description provided for @saleAcceptMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous acceptez le plan et les conditions de {boutique}. Vous pourrez ensuite payer vos échéances ici.'**
  String saleAcceptMessage(String boutique);

  /// No description provided for @saleAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter l’achat'**
  String get saleAccept;

  /// No description provided for @saleAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Achat accepté. Votre plan de paiement commence aujourd’hui.'**
  String get saleAccepted;

  /// No description provided for @saleDecline.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get saleDecline;

  /// No description provided for @saleProposedTitle.
  ///
  /// In fr, this message translates to:
  /// **'{boutique} vous propose cet achat à crédit'**
  String saleProposedTitle(String boutique);

  /// No description provided for @saleProposedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Lisez le plan et les conditions, puis acceptez pour commencer à payer.'**
  String get saleProposedMessage;

  /// No description provided for @abandonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner l’achat ?'**
  String get abandonTitle;

  /// No description provided for @abandonHint.
  ///
  /// In fr, this message translates to:
  /// **'Dites pourquoi à la boutique'**
  String get abandonHint;

  /// No description provided for @abandonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get abandonConfirm;

  /// No description provided for @abandonDone.
  ///
  /// In fr, this message translates to:
  /// **'Achat abandonné. Les conditions acceptées ont été appliquées.'**
  String get abandonDone;

  /// No description provided for @abandonButton.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner l’achat'**
  String get abandonButton;

  /// No description provided for @abandonedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Achat abandonné'**
  String get abandonedTitle;

  /// No description provided for @abandonPreviewIntro.
  ///
  /// In fr, this message translates to:
  /// **'Selon les conditions acceptées :'**
  String get abandonPreviewIntro;

  /// No description provided for @abandonRefundApp.
  ///
  /// In fr, this message translates to:
  /// **'{montant} vous est rendu sur votre numéro Mobile Money.'**
  String abandonRefundApp(String montant);

  /// No description provided for @abandonShopRefundApp.
  ///
  /// In fr, this message translates to:
  /// **'{montant} est rendu au client sur son numéro.'**
  String abandonShopRefundApp(String montant);

  /// No description provided for @abandonFeeKept.
  ///
  /// In fr, this message translates to:
  /// **'{montant} de frais vont à la boutique.'**
  String abandonFeeKept(String montant);

  /// No description provided for @abandonRefundByShop.
  ///
  /// In fr, this message translates to:
  /// **'{montant}, payé directement, doit vous être rendu par la boutique.'**
  String abandonRefundByShop(String montant);

  /// No description provided for @abandonShopMustRefund.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez rendre {montant} (payé directement) au client.'**
  String abandonShopMustRefund(String montant);

  /// No description provided for @abandonCredit.
  ///
  /// In fr, this message translates to:
  /// **'{montant} devient un avoir chez la boutique.'**
  String abandonCredit(String montant);

  /// No description provided for @abandonNothingPaid.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’a encore été payé : l’achat est simplement arrêté.'**
  String get abandonNothingPaid;

  /// No description provided for @handoverViewPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Voir la photo de la remise'**
  String get handoverViewPhoto;

  /// No description provided for @disputeShopAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Réponse de la boutique : {reponse}'**
  String disputeShopAnswer(String reponse);

  /// No description provided for @paymentApproveOnPhone.
  ///
  /// In fr, this message translates to:
  /// **'Validez le paiement de {montant} sur votre téléphone : il apparaîtra dès sa confirmation.'**
  String paymentApproveOnPhone(String montant);

  /// No description provided for @payChipNext.
  ///
  /// In fr, this message translates to:
  /// **'Échéance · {montant}'**
  String payChipNext(String montant);

  /// No description provided for @payChipPayOff.
  ///
  /// In fr, this message translates to:
  /// **'Tout solder · {montant}'**
  String payChipPayOff(String montant);

  /// No description provided for @receiptSendWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer par WhatsApp'**
  String get receiptSendWhatsapp;

  /// No description provided for @receiptWhatsappText.
  ///
  /// In fr, this message translates to:
  /// **'Reçu n° {numero} — {boutique}\nMontant reçu : {montant}, le {date}\nAchat : {produit}\nPayé à ce jour : {paye} sur {du}\nMerci !'**
  String receiptWhatsappText(
    String numero,
    String boutique,
    String montant,
    String date,
    String produit,
    String paye,
    String du,
  );

  /// No description provided for @whatsappUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp n’a pas pu s’ouvrir sur cet appareil.'**
  String get whatsappUnavailable;

  /// No description provided for @saleLinkWhatsappText.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, {boutique} vous propose « {produit} » à crédit. Voyez le plan et acceptez-le ici : {url}'**
  String saleLinkWhatsappText(String boutique, String produit, String url);

  /// No description provided for @payLinkWhatsappText.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, pour « {produit} » il reste {reste} à payer. Payez par Mobile Money ici : {url}'**
  String payLinkWhatsappText(String produit, String reste, String url);

  /// No description provided for @saleLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié : collez-le dans un message au client.'**
  String get saleLinkCopied;

  /// No description provided for @saleCreatedOn.
  ///
  /// In fr, this message translates to:
  /// **'Vente créée le {date}'**
  String saleCreatedOn(String date);

  /// No description provided for @saleWithdrawTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette vente ?'**
  String get saleWithdrawTitle;

  /// No description provided for @saleWithdrawMessage.
  ///
  /// In fr, this message translates to:
  /// **'{client} ne pourra plus l’accepter.'**
  String saleWithdrawMessage(String client);

  /// No description provided for @saleWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la vente'**
  String get saleWithdraw;

  /// No description provided for @saleWithdrawn.
  ///
  /// In fr, this message translates to:
  /// **'Vente retirée.'**
  String get saleWithdrawn;

  /// No description provided for @saleWaitingTitle.
  ///
  /// In fr, this message translates to:
  /// **'En attente de l’accord de {client}'**
  String saleWaitingTitle(String client);

  /// No description provided for @saleWaitingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez-lui le lien : il voit le plan et les conditions, les accepte, puis paie ses échéances — avec ou sans l’application.'**
  String get saleWaitingMessage;

  /// No description provided for @saleSendLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien par WhatsApp'**
  String get saleSendLink;

  /// No description provided for @disputeAnswerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Répondre au client'**
  String get disputeAnswerTitle;

  /// No description provided for @disputeAnswerHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous proposez pour régler le problème'**
  String get disputeAnswerHint;

  /// No description provided for @disputeAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get disputeAnswer;

  /// No description provided for @disputeAnswerAgain.
  ///
  /// In fr, this message translates to:
  /// **'Compléter la réponse'**
  String get disputeAnswerAgain;

  /// No description provided for @disputeAnswered.
  ///
  /// In fr, this message translates to:
  /// **'Réponse envoyée au client.'**
  String get disputeAnswered;

  /// No description provided for @disputeYourAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse : {reponse}'**
  String disputeYourAnswer(String reponse);

  /// No description provided for @cashRecorded.
  ///
  /// In fr, this message translates to:
  /// **'{montant} en espèces enregistré.'**
  String cashRecorded(String montant);

  /// No description provided for @rescheduleSent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan proposé au client.'**
  String get rescheduleSent;

  /// No description provided for @shopAbandonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Constater l’abandon ?'**
  String get shopAbandonTitle;

  /// No description provided for @shopAbandonHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui s’est passé (relances, échanges…)'**
  String get shopAbandonHint;

  /// No description provided for @shopAbandonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Constater l’abandon'**
  String get shopAbandonConfirm;

  /// No description provided for @shopAbandonDone.
  ///
  /// In fr, this message translates to:
  /// **'Abandon enregistré. Les conditions acceptées ont été appliquées.'**
  String get shopAbandonDone;

  /// No description provided for @shopAbandonButton.
  ///
  /// In fr, this message translates to:
  /// **'Constater l’abandon ({nombre} échéances impayées)'**
  String shopAbandonButton(int nombre);

  /// No description provided for @shopAbandonedByShop.
  ///
  /// In fr, this message translates to:
  /// **'Abandon constaté par la boutique'**
  String get shopAbandonedByShop;

  /// No description provided for @shopAbandonedByClient.
  ///
  /// In fr, this message translates to:
  /// **'Abandonné par le client'**
  String get shopAbandonedByClient;

  /// No description provided for @rescheduleWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan proposé ({plan}) : en attente de la réponse du client.'**
  String rescheduleWaiting(String plan);

  /// No description provided for @cashRecord.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un paiement en espèces'**
  String get cashRecord;

  /// No description provided for @payLinkSend.
  ///
  /// In fr, this message translates to:
  /// **'Lien de paiement'**
  String get payLinkSend;

  /// No description provided for @rescheduleButton.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan'**
  String get rescheduleButton;

  /// No description provided for @feeKeepTitle.
  ///
  /// In fr, this message translates to:
  /// **'Maintenir la pénalité ?'**
  String get feeKeepTitle;

  /// No description provided for @feeKeepHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez au client pourquoi elle est maintenue'**
  String get feeKeepHint;

  /// No description provided for @feeKeep.
  ///
  /// In fr, this message translates to:
  /// **'Maintenir'**
  String get feeKeep;

  /// No description provided for @feeKept.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité maintenue.'**
  String get feeKept;

  /// No description provided for @feeWaive.
  ///
  /// In fr, this message translates to:
  /// **'Lever'**
  String get feeWaive;

  /// No description provided for @feeWaived.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité levée.'**
  String get feeWaived;

  /// No description provided for @cashRecordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espèces reçues de {client}'**
  String cashRecordTitle(String client);

  /// No description provided for @cashNote.
  ///
  /// In fr, this message translates to:
  /// **'Note (facultatif)'**
  String get cashNote;

  /// No description provided for @cashNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : payé par son frère'**
  String get cashNoteHint;

  /// No description provided for @cashReceiptHint.
  ///
  /// In fr, this message translates to:
  /// **'Un reçu numéroté est créé : vous pourrez l’envoyer par WhatsApp.'**
  String get cashReceiptHint;

  /// No description provided for @rescheduleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Proposer un nouveau plan'**
  String get rescheduleTitle;

  /// No description provided for @rescheduleSend.
  ///
  /// In fr, this message translates to:
  /// **'Proposer au client'**
  String get rescheduleSend;

  /// No description provided for @rescheduleIntro.
  ///
  /// In fr, this message translates to:
  /// **'Le reste dû ({reste}) est réparti à nouveau. Le client accepte ou refuse ; s’il refuse, le plan actuel continue.'**
  String rescheduleIntro(String reste);

  /// No description provided for @rescheduleFirstDate.
  ///
  /// In fr, this message translates to:
  /// **'Première échéance'**
  String get rescheduleFirstDate;

  /// No description provided for @rescheduleNote.
  ///
  /// In fr, this message translates to:
  /// **'Message au client (facultatif)'**
  String get rescheduleNote;

  /// No description provided for @rescheduleNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : comme convenu au téléphone'**
  String get rescheduleNoteHint;

  /// No description provided for @rescheduleHint.
  ///
  /// In fr, this message translates to:
  /// **'Sans acompte ; les pénalités déjà dues restent dues.'**
  String get rescheduleHint;

  /// No description provided for @handoverPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo de la remise (facultatif)'**
  String get handoverPhoto;

  /// No description provided for @handoverPhotoHint.
  ///
  /// In fr, this message translates to:
  /// **'Le client la verra : elle protège les deux parties en cas de désaccord.'**
  String get handoverPhotoHint;

  /// No description provided for @saleNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle vente'**
  String get saleNew;

  /// No description provided for @saleProductRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le produit vendu.'**
  String get saleProductRequired;

  /// No description provided for @saleNoProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d’abord un produit à votre catalogue : la vente reprend son prix, son plan et ses conditions.'**
  String get saleNoProduct;

  /// No description provided for @saleIntro.
  ///
  /// In fr, this message translates to:
  /// **'Pour un client venu en boutique, avec ou sans l’application. Il reçoit un lien par WhatsApp : il y accepte le plan, puis paie ses échéances par Mobile Money.'**
  String get saleIntro;

  /// No description provided for @saleProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get saleProduct;

  /// No description provided for @saleCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get saleCustomer;

  /// No description provided for @salePhoneHelp.
  ///
  /// In fr, this message translates to:
  /// **'Le lien de paiement lui est envoyé sur ce numéro WhatsApp.'**
  String get salePhoneHelp;

  /// No description provided for @saleCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer la vente et envoyer le lien'**
  String get saleCreate;

  /// No description provided for @saleCreateFootnote.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’est dû tant que le client n’a pas accepté.'**
  String get saleCreateFootnote;

  /// No description provided for @commonRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get commonRefresh;

  /// No description provided for @linkNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce lien de paiement n’existe pas ou n’est plus valable. Demandez un nouveau lien à la boutique.'**
  String get linkNotFound;

  /// No description provided for @linkPaidOff.
  ///
  /// In fr, this message translates to:
  /// **'Tout est payé. La boutique va vous remettre le produit.'**
  String get linkPaidOff;

  /// No description provided for @linkClosed.
  ///
  /// In fr, this message translates to:
  /// **'Cet achat est terminé.'**
  String get linkClosed;

  /// No description provided for @linkGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {client}'**
  String linkGreeting(String client);

  /// No description provided for @linkRemaining.
  ///
  /// In fr, this message translates to:
  /// **'reste à payer'**
  String get linkRemaining;

  /// No description provided for @linkPayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Payer par Mobile Money'**
  String get linkPayTitle;

  /// No description provided for @linkPayUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement en ligne n’est pas encore ouvert. Payez la boutique directement : elle enregistrera votre paiement.'**
  String get linkPayUnavailable;

  /// No description provided for @linkCreateAccountHint.
  ///
  /// In fr, this message translates to:
  /// **'Avec un compte DjanguiBook, vous recevez les rappels d’échéance, vos reçus et votre attestation de paiement.'**
  String get linkCreateAccountHint;

  /// No description provided for @linkCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get linkCreateAccount;

  /// No description provided for @linkFollowInApp.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à mes achats'**
  String get linkFollowInApp;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien de nouveau'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels d’échéance, les paiements et les réponses des boutiques arrivent ici.'**
  String get notificationsEmpty;

  /// No description provided for @notifRequestAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande d’achat est acceptée'**
  String get notifRequestAccepted;

  /// No description provided for @notifRequestRejected.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande d’achat est refusée'**
  String get notifRequestRejected;

  /// No description provided for @notifOrderCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Achat annulé'**
  String get notifOrderCancelled;

  /// No description provided for @notifPurchasePaidOff.
  ///
  /// In fr, this message translates to:
  /// **'Achat entièrement payé'**
  String get notifPurchasePaidOff;

  /// No description provided for @notifHandedOver.
  ///
  /// In fr, this message translates to:
  /// **'La boutique a remis le produit'**
  String get notifHandedOver;

  /// No description provided for @notifProblemAnswered.
  ///
  /// In fr, this message translates to:
  /// **'La boutique a répondu à votre réclamation'**
  String get notifProblemAnswered;

  /// No description provided for @notifPaymentRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Paiement enregistré par la boutique'**
  String get notifPaymentRecorded;

  /// No description provided for @notifPaymentContested.
  ///
  /// In fr, this message translates to:
  /// **'Paiement contesté par la boutique'**
  String get notifPaymentContested;

  /// No description provided for @notifPaymentConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Paiement confirmé'**
  String get notifPaymentConfirmed;

  /// No description provided for @notifLateFee.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité de retard appliquée'**
  String get notifLateFee;

  /// No description provided for @notifLateFeeWaived.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité levée'**
  String get notifLateFeeWaived;

  /// No description provided for @notifLateFeeKept.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité maintenue'**
  String get notifLateFeeKept;

  /// No description provided for @notifRescheduleProposed.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan proposé'**
  String get notifRescheduleProposed;

  /// No description provided for @notifDueSoon.
  ///
  /// In fr, this message translates to:
  /// **'Échéance dans 3 jours'**
  String get notifDueSoon;

  /// No description provided for @notifDueToday.
  ///
  /// In fr, this message translates to:
  /// **'Échéance aujourd’hui'**
  String get notifDueToday;

  /// No description provided for @notifLate.
  ///
  /// In fr, this message translates to:
  /// **'Échéance en retard'**
  String get notifLate;

  /// No description provided for @notifNewRequest.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande d’achat'**
  String get notifNewRequest;

  /// No description provided for @notifSaleAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Vente acceptée par le client'**
  String get notifSaleAccepted;

  /// No description provided for @notifCustomerAbandoned.
  ///
  /// In fr, this message translates to:
  /// **'Achat abandonné par le client'**
  String get notifCustomerAbandoned;

  /// No description provided for @notifProblemReported.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé par un client'**
  String get notifProblemReported;

  /// No description provided for @notifOrderPaidOff.
  ///
  /// In fr, this message translates to:
  /// **'Commande soldée : remettez le produit'**
  String get notifOrderPaidOff;

  /// No description provided for @notifReceptionConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Réception confirmée : argent versé'**
  String get notifReceptionConfirmed;

  /// No description provided for @notifPaymentToCheck.
  ///
  /// In fr, this message translates to:
  /// **'Paiement à vérifier'**
  String get notifPaymentToCheck;

  /// No description provided for @notifPaymentReceived.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu dans l’application'**
  String get notifPaymentReceived;

  /// No description provided for @notifLateFeeContested.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité contestée par un client'**
  String get notifLateFeeContested;

  /// No description provided for @notifRescheduleAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan accepté par le client'**
  String get notifRescheduleAccepted;

  /// No description provided for @notifRescheduleRefused.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau plan refusé par le client'**
  String get notifRescheduleRefused;

  /// No description provided for @notifCustomerLate.
  ///
  /// In fr, this message translates to:
  /// **'Client en retard'**
  String get notifCustomerLate;

  /// No description provided for @notifPayoutPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Versement de la cagnotte à valider'**
  String get notifPayoutPrepared;

  /// No description provided for @notifPayoutDone.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte versée'**
  String get notifPayoutDone;

  /// No description provided for @notifGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle activité'**
  String get notifGeneric;

  /// No description provided for @contribPayMobileMoney.
  ///
  /// In fr, this message translates to:
  /// **'Payer par Mobile Money'**
  String get contribPayMobileMoney;

  /// No description provided for @contribMobileMoneyUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement Mobile Money n’est pas encore ouvert pour cette tontine. Déclarez votre paiement avec une preuve.'**
  String get contribMobileMoneyUnavailable;

  /// No description provided for @contribNothingToPay.
  ///
  /// In fr, this message translates to:
  /// **'Rien à payer pour ce nom sur le tour en cours.'**
  String get contribNothingToPay;

  /// No description provided for @potTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte'**
  String get potTitle;

  /// No description provided for @potEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune cotisation payée dans l’application pour l’instant.'**
  String get potEmpty;

  /// No description provided for @potPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Versements'**
  String get potPayouts;

  /// No description provided for @potNoPayout.
  ///
  /// In fr, this message translates to:
  /// **'Aucun versement pour l’instant.'**
  String get potNoPayout;

  /// No description provided for @potTwoApprovalsRule.
  ///
  /// In fr, this message translates to:
  /// **'Un membre du bureau prépare le versement ; un second membre du bureau, ou le bénéficiaire, le valide. L’argent part alors sur le numéro du bénéficiaire.'**
  String get potTwoApprovalsRule;

  /// No description provided for @potTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour {position} · {nom}'**
  String potTurn(int position, String nom);

  /// No description provided for @potCurrentTurn.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get potCurrentTurn;

  /// No description provided for @potAvailable.
  ///
  /// In fr, this message translates to:
  /// **'disponible à verser'**
  String get potAvailable;

  /// No description provided for @potCollected.
  ///
  /// In fr, this message translates to:
  /// **'Cotisé : {montant}'**
  String potCollected(String montant);

  /// No description provided for @potPending.
  ///
  /// In fr, this message translates to:
  /// **'À valider : {montant}'**
  String potPending(String montant);

  /// No description provided for @potPreparePayout.
  ///
  /// In fr, this message translates to:
  /// **'Préparer le versement'**
  String get potPreparePayout;

  /// No description provided for @potPrepareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Préparer le versement ?'**
  String get potPrepareTitle;

  /// No description provided for @potPrepareMessage.
  ///
  /// In fr, this message translates to:
  /// **'{montant} sera versé aux détenteurs de « {nom} », sur leur numéro de versement, après une seconde validation.'**
  String potPrepareMessage(String montant, String nom);

  /// No description provided for @potPrepared.
  ///
  /// In fr, this message translates to:
  /// **'Versement préparé : il attend une seconde validation.'**
  String get potPrepared;

  /// No description provided for @potPayoutPending.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get potPayoutPending;

  /// No description provided for @potPayoutDone.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get potPayoutDone;

  /// No description provided for @potPayoutCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get potPayoutCancelled;

  /// No description provided for @potPayoutCancelledDone.
  ///
  /// In fr, this message translates to:
  /// **'Versement annulé.'**
  String get potPayoutCancelledDone;

  /// No description provided for @potApproveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider et envoyer ?'**
  String get potApproveTitle;

  /// No description provided for @potApproveMessage.
  ///
  /// In fr, this message translates to:
  /// **'{montant} part maintenant vers {beneficiaire} ({numero}). Cette opération ne peut pas être annulée.'**
  String potApproveMessage(String montant, String beneficiaire, String numero);

  /// No description provided for @potApprove.
  ///
  /// In fr, this message translates to:
  /// **'Valider et envoyer'**
  String get potApprove;

  /// No description provided for @potApproved.
  ///
  /// In fr, this message translates to:
  /// **'Argent envoyé au bénéficiaire.'**
  String get potApproved;

  /// No description provided for @potWaitingSecondApproval.
  ///
  /// In fr, this message translates to:
  /// **'Attend la validation d’un autre membre du bureau ou du bénéficiaire.'**
  String get potWaitingSecondApproval;

  /// No description provided for @potMyNumber.
  ///
  /// In fr, this message translates to:
  /// **'Mon numéro de versement'**
  String get potMyNumber;

  /// No description provided for @potMyNumberMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez le numéro Mobile Money où recevoir votre cagnotte.'**
  String get potMyNumberMissing;

  /// No description provided for @potMyNumberHint.
  ///
  /// In fr, this message translates to:
  /// **'Quand votre tour arrive, la cagnotte est versée sur ce numéro.'**
  String get potMyNumberHint;

  /// No description provided for @potMyNumberSaved.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de versement enregistré.'**
  String get potMyNumberSaved;

  /// No description provided for @potMyNumberRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer mon numéro'**
  String get potMyNumberRemove;

  /// No description provided for @potToApprove.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 versement à valider} other{{nombre} versements à valider}}'**
  String potToApprove(int nombre);

  /// No description provided for @shopStatementButton.
  ///
  /// In fr, this message translates to:
  /// **'Relevé mensuel (PDF)'**
  String get shopStatementButton;

  /// No description provided for @shopStatementPickMonth.
  ///
  /// In fr, this message translates to:
  /// **'Quel mois ?'**
  String get shopStatementPickMonth;

  /// No description provided for @shopStatementHelp.
  ///
  /// In fr, this message translates to:
  /// **'Paiements encaissés ce mois-là, par mode, avec une empreinte SHA-256.'**
  String get shopStatementHelp;

  /// No description provided for @navSectionGroup.
  ///
  /// In fr, this message translates to:
  /// **'Ce groupe'**
  String get navSectionGroup;

  /// No description provided for @navSwitchGroup.
  ///
  /// In fr, this message translates to:
  /// **'Changer de groupe'**
  String get navSwitchGroup;

  /// No description provided for @navNoGroup.
  ///
  /// In fr, this message translates to:
  /// **'Client du marché'**
  String get navNoGroup;

  /// No description provided for @navAccount.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get navAccount;

  /// No description provided for @landingNavTontines.
  ///
  /// In fr, this message translates to:
  /// **'Tontines'**
  String get landingNavTontines;

  /// No description provided for @landingNavShops.
  ///
  /// In fr, this message translates to:
  /// **'Boutiques'**
  String get landingNavShops;

  /// No description provided for @landingNavSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get landingNavSecurity;

  /// No description provided for @landingSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get landingSignIn;

  /// No description provided for @landingCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get landingCreateAccount;

  /// No description provided for @landingEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Tontines · Ventes à crédit · Mobile Money'**
  String get landingEyebrow;

  /// No description provided for @landingHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre tontine et vos ventes à crédit, tenues au franc près.'**
  String get landingHeroTitle;

  /// No description provided for @landingHeroText.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations, tours, déclarations de paiement, échéanciers de vos clients : tout le groupe voit la même chose, et l’argent payé dans l’app attend en séquestre jusqu’à la remise.'**
  String get landingHeroText;

  /// No description provided for @landingHaveCode.
  ///
  /// In fr, this message translates to:
  /// **'J’ai un code d’invitation'**
  String get landingHaveCode;

  /// No description provided for @landingTrustMomo.
  ///
  /// In fr, this message translates to:
  /// **'MTN MoMo et Orange Money'**
  String get landingTrustMomo;

  /// No description provided for @landingTrustEscrow.
  ///
  /// In fr, this message translates to:
  /// **'Argent en séquestre jusqu’à la remise'**
  String get landingTrustEscrow;

  /// No description provided for @landingTrustReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Un reçu numéroté pour chaque paiement'**
  String get landingTrustReceipt;

  /// No description provided for @landingTontineOverline.
  ///
  /// In fr, this message translates to:
  /// **'Pour les tontines'**
  String get landingTontineOverline;

  /// No description provided for @landingTontineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le cercle tourne, chacun sait où il en est.'**
  String get landingTontineTitle;

  /// No description provided for @landingTontineText.
  ///
  /// In fr, this message translates to:
  /// **'Le bureau suit la collecte du tour en direct ; chaque membre voit ce qu’il doit, et quand il reçoit.'**
  String get landingTontineText;

  /// No description provided for @landingTontinePoint1.
  ///
  /// In fr, this message translates to:
  /// **'Échéancier généré, tours attribués par nom'**
  String get landingTontinePoint1;

  /// No description provided for @landingTontinePoint2.
  ///
  /// In fr, this message translates to:
  /// **'« J’ai payé » avec preuve, validé par le bureau'**
  String get landingTontinePoint2;

  /// No description provided for @landingTontinePoint3.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte Mobile Money, remise à deux signatures'**
  String get landingTontinePoint3;

  /// No description provided for @landingShopOverline.
  ///
  /// In fr, this message translates to:
  /// **'Pour les boutiques'**
  String get landingShopOverline;

  /// No description provided for @landingShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vendez à crédit, sans cahier ni relances gênantes.'**
  String get landingShopTitle;

  /// No description provided for @landingShopText.
  ///
  /// In fr, this message translates to:
  /// **'Fixez l’acompte et les échéances, envoyez le lien de paiement sur WhatsApp : le client accepte le plan et paie depuis son téléphone, même sans compte.'**
  String get landingShopText;

  /// No description provided for @landingShopPoint1.
  ///
  /// In fr, this message translates to:
  /// **'Plan de paiement accepté par le client'**
  String get landingShopPoint1;

  /// No description provided for @landingShopPoint2.
  ///
  /// In fr, this message translates to:
  /// **'Pénalités de retard contestables, rééchelonnement en un geste'**
  String get landingShopPoint2;

  /// No description provided for @landingShopPoint3.
  ///
  /// In fr, this message translates to:
  /// **'Relevé mensuel en PDF pour votre comptabilité'**
  String get landingShopPoint3;

  /// No description provided for @landingStepsOverline.
  ///
  /// In fr, this message translates to:
  /// **'Comment ça marche'**
  String get landingStepsOverline;

  /// No description provided for @landingStepsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trois étapes, aucune formation.'**
  String get landingStepsTitle;

  /// No description provided for @landingStep1Title.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre groupe'**
  String get landingStep1Title;

  /// No description provided for @landingStep1Text.
  ///
  /// In fr, this message translates to:
  /// **'Une tontine ou une boutique, en deux minutes.'**
  String get landingStep1Text;

  /// No description provided for @landingStep2Title.
  ///
  /// In fr, this message translates to:
  /// **'Invitez par code'**
  String get landingStep2Title;

  /// No description provided for @landingStep2Text.
  ///
  /// In fr, this message translates to:
  /// **'Partagez le code sur WhatsApp ; chacun rejoint depuis son téléphone ou le web.'**
  String get landingStep2Text;

  /// No description provided for @landingStep3Title.
  ///
  /// In fr, this message translates to:
  /// **'Suivez chaque franc'**
  String get landingStep3Title;

  /// No description provided for @landingStep3Text.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations, paiements et reçus au même endroit, pour tout le monde.'**
  String get landingStep3Text;

  /// No description provided for @landingSecurityOverline.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get landingSecurityOverline;

  /// No description provided for @landingSecurityTitle.
  ///
  /// In fr, this message translates to:
  /// **'L’argent des autres mérite des règles strictes.'**
  String get landingSecurityTitle;

  /// No description provided for @landingSecurity1Title.
  ///
  /// In fr, this message translates to:
  /// **'Séquestre'**
  String get landingSecurity1Title;

  /// No description provided for @landingSecurity1Text.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement fait dans l’app attend la confirmation de remise avant d’être versé à la boutique.'**
  String get landingSecurity1Text;

  /// No description provided for @landingSecurity2Title.
  ///
  /// In fr, this message translates to:
  /// **'Preuve obligatoire'**
  String get landingSecurity2Title;

  /// No description provided for @landingSecurity2Text.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement en espèces ou hors de l’app exige une preuve et la validation du bureau.'**
  String get landingSecurity2Text;

  /// No description provided for @landingSecurity3Title.
  ///
  /// In fr, this message translates to:
  /// **'Données cloisonnées'**
  String get landingSecurity3Title;

  /// No description provided for @landingSecurity3Text.
  ///
  /// In fr, this message translates to:
  /// **'Chaque groupe ne voit que ses propres membres, commandes et paiements.'**
  String get landingSecurity3Text;

  /// No description provided for @landingSecurity4Title.
  ///
  /// In fr, this message translates to:
  /// **'Jamais deux fois'**
  String get landingSecurity4Title;

  /// No description provided for @landingSecurity4Text.
  ///
  /// In fr, this message translates to:
  /// **'Chaque paiement porte une clé unique : un double clic ne débite pas deux fois.'**
  String get landingSecurity4Text;

  /// No description provided for @landingCtaTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lancez votre groupe avant la prochaine réunion.'**
  String get landingCtaTitle;

  /// No description provided for @landingCtaText.
  ///
  /// In fr, this message translates to:
  /// **'Créez un compte, invitez le bureau, et la prochaine collecte se fait dans l’app.'**
  String get landingCtaText;

  /// No description provided for @landingFooterTagline.
  ///
  /// In fr, this message translates to:
  /// **'Tontines et ventes à crédit, au Cameroun et ailleurs.'**
  String get landingFooterTagline;

  /// No description provided for @landingFooterRights.
  ///
  /// In fr, this message translates to:
  /// **'© {annee} DjanguiBook'**
  String landingFooterRights(int annee);

  /// No description provided for @landingOtherLanguage.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get landingOtherLanguage;

  /// No description provided for @landingMockPlan.
  ///
  /// In fr, this message translates to:
  /// **'Réfrigérateur 2 portes'**
  String get landingMockPlan;

  /// No description provided for @landingMockDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Acompte'**
  String get landingMockDeposit;

  /// No description provided for @landingMockInstalment.
  ///
  /// In fr, this message translates to:
  /// **'Échéance {numero}'**
  String landingMockInstalment(int numero);

  /// No description provided for @landingMockLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Lien envoyé sur WhatsApp'**
  String get landingMockLinkSent;

  /// No description provided for @landingMockAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Plan accepté'**
  String get landingMockAccepted;

  /// No description provided for @paymentModeSimulatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiements simulés'**
  String get paymentModeSimulatedTitle;

  /// No description provided for @paymentModeSimulatedBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucun argent ne bouge. Un numéro finissant par 0000 est refusé ; par 1111, il reste en attente puis réussit.'**
  String get paymentModeSimulatedBody;

  /// No description provided for @paymentModeLiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mobile Money réel'**
  String get paymentModeLiveTitle;

  /// No description provided for @paymentModeLiveBody.
  ///
  /// In fr, this message translates to:
  /// **'MeSomb en production : le compte payeur est vraiment débité. Testez avec un petit montant.'**
  String get paymentModeLiveBody;

  /// No description provided for @paymentModeTestAppTitle.
  ///
  /// In fr, this message translates to:
  /// **'MeSomb, application en test'**
  String get paymentModeTestAppTitle;

  /// No description provided for @paymentModeTestAppBody.
  ///
  /// In fr, this message translates to:
  /// **'Les paiements passent par MeSomb, dont l\'application n\'est pas encore en production.'**
  String get paymentModeTestAppBody;

  /// No description provided for @paymentModeMisconfiguredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Clés MeSomb refusées'**
  String get paymentModeMisconfiguredTitle;

  /// No description provided for @paymentModeMisconfiguredBody.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les secrets MESOMB_* de l\'Edge Function.'**
  String get paymentModeMisconfiguredBody;

  /// No description provided for @paymentModeUnreachableTitle.
  ///
  /// In fr, this message translates to:
  /// **'MeSomb ne répond pas'**
  String get paymentModeUnreachableTitle;

  /// No description provided for @paymentModeUnreachableBody.
  ///
  /// In fr, this message translates to:
  /// **'Les paiements risquent d\'échouer pour l\'instant.'**
  String get paymentModeUnreachableBody;

  /// No description provided for @paymentModeNoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun fournisseur de paiement'**
  String get paymentModeNoneTitle;

  /// No description provided for @paymentModeNoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Ni PAIEMENTS_SIMULES ni les clés MeSomb ne sont configurés : le paiement sera refusé.'**
  String get paymentModeNoneBody;

  /// No description provided for @homeQuickDeclare.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer'**
  String get homeQuickDeclare;

  /// No description provided for @homeQuickInvite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get homeQuickInvite;

  /// No description provided for @homeToValidate.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get homeToValidate;

  /// No description provided for @homeUpcomingTours.
  ///
  /// In fr, this message translates to:
  /// **'Prochains tours'**
  String get homeUpcomingTours;

  /// No description provided for @homeDueOn.
  ///
  /// In fr, this message translates to:
  /// **'Remise le {date}'**
  String homeDueOn(String date);

  /// No description provided for @homePotLine.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte : {montant}'**
  String homePotLine(String montant);

  /// No description provided for @homeNextTour.
  ///
  /// In fr, this message translates to:
  /// **'Tour suivant'**
  String get homeNextTour;

  /// No description provided for @homePendingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} en attente'**
  String homePendingCount(int count);

  /// No description provided for @homeTourLine.
  ///
  /// In fr, this message translates to:
  /// **'Tour {numero} · {date}'**
  String homeTourLine(int numero, String date);

  /// No description provided for @homePlannedOn.
  ///
  /// In fr, this message translates to:
  /// **'Prévu le {date}'**
  String homePlannedOn(String date);

  /// No description provided for @homeToursDone.
  ///
  /// In fr, this message translates to:
  /// **'tours remis'**
  String get homeToursDone;

  /// No description provided for @homeTourOf.
  ///
  /// In fr, this message translates to:
  /// **'TOUR {numero} SUR {total}'**
  String homeTourOf(int numero, int total);

  /// No description provided for @homeBeneficiaryDue.
  ///
  /// In fr, this message translates to:
  /// **'Bénéficiaire · remise prévue le {date}'**
  String homeBeneficiaryDue(String date);

  /// No description provided for @homeAvailablePot.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte disponible'**
  String get homeAvailablePot;

  /// No description provided for @homeDeclarationsStat.
  ///
  /// In fr, this message translates to:
  /// **'Déclarations'**
  String get homeDeclarationsStat;

  /// No description provided for @homeDeclareMine.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer ma cotisation'**
  String get homeDeclareMine;

  /// No description provided for @homeInviteMember.
  ///
  /// In fr, this message translates to:
  /// **'Inviter un membre'**
  String get homeInviteMember;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get statusUpcoming;

  /// No description provided for @commonValidate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get commonValidate;

  /// No description provided for @commonRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get commonRefuse;

  /// No description provided for @scheduleEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get scheduleEdit;

  /// No description provided for @scheduleEditDone.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get scheduleEditDone;

  /// No description provided for @scheduleNextPayout.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine remise : {date} à {nom}'**
  String scheduleNextPayout(String date, String nom);

  /// No description provided for @scheduleHintIos.
  ///
  /// In fr, this message translates to:
  /// **'Touchez « Modifier » puis faites glisser un tour pour changer l\'ordre. Chaque membre est prévenu du changement.'**
  String get scheduleHintIos;

  /// No description provided for @scheduleHintAndroid.
  ///
  /// In fr, this message translates to:
  /// **'Appui long puis glisser pour changer l\'ordre des tours à venir.'**
  String get scheduleHintAndroid;

  /// No description provided for @scheduleHintDesktop.
  ///
  /// In fr, this message translates to:
  /// **'Glissez la poignée d\'un tour à venir pour changer l\'ordre. Les tours déjà remis sont verrouillés et chaque membre est prévenu.'**
  String get scheduleHintDesktop;

  /// No description provided for @scheduleReorder.
  ///
  /// In fr, this message translates to:
  /// **'Réorganiser l\'ordre'**
  String get scheduleReorder;

  /// No description provided for @scheduleExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter PDF'**
  String get scheduleExportPdf;

  /// No description provided for @scheduleSurtitle.
  ///
  /// In fr, this message translates to:
  /// **'{groupe} · {count, plural, =1{1 tour} other{{count} tours}}'**
  String scheduleSurtitle(String groupe, int count);

  /// No description provided for @scheduleProgress.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get scheduleProgress;

  /// No description provided for @scheduleProgressLine.
  ///
  /// In fr, this message translates to:
  /// **'{remis} / {total} tours remis · {pourcent} %'**
  String scheduleProgressLine(int remis, int total, int pourcent);

  /// No description provided for @scheduleTurnShort.
  ///
  /// In fr, this message translates to:
  /// **'T{numero}'**
  String scheduleTurnShort(int numero);

  /// No description provided for @scheduleTurnShortCurrent.
  ///
  /// In fr, this message translates to:
  /// **'T{numero} · en cours'**
  String scheduleTurnShortCurrent(int numero);

  /// No description provided for @scheduleColTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour'**
  String get scheduleColTurn;

  /// No description provided for @scheduleColBeneficiary.
  ///
  /// In fr, this message translates to:
  /// **'Bénéficiaire'**
  String get scheduleColBeneficiary;

  /// No description provided for @scheduleColDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de remise'**
  String get scheduleColDate;

  /// No description provided for @scheduleColContributions.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations'**
  String get scheduleColContributions;

  /// No description provided for @scheduleColStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get scheduleColStatus;

  /// No description provided for @scheduleColOrder.
  ///
  /// In fr, this message translates to:
  /// **'Ordre'**
  String get scheduleColOrder;

  /// No description provided for @scheduleClosed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturées'**
  String get scheduleClosed;

  /// No description provided for @scheduleDeclaredOf.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune déclarée sur {total}} =1{1 déclarée sur {total}} other{{count} déclarées sur {total}}}'**
  String scheduleDeclaredOf(int count, int total);

  /// No description provided for @docSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Échéancier'**
  String get docSchedule;

  /// No description provided for @potCollectedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Cotisé'**
  String get potCollectedLabel;

  /// No description provided for @potDeclaredLabel.
  ///
  /// In fr, this message translates to:
  /// **'Déclaré, en attente'**
  String get potDeclaredLabel;

  /// No description provided for @potPaidOutLabel.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get potPaidOutLabel;

  /// No description provided for @potAvailableOn.
  ///
  /// In fr, this message translates to:
  /// **'disponible à verser · {date}'**
  String potAvailableOn(String date);

  /// No description provided for @potMyNumberWhere.
  ///
  /// In fr, this message translates to:
  /// **'Où recevoir votre cagnotte'**
  String get potMyNumberWhere;

  /// No description provided for @potSaveNumber.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le numéro'**
  String get potSaveNumber;

  /// No description provided for @potHowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment l\'argent est versé'**
  String get potHowTitle;

  /// No description provided for @potDoubleValidation.
  ///
  /// In fr, this message translates to:
  /// **'Double validation'**
  String get potDoubleValidation;

  /// No description provided for @potStep1Title.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations validées'**
  String get potStep1Title;

  /// No description provided for @potStep1Text.
  ///
  /// In fr, this message translates to:
  /// **'Les déclarations validées remplissent la cagnotte'**
  String get potStep1Text;

  /// No description provided for @potStep2Title.
  ///
  /// In fr, this message translates to:
  /// **'Préparé par le bureau'**
  String get potStep2Title;

  /// No description provided for @potStep2Text.
  ///
  /// In fr, this message translates to:
  /// **'Un membre du bureau prépare le versement'**
  String get potStep2Text;

  /// No description provided for @potStep3Title.
  ///
  /// In fr, this message translates to:
  /// **'Validé par un second'**
  String get potStep3Title;

  /// No description provided for @potStep3Text.
  ///
  /// In fr, this message translates to:
  /// **'Un second membre du bureau, ou le bénéficiaire, le valide'**
  String get potStep3Text;

  /// No description provided for @potStep4Title.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get potStep4Title;

  /// No description provided for @potStep4Text.
  ///
  /// In fr, this message translates to:
  /// **'L\'argent part sur le numéro Mobile Money du bénéficiaire'**
  String get potStep4Text;

  /// No description provided for @potOtherTurns.
  ///
  /// In fr, this message translates to:
  /// **'Autres tours à verser'**
  String get potOtherTurns;

  /// No description provided for @marketTabProducts.
  ///
  /// In fr, this message translates to:
  /// **'Équipements ({count})'**
  String marketTabProducts(int count);

  /// No description provided for @marketTabShops.
  ///
  /// In fr, this message translates to:
  /// **'Boutiques ({count})'**
  String marketTabShops(int count);

  /// No description provided for @marketProductsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun équipement} =1{1 équipement} other{{count} équipements}} · paiement protégé'**
  String marketProductsCount(int count);

  /// No description provided for @marketSortPriceUp.
  ///
  /// In fr, this message translates to:
  /// **'Prix ↑'**
  String get marketSortPriceUp;

  /// No description provided for @marketSortPriceDown.
  ///
  /// In fr, this message translates to:
  /// **'Prix ↓'**
  String get marketSortPriceDown;

  /// No description provided for @marketSortBy.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get marketSortBy;

  /// No description provided for @marketCreditMonthly.
  ///
  /// In fr, this message translates to:
  /// **'ou {count} × {amount}/mois'**
  String marketCreditMonthly(int count, String amount);

  /// No description provided for @marketCreditWeekly.
  ///
  /// In fr, this message translates to:
  /// **'ou {count} × {amount}/sem.'**
  String marketCreditWeekly(int count, String amount);

  /// No description provided for @marketPerMonth.
  ///
  /// In fr, this message translates to:
  /// **'par mois'**
  String get marketPerMonth;

  /// No description provided for @marketPerWeek.
  ///
  /// In fr, this message translates to:
  /// **'par semaine'**
  String get marketPerWeek;

  /// No description provided for @marketSearchProductsHint.
  ///
  /// In fr, this message translates to:
  /// **'Équipement, boutique, ville…'**
  String get marketSearchProductsHint;

  /// No description provided for @marketColProduct.
  ///
  /// In fr, this message translates to:
  /// **'Équipement'**
  String get marketColProduct;

  /// No description provided for @marketColShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get marketColShop;

  /// No description provided for @marketColCash.
  ///
  /// In fr, this message translates to:
  /// **'Comptant'**
  String get marketColCash;

  /// No description provided for @marketColCredit.
  ///
  /// In fr, this message translates to:
  /// **'À crédit'**
  String get marketColCredit;

  /// No description provided for @marketView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get marketView;

  /// No description provided for @marketTry.
  ///
  /// In fr, this message translates to:
  /// **'Essayez :'**
  String get marketTry;

  /// No description provided for @marketProtected.
  ///
  /// In fr, this message translates to:
  /// **'Paiement protégé'**
  String get marketProtected;

  /// No description provided for @marketNoProductResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun équipement ne correspond à votre recherche.'**
  String get marketNoProductResult;

  /// No description provided for @marketBannerText.
  ///
  /// In fr, this message translates to:
  /// **'Tout l\'équipement des boutiques partenaires, avec un plan de paiement clair.'**
  String get marketBannerText;

  /// No description provided for @settingsAppliesTo.
  ///
  /// In fr, this message translates to:
  /// **'S\'applique à « {groupe} »'**
  String settingsAppliesTo(String groupe);

  /// No description provided for @settingsAccountPayments.
  ///
  /// In fr, this message translates to:
  /// **'Compte et paiements'**
  String get settingsAccountPayments;

  /// No description provided for @settingsPayoutNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de versement'**
  String get settingsPayoutNumber;

  /// No description provided for @settingsPayoutNumberSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Mobile Money où recevoir votre cagnotte'**
  String get settingsPayoutNumberSubtitle;

  /// No description provided for @settingsToAdd.
  ///
  /// In fr, this message translates to:
  /// **'À ajouter'**
  String get settingsToAdd;

  /// No description provided for @settingsSession.
  ///
  /// In fr, this message translates to:
  /// **'Session et compte'**
  String get settingsSession;

  /// No description provided for @settingsSignOutSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez vous reconnecter avec {email}'**
  String settingsSignOutSubtitle(String email);

  /// No description provided for @settingsLanguageAuto.
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get settingsLanguageAuto;

  /// No description provided for @membersStatCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{membre actif} other{membres actifs}}'**
  String membersStatCount(int count);

  /// No description provided for @membersStatDeclared.
  ///
  /// In fr, this message translates to:
  /// **'ont déclaré'**
  String get membersStatDeclared;

  /// No description provided for @membersStatReceived.
  ///
  /// In fr, this message translates to:
  /// **'ont reçu'**
  String get membersStatReceived;

  /// No description provided for @membersFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous · {count}'**
  String membersFilterAll(int count);

  /// No description provided for @membersFilterToRemind.
  ///
  /// In fr, this message translates to:
  /// **'À relancer · {count}'**
  String membersFilterToRemind(int count);

  /// No description provided for @membersCurrentTurnSection.
  ///
  /// In fr, this message translates to:
  /// **'Tour en cours'**
  String get membersCurrentTurnSection;

  /// No description provided for @membersNextSection.
  ///
  /// In fr, this message translates to:
  /// **'Prochains bénéficiaires'**
  String get membersNextSection;

  /// No description provided for @membersUpcomingSection.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get membersUpcomingSection;

  /// No description provided for @membersPastSection.
  ///
  /// In fr, this message translates to:
  /// **'Déjà bénéficiaires'**
  String get membersPastSection;

  /// No description provided for @membersWithoutTurn.
  ///
  /// In fr, this message translates to:
  /// **'Sans tour'**
  String get membersWithoutTurn;

  /// No description provided for @membersTurnLine.
  ///
  /// In fr, this message translates to:
  /// **'Tour {numero} · {date}'**
  String membersTurnLine(int numero, String date);

  /// No description provided for @membersHasDeclared.
  ///
  /// In fr, this message translates to:
  /// **'a déclaré'**
  String get membersHasDeclared;

  /// No description provided for @membersBeneficiaryWord.
  ///
  /// In fr, this message translates to:
  /// **'bénéficiaire'**
  String get membersBeneficiaryWord;

  /// No description provided for @membersReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get membersReceived;

  /// No description provided for @membersTurnReceived.
  ///
  /// In fr, this message translates to:
  /// **'Tour {numero} · reçu'**
  String membersTurnReceived(int numero);

  /// No description provided for @membersRemind.
  ///
  /// In fr, this message translates to:
  /// **'Relancer'**
  String get membersRemind;

  /// No description provided for @membersRemindMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {nom}, petit rappel : votre cotisation du tour {tour} de « {groupe} » est attendue. Vous pouvez la déclarer dans DjanguiBook. Merci !'**
  String membersRemindMessage(String nom, int tour, String groupe);

  /// No description provided for @membersRemindNoWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'Ce membre n\'a pas de numéro WhatsApp.'**
  String get membersRemindNoWhatsapp;

  /// No description provided for @membersRemindHint.
  ///
  /// In fr, this message translates to:
  /// **'« Relancer » ouvre WhatsApp avec un rappel prêt à envoyer.'**
  String get membersRemindHint;

  /// No description provided for @membersStatActive.
  ///
  /// In fr, this message translates to:
  /// **'Membres actifs'**
  String get membersStatActive;

  /// No description provided for @membersStatContributions.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations tour {numero}'**
  String membersStatContributions(int numero);

  /// No description provided for @membersStatDeclaredWord.
  ///
  /// In fr, this message translates to:
  /// **'déclarées'**
  String get membersStatDeclaredWord;

  /// No description provided for @membersStatToursPaid.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun tour remis} =1{1 tour remis} other{{count} tours remis}}'**
  String membersStatToursPaid(int count);

  /// No description provided for @membersNamesPerMember.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nom au total} other{{count} noms au total}}'**
  String membersNamesPerMember(int count);

  /// No description provided for @membersColTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour'**
  String get membersColTurn;

  /// No description provided for @membersColMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre'**
  String get membersColMember;

  /// No description provided for @membersColBenefit.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice'**
  String get membersColBenefit;

  /// No description provided for @membersColContribution.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation tour {numero}'**
  String membersColContribution(int numero);

  /// No description provided for @membersColActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions'**
  String get membersColActions;

  /// No description provided for @membersDeclaredPending.
  ///
  /// In fr, this message translates to:
  /// **'{montant} · en attente'**
  String membersDeclaredPending(String montant);

  /// No description provided for @membersNotDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Non déclarée'**
  String get membersNotDeclared;

  /// No description provided for @membersContributionPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get membersContributionPaid;

  /// No description provided for @membersContributionPartial.
  ///
  /// In fr, this message translates to:
  /// **'Partielle'**
  String get membersContributionPartial;

  /// No description provided for @membersNobodyToRemind.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde a cotisé pour ce tour.'**
  String get membersNobodyToRemind;

  /// No description provided for @declSurtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les versements que les membres déclarent avoir faits'**
  String get declSurtitle;

  /// No description provided for @declTabPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente · {count}'**
  String declTabPending(int count);

  /// No description provided for @declTabApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validées'**
  String get declTabApproved;

  /// No description provided for @declTabRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusées'**
  String get declTabRejected;

  /// No description provided for @declDeclaredOn.
  ///
  /// In fr, this message translates to:
  /// **'Déclaré le {date}'**
  String declDeclaredOn(String date);

  /// No description provided for @declStepDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Déclarée'**
  String get declStepDeclared;

  /// No description provided for @declStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Validation'**
  String get declStepReview;

  /// No description provided for @declStepPot.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte'**
  String get declStepPot;

  /// No description provided for @declNotYetDeclared.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 membre n\'a pas encore déclaré pour le tour {numero}.} other{{count} membres n\'ont pas encore déclaré pour le tour {numero}.}}'**
  String declNotYetDeclared(int count, int numero);

  /// No description provided for @declRemindMembers.
  ///
  /// In fr, this message translates to:
  /// **'Relancer les membres'**
  String get declRemindMembers;

  /// No description provided for @declNoneInTab.
  ///
  /// In fr, this message translates to:
  /// **'Rien ici pour le moment.'**
  String get declNoneInTab;

  /// No description provided for @declPanelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déclaration · Tour {numero}'**
  String declPanelTitle(int numero);

  /// No description provided for @declAwaitingReview.
  ///
  /// In fr, this message translates to:
  /// **'En attente de validation'**
  String get declAwaitingReview;

  /// No description provided for @declDeclaredBy.
  ///
  /// In fr, this message translates to:
  /// **'Déclarée par'**
  String get declDeclaredBy;

  /// No description provided for @declDateLabel.
  ///
  /// In fr, this message translates to:
  /// **'Date du paiement'**
  String get declDateLabel;

  /// No description provided for @declNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get declNameLabel;

  /// No description provided for @declTimelineDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Déclarée par {nom}'**
  String declTimelineDeclared(String nom);

  /// No description provided for @declTimelineReview.
  ///
  /// In fr, this message translates to:
  /// **'Validation par un membre du bureau'**
  String get declTimelineReview;

  /// No description provided for @declTimelinePot.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutée à la cagnotte du tour {numero}'**
  String declTimelinePot(int numero);

  /// No description provided for @declRejectNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Motif, si vous refusez'**
  String get declRejectNoteLabel;

  /// No description provided for @declRejectNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'{nom} verra ce message'**
  String declRejectNoteHint(String nom);

  /// No description provided for @declApprovePayment.
  ///
  /// In fr, this message translates to:
  /// **'Valider le versement'**
  String get declApprovePayment;

  /// No description provided for @declRejectEllipsis.
  ///
  /// In fr, this message translates to:
  /// **'Refuser…'**
  String get declRejectEllipsis;

  /// No description provided for @notifSectionNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get notifSectionNew;

  /// No description provided for @notifSectionEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Plus tôt'**
  String get notifSectionEarlier;

  /// No description provided for @notifSectionToHandle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get notifSectionToHandle;

  /// No description provided for @notifSectionOlder.
  ///
  /// In fr, this message translates to:
  /// **'Plus anciennes'**
  String get notifSectionOlder;

  /// No description provided for @notifSurtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos groupes et achats'**
  String get notifSurtitle;

  /// No description provided for @notifFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get notifFilterAll;

  /// No description provided for @notifFilterUnread.
  ///
  /// In fr, this message translates to:
  /// **'Non lues · {count}'**
  String notifFilterUnread(int count);

  /// No description provided for @notifFilterTontine.
  ///
  /// In fr, this message translates to:
  /// **'Tontine'**
  String get notifFilterTontine;

  /// No description provided for @notifFilterPurchases.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get notifFilterPurchases;

  /// No description provided for @notifMarkAllReadLong.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notifMarkAllReadLong;

  /// No description provided for @notifNoneInFilter.
  ///
  /// In fr, this message translates to:
  /// **'Rien dans ce filtre.'**
  String get notifNoneInFilter;

  /// No description provided for @notifDaysAgo.
  ///
  /// In fr, this message translates to:
  /// **'{count} j'**
  String notifDaysAgo(int count);

  /// No description provided for @purchasesSurtitle.
  ///
  /// In fr, this message translates to:
  /// **'Partout · achats à crédit'**
  String get purchasesSurtitle;

  /// No description provided for @purchasesGoToMarket.
  ///
  /// In fr, this message translates to:
  /// **'Aller au marché'**
  String get purchasesGoToMarket;

  /// No description provided for @purchasesExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter PDF'**
  String get purchasesExportPdf;

  /// No description provided for @purchasesLateTag.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get purchasesLateTag;

  /// No description provided for @purchasesLateBy.
  ///
  /// In fr, this message translates to:
  /// **'{amount} en retard de {count, plural, =1{1 jour} other{{count} jours}}'**
  String purchasesLateBy(String amount, int count);

  /// No description provided for @purchasesPaidAcross.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Sur 1 achat} other{Sur {count} achats}}'**
  String purchasesPaidAcross(int count);

  /// No description provided for @purchasesEscrowHint.
  ///
  /// In fr, this message translates to:
  /// **'Couvert par le paiement protégé'**
  String get purchasesEscrowHint;

  /// No description provided for @purchasesFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous · {count}'**
  String purchasesFilterAll(int count);

  /// No description provided for @purchasesFilterToPay.
  ///
  /// In fr, this message translates to:
  /// **'À payer · {count}'**
  String purchasesFilterToPay(int count);

  /// No description provided for @purchasesFilterWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente · {count}'**
  String purchasesFilterWaiting(int count);

  /// No description provided for @purchasesFilterDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminés · {count}'**
  String purchasesFilterDone(int count);

  /// No description provided for @purchasesColItem.
  ///
  /// In fr, this message translates to:
  /// **'Article'**
  String get purchasesColItem;

  /// No description provided for @purchasesColShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get purchasesColShop;

  /// No description provided for @purchasesColPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get purchasesColPaid;

  /// No description provided for @purchasesColLeft.
  ///
  /// In fr, this message translates to:
  /// **'Reste'**
  String get purchasesColLeft;

  /// No description provided for @purchasesColStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get purchasesColStatus;

  /// No description provided for @purchasesColAction.
  ///
  /// In fr, this message translates to:
  /// **'Action'**
  String get purchasesColAction;

  /// No description provided for @purchasesPayAmount.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String purchasesPayAmount(String amount);

  /// No description provided for @purchasesView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get purchasesView;

  /// No description provided for @purchasesShopPaidOf.
  ///
  /// In fr, this message translates to:
  /// **'{shop} · {paid} sur {total}'**
  String purchasesShopPaidOf(String shop, String paid, String total);

  /// No description provided for @docPurchases.
  ///
  /// In fr, this message translates to:
  /// **'Relevé de mes achats'**
  String get docPurchases;

  /// No description provided for @purchaseInstallmentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Échéances · {count} × {amount}'**
  String purchaseInstallmentsTitle(int count, String amount);

  /// No description provided for @purchaseStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get purchaseStatusPaid;

  /// No description provided for @purchaseStatusLateDays.
  ///
  /// In fr, this message translates to:
  /// **'Retard · {count} j'**
  String purchaseStatusLateDays(int count);

  /// No description provided for @purchaseStatusUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get purchaseStatusUpcoming;

  /// No description provided for @purchaseStatusPartial.
  ///
  /// In fr, this message translates to:
  /// **'Partielle'**
  String get purchaseStatusPartial;

  /// No description provided for @purchasePaidOfShort.
  ///
  /// In fr, this message translates to:
  /// **'{paid} payés sur {total}'**
  String purchasePaidOfShort(String paid, String total);

  /// No description provided for @purchaseColNumber.
  ///
  /// In fr, this message translates to:
  /// **'N°'**
  String get purchaseColNumber;

  /// No description provided for @purchaseColDue.
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get purchaseColDue;

  /// No description provided for @purchaseColAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get purchaseColAmount;

  /// No description provided for @purchaseTotalPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix total'**
  String get purchaseTotalPrice;

  /// No description provided for @purchaseTotalRow.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get purchaseTotalRow;

  /// No description provided for @purchaseLateSince.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count, plural, =1{1 jour} other{{count} jours}}'**
  String purchaseLateSince(int count);

  /// No description provided for @groupsSurtitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer, créer ou rejoindre'**
  String get groupsSurtitle;

  /// No description provided for @groupsActiveSection.
  ///
  /// In fr, this message translates to:
  /// **'Groupe actif'**
  String get groupsActiveSection;

  /// No description provided for @groupsOthersSection.
  ///
  /// In fr, this message translates to:
  /// **'Autres groupes'**
  String get groupsOthersSection;

  /// No description provided for @groupsCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation'**
  String get groupsCodeLabel;

  /// No description provided for @groupsJoin.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get groupsJoin;

  /// No description provided for @groupsCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandez le code au propriétaire du groupe.'**
  String get groupsCodeHint;

  /// No description provided for @groupsCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get groupsCreate;

  /// No description provided for @groupsCreateGroup.
  ///
  /// In fr, this message translates to:
  /// **'Créer un groupe'**
  String get groupsCreateGroup;

  /// No description provided for @groupsToursProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done}/{total} tours'**
  String groupsToursProgress(int done, int total);

  /// No description provided for @groupsCurrentTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour {numero} · {nom}'**
  String groupsCurrentTurn(int numero, String nom);

  /// No description provided for @groupsToValidate.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 déclaration à valider} other{{count} déclarations à valider}}'**
  String groupsToValidate(int count);

  /// No description provided for @groupsOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le groupe'**
  String get groupsOpen;

  /// No description provided for @tontineSettingsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Nom, montant, pénalité, nombre de noms.'**
  String get tontineSettingsIntro;

  /// No description provided for @tontineSectionIdentity.
  ///
  /// In fr, this message translates to:
  /// **'Identité'**
  String get tontineSectionIdentity;

  /// No description provided for @tontineSectionContribution.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation'**
  String get tontineSectionContribution;

  /// No description provided for @tontineSectionFrequency.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence'**
  String get tontineSectionFrequency;

  /// No description provided for @tontineSectionPenalty.
  ///
  /// In fr, this message translates to:
  /// **'Pénalité de retard'**
  String get tontineSectionPenalty;

  /// No description provided for @tontineAmountHelp.
  ///
  /// In fr, this message translates to:
  /// **'Par tour, pour chaque nom'**
  String get tontineAmountHelp;

  /// No description provided for @tontineNamesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Un membre peut avoir plusieurs noms'**
  String get tontineNamesHelp;

  /// No description provided for @tontinePreviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu en direct'**
  String get tontinePreviewTitle;

  /// No description provided for @tontinePotPerTurn.
  ///
  /// In fr, this message translates to:
  /// **'Cagnotte par tour'**
  String get tontinePotPerTurn;

  /// No description provided for @tontinePotFormula.
  ///
  /// In fr, this message translates to:
  /// **'{montant} × {count, plural, =1{1 nom} other{{count} noms}}'**
  String tontinePotFormula(String montant, int count);

  /// No description provided for @tontineCycleLength.
  ///
  /// In fr, this message translates to:
  /// **'Durée du cycle'**
  String get tontineCycleLength;

  /// No description provided for @tontineCycleValue.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 tour} other{{count} tours}} · {frequence}'**
  String tontineCycleValue(int count, String frequence);

  /// No description provided for @tontineTotalPerName.
  ///
  /// In fr, this message translates to:
  /// **'Total versé par nom'**
  String get tontineTotalPerName;

  /// No description provided for @tontineFewerName.
  ///
  /// In fr, this message translates to:
  /// **'Un nom de moins'**
  String get tontineFewerName;

  /// No description provided for @tontineMoreName.
  ///
  /// In fr, this message translates to:
  /// **'Un nom de plus'**
  String get tontineMoreName;

  /// No description provided for @productAsk.
  ///
  /// In fr, this message translates to:
  /// **'Demander'**
  String get productAsk;

  /// No description provided for @productPlanMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 mois} other{{count} mois}}'**
  String productPlanMonths(int count);

  /// No description provided for @productPlanWeeks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 semaine} other{{count} semaines}}'**
  String productPlanWeeks(int count);

  /// No description provided for @productPerMonthShort.
  ///
  /// In fr, this message translates to:
  /// **'{amount} / mois'**
  String productPerMonthShort(String amount);

  /// No description provided for @productPerWeekShort.
  ///
  /// In fr, this message translates to:
  /// **'{amount} / semaine'**
  String productPerWeekShort(String amount);

  /// No description provided for @productPlanSetByShop.
  ///
  /// In fr, this message translates to:
  /// **'Plan fixé par la boutique, sans intérêts : le total reste {total}.'**
  String productPlanSetByShop(String total);

  /// No description provided for @productDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productShopProducts.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 produit} other{{count} produits}}'**
  String productShopProducts(int count);

  /// No description provided for @productQuestionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Poser une question'**
  String get productQuestionTitle;

  /// No description provided for @productQuestionHint.
  ///
  /// In fr, this message translates to:
  /// **'La question s\'ouvre dans WhatsApp, déjà écrite, adressée à la boutique.'**
  String get productQuestionHint;

  /// No description provided for @productQuestionAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité'**
  String get productQuestionAvailability;

  /// No description provided for @productQuestionDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get productQuestionDelivery;

  /// No description provided for @productQuestionPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get productQuestionPrice;

  /// No description provided for @productQuestionMessageAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, « {produit} » est-il disponible en ce moment ?'**
  String productQuestionMessageAvailability(String produit);

  /// No description provided for @productQuestionMessageDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, livrez-vous « {produit} » ? Dans quel délai ?'**
  String productQuestionMessageDelivery(String produit);

  /// No description provided for @productQuestionMessagePrice.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, une question sur le prix de « {produit} » :'**
  String productQuestionMessagePrice(String produit);

  /// No description provided for @productQuestionNoWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp n\'a pas pu s\'ouvrir. Appelez la boutique au {telephone}.'**
  String productQuestionNoWhatsapp(String telephone);

  /// No description provided for @productRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande d\'achat à crédit'**
  String get productRequestTitle;

  /// No description provided for @productCreditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Achat à crédit'**
  String get productCreditTitle;

  /// No description provided for @productStepPlan.
  ///
  /// In fr, this message translates to:
  /// **'Plan'**
  String get productStepPlan;

  /// No description provided for @productStepInfo.
  ///
  /// In fr, this message translates to:
  /// **'Infos'**
  String get productStepInfo;

  /// No description provided for @productStepSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoi'**
  String get productStepSend;

  /// No description provided for @productPlanLine.
  ///
  /// In fr, this message translates to:
  /// **'{plan} · total {total}'**
  String productPlanLine(String plan, String total);

  /// No description provided for @productTotalToPay.
  ///
  /// In fr, this message translates to:
  /// **'Total à payer'**
  String get productTotalToPay;

  /// No description provided for @productSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get productSend;

  /// No description provided for @productNoChargeWithdraw.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'est débité avant l\'accord de la boutique. Vous pouvez retirer la demande tant qu\'elle est en examen.'**
  String get productNoChargeWithdraw;

  /// No description provided for @requestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma demande'**
  String get requestTitle;

  /// No description provided for @requestStepsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get requestStepsTitle;

  /// No description provided for @requestStepSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get requestStepSent;

  /// No description provided for @requestStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Examinée par la boutique'**
  String get requestStepReview;

  /// No description provided for @requestStepReviewing.
  ///
  /// In fr, this message translates to:
  /// **'En examen'**
  String get requestStepReviewing;

  /// No description provided for @requestStepDecision.
  ///
  /// In fr, this message translates to:
  /// **'Décision de la boutique'**
  String get requestStepDecision;

  /// No description provided for @requestStepRefused.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get requestStepRefused;

  /// No description provided for @requestStepFirstPayment.
  ///
  /// In fr, this message translates to:
  /// **'Premier paiement'**
  String get requestStepFirstPayment;

  /// No description provided for @requestStepDepositPaid.
  ///
  /// In fr, this message translates to:
  /// **'Apport payé'**
  String get requestStepDepositPaid;

  /// No description provided for @requestStepInstallments.
  ///
  /// In fr, this message translates to:
  /// **'Échéances payées, puis soldée'**
  String get requestStepInstallments;

  /// No description provided for @requestStepHandover.
  ///
  /// In fr, this message translates to:
  /// **'Remise, réception confirmée'**
  String get requestStepHandover;

  /// No description provided for @declarePaymentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer un versement'**
  String get declarePaymentTitle;

  /// No description provided for @declareGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get declareGroup;

  /// No description provided for @declareTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour'**
  String get declareTurn;

  /// No description provided for @declareTurnValue.
  ///
  /// In fr, this message translates to:
  /// **'{numero} · {beneficiaire}'**
  String declareTurnValue(int numero, String beneficiaire);

  /// No description provided for @declareNameRow.
  ///
  /// In fr, this message translates to:
  /// **'Nom déclaré'**
  String get declareNameRow;

  /// No description provided for @declareSendShort.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get declareSendShort;

  /// No description provided for @declareValidationNote.
  ///
  /// In fr, this message translates to:
  /// **'Un membre du bureau validera votre déclaration. Vous serez prévenu dès qu\'elle est ajoutée à la cagnotte.'**
  String get declareValidationNote;

  /// No description provided for @welcomeReady.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est prêt'**
  String get welcomeReady;

  /// No description provided for @welcomeStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get welcomeStart;

  /// No description provided for @wizardSteps.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get wizardSteps;

  /// No description provided for @wizardStepDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get wizardStepDone;

  /// No description provided for @wizardStepToComplete.
  ///
  /// In fr, this message translates to:
  /// **'À compléter'**
  String get wizardStepToComplete;

  /// No description provided for @wizardStepTodo.
  ///
  /// In fr, this message translates to:
  /// **'À remplir'**
  String get wizardStepTodo;

  /// No description provided for @wizardPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get wizardPrevious;

  /// No description provided for @wizardMissing.
  ///
  /// In fr, this message translates to:
  /// **'À compléter'**
  String get wizardMissing;

  /// No description provided for @createStepGroupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du groupe, le montant et la première échéance.'**
  String get createStepGroupSubtitle;

  /// No description provided for @createStepFrequencySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'À quel rythme les membres cotisent.'**
  String get createStepFrequencySubtitle;

  /// No description provided for @createStepPenaltySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui s\'applique quand un membre paie en retard.'**
  String get createStepPenaltySubtitle;

  /// No description provided for @createStepSharesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment un nom se partage entre plusieurs membres.'**
  String get createStepSharesSubtitle;

  /// No description provided for @createStepConfirmSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez tout avant de créer la tontine.'**
  String get createStepConfirmSubtitle;

  /// No description provided for @wizardIncompleteLead.
  ///
  /// In fr, this message translates to:
  /// **'Pour terminer, complétez :'**
  String get wizardIncompleteLead;

  /// No description provided for @periodErrorDays.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un nombre de jours (1 ou plus).'**
  String get periodErrorDays;

  /// No description provided for @periodErrorDayOfMonth.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un jour entre 1 et 31.'**
  String get periodErrorDayOfMonth;

  /// No description provided for @landingPhotoMeetingAlt.
  ///
  /// In fr, this message translates to:
  /// **'Trois femmes discutent autour d\'un café : leur réunion de tontine.'**
  String get landingPhotoMeetingAlt;

  /// No description provided for @landingPhotoPaymentAlt.
  ///
  /// In fr, this message translates to:
  /// **'Deux clients sourient en payant sur leur téléphone.'**
  String get landingPhotoPaymentAlt;

  /// No description provided for @shopCategoriesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez tout ce que vous vendez ; la première est la catégorie principale.'**
  String get shopCategoriesHelp;

  /// No description provided for @shopCategoryMain.
  ///
  /// In fr, this message translates to:
  /// **'Principale'**
  String get shopCategoryMain;

  /// No description provided for @shopFieldNeighborhood.
  ///
  /// In fr, this message translates to:
  /// **'Quartier ou repère (facultatif)'**
  String get shopFieldNeighborhood;

  /// No description provided for @shopFieldNeighborhoodHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Akwa, face à la pharmacie'**
  String get shopFieldNeighborhoodHint;

  /// No description provided for @productFieldCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get productFieldCategory;

  /// No description provided for @productFieldAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité'**
  String get productFieldAvailability;

  /// No description provided for @productAvailabilityInStock.
  ///
  /// In fr, this message translates to:
  /// **'En stock'**
  String get productAvailabilityInStock;

  /// No description provided for @productAvailabilityOnOrder.
  ///
  /// In fr, this message translates to:
  /// **'Sur commande'**
  String get productAvailabilityOnOrder;

  /// No description provided for @productFieldWarranty.
  ///
  /// In fr, this message translates to:
  /// **'Garantie (mois)'**
  String get productFieldWarranty;

  /// No description provided for @productFieldWarrantyHelp.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide si elle n\'est pas précisée ; 0 pour « sans garantie ».'**
  String get productFieldWarrantyHelp;

  /// No description provided for @productFieldDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison (facultatif)'**
  String get productFieldDelivery;

  /// No description provided for @productFieldDeliveryHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Douala, sous 48 h'**
  String get productFieldDeliveryHint;

  /// No description provided for @productWarrantyValue.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Sans garantie} =1{1 mois} other{{count} mois}}'**
  String productWarrantyValue(int count);

  /// No description provided for @productSpecsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Caractéristiques'**
  String get productSpecsTitle;

  /// No description provided for @productSpecWarranty.
  ///
  /// In fr, this message translates to:
  /// **'Garantie'**
  String get productSpecWarranty;

  /// No description provided for @productSpecDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get productSpecDelivery;

  /// No description provided for @demoAccounts.
  ///
  /// In fr, this message translates to:
  /// **'Comptes de démonstration'**
  String get demoAccounts;

  /// No description provided for @demoAccountsIntro.
  ///
  /// In fr, this message translates to:
  /// **'Données fictives, paiements simulés. Choisissez le parcours à tester : la connexion est immédiate.'**
  String get demoAccountsIntro;

  /// No description provided for @demoReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la démo'**
  String get demoReset;

  /// No description provided for @demoResetDone.
  ///
  /// In fr, this message translates to:
  /// **'Démo remise à neuf.'**
  String get demoResetDone;

  /// No description provided for @demoPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe commun : {motDePasse}'**
  String demoPassword(String motDePasse);

  /// No description provided for @demoProfilePresident.
  ///
  /// In fr, this message translates to:
  /// **'Présidente de tontine'**
  String get demoProfilePresident;

  /// No description provided for @demoProfilePresidentText.
  ///
  /// In fr, this message translates to:
  /// **'Valider une déclaration, gérer les membres, l\'échéancier et la cagnotte.'**
  String get demoProfilePresidentText;

  /// No description provided for @demoProfileTreasurer.
  ///
  /// In fr, this message translates to:
  /// **'Trésorier (bureau)'**
  String get demoProfileTreasurer;

  /// No description provided for @demoProfileTreasurerText.
  ///
  /// In fr, this message translates to:
  /// **'Cotisations et versements, deux groupes et deux boutiques à basculer.'**
  String get demoProfileTreasurerText;

  /// No description provided for @demoProfileMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre d\'une tontine'**
  String get demoProfileMember;

  /// No description provided for @demoProfileMemberText.
  ///
  /// In fr, this message translates to:
  /// **'Sa déclaration en attente, son tour, sa cagnotte à recevoir.'**
  String get demoProfileMemberText;

  /// No description provided for @demoProfileShop.
  ///
  /// In fr, this message translates to:
  /// **'Commerçante'**
  String get demoProfileShop;

  /// No description provided for @demoProfileShopText.
  ///
  /// In fr, this message translates to:
  /// **'Boutique multi-catégories, demandes à traiter, paiements, statistiques.'**
  String get demoProfileShopText;

  /// No description provided for @demoProfileCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client du marché'**
  String get demoProfileCustomer;

  /// No description provided for @demoProfileCustomerText.
  ///
  /// In fr, this message translates to:
  /// **'Une commande dans chaque état : payer, confirmer la réception, signaler.'**
  String get demoProfileCustomerText;

  /// No description provided for @demoProfileNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau compte'**
  String get demoProfileNew;

  /// No description provided for @demoProfileNewText.
  ///
  /// In fr, this message translates to:
  /// **'Page Bienvenue, créer une tontine ou une boutique, ou rejoindre avec le code {code}.'**
  String demoProfileNewText(String code);

  /// No description provided for @googleSimTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un compte'**
  String get googleSimTitle;

  /// No description provided for @googleSimSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'pour continuer vers DjanguiBook'**
  String get googleSimSubtitle;

  /// No description provided for @googleSimFirstTime.
  ///
  /// In fr, this message translates to:
  /// **'Premier passage'**
  String get googleSimFirstTime;

  /// No description provided for @googleSimReal.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser un vrai compte Google'**
  String get googleSimReal;

  /// No description provided for @googleSimNote.
  ///
  /// In fr, this message translates to:
  /// **'Simulation du projet de développement : rien n\'est envoyé à Google. Le compte « Premier passage » repart de zéro à chaque réinitialisation de la démo.'**
  String get googleSimNote;

  /// No description provided for @settingsDeleteTypeWord.
  ///
  /// In fr, this message translates to:
  /// **'SUPPRIMER'**
  String get settingsDeleteTypeWord;

  /// No description provided for @settingsDeleteTypeHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour confirmer, tapez {mot}'**
  String settingsDeleteTypeHint(String mot);

  /// No description provided for @settingsShopPayout.
  ///
  /// In fr, this message translates to:
  /// **'Compte de versement de la boutique'**
  String get settingsShopPayout;

  /// No description provided for @tablePageRange.
  ///
  /// In fr, this message translates to:
  /// **'{debut}–{fin} sur {total}'**
  String tablePageRange(int debut, int fin, int total);

  /// No description provided for @tablePrevious.
  ///
  /// In fr, this message translates to:
  /// **'Page précédente'**
  String get tablePrevious;

  /// No description provided for @tableNext.
  ///
  /// In fr, this message translates to:
  /// **'Page suivante'**
  String get tableNext;

  /// No description provided for @ordersColClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get ordersColClient;

  /// No description provided for @ordersColProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get ordersColProduct;

  /// No description provided for @ordersColTotal.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get ordersColTotal;

  /// No description provided for @ordersColPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get ordersColPaid;

  /// No description provided for @ordersColStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get ordersColStatus;

  /// No description provided for @ordersSearch.
  ///
  /// In fr, this message translates to:
  /// **'Client ou produit…'**
  String get ordersSearch;

  /// No description provided for @ordersKpiToHandle.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get ordersKpiToHandle;

  /// No description provided for @ordersKpiActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get ordersKpiActive;

  /// No description provided for @ordersKpiToCollect.
  ///
  /// In fr, this message translates to:
  /// **'Reste à encaisser'**
  String get ordersKpiToCollect;

  /// No description provided for @ordersKpiCollected.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé'**
  String get ordersKpiCollected;

  /// No description provided for @productsColPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get productsColPrice;

  /// No description provided for @productsColAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité'**
  String get productsColAvailability;

  /// No description provided for @productsOnSale.
  ///
  /// In fr, this message translates to:
  /// **'En vente'**
  String get productsOnSale;

  /// No description provided for @productsSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit…'**
  String get productsSearch;

  /// No description provided for @productSectionInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get productSectionInfo;

  /// No description provided for @productSectionPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix et plan de paiement'**
  String get productSectionPrice;

  /// No description provided for @productPreviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu sur le marché'**
  String get productPreviewTitle;

  /// No description provided for @productWarrantyBadge.
  ///
  /// In fr, this message translates to:
  /// **'Garantie {mois} mois'**
  String productWarrantyBadge(int mois);

  /// No description provided for @declColMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre'**
  String get declColMember;

  /// No description provided for @declColTurn.
  ///
  /// In fr, this message translates to:
  /// **'Tour'**
  String get declColTurn;

  /// No description provided for @declColDate.
  ///
  /// In fr, this message translates to:
  /// **'Payé le'**
  String get declColDate;

  /// No description provided for @declKpiToRemind.
  ///
  /// In fr, this message translates to:
  /// **'Sans déclaration'**
  String get declKpiToRemind;

  /// No description provided for @potColBeneficiary.
  ///
  /// In fr, this message translates to:
  /// **'Bénéficiaire'**
  String get potColBeneficiary;

  /// No description provided for @potColNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de versement'**
  String get potColNumber;

  /// No description provided for @potColDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get potColDate;

  /// No description provided for @marketSortMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Mensualité ↑'**
  String get marketSortMonthly;

  /// No description provided for @marketViewGrid.
  ///
  /// In fr, this message translates to:
  /// **'Grille'**
  String get marketViewGrid;

  /// No description provided for @marketViewList.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get marketViewList;

  /// No description provided for @demoBannerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode démo'**
  String get demoBannerTitle;

  /// No description provided for @demoBannerText.
  ///
  /// In fr, this message translates to:
  /// **'Testez chaque parcours avec un compte fictif.'**
  String get demoBannerText;

  /// No description provided for @demoBannerAction.
  ///
  /// In fr, this message translates to:
  /// **'Voir les comptes'**
  String get demoBannerAction;

  /// No description provided for @panelClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get panelClose;

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterAll;

  /// No description provided for @filterSelectedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} choisis'**
  String filterSelectedCount(int count);

  /// No description provided for @filterStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get filterStatus;

  /// No description provided for @filterCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get filterCategories;

  /// No description provided for @filterPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get filterPrice;

  /// No description provided for @priceRangeUnder.
  ///
  /// In fr, this message translates to:
  /// **'Moins de {montant}'**
  String priceRangeUnder(String montant);

  /// No description provided for @priceRangeBetween.
  ///
  /// In fr, this message translates to:
  /// **'{min} à {max}'**
  String priceRangeBetween(String min, String max);

  /// No description provided for @priceRangeOver.
  ///
  /// In fr, this message translates to:
  /// **'Plus de {montant}'**
  String priceRangeOver(String montant);

  /// No description provided for @ordersColPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get ordersColPayment;

  /// No description provided for @ordersColDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get ordersColDate;

  /// No description provided for @ordersOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la commande'**
  String get ordersOpen;

  /// No description provided for @saleSummary.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get saleSummary;

  /// No description provided for @salePickProduct.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un produit à gauche.'**
  String get salePickProduct;

  /// No description provided for @navSectionExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get navSectionExplore;

  /// No description provided for @payStepNumber.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro'**
  String get payStepNumber;

  /// No description provided for @payStepApprove.
  ///
  /// In fr, this message translates to:
  /// **'Validez sur le téléphone'**
  String get payStepApprove;

  /// No description provided for @payStepDone.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation validée'**
  String get payStepDone;

  /// No description provided for @payHeroLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre part du tour {position}'**
  String payHeroLabel(int position);

  /// No description provided for @payAlreadyPaid.
  ///
  /// In fr, this message translates to:
  /// **'{paye} déjà versés sur {du}'**
  String payAlreadyPaid(String paye, String du);

  /// No description provided for @payButton.
  ///
  /// In fr, this message translates to:
  /// **'Payer {montant}'**
  String payButton(String montant);

  /// No description provided for @payDeclareInstead.
  ///
  /// In fr, this message translates to:
  /// **'Déjà payé autrement ? Déclarer avec une preuve'**
  String get payDeclareInstead;

  /// No description provided for @payWaitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Validez sur votre téléphone'**
  String get payWaitTitle;

  /// No description provided for @payWaitBody.
  ///
  /// In fr, this message translates to:
  /// **'{operateur} vous demande de confirmer {montant} sur le {numero}. Entrez votre code secret pour valider.'**
  String payWaitBody(String operateur, String montant, String numero);

  /// No description provided for @payWaitHint.
  ///
  /// In fr, this message translates to:
  /// **'Rien reçu ? Composez {code} pour voir les paiements à valider.'**
  String payWaitHint(String code);

  /// No description provided for @payWaitLive.
  ///
  /// In fr, this message translates to:
  /// **'En attente de votre confirmation…'**
  String get payWaitLive;

  /// No description provided for @payWaitClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer : la cotisation s’affichera dès la confirmation'**
  String get payWaitClose;

  /// No description provided for @paySlowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Toujours en attente'**
  String get paySlowTitle;

  /// No description provided for @paySlowBody.
  ///
  /// In fr, this message translates to:
  /// **'Dès que vous validez sur votre téléphone, la cotisation apparaît d’elle-même dans l’application.'**
  String get paySlowBody;

  /// No description provided for @payCheckAgain.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier maintenant'**
  String get payCheckAgain;

  /// No description provided for @paySuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cotisation payée'**
  String get paySuccessTitle;

  /// No description provided for @paySuccessBody.
  ///
  /// In fr, this message translates to:
  /// **'Validée d’office et ajoutée à la cagnotte du tour {position}.'**
  String paySuccessBody(int position);

  /// No description provided for @payDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get payDone;

  /// No description provided for @payFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement non abouti'**
  String get payFailedTitle;

  /// No description provided for @payFailedBody.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a été refusé ou annulé sur le téléphone. Vérifiez votre solde, puis réessayez.'**
  String get payFailedBody;

  /// No description provided for @payRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get payRetry;

  /// No description provided for @homeMyContribution.
  ///
  /// In fr, this message translates to:
  /// **'Ma cotisation'**
  String get homeMyContribution;

  /// No description provided for @homePayMine.
  ///
  /// In fr, this message translates to:
  /// **'Payer ma cotisation'**
  String get homePayMine;

  /// No description provided for @homeMyShareLeft.
  ///
  /// In fr, this message translates to:
  /// **'Reste {montant} à payer pour le tour {position}'**
  String homeMyShareLeft(String montant, int position);

  /// No description provided for @homeDeclareOther.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer un paiement'**
  String get homeDeclareOther;

  /// No description provided for @shopStatsColApp.
  ///
  /// In fr, this message translates to:
  /// **'Appli'**
  String get shopStatsColApp;

  /// No description provided for @shopStatsColShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get shopStatsColShop;

  /// No description provided for @productSectionStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock et livraison'**
  String get productSectionStock;

  /// No description provided for @paymentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiements'**
  String get paymentsTitle;

  /// No description provided for @paymentsMineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes paiements'**
  String get paymentsMineTitle;

  /// No description provided for @paymentsShopIntro.
  ///
  /// In fr, this message translates to:
  /// **'Tous les paiements reçus pour vos commandes : dans l’appli, hors appli avec preuve, ou en espèces. Vérifiez les preuves et confirmez.'**
  String get paymentsShopIntro;

  /// No description provided for @paymentsMineIntro.
  ///
  /// In fr, this message translates to:
  /// **'Tout ce que vous avez payé, dans l’appli ou directement à la boutique, avec la preuve et l’état de chaque paiement.'**
  String get paymentsMineIntro;

  /// No description provided for @paymentsKpiToCheck.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get paymentsKpiToCheck;

  /// No description provided for @paymentsKpiInApp.
  ///
  /// In fr, this message translates to:
  /// **'Reçus dans l’appli'**
  String get paymentsKpiInApp;

  /// No description provided for @paymentsKpiOutside.
  ///
  /// In fr, this message translates to:
  /// **'Confirmés hors appli'**
  String get paymentsKpiOutside;

  /// No description provided for @paymentsKpiContested.
  ///
  /// In fr, this message translates to:
  /// **'Contestés'**
  String get paymentsKpiContested;

  /// No description provided for @paymentsKpiPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payé au total'**
  String get paymentsKpiPaid;

  /// No description provided for @paymentsKpiPending.
  ///
  /// In fr, this message translates to:
  /// **'En vérification'**
  String get paymentsKpiPending;

  /// No description provided for @paymentsKpiProtected.
  ///
  /// In fr, this message translates to:
  /// **'Protégé'**
  String get paymentsKpiProtected;

  /// No description provided for @paymentsFilterMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode'**
  String get paymentsFilterMode;

  /// No description provided for @paymentsColPayer.
  ///
  /// In fr, this message translates to:
  /// **'Payé par'**
  String get paymentsColPayer;

  /// No description provided for @paymentsColShop.
  ///
  /// In fr, this message translates to:
  /// **'Boutique'**
  String get paymentsColShop;

  /// No description provided for @paymentsColAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get paymentsColAmount;

  /// No description provided for @paymentsColMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode'**
  String get paymentsColMode;

  /// No description provided for @paymentsColProof.
  ///
  /// In fr, this message translates to:
  /// **'Preuve / référence'**
  String get paymentsColProof;

  /// No description provided for @paymentsSearch.
  ///
  /// In fr, this message translates to:
  /// **'Client, produit ou référence…'**
  String get paymentsSearch;

  /// No description provided for @paymentsSearchMine.
  ///
  /// In fr, this message translates to:
  /// **'Boutique, produit ou référence…'**
  String get paymentsSearchMine;

  /// No description provided for @paymentsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement pour l’instant.'**
  String get paymentsEmpty;

  /// No description provided for @paymentsEmptyFiltered.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement ne correspond à ces filtres.'**
  String get paymentsEmptyFiltered;

  /// No description provided for @paymentsAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get paymentsAll;

  /// No description provided for @paymentsProof.
  ///
  /// In fr, this message translates to:
  /// **'Preuve'**
  String get paymentsProof;

  /// No description provided for @paymentsDetailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get paymentsDetailTitle;

  /// No description provided for @paymentsPaidOn.
  ///
  /// In fr, this message translates to:
  /// **'Payé le'**
  String get paymentsPaidOn;

  /// No description provided for @paymentsDeclaredOn.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré le'**
  String get paymentsDeclaredOn;

  /// No description provided for @paymentsReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get paymentsReference;

  /// No description provided for @paymentsOperator.
  ///
  /// In fr, this message translates to:
  /// **'Opérateur'**
  String get paymentsOperator;

  /// No description provided for @paymentsNoProof.
  ///
  /// In fr, this message translates to:
  /// **'Aucune preuve jointe.'**
  String get paymentsNoProof;

  /// No description provided for @paymentsOpenOrder.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la commande'**
  String get paymentsOpenOrder;

  /// No description provided for @paymentsOpenPurchase.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir l’achat'**
  String get paymentsOpenPurchase;

  /// No description provided for @paymentsRedeclare.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer à nouveau'**
  String get paymentsRedeclare;

  /// No description provided for @paymentsExplainPendingShop.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez la preuve : la somme est-elle bien arrivée ? Confirmez ou contestez ; le client est prévenu aussitôt.'**
  String get paymentsExplainPendingShop;

  /// No description provided for @paymentsExplainPendingMine.
  ///
  /// In fr, this message translates to:
  /// **'La boutique vérifie votre preuve. Vous êtes prévenu dès qu’elle confirme.'**
  String get paymentsExplainPendingMine;

  /// No description provided for @paymentsExplainEscrowShop.
  ///
  /// In fr, this message translates to:
  /// **'Payé dans l’appli : l’argent est protégé et vous sera versé après la remise du produit.'**
  String get paymentsExplainEscrowShop;

  /// No description provided for @paymentsExplainEscrowMine.
  ///
  /// In fr, this message translates to:
  /// **'Payé dans l’appli : l’argent reste protégé jusqu’à ce que vous confirmiez la réception.'**
  String get paymentsExplainEscrowMine;

  /// No description provided for @paymentsExplainContestedMine.
  ///
  /// In fr, this message translates to:
  /// **'La boutique a contesté ce paiement. Déclarez-le à nouveau avec une preuve lisible, ou contactez-la.'**
  String get paymentsExplainContestedMine;

  /// No description provided for @paymentsExplainContestedShop.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez contesté ce paiement : il ne compte pas dans ce que le client a payé.'**
  String get paymentsExplainContestedShop;

  /// No description provided for @paymentsExplainDone.
  ///
  /// In fr, this message translates to:
  /// **'Paiement validé : il compte dans ce qui a été payé.'**
  String get paymentsExplainDone;

  /// No description provided for @paymentsExplainRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Paiement rendu au client.'**
  String get paymentsExplainRefunded;

  /// No description provided for @paymentsToCheckBanner.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 paiement attend votre vérification} other{{n} paiements attendent votre vérification}}'**
  String paymentsToCheckBanner(int n);

  /// No description provided for @notFoundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Page introuvable'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse ne mène nulle part : le lien est peut-être incomplet, ou la page a changé de place.'**
  String get notFoundBody;

  /// No description provided for @notFoundHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l’accueil'**
  String get notFoundHome;

  /// No description provided for @legalPrivacyLink.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get legalPrivacyLink;

  /// No description provided for @legalTermsLink.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d’utilisation'**
  String get legalTermsLink;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d’utilisation'**
  String get legalTermsTitle;

  /// No description provided for @legalUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : {date}'**
  String legalUpdated(String date);

  /// No description provided for @legalSignupConsent.
  ///
  /// In fr, this message translates to:
  /// **'En créant un compte, vous acceptez les conditions d’utilisation et la politique de confidentialité.'**
  String get legalSignupConsent;

  /// No description provided for @legalPrivacyIntro.
  ///
  /// In fr, this message translates to:
  /// **'DjanguiBook aide à tenir les comptes d’une tontine et à acheter ou vendre à crédit. Cette page dit quelles données l’application utilise, pourquoi, qui les voit et comment les supprimer.'**
  String get legalPrivacyIntro;

  /// No description provided for @legalPrivacy1Title.
  ///
  /// In fr, this message translates to:
  /// **'Ce que vous nous confiez'**
  String get legalPrivacy1Title;

  /// No description provided for @legalPrivacy1Body.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse e-mail et votre nom pour le compte ; le numéro de téléphone saisi pour un paiement ou une boutique ; les informations de vos groupes (membres, tours, cotisations) ; vos commandes et paiements, et les photos de preuve ou de produit que vous ajoutez.'**
  String get legalPrivacy1Body;

  /// No description provided for @legalPrivacy2Title.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi'**
  String get legalPrivacy2Title;

  /// No description provided for @legalPrivacy2Body.
  ///
  /// In fr, this message translates to:
  /// **'Uniquement pour faire fonctionner le service : tenir les comptes du groupe, suivre les commandes, vérifier un paiement et vous prévenir de ce qui vous concerne. Pas de publicité, pas de revente de données.'**
  String get legalPrivacy2Body;

  /// No description provided for @legalPrivacy3Title.
  ///
  /// In fr, this message translates to:
  /// **'Qui les voit'**
  String get legalPrivacy3Title;

  /// No description provided for @legalPrivacy3Body.
  ///
  /// In fr, this message translates to:
  /// **'Les membres d’une tontine voient ce qui concerne leur groupe. Une boutique voit les commandes et paiements de ses clients ; un client voit les siens. Ces règles sont appliquées par la base de données elle-même, pas seulement par l’application.'**
  String get legalPrivacy3Body;

  /// No description provided for @legalPrivacy4Title.
  ///
  /// In fr, this message translates to:
  /// **'Nos prestataires'**
  String get legalPrivacy4Title;

  /// No description provided for @legalPrivacy4Body.
  ///
  /// In fr, this message translates to:
  /// **'Base de données et stockage : Supabase. Version web : Vercel. Paiements Mobile Money : MeSomb, qui transmet la demande à MTN ou Orange. Connexion avec Google, si vous la choisissez. Chacun ne reçoit que ce qu’il faut pour son rôle.'**
  String get legalPrivacy4Body;

  /// No description provided for @legalPrivacy5Title.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get legalPrivacy5Title;

  /// No description provided for @legalPrivacy5Body.
  ///
  /// In fr, this message translates to:
  /// **'Les échanges sont chiffrés, l’accès aux données est limité par des règles côté serveur, et les preuves de paiement sont rangées dans un espace privé.'**
  String get legalPrivacy5Body;

  /// No description provided for @legalPrivacy6Title.
  ///
  /// In fr, this message translates to:
  /// **'Vos choix'**
  String get legalPrivacy6Title;

  /// No description provided for @legalPrivacy6Body.
  ///
  /// In fr, this message translates to:
  /// **'Vous consultez et corrigez vos informations dans l’application. Vous pouvez supprimer votre compte depuis les Réglages ; si une commande ou un paiement vous concerne encore, il faut d’abord le clôturer, pour ne léser personne.'**
  String get legalPrivacy6Body;

  /// No description provided for @legalTermsIntro.
  ///
  /// In fr, this message translates to:
  /// **'En utilisant DjanguiBook, vous acceptez les conditions ci-dessous.'**
  String get legalTermsIntro;

  /// No description provided for @legalTerms1Title.
  ///
  /// In fr, this message translates to:
  /// **'Le service'**
  String get legalTerms1Title;

  /// No description provided for @legalTerms1Body.
  ///
  /// In fr, this message translates to:
  /// **'DjanguiBook tient les comptes de tontines et met en relation des boutiques et des clients pour des achats à crédit. DjanguiBook n’est pas une banque.'**
  String get legalTerms1Body;

  /// No description provided for @legalTerms2Title.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte'**
  String get legalTerms2Title;

  /// No description provided for @legalTerms2Body.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes responsable des informations que vous saisissez et du secret de votre mot de passe.'**
  String get legalTerms2Body;

  /// No description provided for @legalTerms3Title.
  ///
  /// In fr, this message translates to:
  /// **'Tontines'**
  String get legalTerms3Title;

  /// No description provided for @legalTerms3Body.
  ///
  /// In fr, this message translates to:
  /// **'Les règles d’une tontine (montant, rythme, ordre des tours, pénalités) sont fixées par son bureau. L’application les enregistre et les applique ; les engagements restent entre les membres.'**
  String get legalTerms3Body;

  /// No description provided for @legalTerms4Title.
  ///
  /// In fr, this message translates to:
  /// **'Achats à crédit'**
  String get legalTerms4Title;

  /// No description provided for @legalTerms4Body.
  ///
  /// In fr, this message translates to:
  /// **'Chaque commande affiche son prix, son échéancier et ses conditions (acompte, pénalités, cas d’abandon) avant d’être acceptée. Le client et la boutique s’engagent à les respecter.'**
  String get legalTerms4Body;

  /// No description provided for @legalTerms5Title.
  ///
  /// In fr, this message translates to:
  /// **'Paiements dans l’application'**
  String get legalTerms5Title;

  /// No description provided for @legalTerms5Body.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement fait dans l’application est conservé, puis versé à la boutique après la remise du produit. Si la boutique annule, il est rendu selon les conditions de la commande.'**
  String get legalTerms5Body;

  /// No description provided for @legalTerms6Title.
  ///
  /// In fr, this message translates to:
  /// **'Paiements hors application'**
  String get legalTerms6Title;

  /// No description provided for @legalTerms6Body.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement fait directement à la boutique se déclare avec une preuve. La boutique le confirme ou le conteste ; un paiement contesté ne compte pas tant qu’il n’est pas réglé.'**
  String get legalTerms6Body;

  /// No description provided for @legalTerms7Title.
  ///
  /// In fr, this message translates to:
  /// **'Problèmes et litiges'**
  String get legalTerms7Title;

  /// No description provided for @legalTerms7Body.
  ///
  /// In fr, this message translates to:
  /// **'Un problème se signale depuis la commande. La boutique répond, et l’argent protégé n’est pas versé tant que le problème n’est pas réglé.'**
  String get legalTerms7Body;

  /// No description provided for @legalTerms8Title.
  ///
  /// In fr, this message translates to:
  /// **'Usages interdits'**
  String get legalTerms8Title;

  /// No description provided for @legalTerms8Body.
  ///
  /// In fr, this message translates to:
  /// **'Vendre un produit illégal, fournir une fausse preuve ou se faire passer pour quelqu’un d’autre est interdit.'**
  String get legalTerms8Body;

  /// No description provided for @legalTerms9Title.
  ///
  /// In fr, this message translates to:
  /// **'Évolution'**
  String get legalTerms9Title;

  /// No description provided for @legalTerms9Body.
  ///
  /// In fr, this message translates to:
  /// **'Ces conditions peuvent évoluer ; la date de la dernière mise à jour figure sur cette page.'**
  String get legalTerms9Body;

  /// No description provided for @legalSection.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get legalSection;

  /// No description provided for @receiptButton.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get receiptButton;

  /// No description provided for @receiptDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger le reçu (PDF)'**
  String get receiptDownload;

  /// No description provided for @receiptReadyShop.
  ///
  /// In fr, this message translates to:
  /// **'Reçu officiel de la boutique : envoyez-le au client par WhatsApp ou partagez le PDF.'**
  String get receiptReadyShop;

  /// No description provided for @receiptReadyMine.
  ///
  /// In fr, this message translates to:
  /// **'Votre reçu officiel, émis par la boutique : gardez-le comme preuve de paiement.'**
  String get receiptReadyMine;

  /// No description provided for @receiptPendingHint.
  ///
  /// In fr, this message translates to:
  /// **'Le reçu sera créé dès que le paiement sera confirmé.'**
  String get receiptPendingHint;

  /// No description provided for @navAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get navAlerts;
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
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
