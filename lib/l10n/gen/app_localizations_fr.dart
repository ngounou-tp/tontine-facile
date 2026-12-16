// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get relativeToday => 'aujourd\'hui';

  @override
  String get relativeTomorrow => 'demain';

  @override
  String get relativeYesterday => 'hier';

  @override
  String relativeInDays(int days) {
    return 'dans $days jours';
  }

  @override
  String relativeDaysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String get errorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get errorNetwork =>
      'La connexion a expiré. Vérifiez votre connexion et réessayez.';

  @override
  String get errorInvalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get errorEmailAlreadyInUse => 'Un compte existe déjà avec cet email.';

  @override
  String get errorWeakPassword =>
      'Le mot de passe est trop faible (6 caractères minimum).';

  @override
  String get errorInvalidEmail => 'L\'adresse email est invalide.';

  @override
  String get errorUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get errorTooManyRequests => 'Trop de tentatives. Réessaie plus tard.';

  @override
  String get errorSignInRequired => 'Connectez-vous pour continuer.';

  @override
  String get errorExternalSignIn =>
      'La connexion avec ce compte a échoué. Réessayez.';

  @override
  String get errorAuthUnknown => 'Erreur d\'authentification. Réessayez.';

  @override
  String get errorInvitationNotFound =>
      'Ce code d\'invitation est introuvable.';

  @override
  String get errorInvitationAlreadyUsed =>
      'Cette invitation a déjà été utilisée.';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonLoading => 'Chargement en cours';

  @override
  String get commonComingSoon => 'Cette fonctionnalité arrive bientôt.';

  @override
  String get amountFieldLabel => 'Montant de la cotisation';

  @override
  String get amountFieldHint => '25 000 FCFA';

  @override
  String get navHome => 'Accueil';

  @override
  String get navMembers => 'Membres';

  @override
  String get navSchedule => 'Échéancier';

  @override
  String get navDeclarations => 'Déclarations';

  @override
  String get navSettings => 'Réglages';

  @override
  String get statusPaid => 'Payé';

  @override
  String get statusLate => 'En retard';

  @override
  String get statusPartial => 'Partiel';

  @override
  String get statusException => 'Exception';

  @override
  String get statusToCollect => 'À encaisser';

  @override
  String get memberCardRecordPayment => 'Noter un paiement';

  @override
  String get memberCardMoreOptions => 'Plus d’options';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get authTogglePasswordVisibility =>
      'Afficher ou masquer le mot de passe';

  @override
  String get authPasswordsDoNotMatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get authInvalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get authPasswordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères.';

  @override
  String get authEmailHint => 'nom@exemple.com';

  @override
  String get loginTitle => 'Bon retour parmi nous';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour retrouver vos tontines et vos boutiques.';

  @override
  String get loginNoAccount => 'Pas encore de compte ?';

  @override
  String get signupSubtitle =>
      'Un e-mail et un mot de passe suffisent. Vous créerez ou rejoindrez un groupe juste après.';

  @override
  String get signupAccountCreated =>
      'Compte créé. Connectez-vous avec votre e-mail et votre mot de passe.';

  @override
  String get loginEnterEmailForReset =>
      'Saisissez votre e-mail pour recevoir le lien de réinitialisation.';

  @override
  String get loginResetLinkSent =>
      'Un lien de réinitialisation a été envoyé à votre adresse e-mail.';

  @override
  String get loginSubmit => 'Se connecter';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get commonOr => 'ou';

  @override
  String get loginContinueWithGoogle => 'Continuer avec Google';

  @override
  String get loginCreateAccount => 'Créer un compte';

  @override
  String get signupTitle => 'Créer un compte';

  @override
  String get signupSubmit => 'Créer mon compte';

  @override
  String get signupHaveAccount => 'J’ai déjà un compte';

  @override
  String welcomeTitle(String appName) {
    return 'Bienvenue sur $appName';
  }

  @override
  String get welcomeSubtitle => 'Comment souhaitez-vous commencer ?';

  @override
  String get welcomeCreateTitle => 'Créer une tontine';

  @override
  String get welcomeCreateDescription =>
      'Créez le groupe, invitez les membres, suivez chaque cotisation.';

  @override
  String get welcomeJoinTitle => 'Rejoindre une tontine';

  @override
  String get welcomeJoinDescription =>
      'Un code reçu de votre trésorier ? Rejoignez son groupe.';

  @override
  String get commonSignOut => 'Se déconnecter';

  @override
  String get joinEnterSixChars =>
      'Saisissez les 6 caractères du code d’invitation.';

  @override
  String get joinSuccess => 'Vous avez rejoint la tontine.';

  @override
  String get joinTitle => 'Entrez votre code d’invitation';

  @override
  String get joinSubtitle =>
      'Six caractères, remis par la trésorière du groupe.';

  @override
  String get joinPasteHint => 'Vous pouvez coller le code';

  @override
  String get joinSubmit => 'Rejoindre';

  @override
  String get joinSearching => 'Recherche de la tontine…';

  @override
  String joinMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
      zero: 'aucun membre',
    );
    return ' · $_temp0';
  }

  @override
  String get verifyEmailResent => 'Email de vérification renvoyé.';

  @override
  String get verifyYourAddressFallback => 'votre adresse';

  @override
  String get verifyTitle => 'Vérifiez votre adresse email';

  @override
  String verifyResendIn(int seconds) {
    return 'Renvoyer l\'email ($seconds s)';
  }

  @override
  String get verifyResend => 'Renvoyer l\'email';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdayTuesday => 'Mardi';

  @override
  String get weekdayWednesday => 'Mercredi';

  @override
  String get weekdayThursday => 'Jeudi';

  @override
  String get weekdayFriday => 'Vendredi';

  @override
  String get weekdaySaturday => 'Samedi';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get occurrenceFirst => 'Premier';

  @override
  String get occurrenceSecond => 'Deuxième';

  @override
  String get occurrenceThird => 'Troisième';

  @override
  String get occurrenceFourth => 'Quatrième';

  @override
  String get occurrenceLast => 'Dernier';

  @override
  String get sharesModeFixed => 'Montant fixe par part';

  @override
  String get sharesModeProportional => 'Répartition proportionnelle';

  @override
  String get sharesModeEqual => 'Parts égales';

  @override
  String get sharesModeFixedDescription =>
      'Chaque détenteur de part verse le même montant fixe, quelle que soit sa fraction.';

  @override
  String get sharesModeProportionalDescription =>
      'Chaque détenteur verse un montant proportionnel à sa fraction du nom.';

  @override
  String get sharesModeEqualDescription =>
      'Le montant du nom est réparti à parts égales entre ses détenteurs.';

  @override
  String get penaltyNone => 'Aucune pénalité';

  @override
  String get penaltyFlat => 'Pénalité forfaitaire (montant fixe)';

  @override
  String get penaltyProportional =>
      'Pénalité proportionnelle (% du montant dû)';

  @override
  String periodEveryNDays(int days) {
    return 'Tous les $days jours';
  }

  @override
  String periodWeekly(String day) {
    return 'Chaque $day';
  }

  @override
  String periodBiweekly(String day) {
    return 'Toutes les deux semaines, le $day';
  }

  @override
  String periodMonthlyDay(int day) {
    return 'Chaque mois, le $day';
  }

  @override
  String periodMonthlyWeekday(String occurrence, String day) {
    return '$occurrence $day du mois';
  }

  @override
  String get periodTypeEveryNDays => 'Tous les N jours';

  @override
  String get periodTypeWeekly => 'Chaque semaine';

  @override
  String get periodTypeBiweekly => 'Toutes les deux semaines';

  @override
  String get periodTypeMonthlyDay => 'Chaque mois, jour fixe';

  @override
  String get periodTypeMonthlyWeekday => 'Chaque mois, Nième jour de semaine';

  @override
  String get fieldFrequency => 'Fréquence';

  @override
  String get fieldDaysBetweenDueDates => 'Nombre de jours entre deux échéances';

  @override
  String get fieldDayOfMonth => 'Jour du mois (1 à 31)';

  @override
  String get fieldWeekday => 'Jour de la semaine';

  @override
  String get fieldOccurrenceInMonth => 'Occurrence dans le mois';

  @override
  String get fieldPenaltyRule => 'Règle de pénalité';

  @override
  String get fieldPenaltyAmount => 'Montant de la pénalité (FCFA)';

  @override
  String get fieldPenaltyPercent => 'Pourcentage de pénalité (%)';

  @override
  String get fieldGraceDays => 'Délai de grâce (jours, 0 à 30)';

  @override
  String get createStepGroup => 'Le groupe';

  @override
  String get createStepFrequency => 'Fréquence des échéances';

  @override
  String get createStepPenalty => 'Pénalité et délai de grâce';

  @override
  String get createStepShares => 'Répartition des parts';

  @override
  String get createStepConfirm => 'Confirmation';

  @override
  String get createErrorGroupName =>
      'Le nom du groupe doit contenir au moins 2 caractères.';

  @override
  String get createErrorFullName => 'Indiquez votre nom complet.';

  @override
  String get createErrorAmount => 'Indiquez un montant par nom valide.';

  @override
  String get createErrorNamesCount =>
      'Indiquez le nombre de noms que comptera la tontine.';

  @override
  String get createErrorFirstDueDate =>
      'Choisissez la date de la première échéance.';

  @override
  String get createErrorPenaltyValue =>
      'Indiquez une valeur de pénalité supérieure à zéro.';

  @override
  String get createErrorGraceDays =>
      'Le délai de grâce doit être compris entre 0 et 30 jours.';

  @override
  String get createSuccess =>
      'Tontine créée avec succès. Ajoutez vos premiers membres.';

  @override
  String get createPreviousStep => 'Étape précédente';

  @override
  String get createTitle => 'Créer une tontine';

  @override
  String createStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get createSubmit => 'Créer la tontine';

  @override
  String get commonNext => 'Suivant';

  @override
  String get fieldGroupName => 'Nom du groupe';

  @override
  String get fieldGroupNameHint => 'Tontine des Dames';

  @override
  String get fieldYourFullName => 'Votre nom complet';

  @override
  String get fieldFullNameHint => 'Adèle Tchoumi';

  @override
  String get fieldAmountPerName => 'Montant par nom';

  @override
  String get fieldAmountHint => '25 000';

  @override
  String get fieldNamesCount => 'Nombre de noms';

  @override
  String get fieldNamesCountHelp =>
      'Combien de noms (parts) comptera la tontine au total ? Vous les attribuerez aux membres au fil des inscriptions.';

  @override
  String get fieldFirstDueDate => 'Date de la première échéance';

  @override
  String get fieldChooseDate => 'Choisir une date';

  @override
  String get recapGroup => 'Groupe';

  @override
  String get recapAdmin => 'Administratrice';

  @override
  String get recapFirstDueDate => 'Première échéance';

  @override
  String get recapPenalty => 'Pénalité';

  @override
  String get recapPenaltyValue => 'Valeur de la pénalité';

  @override
  String get recapGraceDays => 'Délai de grâce';

  @override
  String recapGraceDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String editErrorNamesBelowExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count noms existent déjà : le nombre de noms ne peut pas être réduit en dessous de ce total.',
      one:
          '1 nom existe déjà : le nombre de noms ne peut pas être réduit en dessous de ce total.',
    );
    return '$_temp0';
  }

  @override
  String get editSuccess => 'Tontine mise à jour.';

  @override
  String get editTitleAdmin => 'Modifier la tontine';

  @override
  String get editTitleMember => 'Réglages de la tontine';

  @override
  String get errorLoadTontine => 'Impossible de charger la tontine.';

  @override
  String get errorNoTontine => 'Aucune tontine associée à ce compte.';

  @override
  String get editSave => 'Enregistrer les modifications';

  @override
  String get editFrozenStarted => 'Figée — l\'échéancier a démarré';

  @override
  String get editReadOnlyAdminOnly =>
      'Lecture seule — réservé à l\'administratrice';

  @override
  String get editFrozenExplanation =>
      'Toute modification invaliderait les montants dus et les tours déjà calculés. Ces informations ne peuvent plus changer une fois la collecte commencée.';

  @override
  String get editAdminOnlyExplanation =>
      'Seule l\'administratrice de la tontine peut modifier ces informations.';

  @override
  String get homeLoading => 'Chargement de votre tontine…';

  @override
  String get homeLoadError => 'Impossible de charger votre tontine.';

  @override
  String homeHelloName(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get unknownName => 'Nom inconnu';

  @override
  String get tourScheduleToPrepare => 'Échéancier à préparer';

  @override
  String get tourScheduleToPrepareMessage =>
      'L\'échéancier n\'a pas encore été généré. Attribuez les noms puis générez-le depuis Membres.';

  @override
  String get tourGoToMembers => 'Aller aux membres';

  @override
  String get tourTontineFinished => 'Tontine terminée';

  @override
  String get tourTontineFinishedMessage =>
      'Tous les tours ont été remis. Bravo !';

  @override
  String tourCurrentOverline(int position) {
    return 'TOUR $position · EN COURS';
  }

  @override
  String tourReceives(String amount, String date, String relative) {
    return 'Reçoit $amount · $date ($relative)';
  }

  @override
  String tourCollectedOf(String amount) {
    return 'collectés sur $amount';
  }

  @override
  String get tourSeeCollection => 'Voir la collecte';

  @override
  String get tourCollect => 'Collecter les cotisations';

  @override
  String percentValue(int value) {
    return '$value %';
  }

  @override
  String statsActiveMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Membres actifs',
      one: 'Membre actif',
      zero: 'Membre actif',
    );
    return '$_temp0';
  }

  @override
  String get statsNamesAssigned => 'Noms attribués';

  @override
  String get statsTurnsPaid => 'Tours remis';

  @override
  String get statsOnTimeLate => 'À temps / en retard';

  @override
  String bannerPendingDeclarations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations de paiement à traiter',
      one: '1 déclaration de paiement à traiter',
    );
    return '$_temp0';
  }

  @override
  String get bannerCheckProofs =>
      'Vérifiez les preuves pour valider les paiements.';

  @override
  String get settingsSignOutTitle => 'Se déconnecter ?';

  @override
  String get settingsSignOutMessage =>
      'Vous devrez vous reconnecter pour accéder à votre tontine.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSectionGroup => 'Groupe';

  @override
  String get settingsTontineSettings => 'Réglages de la tontine';

  @override
  String get settingsTontineSettingsAdmin =>
      'Nom, montant, pénalité, nombre de noms';

  @override
  String get settingsTontineSettingsMember => 'Consulter (lecture seule)';

  @override
  String get settingsMyProfile => 'Mon profil';

  @override
  String get settingsMyProfileAdmin =>
      'Vos coordonnées et votre code d\'invitation';

  @override
  String get settingsMyProfileMember =>
      'Vos noms, vos cotisations et vos déclarations';

  @override
  String get settingsSectionPreferences => 'Préférences';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du téléphone';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String namesCountWhole(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noms',
      one: '1 nom',
      zero: '0 nom',
    );
    return '$_temp0';
  }

  @override
  String get namesCountHalfOnly => '½ nom';

  @override
  String namesCountWithHalf(int count) {
    return '$count½ noms';
  }

  @override
  String get namesRemoveHalf => 'Retirer une demie';

  @override
  String get namesAddHalf => 'Ajouter une demie';

  @override
  String get membersTitle => 'Membres';

  @override
  String get membersLoadError => 'Impossible de charger les membres.';

  @override
  String get membersSectionNames => 'Noms';

  @override
  String get membersAssign => 'Attribuer';

  @override
  String get membersNoNamesYet =>
      'Aucun nom n\'a encore été créé. Attribuez le premier pour commencer.';

  @override
  String get membersAssignName => 'Attribuer un nom';

  @override
  String get membersGenerateSchedule => 'Générer l\'échéancier';

  @override
  String membersNamesLeftBeforeSchedule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count noms à attribuer avant de pouvoir générer l\'échéancier.',
      one: 'Encore 1 nom à attribuer avant de pouvoir générer l\'échéancier.',
    );
    return '$_temp0';
  }

  @override
  String membersActiveSection(int count) {
    return 'Membres actifs ($count)';
  }

  @override
  String get membersNoActive => 'Aucun membre actif pour le moment.';

  @override
  String membersInactiveSection(int count) {
    return 'Membres désactivés ($count)';
  }

  @override
  String get unknownMember => 'Membre inconnu';

  @override
  String get membersNoHolder => 'Aucun détenteur';

  @override
  String get membersToComplete => 'À compléter';

  @override
  String get membersNoContact => 'Aucun contact';

  @override
  String get membersPending => 'En attente';

  @override
  String membersNamesAssignedOf(int total) {
    return '/$total noms attribués';
  }

  @override
  String get membersComplete => 'Complet';

  @override
  String get addMemberCodeCopied => 'Code copié.';

  @override
  String get addMemberTitle => 'Ajouter un membre';

  @override
  String get addMemberSubmit => 'Ajouter et générer le code';

  @override
  String addMemberAddedFlash(String name) {
    return '$name a été ajouté(e) à la tontine.';
  }

  @override
  String addMemberAddedTitle(String name) {
    return '$name a été ajouté(e)';
  }

  @override
  String get addMemberNoNamesYet => 'Sans nom attribué pour le moment.';

  @override
  String addMemberWithNames(String names) {
    return 'Avec $names.';
  }

  @override
  String get addMemberShareCode =>
      'Transmettez-lui ce code pour qu\'il ou elle rejoigne la tontine.';

  @override
  String get addMemberInviteCodeOverline => 'CODE D\'INVITATION';

  @override
  String addMemberInviteCodeSemantics(String code) {
    return 'Code d\'invitation $code';
  }

  @override
  String get addMemberCopyCode => 'Copier le code';

  @override
  String get commonDone => 'Terminé';

  @override
  String get profileContactUpdated => 'Coordonnées mises à jour.';

  @override
  String profileDeactivateTitle(String name) {
    return 'Désactiver $name ?';
  }

  @override
  String get profileDeactivateMessage =>
      'Ce membre n\'apparaîtra plus dans les membres actifs. Vous pourrez le réactiver à tout moment.';

  @override
  String get profileDeactivate => 'Désactiver';

  @override
  String profileDeactivated(String name) {
    return '$name a été désactivé(e).';
  }

  @override
  String profileReactivated(String name) {
    return '$name a été réactivé(e).';
  }

  @override
  String profileNamesAssigned(String names, String name) {
    return '$names attribué(s) à $name.';
  }

  @override
  String get profileLoadError => 'Impossible de charger ce membre.';

  @override
  String get profileNotFound => 'Ce membre est introuvable.';

  @override
  String get profileEditContact => 'Modifier les coordonnées';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get profileNamesHeld => 'Noms détenus';

  @override
  String get profileNoNamesYet => 'Aucun nom attribué pour le moment.';

  @override
  String get profileDeactivateMember => 'Désactiver ce membre';

  @override
  String get profileReactivateMember => 'Réactiver ce membre';

  @override
  String get profileInviteCodeUsed => 'Code d\'invitation (utilisé)';

  @override
  String get profileInviteCode => 'Code d\'invitation';

  @override
  String get profileRegistered => 'Inscrit';

  @override
  String profileShareCodeWith(String name) {
    return 'À transmettre à $name pour qu\'il ou elle rejoigne la tontine.';
  }

  @override
  String get profileDuePerDueDate => 'DÛ PAR ÉCHÉANCE';

  @override
  String profileNamesHeldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noms détenus',
      one: '1 nom détenu',
    );
    return '$_temp0';
  }

  @override
  String get statusDeactivated => 'Désactivé';

  @override
  String get statusAwaitingSignup => 'En attente d\'inscription';

  @override
  String get statusActive => 'Actif';

  @override
  String get profileAssignNamesTitle => 'Attribuer des noms';

  @override
  String profileAssignNamesQuestion(String name) {
    return 'Combien de noms supplémentaires pour $name ?';
  }

  @override
  String get memberFormContactRequired =>
      'Indiquez au moins un email ou un numéro WhatsApp.';

  @override
  String get memberFormFullName => 'Nom complet';

  @override
  String get memberFormNameTooShort =>
      'Le nom doit contenir au moins 2 caractères.';

  @override
  String get memberFormWhatsApp => 'Numéro WhatsApp';

  @override
  String get memberFormEmail => 'Email';

  @override
  String get memberFormOneContactRequired =>
      'Au moins un des deux moyens de contact est requis.';

  @override
  String get memberFormHalfNamesHelp =>
      'Un nom peut être partagé en demies entre deux membres ; le nom entier lui appartient exclusivement.';

  @override
  String errorNamesQuotaExceeded(int total) {
    return 'Cette attribution dépasserait le nombre de noms prévu pour la tontine ($total).';
  }

  @override
  String defaultNameLabel(int position) {
    return 'Nom $position';
  }

  @override
  String get assignSharesMustTotal100 =>
      'La somme des parts doit être égale à 100 %.';

  @override
  String get assignSharesSaved => 'Parts enregistrées.';

  @override
  String get assignLoadNamesError => 'Impossible de charger les noms.';

  @override
  String get assignNameNotFound => 'Ce nom est introuvable.';

  @override
  String get assignNewName => 'Nouveau nom';

  @override
  String get assignEditShares => 'Modifier les parts';

  @override
  String get assignAddActiveMembersFirst =>
      'Ajoutez d\'abord des membres actifs pour pouvoir leur attribuer ce nom.';

  @override
  String get assignFrozen =>
      'Figé — l\'échéancier a déjà démarré. Modifier ces parts fausserait les montants dus déjà calculés.';

  @override
  String get partsHolders => 'Détenteurs de part';

  @override
  String get partsSplitEqually => 'Répartir également';

  @override
  String partsTotal(int percent) {
    return 'Total : $percent %';
  }

  @override
  String scheduleTabUpcoming(int count) {
    return 'À venir ($count)';
  }

  @override
  String scheduleTabHistory(int count) {
    return 'Historique ($count)';
  }

  @override
  String get scheduleLoadError => 'Impossible de charger l\'échéancier.';

  @override
  String get scheduleNoCalendarYet => 'Pas encore de calendrier';

  @override
  String get scheduleNoTurnPaid =>
      'Aucun tour remis pour le moment. Les tours apparaîtront ici une fois la cagnotte remise.';

  @override
  String get reorderReasonRequired => 'Indiquez la raison de ce changement.';

  @override
  String get reorderTitle => 'Déplacer ce tour';

  @override
  String get reorderExplanation =>
      'Les dates des tours suivants seront recalculées. Expliquez pourquoi l\'ordre change.';

  @override
  String get reorderHint => 'Ex. absence exceptionnelle, demande du membre…';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get turnStatusUpcoming => 'À venir';

  @override
  String get turnStatusInProgress => 'En cours';

  @override
  String get turnStatusPaid => 'Remis';

  @override
  String get turnStatusPostponed => 'Reporté';

  @override
  String get turnHistoryTitle => 'Historique du tour';

  @override
  String turnPositionChange(int from, int to) {
    return 'Position $from → $to';
  }

  @override
  String turnPaidOn(String date) {
    return 'Remis le $date';
  }

  @override
  String turnPlannedOn(String date) {
    return 'Prévu le $date';
  }

  @override
  String turnChangesSeeHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements — voir l\'historique',
      one: 'Repositionné — voir l\'historique',
    );
    return '$_temp0';
  }

  @override
  String turnsPaidOf(int total) {
    return ' / $total tours remis';
  }

  @override
  String get collectLoadError => 'Impossible de charger la collecte.';

  @override
  String get collectTurnNotFound => 'Ce tour est introuvable.';

  @override
  String collectRecorded(String name) {
    return 'Cotisation de $name enregistrée.';
  }

  @override
  String collectTitleAdmin(int position) {
    return 'Collecte — Tour $position';
  }

  @override
  String collectTitleMember(int position) {
    return 'Tour $position — Contributions';
  }

  @override
  String collectTabToCollect(int count) {
    return 'À collecter ($count)';
  }

  @override
  String collectTabSettled(int count) {
    return 'Réglé ($count)';
  }

  @override
  String get collectNoHolders => 'Aucun détenteur de part pour ce tour.';

  @override
  String get collectEveryonePaid => 'Tout le monde a réglé ce tour.';

  @override
  String get collectNoPaymentsYet =>
      'Aucun règlement enregistré pour le moment.';

  @override
  String collectDueOverline(String date) {
    return 'ÉCHÉANCE · $date';
  }

  @override
  String get collectComplete => 'Collecte complète';

  @override
  String collectPeopleLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes à encaisser',
      one: '1 personne à encaisser',
    );
    return '$_temp0';
  }

  @override
  String get statusUnpaid => 'Impayé';

  @override
  String collectRemainingOf(String amount) {
    return 'reste sur $amount';
  }

  @override
  String get contribInvalidAmount => 'Indiquez un montant versé valide.';

  @override
  String get contribAmountExceedsDue =>
      'Le montant versé ne peut pas dépasser le montant dû.';

  @override
  String get contribMarkedOnTimeReason =>
      'Marqué comme à temps par l’administratrice.';

  @override
  String contribAmountDue(String amount) {
    return 'Montant dû : $amount';
  }

  @override
  String get contribAmountPaid => 'Montant versé';

  @override
  String get contribPaymentDate => 'Date du paiement';

  @override
  String get contribIsLate => 'Ce paiement est-il en retard ?';

  @override
  String get contribOnTime => 'À temps';

  @override
  String get contribPenaltyWaived => 'Pénalité levée';

  @override
  String get contribPenaltyComputed => 'Pénalité calculée';

  @override
  String get contribCancelWaiver => 'Annuler la levée';

  @override
  String get contribWaivePenalty => 'Lever la pénalité';

  @override
  String get contribSubmit => 'Enregistrer la cotisation';

  @override
  String get declValidated => 'Déclaration validée.';

  @override
  String get declRejected => 'Déclaration refusée.';

  @override
  String get declTitle => 'Déclaration';

  @override
  String get declLoadError => 'Impossible de charger cette déclaration.';

  @override
  String get declNotFound => 'Cette déclaration est introuvable.';

  @override
  String turnLabel(int position) {
    return 'Tour $position';
  }

  @override
  String get declAmountDeclared => 'Montant déclaré';

  @override
  String declPaidOn(String date) {
    return 'Payé le $date';
  }

  @override
  String declRejectionReason(String reason) {
    return 'Motif du refus : $reason';
  }

  @override
  String get declProofOfPayment => 'Preuve de paiement';

  @override
  String get declApprove => 'Valider la déclaration';

  @override
  String get declReject => 'Refuser';

  @override
  String get declNewDeclaration => 'Faire une nouvelle déclaration';

  @override
  String get declStatusPending => 'En attente';

  @override
  String get declStatusApproved => 'Validée';

  @override
  String get declStatusDisputed => 'Contestée';

  @override
  String get declProofLoadError => 'Impossible de charger la preuve.';

  @override
  String get declNoProof => 'Aucune preuve disponible.';

  @override
  String get declEnlargeProof => 'Agrandir la preuve';

  @override
  String get declRejectReasonRequired => 'Indiquez la raison du refus.';

  @override
  String get declRejectTitle => 'Refuser cette déclaration';

  @override
  String get declRejectHint => 'Ex. preuve illisible, montant incorrect…';

  @override
  String get declListLoadError => 'Impossible de charger les déclarations.';

  @override
  String get declNone => 'Aucune déclaration';

  @override
  String get declNoneMessage =>
      'Quand un membre signale avoir payé, sa déclaration et sa preuve apparaissent ici.';

  @override
  String get unknownTurn => 'Tour inconnu';

  @override
  String declGroupTitle(int position, String beneficiaries) {
    return 'Tour $position — $beneficiaries';
  }

  @override
  String declPendingOf(int pending, int total) {
    return '$pending en attente sur $total';
  }

  @override
  String declCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations',
      one: '1 déclaration',
    );
    return '$_temp0';
  }

  @override
  String get waiverReasonRequired => 'Indiquez la raison de cette exception.';

  @override
  String get waiverExplanation =>
      'La pénalité de retard calculée ne sera pas appliquée à cette cotisation. Expliquez pourquoi.';

  @override
  String get waiverHint => 'Ex. panne réseau signalée à l’avance';

  @override
  String get proofImageError => 'Impossible de récupérer l\'image. Réessayez.';

  @override
  String get proofTakePhoto => 'Prendre une photo';

  @override
  String get proofChooseFromGallery => 'Choisir dans la galerie';

  @override
  String get proofRequired => 'Preuve (obligatoire)';

  @override
  String get proofOptional => 'Preuve (optionnelle)';

  @override
  String get proofRemove => 'Retirer la preuve';

  @override
  String get proofCompressing => 'Compression en cours…';

  @override
  String get proofAdd => 'Ajouter une preuve';

  @override
  String get memberSpaceTitle => 'Mon espace';

  @override
  String get memberSpaceLoadError => 'Impossible de charger votre espace.';

  @override
  String get memberSpaceNoMember => 'Aucune fiche membre associée à ce compte.';

  @override
  String get memberSpaceScheduleNotGenerated =>
      'L\'échéancier n\'a pas encore été généré par l\'administratrice.';

  @override
  String get memberSpaceAllTurnsPaid => 'Tous les tours ont été remis.';

  @override
  String get memberSpaceToPayThisTurn => 'À régler pour ce tour';

  @override
  String get memberSpaceMyDeclarations => 'Mes déclarations';

  @override
  String memberSpaceDeclaredOn(String date) {
    return 'Déclaré le $date';
  }

  @override
  String get memberSpaceContributionHistory => 'Historique des cotisations';

  @override
  String get declareInvalidAmount => 'Indiquez un montant valide.';

  @override
  String get declareAmountExceedsRemaining =>
      'Le montant ne peut pas dépasser le reste à devoir.';

  @override
  String get declareProofRequired =>
      'Une preuve est obligatoire pour déclarer un paiement.';

  @override
  String get declareSent =>
      'Déclaration envoyée. En attente de validation par l\'administratrice.';

  @override
  String get declareTitle => 'J\'ai payé';

  @override
  String get declareNotAllowed =>
      'Ce nom ne peut plus être déclaré pour le tour en cours.';

  @override
  String declareRemaining(String amount) {
    return 'Reste à devoir : $amount';
  }

  @override
  String get declareSubmit => 'Envoyer la déclaration';

  @override
  String get myNamesNoCurrentTurn => 'Aucun tour en cours pour vos noms.';

  @override
  String get myNamesDeclarationPending => 'Déclaration en attente';

  @override
  String get myNamesDeclarationDisputed => 'Déclaration contestée';

  @override
  String myNamesShare(String fraction) {
    return 'Part : $fraction';
  }

  @override
  String get situationNoUpcomingTurn => 'Aucun tour à venir pour vos noms.';

  @override
  String get situationYourNextTurn => 'Votre prochain tour';

  @override
  String situationTurnLine(String name, int position, String relative) {
    return '$name · tour $position · $relative';
  }

  @override
  String get onboarding1Title => 'Votre tontine,\nsans cahier ni calculs';

  @override
  String onboarding1Text(String appName) {
    return 'Membres, noms, parts et ordre des tours : tout le cercle est réglé une fois, puis $appName tient le calendrier pour vous.';
  }

  @override
  String get onboarding2Title => 'Chaque franc,\nsuivi en direct';

  @override
  String get onboarding2Text =>
      'Voyez qui a payé, qui est en retard et combien il reste à collecter pour le tour en cours. Les pénalités se calculent toutes seules.';

  @override
  String get onboarding3Title => 'Les membres déclarent,\nvous validez';

  @override
  String get onboarding3Text =>
      'Chaque membre signale son paiement avec une preuve, depuis son téléphone. L\'administratrice vérifie et valide en un geste.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get onboardingHaveCode => 'J\'ai reçu un code d\'invitation';

  @override
  String get onboardingCircleCaption => 'Tour 5 · Aïcha reçoit la cagnotte';

  @override
  String get onboardingCollectOverline => 'COLLECTE · TOUR 3';

  @override
  String get onboardingDeclaredPayment => 'a déclaré un paiement';

  @override
  String get onboardingMobileMoneyReceipt => 'Reçu Mobile Money joint';

  @override
  String get errorAlreadyMember => 'Vous faites déjà partie de ce groupe.';

  @override
  String get errorForbidden => 'Cette action est réservée au bureau du groupe.';

  @override
  String get errorDeclarationNotPending =>
      'Cette déclaration a déjà été traitée.';

  @override
  String get errorTurnAlreadyPaid =>
      'Un tour déjà remis ne peut pas être déplacé.';

  @override
  String get errorLastOwner =>
      'Le groupe doit garder au moins un propriétaire.';

  @override
  String get errorNamesQuotaReached =>
      'Tous les noms prévus pour la tontine sont déjà attribués.';

  @override
  String get errorServerNotConfigured =>
      'L\'application n\'est pas reliée à son serveur. Contactez le support.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirmez d\'abord votre adresse : ouvrez le lien reçu par email.';

  @override
  String verifyBodyLink(String email) {
    return 'Un lien de confirmation a été envoyé à $email. Ouvrez-le depuis ce téléphone pour entrer directement dans l\'application, ou connectez-vous ensuite.';
  }

  @override
  String get verifyDoneSignIn => 'J\'ai confirmé, me connecter';

  @override
  String get roleOwner => 'Propriétaire';

  @override
  String get rolePresident => 'Président(e)';

  @override
  String get roleTreasurer => 'Trésorier(ère)';

  @override
  String get roleAuditor => 'Commissaire aux comptes';

  @override
  String get roleMember => 'Membre';

  @override
  String get groupsTitle => 'Mes groupes';

  @override
  String get groupsSubtitle => 'Touchez un groupe pour l\'afficher.';

  @override
  String get groupsCurrent => 'Affiché';

  @override
  String get groupsJoinWithCode => 'Rejoindre avec un code';

  @override
  String get groupsSwitch => 'Changer de groupe';

  @override
  String get settingsMyGroups => 'Mes groupes';

  @override
  String settingsMyGroupsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groupes · changer, créer ou rejoindre',
      one: '1 groupe · créer ou rejoindre un autre',
    );
    return '$_temp0';
  }

  @override
  String get loginContinueWithApple => 'Continuer avec Apple';

  @override
  String get newPasswordTitle => 'Choisissez un nouveau mot de passe';

  @override
  String get newPasswordSubmit => 'Enregistrer le mot de passe';

  @override
  String get newPasswordSaved => 'Mot de passe modifié.';

  @override
  String get settingsDeleteAccount => 'Supprimer mon compte';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Définitif. Vos fiches restent dans les groupes, anonymisées.';

  @override
  String get settingsDeleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get settingsDeleteAccountMessage =>
      'Votre compte et vos coordonnées seront effacés. Les cotisations et l\'historique restent dans vos groupes, sans votre nom de compte, pour ne pas fausser les comptes des autres membres. Un groupe dont vous êtes le seul membre sera supprimé. Cette action est irréversible.';

  @override
  String get settingsDeleteAccountConfirm => 'Supprimer définitivement';

  @override
  String get errorTransferOwnershipRequired =>
      'Vous êtes le seul propriétaire d\'un groupe : nommez d\'abord un autre propriétaire avant de supprimer votre compte.';

  @override
  String get errorInvalidPhone =>
      'Ce numéro n\'est pas un numéro mobile camerounais valide.';

  @override
  String get errorNotAShop => 'Ce groupe n\'est pas une boutique.';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get groupTypeTontine => 'Tontine';

  @override
  String get groupTypeSavings => 'Caisse';

  @override
  String get groupTypeShop => 'Boutique';

  @override
  String get groupsOpenShop => 'Ouvrir une boutique';

  @override
  String get welcomeShopTitle => 'Ouvrir ma boutique';

  @override
  String get welcomeShopDescription =>
      'Vendez en paiements échelonnés, encaissez sur Mobile Money.';

  @override
  String get categoryAppliances => 'Électroménager';

  @override
  String get categoryPhones => 'Téléphonie';

  @override
  String get categoryFashion => 'Mode & beauté';

  @override
  String get categoryHome => 'Maison';

  @override
  String get categoryFood => 'Alimentation';

  @override
  String get categoryBuilding => 'Matériaux';

  @override
  String get categoryServices => 'Services';

  @override
  String get categoryOther => 'Autre';

  @override
  String get operatorMtn => 'MTN MoMo';

  @override
  String get operatorOrange => 'Orange Money';

  @override
  String get shopCreateTitle => 'Ouvrir ma boutique';

  @override
  String get shopStepIdentity => 'Votre boutique';

  @override
  String get shopStepIdentitySubtitle =>
      'Son nom et ce que vous vendez : c\'est ce que vos clients verront.';

  @override
  String get shopStepContact => 'Où vous trouver';

  @override
  String get shopStepContactSubtitle =>
      'Vos clients sauront où vous êtes et qui appeler.';

  @override
  String get shopStepPayout => 'Recevoir l\'argent';

  @override
  String get shopStepPayoutSubtitle =>
      'Le compte Mobile Money où arrivent les paiements de vos clients.';

  @override
  String get shopStepReview => 'Tout est prêt ?';

  @override
  String get shopStepReviewSubtitle =>
      'Vérifiez avant d\'ouvrir. Tout reste modifiable ensuite.';

  @override
  String get shopFieldName => 'Nom de la boutique';

  @override
  String get shopFieldNameHint => 'Ex. Électro Akwa';

  @override
  String get shopFieldCategory => 'Ce que vous vendez';

  @override
  String get shopFieldTown => 'Ville';

  @override
  String get shopFieldTownHint => 'Ex. Douala';

  @override
  String get shopFieldContactPhone => 'Téléphone de la boutique';

  @override
  String get shopFieldContactPhoneHelp =>
      'Le numéro que vos clients peuvent appeler.';

  @override
  String get shopFieldDescription => 'Description (facultatif)';

  @override
  String get shopFieldDescriptionHint =>
      'Ex. Téléviseurs et réfrigérateurs, livraison dans tout Douala.';

  @override
  String get shopFieldOperator => 'Opérateur';

  @override
  String get shopFieldPayoutPhone => 'Numéro Mobile Money';

  @override
  String get shopFieldHolder => 'Nom du titulaire';

  @override
  String get shopFieldHolderHelp =>
      'Tel qu\'enregistré chez l\'opérateur : vos clients le voient au moment de payer.';

  @override
  String get shopUseContactPhone => 'Utiliser le numéro de la boutique';

  @override
  String shopOperatorDetected(String operator) {
    return '$operator reconnu d\'après le numéro';
  }

  @override
  String get shopPayoutSkip => 'Ajouter plus tard';

  @override
  String get shopPayoutSkipHint =>
      'Sans compte de versement, vos clients ne pourront pas encore payer en ligne.';

  @override
  String get shopPayoutSecurity =>
      'Seul le propriétaire de la boutique peut modifier ce compte.';

  @override
  String get shopReviewPayoutLater => 'À ajouter plus tard';

  @override
  String get shopSubmit => 'Ouvrir ma boutique';

  @override
  String get shopErrorName => 'Donnez un nom d\'au moins 2 lettres.';

  @override
  String get shopErrorCategory => 'Choisissez ce que vous vendez.';

  @override
  String get shopErrorTown => 'Indiquez votre ville.';

  @override
  String get shopErrorPhone =>
      '9 chiffres commençant par 6, par exemple 677 12 34 56.';

  @override
  String get shopErrorHolder => 'Indiquez le nom du titulaire.';

  @override
  String get shopErrorOperator => 'Choisissez l\'opérateur.';

  @override
  String get shopSuccessTitle => 'Votre boutique est ouverte';

  @override
  String shopSuccessMessage(String name) {
    return '$name est prête. Encore quelques pas et vos premiers clients pourront payer.';
  }

  @override
  String get shopSuccessCta => 'Aller à ma boutique';

  @override
  String get shopHomeFirstSteps => 'Premiers pas';

  @override
  String shopHomeProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get shopTaskOpened => 'Boutique ouverte';

  @override
  String get shopTaskOpenedDescription =>
      'Votre vitrine existe : nom, ville et contact.';

  @override
  String get shopTaskPayout => 'Ajouter le compte de versement';

  @override
  String get shopTaskPayoutDescription =>
      'Pour recevoir les paiements Mobile Money.';

  @override
  String get shopTaskProducts => 'Ajouter vos produits';

  @override
  String get shopTaskProductsDescription =>
      'Avec leur prix et leur plan de paiement.';

  @override
  String get shopTaskCustomers => 'Inviter vos premiers clients';

  @override
  String get shopTaskCustomersDescription =>
      'Ils suivront leurs paiements depuis leur téléphone.';

  @override
  String get shopHomePayoutSection => 'Encaissement';

  @override
  String get shopHomePayoutMissing => 'Aucun compte de versement';

  @override
  String get shopHomePayoutMissingOwner =>
      'Ajoutez-le pour que vos clients puissent payer.';

  @override
  String get shopHomePayoutMissingOther => 'Le propriétaire doit l\'ajouter.';

  @override
  String get shopHomePayoutAdd => 'Ajouter le compte';

  @override
  String get shopHomeAboutSection => 'La boutique';

  @override
  String get shopHomeContact => 'Contact';

  @override
  String get shopHomeNotFound => 'Cette boutique n\'est plus accessible.';

  @override
  String get payoutTitle => 'Compte de versement';

  @override
  String get payoutSubtitle =>
      'Les paiements de vos clients arrivent sur ce compte.';

  @override
  String get payoutSave => 'Enregistrer le compte';

  @override
  String get payoutSaved => 'Compte de versement enregistré.';

  @override
  String get commonCopyNumber => 'Copier le numéro';

  @override
  String get commonNumberCopied => 'Numéro copié.';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonLess => 'Moins';

  @override
  String get commonMore => 'Plus';

  @override
  String get reasonRequired => 'Indiquez un motif.';

  @override
  String get welcomeBuyTitle => 'Acheter à crédit';

  @override
  String get welcomeBuyDescription =>
      'Choisissez un produit dans une boutique et payez-le petit à petit.';

  @override
  String get groupsMarketSection => 'Acheter';

  @override
  String get groupsExploreMarket => 'Explorer le marché';

  @override
  String get marketTitle => 'Marché';

  @override
  String get marketHeadline => 'Achetez maintenant, payez petit à petit';

  @override
  String get marketSearchHint => 'Boutique, ville…';

  @override
  String get marketAllCategories => 'Tout';

  @override
  String get marketEmpty => 'Aucune boutique ne vend encore à crédit.';

  @override
  String get marketNoResult =>
      'Aucune boutique ne correspond à votre recherche.';

  @override
  String marketShopSummary(int count, String minPrice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0 · dès $minPrice';
  }

  @override
  String marketProductsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0';
  }

  @override
  String get marketNoProducts =>
      'Cette boutique n’a aucun produit en vente pour le moment.';

  @override
  String get marketBuyOnCredit => 'Acheter à crédit';

  @override
  String get escrowTitle => 'Paiement protégé';

  @override
  String get escrowExplanation =>
      'Payé dans l’application, votre argent est retenu jusqu’à ce que vous confirmiez avoir reçu le produit. En cas d’annulation, il vous est remboursé.';

  @override
  String get paymentModeApp => 'Dans l’application';

  @override
  String get paymentModeOffApp => 'Directement à la boutique';

  @override
  String get periodicityWeekly => 'Chaque semaine';

  @override
  String get periodicityMonthly => 'Chaque mois';

  @override
  String planWeekly(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines × $amount',
      one: '1 paiement de $amount',
    );
    return '$_temp0';
  }

  @override
  String planMonthly(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois × $amount',
      one: '1 paiement de $amount',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusPending => 'En attente';

  @override
  String get orderStatusRejected => 'Refusée';

  @override
  String get orderStatusCancelled => 'Annulée';

  @override
  String get orderStatusActive => 'En cours';

  @override
  String get orderStatusPaid => 'Payée';

  @override
  String get orderStatusDelivered => 'Livrée';

  @override
  String get orderStatusDisputed => 'Problème signalé';

  @override
  String get paymentStatusPending => 'À vérifier';

  @override
  String get paymentStatusConfirmed => 'Confirmé';

  @override
  String get paymentStatusContested => 'Contesté';

  @override
  String get paymentStatusEscrow => 'Protégé';

  @override
  String get paymentStatusReleased => 'Versé';

  @override
  String get paymentStatusRefunded => 'Remboursé';

  @override
  String get purchaseSchedulePreview => 'Votre plan de paiement';

  @override
  String purchaseInstallmentNumber(int number) {
    return 'Échéance $number';
  }

  @override
  String purchaseInstallmentPartial(String amount) {
    return '$amount déjà payés';
  }

  @override
  String get purchaseFirstDueOnAcceptance => 'À l’acceptation';

  @override
  String purchaseMoreInstallments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count autres échéances',
      one: '+ 1 autre échéance',
    );
    return '$_temp0';
  }

  @override
  String get purchaseYourDetails => 'Vos coordonnées';

  @override
  String get purchaseFullName => 'Nom complet';

  @override
  String get purchaseNameRequired =>
      'Indiquez votre nom (2 caractères au moins).';

  @override
  String get purchasePhone => 'Téléphone';

  @override
  String get purchasePhoneHelp => 'La boutique vous appellera à ce numéro.';

  @override
  String get purchaseMessage => 'Message à la boutique (facultatif)';

  @override
  String get purchaseMessageHint =>
      'Couleur, taille, date de retrait souhaitée…';

  @override
  String get purchaseSendRequest => 'Envoyer la demande';

  @override
  String get purchaseRequestSent => 'Demande envoyée à la boutique.';

  @override
  String get purchasesTitle => 'Mes achats';

  @override
  String get purchasesEmptyTitle => 'Aucun achat pour l’instant';

  @override
  String get purchasesEmpty =>
      'Trouvez un produit sur le marché et payez-le en plusieurs fois.';

  @override
  String get purchasesExplore => 'Explorer le marché';

  @override
  String get purchasesToPay => 'À payer';

  @override
  String get purchasesWaiting => 'En attente';

  @override
  String get purchasesDone => 'Terminés';

  @override
  String get purchasesLeftToPay => 'Reste à payer';

  @override
  String purchasesNextDue(String amount, String when, String product) {
    return 'Prochaine échéance : $amount $when · $product';
  }

  @override
  String get purchasesPaidTotal => 'Déjà payé';

  @override
  String get purchasesInEscrow => 'Protégé';

  @override
  String get purchaseTitle => 'Mon achat';

  @override
  String get purchaseNotFound => 'Cette commande est introuvable.';

  @override
  String purchasePaidOf(String paid, String total) {
    return '$paid sur $total';
  }

  @override
  String purchaseRemaining(String amount) {
    return 'reste $amount';
  }

  @override
  String purchaseLate(String amount) {
    return 'En retard : $amount';
  }

  @override
  String purchaseNextInstallment(String amount, String when) {
    return 'Prochaine échéance : $amount $when';
  }

  @override
  String get purchaseConfirmReceptionHint =>
      'Tout est payé : confirmez la réception une fois le produit en main.';

  @override
  String get purchaseViewProof => 'Voir la preuve';

  @override
  String purchaseHeldInEscrow(String amount) {
    return '$amount protégés';
  }

  @override
  String purchaseBeingChecked(String amount) {
    return '$amount en vérification';
  }

  @override
  String get purchasePlanSection => 'Plan de paiement';

  @override
  String purchasePaymentsSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements',
      one: '1 paiement',
    );
    return '$_temp0';
  }

  @override
  String get purchaseShopContact => 'Boutique';

  @override
  String purchaseRequestedOn(String date) {
    return 'Demande du $date';
  }

  @override
  String get purchasePendingTitle => 'Demande envoyée';

  @override
  String purchasePendingMessage(String shop) {
    return '$shop doit l’accepter avant que vous ne commenciez à payer.';
  }

  @override
  String get purchaseWithdraw => 'Retirer ma demande';

  @override
  String get purchaseWithdrawTitle => 'Retirer la demande ?';

  @override
  String get purchaseWithdrawMessage =>
      'La boutique ne la verra plus. Vous pourrez en envoyer une autre.';

  @override
  String get purchaseWithdrawn => 'Demande retirée.';

  @override
  String get purchaseRejectedTitle => 'Demande refusée';

  @override
  String get purchaseRejectedNoReason => 'La boutique n’a pas donné de motif.';

  @override
  String get purchaseCancelledTitle => 'Commande annulée';

  @override
  String get purchaseCancelledMessage => 'Cette commande n’est plus active.';

  @override
  String get purchaseRefunded =>
      'Les paiements faits dans l’application vous ont été remboursés.';

  @override
  String get purchaseActiveMessage =>
      'Payez à votre rythme : chaque paiement réduit le reste, même partiel.';

  @override
  String get purchasePay => 'Payer une échéance';

  @override
  String get purchaseAllDeclared =>
      'Tout le reste est déjà déclaré : la boutique vérifie vos paiements.';

  @override
  String get purchasePaidTitle => 'Tout est payé';

  @override
  String purchasePaidWaitingHandover(String shop) {
    return '$shop prépare votre produit. Confirmez la réception dès que vous l’avez : le paiement protégé lui sera alors versé.';
  }

  @override
  String purchaseHandedOver(String date, String releaseDate) {
    return 'La boutique indique vous avoir remis le produit le $date. Sans réclamation de votre part, le paiement lui sera versé à partir du $releaseDate.';
  }

  @override
  String get purchaseConfirmReception => 'J’ai reçu mon produit';

  @override
  String get purchaseConfirmReceptionTitle => 'Confirmer la réception ?';

  @override
  String purchaseConfirmReceptionMessage(String shop) {
    return 'Le paiement protégé sera versé à $shop. Ne confirmez qu’une fois le produit en main et en bon état.';
  }

  @override
  String get purchaseReceptionConfirmed => 'Réception confirmée. Merci !';

  @override
  String get purchaseDeliveredTitle => 'Produit reçu';

  @override
  String purchaseDeliveredMessage(String date) {
    return 'Achat terminé le $date.';
  }

  @override
  String get purchaseReport => 'Signaler un problème';

  @override
  String get purchaseReportTitle => 'Signaler un problème';

  @override
  String get purchaseReportHint =>
      'Décrivez le problème : produit absent, abîmé, différent…';

  @override
  String get purchaseReported =>
      'Problème signalé : le paiement protégé est gelé jusqu’à ce qu’il soit réglé.';

  @override
  String get purchaseDisputeTitle => 'Problème signalé';

  @override
  String get purchaseDisputeMessage =>
      'Le paiement protégé est gelé. Contactez la boutique ; une fois le problème réglé, indiquez-le ici.';

  @override
  String get purchaseResolveProblem => 'Le problème est réglé';

  @override
  String get purchaseProblemResolved =>
      'C’est noté : la commande reprend son cours.';

  @override
  String get purchasePayTitle => 'Payer';

  @override
  String get purchaseNothingToPay =>
      'Rien à payer sur cette commande pour le moment.';

  @override
  String purchaseRemainingToPay(String amount, String shop) {
    return 'Reste à payer : $amount à $shop';
  }

  @override
  String get purchasePaymentMode => 'Comment payez-vous ?';

  @override
  String get purchaseRecommended => 'Recommandé';

  @override
  String get purchaseModeAppDetail =>
      'Mobile Money depuis l’application. L’argent reste protégé jusqu’à la réception du produit.';

  @override
  String get purchaseModeOffAppDetail =>
      'Vous avez déjà payé en main propre ou par transfert : joignez la preuve, la boutique la vérifie.';

  @override
  String get purchaseAmount => 'Montant';

  @override
  String purchaseAmountTooHigh(String amount) {
    return 'Au plus $amount.';
  }

  @override
  String get purchasePayingNumber => 'Numéro Mobile Money à débiter';

  @override
  String get purchaseOperatorRequired => 'Choisissez l’opérateur.';

  @override
  String get purchasePayNow => 'Payer maintenant';

  @override
  String get purchasePayNowFootnote =>
      'Vous validerez le paiement sur votre téléphone. Il est retenu jusqu’à la réception du produit.';

  @override
  String get purchaseDeclarePayment => 'Envoyer la preuve';

  @override
  String get purchaseDeclareFootnote =>
      'Ce paiement compte dès que la boutique le confirme.';

  @override
  String purchasePaidInApp(String amount) {
    return '$amount payés et protégés.';
  }

  @override
  String get purchasePaymentDeclared =>
      'Paiement envoyé à la boutique pour vérification.';

  @override
  String get purchaseInAppUnavailable =>
      'Le paiement dans l’application n’est pas encore disponible. Payez la boutique directement et envoyez la preuve.';

  @override
  String get shopHomeAllHandled => 'À jour';

  @override
  String shopHomeToHandle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à traiter',
      one: '1 à traiter',
    );
    return '$_temp0';
  }

  @override
  String get shopHomeListedTitle => 'Visible sur le marché';

  @override
  String get shopHomeListedHint =>
      'Les clients voient vos produits en vente et peuvent demander à les acheter à crédit.';

  @override
  String get shopHomeListed => 'Votre boutique est visible sur le marché.';

  @override
  String get shopHomeUnlisted =>
      'Votre boutique n’est plus visible sur le marché.';

  @override
  String get shopProductsTitle => 'Produits';

  @override
  String get shopProductsEmptyTitle => 'Aucun produit';

  @override
  String get shopProductsEmpty =>
      'Ajoutez ce que vous vendez à crédit : vos clients pourront le demander depuis le marché.';

  @override
  String get shopProductAdd => 'Ajouter un produit';

  @override
  String get shopProductHidden => 'Retiré';

  @override
  String get shopProductNew => 'Nouveau produit';

  @override
  String get shopProductEdit => 'Modifier le produit';

  @override
  String get shopProductName => 'Nom';

  @override
  String get shopProductNameHint => 'Ex. : Réfrigérateur 180 L';

  @override
  String get shopProductNameRequired =>
      'Indiquez un nom (2 caractères au moins).';

  @override
  String get shopProductDescription => 'Description (facultatif)';

  @override
  String get shopProductPrice => 'Prix total';

  @override
  String shopProductPriceRange(String min, String max) {
    return 'Entre $min et $max.';
  }

  @override
  String get shopProductRhythm => 'Rythme des paiements';

  @override
  String get shopProductInstallments => 'Nombre d’échéances';

  @override
  String get shopProductPlanPreviewEmpty =>
      'Indiquez le prix pour voir le plan.';

  @override
  String get shopProductOnSale => 'En vente';

  @override
  String get shopProductOnSaleHint =>
      'Retiré de la vente, il n’apparaît plus sur le marché ; les commandes en cours continuent.';

  @override
  String get shopProductCreate => 'Ajouter le produit';

  @override
  String get shopProductCreated => 'Produit ajouté.';

  @override
  String get shopProductSaved => 'Produit enregistré.';

  @override
  String get shopProductDeleteTitle => 'Supprimer ce produit ?';

  @override
  String get shopProductDeleteMessage =>
      'Il disparaît de votre catalogue. Un produit déjà commandé ne peut pas être supprimé : retirez-le de la vente.';

  @override
  String get shopProductDeleted => 'Produit supprimé.';

  @override
  String get shopOrdersTitle => 'Commandes';

  @override
  String shopOrdersToHandle(int count) {
    return 'À traiter ($count)';
  }

  @override
  String get shopOrdersActive => 'En cours';

  @override
  String get shopOrdersClosed => 'Terminées';

  @override
  String get shopOrdersNothingToHandle =>
      'Rien à traiter. Les nouvelles demandes et les paiements à vérifier arrivent ici.';

  @override
  String get shopOrdersNoneActive => 'Aucune commande en cours.';

  @override
  String get shopOrdersNoneClosed => 'Aucune commande terminée.';

  @override
  String get shopOrderReasonNew => 'Nouvelle demande : acceptez ou refusez';

  @override
  String get shopOrderReasonDispute => 'Problème signalé par le client';

  @override
  String shopOrderReasonCheck(String amount) {
    return '$amount à vérifier';
  }

  @override
  String get shopOrderReasonHandover => 'Payée : remettez le produit';

  @override
  String shopOrderLate(String amount) {
    return 'Retard : $amount';
  }

  @override
  String get shopOrderTitle => 'Commande';

  @override
  String get shopOrderCustomer => 'Client';

  @override
  String shopOrderEscrowHeld(String amount) {
    return '$amount protégés, versés à la réception.';
  }

  @override
  String get shopOrderNewTitle => 'Nouvelle demande';

  @override
  String get shopOrderNewMessage =>
      'En acceptant, le plan de paiement démarre aujourd’hui. Vérifiez d’abord que le produit est disponible.';

  @override
  String get shopOrderAccept => 'Accepter';

  @override
  String get shopOrderAcceptTitle => 'Accepter la demande ?';

  @override
  String shopOrderAcceptMessage(String customer, String plan) {
    return '$customer pourra commencer à payer : $plan.';
  }

  @override
  String get shopOrderAccepted => 'Demande acceptée.';

  @override
  String get shopOrderReject => 'Refuser';

  @override
  String get shopOrderRejectTitle => 'Refuser la demande';

  @override
  String get shopOrderRejectHint =>
      'Expliquez au client pourquoi (rupture de stock…).';

  @override
  String get shopOrderRejected => 'Demande refusée.';

  @override
  String shopOrderNextDue(String amount, String when) {
    return 'Prochaine échéance : $amount $when';
  }

  @override
  String get shopOrderActiveMessage =>
      'Le client paie ses échéances. Vous serez prévenu des paiements à vérifier.';

  @override
  String get shopOrderCheckBelow =>
      'Un paiement déclaré attend votre vérification, plus bas.';

  @override
  String get shopOrderPaidTitle => 'Commande payée';

  @override
  String get shopOrderPaidMessage =>
      'Remettez le produit au client, puis indiquez-le ici.';

  @override
  String get shopOrderHandover => 'J’ai remis le produit';

  @override
  String get shopOrderHandoverTitle => 'Produit remis ?';

  @override
  String shopOrderHandoverMessage(String customer) {
    return '$customer sera invité à confirmer la réception. Sans réclamation sous 7 jours, vous pourrez débloquer le paiement protégé.';
  }

  @override
  String get shopOrderHandedOver => 'Remise enregistrée.';

  @override
  String get shopOrderWaitingConfirmationTitle =>
      'En attente de la confirmation du client';

  @override
  String get shopOrderReleaseAllowed =>
      '7 jours sont passés sans réclamation : vous pouvez débloquer le paiement.';

  @override
  String shopOrderReleaseFrom(String date) {
    return 'Sans réclamation, vous pourrez débloquer le paiement à partir du $date.';
  }

  @override
  String get shopOrderRelease => 'Débloquer le paiement';

  @override
  String get shopOrderReleased =>
      'Paiement débloqué : il est versé sur votre compte.';

  @override
  String get shopOrderDisputeTitle => 'Problème signalé';

  @override
  String get shopOrderDisputeMessage =>
      'Le paiement protégé est gelé. Contactez le client ; il lèvera le signalement une fois le problème réglé.';

  @override
  String get shopOrderDeliveredMessage => 'Le client a confirmé la réception.';

  @override
  String get shopOrderClosedMessage => 'Cette commande est close.';

  @override
  String get shopOrderCancel => 'Annuler la commande';

  @override
  String get shopOrderCancelTitle => 'Annuler la commande';

  @override
  String get shopOrderCancelReasonHint => 'Motif communiqué au client';

  @override
  String get shopOrderCancelHint => 'Le client sera prévenu.';

  @override
  String shopOrderCancelRefundHint(String amount) {
    return '$amount payés dans l’application seront remboursés au client.';
  }

  @override
  String get shopOrderCancelled => 'Commande annulée.';

  @override
  String get shopPaymentConfirm => 'Confirmer';

  @override
  String shopPaymentConfirmed(String amount) {
    return '$amount confirmés.';
  }

  @override
  String get shopPaymentContest => 'Contester';

  @override
  String get shopPaymentContestTitle => 'Contester ce paiement';

  @override
  String get shopPaymentContestHint =>
      'Ex. : rien reçu sur le compte, montant différent…';

  @override
  String get shopPaymentContested => 'Paiement contesté.';

  @override
  String get shopStatsTitle => 'Statistiques';

  @override
  String get shopStatsThisMonth => 'Encaissé ce mois-ci';

  @override
  String shopStatsVsLastMonth(String delta) {
    return '$delta par rapport au mois dernier';
  }

  @override
  String get shopStatsEscrow => 'Protégé';

  @override
  String get shopStatsPaidOut => 'Versé';

  @override
  String get shopStatsOutstanding => 'Reste à encaisser';

  @override
  String get shopStatsToCheck => 'Paiements à vérifier';

  @override
  String get shopStatsOrders => 'Commandes en cours';

  @override
  String shopStatsOrdersDetail(int pending, int delivered) {
    return '$pending en attente · $delivered livrées';
  }

  @override
  String get shopStatsAcceptance => 'Demandes acceptées';

  @override
  String shopStatsInAppShare(String share) {
    return '$share payé dans l’app';
  }

  @override
  String get shopStatsMonthly => 'Encaissements sur 6 mois';

  @override
  String get shopStatsChartLabel =>
      'Encaissements par mois, dans l’application et hors application';

  @override
  String get shopStatsMonth => 'Mois';

  @override
  String get shopStatsTotal => 'Total';

  @override
  String get shopStatsTopProducts => 'Produits qui vendent';

  @override
  String shopStatsOrderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return '$_temp0';
  }

  @override
  String get errorAmountExceedsRemaining =>
      'Ce montant dépasse ce qu’il reste à payer.';

  @override
  String get errorDemoDisabled =>
      'Les données de démonstration ne sont pas activées sur ce serveur.';

  @override
  String get errorInvalidAmount => 'Montant invalide.';

  @override
  String get errorInvalidOperator => 'Opérateur non pris en charge.';

  @override
  String get errorInvalidPaymentDate =>
      'La date du paiement ne peut pas être dans le futur.';

  @override
  String get errorOpenOrders =>
      'Des achats ou des commandes sont en cours : terminez-les ou annulez-les d’abord.';

  @override
  String get errorOrderAlreadyOpen =>
      'Vous avez déjà une commande en cours pour ce produit.';

  @override
  String get errorOrderNotActive =>
      'Cette commande n’est pas en cours de paiement.';

  @override
  String get errorOrderNotDisputed =>
      'Aucun problème n’est signalé sur cette commande.';

  @override
  String get errorOrderNotFound => 'Cette commande est introuvable.';

  @override
  String get errorOrderNotPaid =>
      'La commande n’est pas encore entièrement payée.';

  @override
  String get errorOrderNotPending => 'Cette demande a déjà reçu une réponse.';

  @override
  String get errorOwnShop =>
      'Vous ne pouvez pas acheter dans votre propre boutique.';

  @override
  String get errorPaymentDeclined =>
      'Le paiement a été refusé par l’opérateur. Vérifiez votre solde et réessayez.';

  @override
  String get errorPaymentNotFound => 'Ce paiement est introuvable.';

  @override
  String get errorPaymentNotPending => 'Ce paiement a déjà été vérifié.';

  @override
  String get errorPayoutAccountMissing =>
      'La boutique n’a pas encore de compte de versement.';

  @override
  String get errorProductUnavailable => 'Ce produit n’est plus en vente.';

  @override
  String get errorProofRequired => 'Ajoutez une preuve de paiement.';

  @override
  String get errorProviderNotConfigured =>
      'Le paiement dans l’application n’est pas encore disponible.';

  @override
  String get errorRefundIncomplete =>
      'Un remboursement n’a pas abouti. L’annulation est suspendue ; réessayez dans un instant.';

  @override
  String get errorReleaseNotYetAllowed =>
      'Le paiement ne peut pas encore être débloqué.';

  @override
  String get errorTooManyOpenOrders =>
      'Vous avez trop d’achats en cours. Terminez-en un avant d’en commencer un autre.';

  @override
  String get errorProductHasOrders =>
      'Ce produit a déjà été commandé : retirez-le de la vente plutôt que de le supprimer.';

  @override
  String get errorSecondApprovalRequired =>
      'Un second membre du bureau, ou le bénéficiaire, doit valider ce versement.';

  @override
  String get errorTermsRequired =>
      'Acceptez les conditions du plan pour continuer.';

  @override
  String get errorAbandonNotAllowed =>
      'L’abandon n’est possible qu’après 3 échéances impayées.';

  @override
  String get errorPaymentPending =>
      'Un paiement est encore en cours de validation. Réessayez dans quelques minutes.';

  @override
  String get errorFeeNotDue => 'Cette pénalité a déjà été traitée.';

  @override
  String get errorInvalidPlan =>
      'Ce plan n’est pas valable : au moins 500 FCFA par échéance, entre 1 et 52 échéances.';

  @override
  String get errorRescheduleNotPending =>
      'Cette proposition n’est plus en attente.';

  @override
  String get errorTurnClosed => 'Ce tour est déjà clos.';

  @override
  String get errorPotEmpty =>
      'La cagnotte de ce tour est vide : aucune cotisation payée dans l’application.';

  @override
  String get errorPayoutPending =>
      'Un versement est en attente sur votre numéro : vous pourrez le changer après.';

  @override
  String get errorPayoutNotPending => 'Ce versement n’est plus en attente.';

  @override
  String get errorPayoutAccountChanged =>
      'Le numéro du bénéficiaire a changé depuis la préparation. Annulez et préparez à nouveau le versement.';

  @override
  String get errorTurnWithoutBeneficiary => 'Ce tour n’a pas de bénéficiaire.';

  @override
  String get errorProviderUnavailable =>
      'Le service Mobile Money ne répond pas. Réessayez dans un instant.';

  @override
  String get errorPayoutFailed =>
      'L’envoi de l’argent a échoué. Rien n’a été débité ; réessayez.';

  @override
  String get errorInvalidRequest =>
      'Demande invalide. Rechargez la page et réessayez.';

  @override
  String get paymentModeCash => 'Espèces';

  @override
  String receiptNumber(String numero) {
    return 'Reçu n° $numero';
  }

  @override
  String get receiptShare => 'Partager le reçu';

  @override
  String get photoAdd => 'Ajouter une photo';

  @override
  String get planTermsTitle => 'Conditions du plan';

  @override
  String get planTermsDeposit => 'Acompte';

  @override
  String planTermsDepositText(String montant) {
    return '$montant à payer d’abord, à la première date du plan.';
  }

  @override
  String get planTermsLateFee => 'Retard';

  @override
  String planTermsLateFeeValue(String montant, int jours) {
    return '$montant de pénalité par échéance payée plus de $jours jours après sa date.';
  }

  @override
  String get planTermsNoLateFee => 'Aucune pénalité de retard.';

  @override
  String get planTermsCancellation => 'En cas d’abandon';

  @override
  String planTermsAcceptedOn(String date) {
    return 'Conditions acceptées le $date';
  }

  @override
  String get policyFullRefund => 'Remboursement intégral';

  @override
  String get policyRefundMinusFee => 'Remboursement moins des frais';

  @override
  String get policyCredit => 'Avoir chez la boutique';

  @override
  String get policyFullRefundText => 'Tout ce qui a été payé est rendu.';

  @override
  String policyRefundMinusFeeText(int pourcentage) {
    return 'Ce qui a été payé est rendu, moins $pourcentage % de frais gardés par la boutique.';
  }

  @override
  String get policyCreditText =>
      'Rien n’est rendu en argent : le montant payé devient un avoir chez la boutique.';

  @override
  String get feeStatusDue => 'Due';

  @override
  String get feeStatusContested => 'Contestée';

  @override
  String get feeStatusWaived => 'Levée';

  @override
  String feeInstallment(int numero) {
    return 'Retard sur l’échéance $numero';
  }

  @override
  String feeClientReason(String motif) {
    return 'Client : $motif';
  }

  @override
  String feeShopAnswer(String reponse) {
    return 'Boutique : $reponse';
  }

  @override
  String get shopProductPhoto => 'Photo (facultatif)';

  @override
  String shopProductInstallmentTooSmall(String montant) {
    return 'L’acompte doit laisser au moins $montant par échéance.';
  }

  @override
  String planWithDeposit(String acompte, String plan) {
    return '$acompte d’acompte, puis $plan';
  }

  @override
  String get shopProductTermsHint =>
      'Le client les voit et les accepte avant d’acheter. Elles s’appliquent ensuite à sa commande, même si vous les changez.';

  @override
  String get shopProductDeposit => 'Acompte (facultatif)';

  @override
  String get shopProductDepositHint =>
      'Payé d’abord ; le reste est réparti sur les échéances.';

  @override
  String get shopProductLateFee => 'Pénalité de retard (facultatif)';

  @override
  String get shopProductLateFeeHint =>
      'Par échéance en retard. Le client peut la contester.';

  @override
  String get shopProductGraceDays => 'Délai de grâce';

  @override
  String get shopProductCancellationFee => 'Frais gardés';

  @override
  String get purchaseAcceptTerms =>
      'J’ai lu et j’accepte ces conditions et le plan de paiement.';

  @override
  String get docShop => 'Boutique';

  @override
  String get docCustomer => 'Client';

  @override
  String get docProduct => 'Produit';

  @override
  String get docAmount => 'Montant';

  @override
  String get docDate => 'Date';

  @override
  String get docMode => 'Mode de paiement';

  @override
  String get docReference => 'Référence';

  @override
  String get docNote => 'Note';

  @override
  String get docTotalPaid => 'Payé à ce jour';

  @override
  String get docReceipt => 'Reçu de paiement';

  @override
  String get docReceiptShort => 'Reçu';

  @override
  String get docPrice => 'Prix';

  @override
  String get docLateFees => 'Pénalités de retard';

  @override
  String get docTermsAccepted => 'Conditions acceptées le';

  @override
  String get docStatus => 'Statut';

  @override
  String get docRemaining => 'Reste à payer';

  @override
  String get docAttestation => 'Attestation de paiement';

  @override
  String docAttestationText(String client, String montant, String produit) {
    return '$client a payé $montant pour « $produit ».';
  }

  @override
  String docMonthlyStatement(String mois) {
    return 'Relevé de $mois';
  }

  @override
  String get docCollectedApp => 'Encaissé dans l’application';

  @override
  String get docCollectedDeclared => 'Payé directement (preuve confirmée)';

  @override
  String get docCollectedCash => 'Espèces enregistrées';

  @override
  String get docTotal => 'Total encaissé';

  @override
  String get docStillInEscrow => 'Dont encore en séquestre';

  @override
  String get docRefunded => 'Remboursé aux clients';

  @override
  String get docPaymentsCount => 'Nombre de paiements';

  @override
  String get docFingerprint => 'Empreinte SHA-256 du contenu';

  @override
  String get docFingerprintHelp =>
      'Recalculée depuis DjanguiBook, elle prouve que ce document n’a pas été modifié.';

  @override
  String get docAttestationButton => 'Attestation de paiement (PDF)';

  @override
  String get docError => 'Le document n’a pas pu être créé. Réessayez.';

  @override
  String get rescheduleAccepted => 'Nouveau plan accepté.';

  @override
  String get rescheduleRefused =>
      'Proposition refusée : le plan actuel continue.';

  @override
  String get rescheduleProposedTitle => 'La boutique propose un nouveau plan';

  @override
  String rescheduleProposedText(String reste, String plan, String date) {
    return 'Il reste $reste à payer : $plan, à partir du $date.';
  }

  @override
  String get rescheduleAccept => 'Accepter';

  @override
  String get rescheduleRefuse => 'Refuser';

  @override
  String get feesSection => 'Pénalités de retard';

  @override
  String get feeContest => 'Contester';

  @override
  String get feeContestTitle => 'Contester la pénalité ?';

  @override
  String get feeContestHint =>
      'Expliquez pourquoi (paiement fait à temps, accord avec la boutique…)';

  @override
  String get feeContested => 'Contestation envoyée à la boutique.';

  @override
  String purchaseProviderPending(String montant) {
    return '$montant en cours de validation sur votre téléphone';
  }

  @override
  String get purchaseProviderPendingHint =>
      'Un paiement attend votre validation Mobile Money. Il apparaîtra dès qu’il sera confirmé.';

  @override
  String purchaseFeesIncluded(String montant) {
    return 'Dont $montant de pénalités';
  }

  @override
  String get saleAcceptTitle => 'Accepter cet achat ?';

  @override
  String saleAcceptMessage(String boutique) {
    return 'Vous acceptez le plan et les conditions de $boutique. Vous pourrez ensuite payer vos échéances ici.';
  }

  @override
  String get saleAccept => 'Accepter l’achat';

  @override
  String get saleAccepted =>
      'Achat accepté. Votre plan de paiement commence aujourd’hui.';

  @override
  String get saleDecline => 'Refuser';

  @override
  String saleProposedTitle(String boutique) {
    return '$boutique vous propose cet achat à crédit';
  }

  @override
  String get saleProposedMessage =>
      'Lisez le plan et les conditions, puis acceptez pour commencer à payer.';

  @override
  String get abandonTitle => 'Abandonner l’achat ?';

  @override
  String get abandonHint => 'Dites pourquoi à la boutique';

  @override
  String get abandonConfirm => 'Abandonner';

  @override
  String get abandonDone =>
      'Achat abandonné. Les conditions acceptées ont été appliquées.';

  @override
  String get abandonButton => 'Abandonner l’achat';

  @override
  String get abandonedTitle => 'Achat abandonné';

  @override
  String get abandonPreviewIntro => 'Selon les conditions acceptées :';

  @override
  String abandonRefundApp(String montant) {
    return '$montant vous est rendu sur votre numéro Mobile Money.';
  }

  @override
  String abandonShopRefundApp(String montant) {
    return '$montant est rendu au client sur son numéro.';
  }

  @override
  String abandonFeeKept(String montant) {
    return '$montant de frais vont à la boutique.';
  }

  @override
  String abandonRefundByShop(String montant) {
    return '$montant, payé directement, doit vous être rendu par la boutique.';
  }

  @override
  String abandonShopMustRefund(String montant) {
    return 'Vous devez rendre $montant (payé directement) au client.';
  }

  @override
  String abandonCredit(String montant) {
    return '$montant devient un avoir chez la boutique.';
  }

  @override
  String get abandonNothingPaid =>
      'Rien n’a encore été payé : l’achat est simplement arrêté.';

  @override
  String get handoverViewPhoto => 'Voir la photo de la remise';

  @override
  String disputeShopAnswer(String reponse) {
    return 'Réponse de la boutique : $reponse';
  }

  @override
  String paymentApproveOnPhone(String montant) {
    return 'Validez le paiement de $montant sur votre téléphone : il apparaîtra dès sa confirmation.';
  }

  @override
  String payChipNext(String montant) {
    return 'Échéance · $montant';
  }

  @override
  String payChipPayOff(String montant) {
    return 'Tout solder · $montant';
  }

  @override
  String get receiptSendWhatsapp => 'Envoyer par WhatsApp';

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
    return 'Reçu n° $numero — $boutique\nMontant reçu : $montant, le $date\nAchat : $produit\nPayé à ce jour : $paye sur $du\nMerci !';
  }

  @override
  String get whatsappUnavailable =>
      'WhatsApp n’a pas pu s’ouvrir sur cet appareil.';

  @override
  String saleLinkWhatsappText(String boutique, String produit, String url) {
    return 'Bonjour, $boutique vous propose « $produit » à crédit. Voyez le plan et acceptez-le ici : $url';
  }

  @override
  String payLinkWhatsappText(String produit, String reste, String url) {
    return 'Bonjour, pour « $produit » il reste $reste à payer. Payez par Mobile Money ici : $url';
  }

  @override
  String get saleLinkCopied =>
      'Lien copié : collez-le dans un message au client.';

  @override
  String saleCreatedOn(String date) {
    return 'Vente créée le $date';
  }

  @override
  String get saleWithdrawTitle => 'Retirer cette vente ?';

  @override
  String saleWithdrawMessage(String client) {
    return '$client ne pourra plus l’accepter.';
  }

  @override
  String get saleWithdraw => 'Retirer la vente';

  @override
  String get saleWithdrawn => 'Vente retirée.';

  @override
  String saleWaitingTitle(String client) {
    return 'En attente de l’accord de $client';
  }

  @override
  String get saleWaitingMessage =>
      'Envoyez-lui le lien : il voit le plan et les conditions, les accepte, puis paie ses échéances — avec ou sans l’application.';

  @override
  String get saleSendLink => 'Envoyer le lien par WhatsApp';

  @override
  String get disputeAnswerTitle => 'Répondre au client';

  @override
  String get disputeAnswerHint =>
      'Ce que vous proposez pour régler le problème';

  @override
  String get disputeAnswer => 'Répondre';

  @override
  String get disputeAnswerAgain => 'Compléter la réponse';

  @override
  String get disputeAnswered => 'Réponse envoyée au client.';

  @override
  String disputeYourAnswer(String reponse) {
    return 'Votre réponse : $reponse';
  }

  @override
  String cashRecorded(String montant) {
    return '$montant en espèces enregistré.';
  }

  @override
  String get rescheduleSent => 'Nouveau plan proposé au client.';

  @override
  String get shopAbandonTitle => 'Constater l’abandon ?';

  @override
  String get shopAbandonHint => 'Ce qui s’est passé (relances, échanges…)';

  @override
  String get shopAbandonConfirm => 'Constater l’abandon';

  @override
  String get shopAbandonDone =>
      'Abandon enregistré. Les conditions acceptées ont été appliquées.';

  @override
  String shopAbandonButton(int nombre) {
    return 'Constater l’abandon ($nombre échéances impayées)';
  }

  @override
  String get shopAbandonedByShop => 'Abandon constaté par la boutique';

  @override
  String get shopAbandonedByClient => 'Abandonné par le client';

  @override
  String rescheduleWaiting(String plan) {
    return 'Nouveau plan proposé ($plan) : en attente de la réponse du client.';
  }

  @override
  String get cashRecord => 'Enregistrer un paiement en espèces';

  @override
  String get payLinkSend => 'Lien de paiement';

  @override
  String get rescheduleButton => 'Nouveau plan';

  @override
  String get feeKeepTitle => 'Maintenir la pénalité ?';

  @override
  String get feeKeepHint => 'Expliquez au client pourquoi elle est maintenue';

  @override
  String get feeKeep => 'Maintenir';

  @override
  String get feeKept => 'Pénalité maintenue.';

  @override
  String get feeWaive => 'Lever';

  @override
  String get feeWaived => 'Pénalité levée.';

  @override
  String cashRecordTitle(String client) {
    return 'Espèces reçues de $client';
  }

  @override
  String get cashNote => 'Note (facultatif)';

  @override
  String get cashNoteHint => 'Ex. : payé par son frère';

  @override
  String get cashReceiptHint =>
      'Un reçu numéroté est créé : vous pourrez l’envoyer par WhatsApp.';

  @override
  String get rescheduleTitle => 'Proposer un nouveau plan';

  @override
  String get rescheduleSend => 'Proposer au client';

  @override
  String rescheduleIntro(String reste) {
    return 'Le reste dû ($reste) est réparti à nouveau. Le client accepte ou refuse ; s’il refuse, le plan actuel continue.';
  }

  @override
  String get rescheduleFirstDate => 'Première échéance';

  @override
  String get rescheduleNote => 'Message au client (facultatif)';

  @override
  String get rescheduleNoteHint => 'Ex. : comme convenu au téléphone';

  @override
  String get rescheduleHint =>
      'Sans acompte ; les pénalités déjà dues restent dues.';

  @override
  String get handoverPhoto => 'Photo de la remise (facultatif)';

  @override
  String get handoverPhotoHint =>
      'Le client la verra : elle protège les deux parties en cas de désaccord.';

  @override
  String get saleNew => 'Nouvelle vente';

  @override
  String get saleProductRequired => 'Choisissez le produit vendu.';

  @override
  String get saleNoProduct =>
      'Ajoutez d’abord un produit à votre catalogue : la vente reprend son prix, son plan et ses conditions.';

  @override
  String get saleIntro =>
      'Pour un client venu en boutique, avec ou sans l’application. Il reçoit un lien par WhatsApp : il y accepte le plan, puis paie ses échéances par Mobile Money.';

  @override
  String get saleProduct => 'Produit';

  @override
  String get saleCustomer => 'Client';

  @override
  String get salePhoneHelp =>
      'Le lien de paiement lui est envoyé sur ce numéro WhatsApp.';

  @override
  String get saleCreate => 'Créer la vente et envoyer le lien';

  @override
  String get saleCreateFootnote =>
      'Rien n’est dû tant que le client n’a pas accepté.';

  @override
  String get commonRefresh => 'Actualiser';

  @override
  String get linkNotFound =>
      'Ce lien de paiement n’existe pas ou n’est plus valable. Demandez un nouveau lien à la boutique.';

  @override
  String get linkPaidOff =>
      'Tout est payé. La boutique va vous remettre le produit.';

  @override
  String get linkClosed => 'Cet achat est terminé.';

  @override
  String linkGreeting(String client) {
    return 'Bonjour $client';
  }

  @override
  String get linkRemaining => 'reste à payer';

  @override
  String get linkPayTitle => 'Payer par Mobile Money';

  @override
  String get linkPayUnavailable =>
      'Le paiement en ligne n’est pas encore ouvert. Payez la boutique directement : elle enregistrera votre paiement.';

  @override
  String get linkCreateAccountHint =>
      'Avec un compte DjanguiBook, vous recevez les rappels d’échéance, vos reçus et votre attestation de paiement.';

  @override
  String get linkCreateAccount => 'Créer mon compte';

  @override
  String get linkFollowInApp => 'Ajouter à mes achats';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Tout lire';

  @override
  String get notificationsEmptyTitle => 'Rien de nouveau';

  @override
  String get notificationsEmpty =>
      'Les rappels d’échéance, les paiements et les réponses des boutiques arrivent ici.';

  @override
  String get notifRequestAccepted => 'Votre demande d’achat est acceptée';

  @override
  String get notifRequestRejected => 'Votre demande d’achat est refusée';

  @override
  String get notifOrderCancelled => 'Achat annulé';

  @override
  String get notifPurchasePaidOff => 'Achat entièrement payé';

  @override
  String get notifHandedOver => 'La boutique a remis le produit';

  @override
  String get notifProblemAnswered =>
      'La boutique a répondu à votre réclamation';

  @override
  String get notifPaymentRecorded => 'Paiement enregistré par la boutique';

  @override
  String get notifPaymentContested => 'Paiement contesté par la boutique';

  @override
  String get notifPaymentConfirmed => 'Paiement confirmé';

  @override
  String get notifLateFee => 'Pénalité de retard appliquée';

  @override
  String get notifLateFeeWaived => 'Pénalité levée';

  @override
  String get notifLateFeeKept => 'Pénalité maintenue';

  @override
  String get notifRescheduleProposed => 'Nouveau plan proposé';

  @override
  String get notifDueSoon => 'Échéance dans 3 jours';

  @override
  String get notifDueToday => 'Échéance aujourd’hui';

  @override
  String get notifLate => 'Échéance en retard';

  @override
  String get notifNewRequest => 'Nouvelle demande d’achat';

  @override
  String get notifSaleAccepted => 'Vente acceptée par le client';

  @override
  String get notifCustomerAbandoned => 'Achat abandonné par le client';

  @override
  String get notifProblemReported => 'Problème signalé par un client';

  @override
  String get notifOrderPaidOff => 'Commande soldée : remettez le produit';

  @override
  String get notifReceptionConfirmed => 'Réception confirmée : argent versé';

  @override
  String get notifPaymentToCheck => 'Paiement à vérifier';

  @override
  String get notifPaymentReceived => 'Paiement reçu dans l’application';

  @override
  String get notifLateFeeContested => 'Pénalité contestée par un client';

  @override
  String get notifRescheduleAccepted => 'Nouveau plan accepté par le client';

  @override
  String get notifRescheduleRefused => 'Nouveau plan refusé par le client';

  @override
  String get notifCustomerLate => 'Client en retard';

  @override
  String get notifPayoutPrepared => 'Versement de la cagnotte à valider';

  @override
  String get notifPayoutDone => 'Cagnotte versée';

  @override
  String get notifGeneric => 'Nouvelle activité';

  @override
  String get contribPayMobileMoney => 'Payer par Mobile Money';

  @override
  String get contribMobileMoneyUnavailable =>
      'Le paiement Mobile Money n’est pas encore ouvert pour cette tontine. Déclarez votre paiement avec une preuve.';

  @override
  String get contribNothingToPay =>
      'Rien à payer pour ce nom sur le tour en cours.';

  @override
  String get potTitle => 'Cagnotte';

  @override
  String get potEmpty =>
      'Aucune cotisation payée dans l’application pour l’instant.';

  @override
  String get potPayouts => 'Versements';

  @override
  String get potNoPayout => 'Aucun versement pour l’instant.';

  @override
  String get potTwoApprovalsRule =>
      'Un membre du bureau prépare le versement ; un second membre du bureau, ou le bénéficiaire, le valide. L’argent part alors sur le numéro du bénéficiaire.';

  @override
  String potTurn(int position, String nom) {
    return 'Tour $position · $nom';
  }

  @override
  String get potCurrentTurn => 'En cours';

  @override
  String get potAvailable => 'disponible à verser';

  @override
  String potCollected(String montant) {
    return 'Cotisé : $montant';
  }

  @override
  String potPending(String montant) {
    return 'À valider : $montant';
  }

  @override
  String get potPreparePayout => 'Préparer le versement';

  @override
  String get potPrepareTitle => 'Préparer le versement ?';

  @override
  String potPrepareMessage(String montant, String nom) {
    return '$montant sera versé aux détenteurs de « $nom », sur leur numéro de versement, après une seconde validation.';
  }

  @override
  String get potPrepared =>
      'Versement préparé : il attend une seconde validation.';

  @override
  String get potPayoutPending => 'À valider';

  @override
  String get potPayoutDone => 'Versé';

  @override
  String get potPayoutCancelled => 'Annulé';

  @override
  String get potPayoutCancelledDone => 'Versement annulé.';

  @override
  String get potApproveTitle => 'Valider et envoyer ?';

  @override
  String potApproveMessage(String montant, String beneficiaire, String numero) {
    return '$montant part maintenant vers $beneficiaire ($numero). Cette opération ne peut pas être annulée.';
  }

  @override
  String get potApprove => 'Valider et envoyer';

  @override
  String get potApproved => 'Argent envoyé au bénéficiaire.';

  @override
  String get potWaitingSecondApproval =>
      'Attend la validation d’un autre membre du bureau ou du bénéficiaire.';

  @override
  String get potMyNumber => 'Mon numéro de versement';

  @override
  String get potMyNumberMissing =>
      'Ajoutez le numéro Mobile Money où recevoir votre cagnotte.';

  @override
  String get potMyNumberHint =>
      'Quand votre tour arrive, la cagnotte est versée sur ce numéro.';

  @override
  String get potMyNumberSaved => 'Numéro de versement enregistré.';

  @override
  String get potMyNumberRemove => 'Retirer mon numéro';

  @override
  String potToApprove(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre versements à valider',
      one: '1 versement à valider',
    );
    return '$_temp0';
  }

  @override
  String get shopStatementButton => 'Relevé mensuel (PDF)';

  @override
  String get shopStatementPickMonth => 'Quel mois ?';

  @override
  String get shopStatementHelp =>
      'Paiements encaissés ce mois-là, par mode, avec une empreinte SHA-256.';

  @override
  String get navSectionGroup => 'Ce groupe';

  @override
  String get navSwitchGroup => 'Changer de groupe';

  @override
  String get navNoGroup => 'Client du marché';

  @override
  String get navAccount => 'Mon compte';

  @override
  String get landingNavTontines => 'Tontines';

  @override
  String get landingNavShops => 'Boutiques';

  @override
  String get landingNavSecurity => 'Sécurité';

  @override
  String get landingSignIn => 'Se connecter';

  @override
  String get landingCreateAccount => 'Créer un compte';

  @override
  String get landingEyebrow => 'Tontines · Ventes à crédit · Mobile Money';

  @override
  String get landingHeroTitle =>
      'Votre tontine et vos ventes à crédit, tenues au franc près.';

  @override
  String get landingHeroText =>
      'Cotisations, tours, déclarations de paiement, échéanciers de vos clients : tout le groupe voit la même chose, et l’argent payé dans l’app attend en séquestre jusqu’à la remise.';

  @override
  String get landingHaveCode => 'J’ai un code d’invitation';

  @override
  String get landingTrustMomo => 'MTN MoMo et Orange Money';

  @override
  String get landingTrustEscrow => 'Argent en séquestre jusqu’à la remise';

  @override
  String get landingTrustReceipt => 'Un reçu numéroté pour chaque paiement';

  @override
  String get landingTontineOverline => 'Pour les tontines';

  @override
  String get landingTontineTitle =>
      'Le cercle tourne, chacun sait où il en est.';

  @override
  String get landingTontineText =>
      'Le bureau suit la collecte du tour en direct ; chaque membre voit ce qu’il doit, et quand il reçoit.';

  @override
  String get landingTontinePoint1 =>
      'Échéancier généré, tours attribués par nom';

  @override
  String get landingTontinePoint2 =>
      '« J’ai payé » avec preuve, validé par le bureau';

  @override
  String get landingTontinePoint3 =>
      'Cagnotte Mobile Money, remise à deux signatures';

  @override
  String get landingShopOverline => 'Pour les boutiques';

  @override
  String get landingShopTitle =>
      'Vendez à crédit, sans cahier ni relances gênantes.';

  @override
  String get landingShopText =>
      'Fixez l’acompte et les échéances, envoyez le lien de paiement sur WhatsApp : le client accepte le plan et paie depuis son téléphone, même sans compte.';

  @override
  String get landingShopPoint1 => 'Plan de paiement accepté par le client';

  @override
  String get landingShopPoint2 =>
      'Pénalités de retard contestables, rééchelonnement en un geste';

  @override
  String get landingShopPoint3 =>
      'Relevé mensuel en PDF pour votre comptabilité';

  @override
  String get landingStepsOverline => 'Comment ça marche';

  @override
  String get landingStepsTitle => 'Trois étapes, aucune formation.';

  @override
  String get landingStep1Title => 'Créez votre groupe';

  @override
  String get landingStep1Text =>
      'Une tontine ou une boutique, en deux minutes.';

  @override
  String get landingStep2Title => 'Invitez par code';

  @override
  String get landingStep2Text =>
      'Partagez le code sur WhatsApp ; chacun rejoint depuis son téléphone ou le web.';

  @override
  String get landingStep3Title => 'Suivez chaque franc';

  @override
  String get landingStep3Text =>
      'Cotisations, paiements et reçus au même endroit, pour tout le monde.';

  @override
  String get landingSecurityOverline => 'Sécurité';

  @override
  String get landingSecurityTitle =>
      'L’argent des autres mérite des règles strictes.';

  @override
  String get landingSecurity1Title => 'Séquestre';

  @override
  String get landingSecurity1Text =>
      'Un paiement fait dans l’app attend la confirmation de remise avant d’être versé à la boutique.';

  @override
  String get landingSecurity2Title => 'Preuve obligatoire';

  @override
  String get landingSecurity2Text =>
      'Un paiement en espèces ou hors de l’app exige une preuve et la validation du bureau.';

  @override
  String get landingSecurity3Title => 'Données cloisonnées';

  @override
  String get landingSecurity3Text =>
      'Chaque groupe ne voit que ses propres membres, commandes et paiements.';

  @override
  String get landingSecurity4Title => 'Jamais deux fois';

  @override
  String get landingSecurity4Text =>
      'Chaque paiement porte une clé unique : un double clic ne débite pas deux fois.';

  @override
  String get landingCtaTitle =>
      'Lancez votre groupe avant la prochaine réunion.';

  @override
  String get landingCtaText =>
      'Créez un compte, invitez le bureau, et la prochaine collecte se fait dans l’app.';

  @override
  String get landingFooterTagline =>
      'Tontines et ventes à crédit, au Cameroun et ailleurs.';

  @override
  String landingFooterRights(int annee) {
    return '© $annee DjanguiBook';
  }

  @override
  String get landingOtherLanguage => 'English';

  @override
  String get landingMockPlan => 'Réfrigérateur 2 portes';

  @override
  String get landingMockDeposit => 'Acompte';

  @override
  String landingMockInstalment(int numero) {
    return 'Échéance $numero';
  }

  @override
  String get landingMockLinkSent => 'Lien envoyé sur WhatsApp';

  @override
  String get landingMockAccepted => 'Plan accepté';

  @override
  String get paymentModeSimulatedTitle => 'Paiements simulés';

  @override
  String get paymentModeSimulatedBody =>
      'Aucun argent ne bouge. Un numéro finissant par 0000 est refusé ; par 1111, il reste en attente puis réussit.';

  @override
  String get paymentModeLiveTitle => 'Mobile Money réel';

  @override
  String get paymentModeLiveBody =>
      'MeSomb en production : le compte payeur est vraiment débité. Testez avec un petit montant.';

  @override
  String get paymentModeTestAppTitle => 'MeSomb, application en test';

  @override
  String get paymentModeTestAppBody =>
      'Les paiements passent par MeSomb, dont l\'application n\'est pas encore en production.';

  @override
  String get paymentModeMisconfiguredTitle => 'Clés MeSomb refusées';

  @override
  String get paymentModeMisconfiguredBody =>
      'Vérifiez les secrets MESOMB_* de l\'Edge Function.';

  @override
  String get paymentModeUnreachableTitle => 'MeSomb ne répond pas';

  @override
  String get paymentModeUnreachableBody =>
      'Les paiements risquent d\'échouer pour l\'instant.';

  @override
  String get paymentModeNoneTitle => 'Aucun fournisseur de paiement';

  @override
  String get paymentModeNoneBody =>
      'Ni PAIEMENTS_SIMULES ni les clés MeSomb ne sont configurés : le paiement sera refusé.';

  @override
  String get homeQuickDeclare => 'Déclarer';

  @override
  String get homeQuickInvite => 'Inviter';

  @override
  String get homeToValidate => 'À valider';

  @override
  String get homeUpcomingTours => 'Prochains tours';

  @override
  String homeDueOn(String date) {
    return 'Remise le $date';
  }

  @override
  String homePotLine(String montant) {
    return 'Cagnotte : $montant';
  }

  @override
  String get homeNextTour => 'Tour suivant';

  @override
  String homePendingCount(int count) {
    return '$count en attente';
  }

  @override
  String homeTourLine(int numero, String date) {
    return 'Tour $numero · $date';
  }

  @override
  String homePlannedOn(String date) {
    return 'Prévu le $date';
  }

  @override
  String get homeToursDone => 'tours remis';

  @override
  String homeTourOf(int numero, int total) {
    return 'TOUR $numero SUR $total';
  }

  @override
  String homeBeneficiaryDue(String date) {
    return 'Bénéficiaire · remise prévue le $date';
  }

  @override
  String get homeAvailablePot => 'Cagnotte disponible';

  @override
  String get homeDeclarationsStat => 'Déclarations';

  @override
  String get homeDeclareMine => 'Déclarer ma cotisation';

  @override
  String get homeInviteMember => 'Inviter un membre';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusUpcoming => 'À venir';

  @override
  String get commonValidate => 'Valider';

  @override
  String get commonRefuse => 'Refuser';

  @override
  String get scheduleEdit => 'Modifier';

  @override
  String get scheduleEditDone => 'OK';

  @override
  String scheduleNextPayout(String date, String nom) {
    return 'Prochaine remise : $date à $nom';
  }

  @override
  String get scheduleHintIos =>
      'Touchez « Modifier » puis faites glisser un tour pour changer l\'ordre. Chaque membre est prévenu du changement.';

  @override
  String get scheduleHintAndroid =>
      'Appui long puis glisser pour changer l\'ordre des tours à venir.';

  @override
  String get scheduleHintDesktop =>
      'Glissez la poignée d\'un tour à venir pour changer l\'ordre. Les tours déjà remis sont verrouillés et chaque membre est prévenu.';

  @override
  String get scheduleReorder => 'Réorganiser l\'ordre';

  @override
  String get scheduleExportPdf => 'Exporter PDF';

  @override
  String scheduleSurtitle(String groupe, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$groupe · $_temp0';
  }

  @override
  String get scheduleProgress => 'Progression';

  @override
  String scheduleProgressLine(int remis, int total, int pourcent) {
    return '$remis / $total tours remis · $pourcent %';
  }

  @override
  String scheduleTurnShort(int numero) {
    return 'T$numero';
  }

  @override
  String scheduleTurnShortCurrent(int numero) {
    return 'T$numero · en cours';
  }

  @override
  String get scheduleColTurn => 'Tour';

  @override
  String get scheduleColBeneficiary => 'Bénéficiaire';

  @override
  String get scheduleColDate => 'Date de remise';

  @override
  String get scheduleColContributions => 'Cotisations';

  @override
  String get scheduleColStatus => 'Statut';

  @override
  String get scheduleColOrder => 'Ordre';

  @override
  String get scheduleClosed => 'Clôturées';

  @override
  String scheduleDeclaredOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarées sur $total',
      one: '1 déclarée sur $total',
      zero: 'Aucune déclarée sur $total',
    );
    return '$_temp0';
  }

  @override
  String get docSchedule => 'Échéancier';

  @override
  String get potCollectedLabel => 'Cotisé';

  @override
  String get potDeclaredLabel => 'Déclaré, en attente';

  @override
  String get potPaidOutLabel => 'Versé';

  @override
  String potAvailableOn(String date) {
    return 'disponible à verser · $date';
  }

  @override
  String get potMyNumberWhere => 'Où recevoir votre cagnotte';

  @override
  String get potSaveNumber => 'Enregistrer le numéro';

  @override
  String get potHowTitle => 'Comment l\'argent est versé';

  @override
  String get potDoubleValidation => 'Double validation';

  @override
  String get potStep1Title => 'Cotisations validées';

  @override
  String get potStep1Text =>
      'Les déclarations validées remplissent la cagnotte';

  @override
  String get potStep2Title => 'Préparé par le bureau';

  @override
  String get potStep2Text => 'Un membre du bureau prépare le versement';

  @override
  String get potStep3Title => 'Validé par un second';

  @override
  String get potStep3Text =>
      'Un second membre du bureau, ou le bénéficiaire, le valide';

  @override
  String get potStep4Title => 'Envoyé';

  @override
  String get potStep4Text =>
      'L\'argent part sur le numéro Mobile Money du bénéficiaire';

  @override
  String get potOtherTurns => 'Autres tours à verser';

  @override
  String marketTabProducts(int count) {
    return 'Équipements ($count)';
  }

  @override
  String marketTabShops(int count) {
    return 'Boutiques ($count)';
  }

  @override
  String marketProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count équipements',
      one: '1 équipement',
      zero: 'Aucun équipement',
    );
    return '$_temp0 · paiement protégé';
  }

  @override
  String get marketSortPriceUp => 'Prix ↑';

  @override
  String get marketSortPriceDown => 'Prix ↓';

  @override
  String get marketSortBy => 'Trier par';

  @override
  String marketCreditMonthly(int count, String amount) {
    return 'ou $count × $amount/mois';
  }

  @override
  String marketCreditWeekly(int count, String amount) {
    return 'ou $count × $amount/sem.';
  }

  @override
  String get marketPerMonth => 'par mois';

  @override
  String get marketPerWeek => 'par semaine';

  @override
  String get marketSearchProductsHint => 'Équipement, boutique, ville…';

  @override
  String get marketColProduct => 'Équipement';

  @override
  String get marketColShop => 'Boutique';

  @override
  String get marketColCash => 'Comptant';

  @override
  String get marketColCredit => 'À crédit';

  @override
  String get marketView => 'Voir';

  @override
  String get marketTry => 'Essayez :';

  @override
  String get marketProtected => 'Paiement protégé';

  @override
  String get marketNoProductResult =>
      'Aucun équipement ne correspond à votre recherche.';

  @override
  String get marketBannerText =>
      'Tout l\'équipement des boutiques partenaires, avec un plan de paiement clair.';

  @override
  String settingsAppliesTo(String groupe) {
    return 'S\'applique à « $groupe »';
  }

  @override
  String get settingsAccountPayments => 'Compte et paiements';

  @override
  String get settingsPayoutNumber => 'Numéro de versement';

  @override
  String get settingsPayoutNumberSubtitle =>
      'Mobile Money où recevoir votre cagnotte';

  @override
  String get settingsToAdd => 'À ajouter';

  @override
  String get settingsSession => 'Session et compte';

  @override
  String settingsSignOutSubtitle(String email) {
    return 'Vous pourrez vous reconnecter avec $email';
  }

  @override
  String get settingsLanguageAuto => 'Auto';

  @override
  String membersStatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'membres actifs',
      one: 'membre actif',
    );
    return '$_temp0';
  }

  @override
  String get membersStatDeclared => 'ont déclaré';

  @override
  String get membersStatReceived => 'ont reçu';

  @override
  String membersFilterAll(int count) {
    return 'Tous · $count';
  }

  @override
  String membersFilterToRemind(int count) {
    return 'À relancer · $count';
  }

  @override
  String get membersCurrentTurnSection => 'Tour en cours';

  @override
  String get membersNextSection => 'Prochains bénéficiaires';

  @override
  String get membersUpcomingSection => 'À venir';

  @override
  String get membersPastSection => 'Déjà bénéficiaires';

  @override
  String get membersWithoutTurn => 'Sans tour';

  @override
  String membersTurnLine(int numero, String date) {
    return 'Tour $numero · $date';
  }

  @override
  String get membersHasDeclared => 'a déclaré';

  @override
  String get membersBeneficiaryWord => 'bénéficiaire';

  @override
  String get membersReceived => 'Reçu';

  @override
  String membersTurnReceived(int numero) {
    return 'Tour $numero · reçu';
  }

  @override
  String get membersRemind => 'Relancer';

  @override
  String membersRemindMessage(String nom, int tour, String groupe) {
    return 'Bonjour $nom, petit rappel : votre cotisation du tour $tour de « $groupe » est attendue. Vous pouvez la déclarer dans DjanguiBook. Merci !';
  }

  @override
  String get membersRemindNoWhatsapp =>
      'Ce membre n\'a pas de numéro WhatsApp.';

  @override
  String get membersRemindHint =>
      '« Relancer » ouvre WhatsApp avec un rappel prêt à envoyer.';

  @override
  String get membersStatActive => 'Membres actifs';

  @override
  String membersStatContributions(int numero) {
    return 'Cotisations tour $numero';
  }

  @override
  String get membersStatDeclaredWord => 'déclarées';

  @override
  String membersStatToursPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours remis',
      one: '1 tour remis',
      zero: 'aucun tour remis',
    );
    return '$_temp0';
  }

  @override
  String membersNamesPerMember(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noms au total',
      one: '1 nom au total',
    );
    return '$_temp0';
  }

  @override
  String get membersColTurn => 'Tour';

  @override
  String get membersColMember => 'Membre';

  @override
  String get membersColBenefit => 'Bénéfice';

  @override
  String membersColContribution(int numero) {
    return 'Cotisation tour $numero';
  }

  @override
  String get membersColActions => 'Actions';

  @override
  String membersDeclaredPending(String montant) {
    return '$montant · en attente';
  }

  @override
  String get membersNotDeclared => 'Non déclarée';

  @override
  String get membersContributionPaid => 'Payée';

  @override
  String get membersContributionPartial => 'Partielle';

  @override
  String get membersNobodyToRemind => 'Tout le monde a cotisé pour ce tour.';

  @override
  String get declSurtitle =>
      'Les versements que les membres déclarent avoir faits';

  @override
  String declTabPending(int count) {
    return 'En attente · $count';
  }

  @override
  String get declTabApproved => 'Validées';

  @override
  String get declTabRejected => 'Refusées';

  @override
  String declDeclaredOn(String date) {
    return 'Déclaré le $date';
  }

  @override
  String get declStepDeclared => 'Déclarée';

  @override
  String get declStepReview => 'Validation';

  @override
  String get declStepPot => 'Cagnotte';

  @override
  String declNotYetDeclared(int count, int numero) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres n\'ont pas encore déclaré pour le tour $numero.',
      one: '1 membre n\'a pas encore déclaré pour le tour $numero.',
    );
    return '$_temp0';
  }

  @override
  String get declRemindMembers => 'Relancer les membres';

  @override
  String get declNoneInTab => 'Rien ici pour le moment.';

  @override
  String declPanelTitle(int numero) {
    return 'Déclaration · Tour $numero';
  }

  @override
  String get declAwaitingReview => 'En attente de validation';

  @override
  String get declDeclaredBy => 'Déclarée par';

  @override
  String get declDateLabel => 'Date du paiement';

  @override
  String get declNameLabel => 'Nom';

  @override
  String declTimelineDeclared(String nom) {
    return 'Déclarée par $nom';
  }

  @override
  String get declTimelineReview => 'Validation par un membre du bureau';

  @override
  String declTimelinePot(int numero) {
    return 'Ajoutée à la cagnotte du tour $numero';
  }

  @override
  String get declRejectNoteLabel => 'Motif, si vous refusez';

  @override
  String declRejectNoteHint(String nom) {
    return '$nom verra ce message';
  }

  @override
  String get declApprovePayment => 'Valider le versement';

  @override
  String get declRejectEllipsis => 'Refuser…';

  @override
  String get notifSectionNew => 'Nouveau';

  @override
  String get notifSectionEarlier => 'Plus tôt';

  @override
  String get notifSectionToHandle => 'À traiter';

  @override
  String get notifSectionOlder => 'Plus anciennes';

  @override
  String get notifSurtitle => 'Tous vos groupes et achats';

  @override
  String get notifFilterAll => 'Toutes';

  @override
  String notifFilterUnread(int count) {
    return 'Non lues · $count';
  }

  @override
  String get notifFilterTontine => 'Tontine';

  @override
  String get notifFilterPurchases => 'Achats';

  @override
  String get notifMarkAllReadLong => 'Tout marquer comme lu';

  @override
  String get notifNoneInFilter => 'Rien dans ce filtre.';

  @override
  String notifDaysAgo(int count) {
    return '$count j';
  }

  @override
  String get purchasesSurtitle => 'Partout · achats à crédit';

  @override
  String get purchasesGoToMarket => 'Aller au marché';

  @override
  String get purchasesExportPdf => 'Exporter PDF';

  @override
  String get purchasesLateTag => 'En retard';

  @override
  String purchasesLateBy(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$amount en retard de $_temp0';
  }

  @override
  String purchasesPaidAcross(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sur $count achats',
      one: 'Sur 1 achat',
    );
    return '$_temp0';
  }

  @override
  String get purchasesEscrowHint => 'Couvert par le paiement protégé';

  @override
  String purchasesFilterAll(int count) {
    return 'Tous · $count';
  }

  @override
  String purchasesFilterToPay(int count) {
    return 'À payer · $count';
  }

  @override
  String purchasesFilterWaiting(int count) {
    return 'En attente · $count';
  }

  @override
  String purchasesFilterDone(int count) {
    return 'Terminés · $count';
  }

  @override
  String get purchasesColItem => 'Article';

  @override
  String get purchasesColShop => 'Boutique';

  @override
  String get purchasesColPaid => 'Payé';

  @override
  String get purchasesColLeft => 'Reste';

  @override
  String get purchasesColStatus => 'Statut';

  @override
  String get purchasesColAction => 'Action';

  @override
  String purchasesPayAmount(String amount) {
    return 'Payer $amount';
  }

  @override
  String get purchasesView => 'Voir';

  @override
  String purchasesShopPaidOf(String shop, String paid, String total) {
    return '$shop · $paid sur $total';
  }

  @override
  String get docPurchases => 'Relevé de mes achats';

  @override
  String purchaseInstallmentsTitle(int count, String amount) {
    return 'Échéances · $count × $amount';
  }

  @override
  String get purchaseStatusPaid => 'Payée';

  @override
  String purchaseStatusLateDays(int count) {
    return 'Retard · $count j';
  }

  @override
  String get purchaseStatusUpcoming => 'À venir';

  @override
  String get purchaseStatusPartial => 'Partielle';

  @override
  String purchasePaidOfShort(String paid, String total) {
    return '$paid payés sur $total';
  }

  @override
  String get purchaseColNumber => 'N°';

  @override
  String get purchaseColDue => 'Échéance';

  @override
  String get purchaseColAmount => 'Montant';

  @override
  String get purchaseTotalPrice => 'Prix total';

  @override
  String get purchaseTotalRow => 'Total';

  @override
  String purchaseLateSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return 'Il y a $_temp0';
  }

  @override
  String get groupsSurtitle => 'Changer, créer ou rejoindre';

  @override
  String get groupsActiveSection => 'Groupe actif';

  @override
  String get groupsOthersSection => 'Autres groupes';

  @override
  String get groupsCodeLabel => 'Code d\'invitation';

  @override
  String get groupsJoin => 'Rejoindre';

  @override
  String get groupsCodeHint => 'Demandez le code au propriétaire du groupe.';

  @override
  String get groupsCreate => 'Créer';

  @override
  String get groupsCreateGroup => 'Créer un groupe';

  @override
  String groupsToursProgress(int done, int total) {
    return '$done/$total tours';
  }

  @override
  String groupsCurrentTurn(int numero, String nom) {
    return 'Tour $numero · $nom';
  }

  @override
  String groupsToValidate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déclarations à valider',
      one: '1 déclaration à valider',
    );
    return '$_temp0';
  }

  @override
  String get groupsOpen => 'Ouvrir le groupe';

  @override
  String get tontineSettingsIntro => 'Nom, montant, pénalité, nombre de noms.';

  @override
  String get tontineSectionIdentity => 'Identité';

  @override
  String get tontineSectionContribution => 'Cotisation';

  @override
  String get tontineSectionFrequency => 'Fréquence';

  @override
  String get tontineSectionPenalty => 'Pénalité de retard';

  @override
  String get tontineAmountHelp => 'Par tour, pour chaque nom';

  @override
  String get tontineNamesHelp => 'Un membre peut avoir plusieurs noms';

  @override
  String get tontinePreviewTitle => 'Aperçu en direct';

  @override
  String get tontinePotPerTurn => 'Cagnotte par tour';

  @override
  String tontinePotFormula(String montant, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noms',
      one: '1 nom',
    );
    return '$montant × $_temp0';
  }

  @override
  String get tontineCycleLength => 'Durée du cycle';

  @override
  String tontineCycleValue(int count, String frequence) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0 · $frequence';
  }

  @override
  String get tontineTotalPerName => 'Total versé par nom';

  @override
  String get tontineFewerName => 'Un nom de moins';

  @override
  String get tontineMoreName => 'Un nom de plus';

  @override
  String get productAsk => 'Demander';

  @override
  String productPlanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String productPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '1 semaine',
    );
    return '$_temp0';
  }

  @override
  String productPerMonthShort(String amount) {
    return '$amount / mois';
  }

  @override
  String productPerWeekShort(String amount) {
    return '$amount / semaine';
  }

  @override
  String productPlanSetByShop(String total) {
    return 'Plan fixé par la boutique, sans intérêts : le total reste $total.';
  }

  @override
  String get productDescription => 'Description';

  @override
  String productShopProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0';
  }

  @override
  String get productQuestionTitle => 'Poser une question';

  @override
  String get productQuestionHint =>
      'La question s\'ouvre dans WhatsApp, déjà écrite, adressée à la boutique.';

  @override
  String get productQuestionAvailability => 'Disponibilité';

  @override
  String get productQuestionDelivery => 'Livraison';

  @override
  String get productQuestionPrice => 'Prix';

  @override
  String productQuestionMessageAvailability(String produit) {
    return 'Bonjour, « $produit » est-il disponible en ce moment ?';
  }

  @override
  String productQuestionMessageDelivery(String produit) {
    return 'Bonjour, livrez-vous « $produit » ? Dans quel délai ?';
  }

  @override
  String productQuestionMessagePrice(String produit) {
    return 'Bonjour, une question sur le prix de « $produit » :';
  }

  @override
  String productQuestionNoWhatsapp(String telephone) {
    return 'WhatsApp n\'a pas pu s\'ouvrir. Appelez la boutique au $telephone.';
  }

  @override
  String get productRequestTitle => 'Demande d\'achat à crédit';

  @override
  String get productCreditTitle => 'Achat à crédit';

  @override
  String get productStepPlan => 'Plan';

  @override
  String get productStepInfo => 'Infos';

  @override
  String get productStepSend => 'Envoi';

  @override
  String productPlanLine(String plan, String total) {
    return '$plan · total $total';
  }

  @override
  String get productTotalToPay => 'Total à payer';

  @override
  String get productSend => 'Envoyer';

  @override
  String get productNoChargeWithdraw =>
      'Rien n\'est débité avant l\'accord de la boutique. Vous pouvez retirer la demande tant qu\'elle est en examen.';

  @override
  String get requestTitle => 'Ma demande';

  @override
  String get requestStepsTitle => 'Étapes';

  @override
  String get requestStepSent => 'Demande envoyée';

  @override
  String get requestStepReview => 'Examinée par la boutique';

  @override
  String get requestStepReviewing => 'En examen';

  @override
  String get requestStepDecision => 'Décision de la boutique';

  @override
  String get requestStepRefused => 'Refusée';

  @override
  String get requestStepFirstPayment => 'Premier paiement';

  @override
  String get requestStepDepositPaid => 'Apport payé';

  @override
  String get requestStepInstallments => 'Échéances payées, puis soldée';

  @override
  String get requestStepHandover => 'Remise, réception confirmée';

  @override
  String get declarePaymentTitle => 'Déclarer un versement';

  @override
  String get declareGroup => 'Groupe';

  @override
  String get declareTurn => 'Tour';

  @override
  String declareTurnValue(int numero, String beneficiaire) {
    return '$numero · $beneficiaire';
  }

  @override
  String get declareNameRow => 'Nom déclaré';

  @override
  String get declareSendShort => 'Envoyer';

  @override
  String get declareValidationNote =>
      'Un membre du bureau validera votre déclaration. Vous serez prévenu dès qu\'elle est ajoutée à la cagnotte.';

  @override
  String get welcomeReady => 'Votre compte est prêt';

  @override
  String get welcomeStart => 'Commencer';

  @override
  String get wizardSteps => 'Étapes';

  @override
  String get wizardStepDone => 'Terminé';

  @override
  String get wizardStepToComplete => 'À compléter';

  @override
  String get wizardStepTodo => 'À remplir';

  @override
  String get wizardPrevious => 'Précédent';

  @override
  String get wizardMissing => 'À compléter';

  @override
  String get createStepGroupSubtitle =>
      'Le nom du groupe, le montant et la première échéance.';

  @override
  String get createStepFrequencySubtitle =>
      'À quel rythme les membres cotisent.';

  @override
  String get createStepPenaltySubtitle =>
      'Ce qui s\'applique quand un membre paie en retard.';

  @override
  String get createStepSharesSubtitle =>
      'Comment un nom se partage entre plusieurs membres.';

  @override
  String get createStepConfirmSubtitle =>
      'Vérifiez tout avant de créer la tontine.';

  @override
  String get wizardIncompleteLead => 'Pour terminer, complétez :';

  @override
  String get periodErrorDays => 'Indiquez un nombre de jours (1 ou plus).';

  @override
  String get periodErrorDayOfMonth => 'Indiquez un jour entre 1 et 31.';

  @override
  String get landingPhotoMeetingAlt =>
      'Trois femmes discutent autour d\'un café : leur réunion de tontine.';

  @override
  String get landingPhotoPaymentAlt =>
      'Deux clients sourient en payant sur leur téléphone.';

  @override
  String get shopCategoriesHelp =>
      'Choisissez tout ce que vous vendez ; la première est la catégorie principale.';

  @override
  String get shopCategoryMain => 'Principale';

  @override
  String get shopFieldNeighborhood => 'Quartier ou repère (facultatif)';

  @override
  String get shopFieldNeighborhoodHint => 'Ex. Akwa, face à la pharmacie';

  @override
  String get productFieldCategory => 'Catégorie';

  @override
  String get productFieldAvailability => 'Disponibilité';

  @override
  String get productAvailabilityInStock => 'En stock';

  @override
  String get productAvailabilityOnOrder => 'Sur commande';

  @override
  String get productFieldWarranty => 'Garantie (mois)';

  @override
  String get productFieldWarrantyHelp =>
      'Laissez vide si elle n\'est pas précisée ; 0 pour « sans garantie ».';

  @override
  String get productFieldDelivery => 'Livraison (facultatif)';

  @override
  String get productFieldDeliveryHint => 'Ex. Douala, sous 48 h';

  @override
  String productWarrantyValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
      zero: 'Sans garantie',
    );
    return '$_temp0';
  }

  @override
  String get productSpecsTitle => 'Caractéristiques';

  @override
  String get productSpecWarranty => 'Garantie';

  @override
  String get productSpecDelivery => 'Livraison';

  @override
  String get demoAccounts => 'Comptes de démonstration';

  @override
  String get demoAccountsIntro =>
      'Données fictives, paiements simulés. Choisissez le parcours à tester : la connexion est immédiate.';

  @override
  String get demoReset => 'Réinitialiser la démo';

  @override
  String get demoResetDone => 'Démo remise à neuf.';

  @override
  String demoPassword(String motDePasse) {
    return 'Mot de passe commun : $motDePasse';
  }

  @override
  String get demoProfilePresident => 'Présidente de tontine';

  @override
  String get demoProfilePresidentText =>
      'Valider une déclaration, gérer les membres, l\'échéancier et la cagnotte.';

  @override
  String get demoProfileTreasurer => 'Trésorier (bureau)';

  @override
  String get demoProfileTreasurerText =>
      'Cotisations et versements, deux groupes et deux boutiques à basculer.';

  @override
  String get demoProfileMember => 'Membre d\'une tontine';

  @override
  String get demoProfileMemberText =>
      'Sa déclaration en attente, son tour, sa cagnotte à recevoir.';

  @override
  String get demoProfileShop => 'Commerçante';

  @override
  String get demoProfileShopText =>
      'Boutique multi-catégories, demandes à traiter, paiements, statistiques.';

  @override
  String get demoProfileCustomer => 'Client du marché';

  @override
  String get demoProfileCustomerText =>
      'Une commande dans chaque état : payer, confirmer la réception, signaler.';

  @override
  String get demoProfileNew => 'Nouveau compte';

  @override
  String demoProfileNewText(String code) {
    return 'Page Bienvenue, créer une tontine ou une boutique, ou rejoindre avec le code $code.';
  }

  @override
  String get googleSimTitle => 'Choisir un compte';

  @override
  String get googleSimSubtitle => 'pour continuer vers DjanguiBook';

  @override
  String get googleSimFirstTime => 'Premier passage';

  @override
  String get googleSimReal => 'Utiliser un vrai compte Google';

  @override
  String get googleSimNote =>
      'Simulation du projet de développement : rien n\'est envoyé à Google. Le compte « Premier passage » repart de zéro à chaque réinitialisation de la démo.';

  @override
  String get settingsDeleteTypeWord => 'SUPPRIMER';

  @override
  String settingsDeleteTypeHint(String mot) {
    return 'Pour confirmer, tapez $mot';
  }

  @override
  String get settingsShopPayout => 'Compte de versement de la boutique';

  @override
  String tablePageRange(int debut, int fin, int total) {
    return '$debut–$fin sur $total';
  }

  @override
  String get tablePrevious => 'Page précédente';

  @override
  String get tableNext => 'Page suivante';

  @override
  String get ordersColClient => 'Client';

  @override
  String get ordersColProduct => 'Produit';

  @override
  String get ordersColTotal => 'Montant';

  @override
  String get ordersColPaid => 'Payé';

  @override
  String get ordersColStatus => 'Statut';

  @override
  String get ordersSearch => 'Client ou produit…';

  @override
  String get ordersKpiToHandle => 'À traiter';

  @override
  String get ordersKpiActive => 'En cours';

  @override
  String get ordersKpiToCollect => 'Reste à encaisser';

  @override
  String get ordersKpiCollected => 'Encaissé';

  @override
  String get productsColPrice => 'Prix';

  @override
  String get productsColAvailability => 'Disponibilité';

  @override
  String get productsOnSale => 'En vente';

  @override
  String get productsSearch => 'Rechercher un produit…';

  @override
  String get productSectionInfo => 'Informations';

  @override
  String get productSectionPrice => 'Prix et plan de paiement';

  @override
  String get productPreviewTitle => 'Aperçu sur le marché';

  @override
  String productWarrantyBadge(int mois) {
    return 'Garantie $mois mois';
  }

  @override
  String get declColMember => 'Membre';

  @override
  String get declColTurn => 'Tour';

  @override
  String get declColDate => 'Payé le';

  @override
  String get declKpiToRemind => 'Sans déclaration';

  @override
  String get potColBeneficiary => 'Bénéficiaire';

  @override
  String get potColNumber => 'Numéro de versement';

  @override
  String get potColDate => 'Date';

  @override
  String get marketSortMonthly => 'Mensualité ↑';

  @override
  String get marketViewGrid => 'Grille';

  @override
  String get marketViewList => 'Liste';

  @override
  String get demoBannerTitle => 'Mode démo';

  @override
  String get demoBannerText => 'Testez chaque parcours avec un compte fictif.';

  @override
  String get demoBannerAction => 'Voir les comptes';

  @override
  String get panelClose => 'Fermer';

  @override
  String get filterAll => 'Tous';

  @override
  String filterSelectedCount(int count) {
    return '$count choisis';
  }

  @override
  String get filterStatus => 'Statut';

  @override
  String get filterCategories => 'Catégories';

  @override
  String get filterPrice => 'Prix';

  @override
  String priceRangeUnder(String montant) {
    return 'Moins de $montant';
  }

  @override
  String priceRangeBetween(String min, String max) {
    return '$min à $max';
  }

  @override
  String priceRangeOver(String montant) {
    return 'Plus de $montant';
  }

  @override
  String get ordersColPayment => 'Paiement';

  @override
  String get ordersColDate => 'Date';

  @override
  String get ordersOpen => 'Ouvrir la commande';

  @override
  String get saleSummary => 'Récapitulatif';

  @override
  String get salePickProduct => 'Choisissez un produit à gauche.';

  @override
  String get navSectionExplore => 'Explorer';

  @override
  String get payStepNumber => 'Votre numéro';

  @override
  String get payStepApprove => 'Validez sur le téléphone';

  @override
  String get payStepDone => 'Cotisation validée';

  @override
  String payHeroLabel(int position) {
    return 'Votre part du tour $position';
  }

  @override
  String payAlreadyPaid(String paye, String du) {
    return '$paye déjà versés sur $du';
  }

  @override
  String payButton(String montant) {
    return 'Payer $montant';
  }

  @override
  String get payDeclareInstead =>
      'Déjà payé autrement ? Déclarer avec une preuve';

  @override
  String get payWaitTitle => 'Validez sur votre téléphone';

  @override
  String payWaitBody(String operateur, String montant, String numero) {
    return '$operateur vous demande de confirmer $montant sur le $numero. Entrez votre code secret pour valider.';
  }

  @override
  String payWaitHint(String code) {
    return 'Rien reçu ? Composez $code pour voir les paiements à valider.';
  }

  @override
  String get payWaitLive => 'En attente de votre confirmation…';

  @override
  String get payWaitClose =>
      'Fermer : la cotisation s’affichera dès la confirmation';

  @override
  String get paySlowTitle => 'Toujours en attente';

  @override
  String get paySlowBody =>
      'Dès que vous validez sur votre téléphone, la cotisation apparaît d’elle-même dans l’application.';

  @override
  String get payCheckAgain => 'Vérifier maintenant';

  @override
  String get paySuccessTitle => 'Cotisation payée';

  @override
  String paySuccessBody(int position) {
    return 'Validée d’office et ajoutée à la cagnotte du tour $position.';
  }

  @override
  String get payDone => 'Terminé';

  @override
  String get payFailedTitle => 'Paiement non abouti';

  @override
  String get payFailedBody =>
      'Le paiement a été refusé ou annulé sur le téléphone. Vérifiez votre solde, puis réessayez.';

  @override
  String get payRetry => 'Réessayer';

  @override
  String get homeMyContribution => 'Ma cotisation';

  @override
  String get homePayMine => 'Payer ma cotisation';

  @override
  String homeMyShareLeft(String montant, int position) {
    return 'Reste $montant à payer pour le tour $position';
  }

  @override
  String get homeDeclareOther => 'Déclarer un paiement';

  @override
  String get shopStatsColApp => 'Appli';

  @override
  String get shopStatsColShop => 'Boutique';

  @override
  String get productSectionStock => 'Stock et livraison';

  @override
  String get paymentsTitle => 'Paiements';

  @override
  String get paymentsMineTitle => 'Mes paiements';

  @override
  String get paymentsShopIntro =>
      'Tous les paiements reçus pour vos commandes : dans l’appli, hors appli avec preuve, ou en espèces. Vérifiez les preuves et confirmez.';

  @override
  String get paymentsMineIntro =>
      'Tout ce que vous avez payé, dans l’appli ou directement à la boutique, avec la preuve et l’état de chaque paiement.';

  @override
  String get paymentsKpiToCheck => 'À vérifier';

  @override
  String get paymentsKpiInApp => 'Reçus dans l’appli';

  @override
  String get paymentsKpiOutside => 'Confirmés hors appli';

  @override
  String get paymentsKpiContested => 'Contestés';

  @override
  String get paymentsKpiPaid => 'Payé au total';

  @override
  String get paymentsKpiPending => 'En vérification';

  @override
  String get paymentsKpiProtected => 'Protégé';

  @override
  String get paymentsFilterMode => 'Mode';

  @override
  String get paymentsColPayer => 'Payé par';

  @override
  String get paymentsColShop => 'Boutique';

  @override
  String get paymentsColAmount => 'Montant';

  @override
  String get paymentsColMode => 'Mode';

  @override
  String get paymentsColProof => 'Preuve / référence';

  @override
  String get paymentsSearch => 'Client, produit ou référence…';

  @override
  String get paymentsSearchMine => 'Boutique, produit ou référence…';

  @override
  String get paymentsEmpty => 'Aucun paiement pour l’instant.';

  @override
  String get paymentsEmptyFiltered =>
      'Aucun paiement ne correspond à ces filtres.';

  @override
  String get paymentsAll => 'Tous';

  @override
  String get paymentsProof => 'Preuve';

  @override
  String get paymentsDetailTitle => 'Paiement';

  @override
  String get paymentsPaidOn => 'Payé le';

  @override
  String get paymentsDeclaredOn => 'Enregistré le';

  @override
  String get paymentsReference => 'Référence';

  @override
  String get paymentsOperator => 'Opérateur';

  @override
  String get paymentsNoProof => 'Aucune preuve jointe.';

  @override
  String get paymentsOpenOrder => 'Ouvrir la commande';

  @override
  String get paymentsOpenPurchase => 'Ouvrir l’achat';

  @override
  String get paymentsRedeclare => 'Déclarer à nouveau';

  @override
  String get paymentsExplainPendingShop =>
      'Vérifiez la preuve : la somme est-elle bien arrivée ? Confirmez ou contestez ; le client est prévenu aussitôt.';

  @override
  String get paymentsExplainPendingMine =>
      'La boutique vérifie votre preuve. Vous êtes prévenu dès qu’elle confirme.';

  @override
  String get paymentsExplainEscrowShop =>
      'Payé dans l’appli : l’argent est protégé et vous sera versé après la remise du produit.';

  @override
  String get paymentsExplainEscrowMine =>
      'Payé dans l’appli : l’argent reste protégé jusqu’à ce que vous confirmiez la réception.';

  @override
  String get paymentsExplainContestedMine =>
      'La boutique a contesté ce paiement. Déclarez-le à nouveau avec une preuve lisible, ou contactez-la.';

  @override
  String get paymentsExplainContestedShop =>
      'Vous avez contesté ce paiement : il ne compte pas dans ce que le client a payé.';

  @override
  String get paymentsExplainDone =>
      'Paiement validé : il compte dans ce qui a été payé.';

  @override
  String get paymentsExplainRefunded => 'Paiement rendu au client.';

  @override
  String paymentsToCheckBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paiements attendent votre vérification',
      one: '1 paiement attend votre vérification',
    );
    return '$_temp0';
  }

  @override
  String get notFoundTitle => 'Page introuvable';

  @override
  String get notFoundBody =>
      'Cette adresse ne mène nulle part : le lien est peut-être incomplet, ou la page a changé de place.';

  @override
  String get notFoundHome => 'Retour à l’accueil';

  @override
  String get legalPrivacyLink => 'Confidentialité';

  @override
  String get legalTermsLink => 'Conditions d’utilisation';

  @override
  String get legalPrivacyTitle => 'Politique de confidentialité';

  @override
  String get legalTermsTitle => 'Conditions d’utilisation';

  @override
  String legalUpdated(String date) {
    return 'Dernière mise à jour : $date';
  }

  @override
  String get legalSignupConsent =>
      'En créant un compte, vous acceptez les conditions d’utilisation et la politique de confidentialité.';

  @override
  String get legalPrivacyIntro =>
      'DjanguiBook aide à tenir les comptes d’une tontine et à acheter ou vendre à crédit. Cette page dit quelles données l’application utilise, pourquoi, qui les voit et comment les supprimer.';

  @override
  String get legalPrivacy1Title => 'Ce que vous nous confiez';

  @override
  String get legalPrivacy1Body =>
      'Votre adresse e-mail et votre nom pour le compte ; le numéro de téléphone saisi pour un paiement ou une boutique ; les informations de vos groupes (membres, tours, cotisations) ; vos commandes et paiements, et les photos de preuve ou de produit que vous ajoutez.';

  @override
  String get legalPrivacy2Title => 'Pourquoi';

  @override
  String get legalPrivacy2Body =>
      'Uniquement pour faire fonctionner le service : tenir les comptes du groupe, suivre les commandes, vérifier un paiement et vous prévenir de ce qui vous concerne. Pas de publicité, pas de revente de données.';

  @override
  String get legalPrivacy3Title => 'Qui les voit';

  @override
  String get legalPrivacy3Body =>
      'Les membres d’une tontine voient ce qui concerne leur groupe. Une boutique voit les commandes et paiements de ses clients ; un client voit les siens. Ces règles sont appliquées par la base de données elle-même, pas seulement par l’application.';

  @override
  String get legalPrivacy4Title => 'Nos prestataires';

  @override
  String get legalPrivacy4Body =>
      'Base de données et stockage : Supabase. Version web : Vercel. Paiements Mobile Money : MeSomb, qui transmet la demande à MTN ou Orange. Connexion avec Google, si vous la choisissez. Chacun ne reçoit que ce qu’il faut pour son rôle.';

  @override
  String get legalPrivacy5Title => 'Sécurité';

  @override
  String get legalPrivacy5Body =>
      'Les échanges sont chiffrés, l’accès aux données est limité par des règles côté serveur, et les preuves de paiement sont rangées dans un espace privé.';

  @override
  String get legalPrivacy6Title => 'Vos choix';

  @override
  String get legalPrivacy6Body =>
      'Vous consultez et corrigez vos informations dans l’application. Vous pouvez supprimer votre compte depuis les Réglages ; si une commande ou un paiement vous concerne encore, il faut d’abord le clôturer, pour ne léser personne.';

  @override
  String get legalTermsIntro =>
      'En utilisant DjanguiBook, vous acceptez les conditions ci-dessous.';

  @override
  String get legalTerms1Title => 'Le service';

  @override
  String get legalTerms1Body =>
      'DjanguiBook tient les comptes de tontines et met en relation des boutiques et des clients pour des achats à crédit. DjanguiBook n’est pas une banque.';

  @override
  String get legalTerms2Title => 'Votre compte';

  @override
  String get legalTerms2Body =>
      'Vous êtes responsable des informations que vous saisissez et du secret de votre mot de passe.';

  @override
  String get legalTerms3Title => 'Tontines';

  @override
  String get legalTerms3Body =>
      'Les règles d’une tontine (montant, rythme, ordre des tours, pénalités) sont fixées par son bureau. L’application les enregistre et les applique ; les engagements restent entre les membres.';

  @override
  String get legalTerms4Title => 'Achats à crédit';

  @override
  String get legalTerms4Body =>
      'Chaque commande affiche son prix, son échéancier et ses conditions (acompte, pénalités, cas d’abandon) avant d’être acceptée. Le client et la boutique s’engagent à les respecter.';

  @override
  String get legalTerms5Title => 'Paiements dans l’application';

  @override
  String get legalTerms5Body =>
      'Un paiement fait dans l’application est conservé, puis versé à la boutique après la remise du produit. Si la boutique annule, il est rendu selon les conditions de la commande.';

  @override
  String get legalTerms6Title => 'Paiements hors application';

  @override
  String get legalTerms6Body =>
      'Un paiement fait directement à la boutique se déclare avec une preuve. La boutique le confirme ou le conteste ; un paiement contesté ne compte pas tant qu’il n’est pas réglé.';

  @override
  String get legalTerms7Title => 'Problèmes et litiges';

  @override
  String get legalTerms7Body =>
      'Un problème se signale depuis la commande. La boutique répond, et l’argent protégé n’est pas versé tant que le problème n’est pas réglé.';

  @override
  String get legalTerms8Title => 'Usages interdits';

  @override
  String get legalTerms8Body =>
      'Vendre un produit illégal, fournir une fausse preuve ou se faire passer pour quelqu’un d’autre est interdit.';

  @override
  String get legalTerms9Title => 'Évolution';

  @override
  String get legalTerms9Body =>
      'Ces conditions peuvent évoluer ; la date de la dernière mise à jour figure sur cette page.';

  @override
  String get legalSection => 'À propos';

  @override
  String get receiptButton => 'Reçu';

  @override
  String get receiptDownload => 'Télécharger le reçu (PDF)';

  @override
  String get receiptReadyShop =>
      'Reçu officiel de la boutique : envoyez-le au client par WhatsApp ou partagez le PDF.';

  @override
  String get receiptReadyMine =>
      'Votre reçu officiel, émis par la boutique : gardez-le comme preuve de paiement.';

  @override
  String get receiptPendingHint =>
      'Le reçu sera créé dès que le paiement sera confirmé.';

  @override
  String get navAlerts => 'Alertes';
}
