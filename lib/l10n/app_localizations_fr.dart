// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageName => 'Français';

  @override
  String get language => 'Langue';

  @override
  String get chooseLanguage => 'Choisissez votre langue';

  @override
  String get appTagline => 'L\'ART DE LA GASTRONOMIE';

  @override
  String get welcomeBack => 'BON RETOUR';

  @override
  String get signInSubtitle => 'Connectez-vous pour continuer votre expérience';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get orContinueWith => 'ou continuer avec';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordInfo =>
      'Entrez votre e-mail et nous vous enverrons un lien pour réinitialiser votre mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien';

  @override
  String get checkYourInbox => 'Vérifiez votre boîte mail';

  @override
  String resetLinkSent(Object email) {
    return 'Nous avons envoyé un lien à\n$email';
  }

  @override
  String get done => 'Terminé';

  @override
  String get noAccount => 'Pas encore de compte ?';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get createAccountTitle => 'CRÉER UN COMPTE';

  @override
  String get signUpSubtitle =>
      'Rejoignez-nous pour une expérience culinaire inoubliable';

  @override
  String get fullName => 'Nom complet';

  @override
  String get passwordHint => 'Au moins 6 caractères';

  @override
  String get enterName => 'Veuillez saisir votre nom';

  @override
  String get enterPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get enterNewPassword => 'Veuillez choisir un mot de passe';

  @override
  String get atLeast6 => 'Au moins 6 caractères';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get confirmYourPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get iAgreeTo => 'J\'accepte les ';

  @override
  String get termsPrivacy => 'Conditions et la Politique de confidentialité';

  @override
  String get acceptTerms => 'Veuillez accepter les conditions pour continuer';

  @override
  String get orSignUpWith => 'ou s\'inscrire avec';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String continueWith(Object provider) {
    return 'Continuer avec $provider';
  }

  @override
  String get errWrongCredentials => 'E-mail ou mot de passe incorrect';

  @override
  String get errEmailInUse => 'Un compte existe déjà avec cet e-mail';

  @override
  String get errInvalidEmail => 'Cette adresse e-mail n\'est pas valide';

  @override
  String get errWeakPassword => 'Ce mot de passe est trop faible';

  @override
  String get errUserDisabled => 'Ce compte a été désactivé';

  @override
  String get errTooManyRequests =>
      'Trop de tentatives. Patientez un moment puis réessayez';

  @override
  String get errNoInternet => 'Pas de connexion Internet';

  @override
  String get errEmailSignInDisabled =>
      'La connexion par e-mail n\'est pas encore activée';

  @override
  String get errGoogleFailed =>
      'La connexion Google a échoué. Veuillez réessayer';

  @override
  String get errGeneric => 'Une erreur est survenue. Veuillez réessayer';

  @override
  String get enterEmail => 'Veuillez saisir votre e-mail';

  @override
  String get enterValidEmail => 'Veuillez saisir un e-mail valide';

  @override
  String get enterPhone => 'Veuillez saisir votre numéro de téléphone';

  @override
  String get enterValidPhone => 'Veuillez saisir un numéro valide';

  @override
  String get morning => 'Matin';

  @override
  String get afternoon => 'Après-midi';

  @override
  String get evening => 'Soir';

  @override
  String get openEveryDay => 'Ouvert tous les jours ';

  @override
  String get timesOutsideDisabled =>
      'Les horaires hors ouverture sont désactivés.';

  @override
  String get date => 'Date';

  @override
  String get time => 'Heure';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String todayDate(Object date) {
    return 'Aujourd\'hui, $date';
  }

  @override
  String addedToCart(Object item) {
    return '$item ajouté au panier !';
  }

  @override
  String get viewCart => 'VOIR LE PANIER';

  @override
  String results(int count) {
    return 'Résultats ($count)';
  }

  @override
  String get myFavorites => 'Mes favoris';

  @override
  String get popularDishes => 'Plats populaires';

  @override
  String get bookATable => 'Réserver une table';

  @override
  String get noFavoritesYet => 'Pas encore de favoris';

  @override
  String get tapHeartToSave => 'Touchez ♡ sur un plat pour l\'enregistrer ici';

  @override
  String get browseTheMenu => 'Voir le menu';

  @override
  String get noDishesFound => 'Aucun plat trouvé';

  @override
  String get showFullMenu => 'Afficher tout le menu';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCart => 'Panier';

  @override
  String get navBookings => 'Réservations';

  @override
  String get navProfile => 'Profil';

  @override
  String get viewAll => 'Tout voir';

  @override
  String get favorites => 'Favoris';

  @override
  String get searchHint => 'Découvrez votre plat préféré...';

  @override
  String noDishCalled(Object query) {
    return 'Aucun plat nommé « $query » sur notre menu';
  }

  @override
  String get closeMenu => 'Fermer le menu';

  @override
  String get openingHours => 'Horaires d\'ouverture';

  @override
  String get sameHoursNote =>
      'La livraison et les réservations suivent les mêmes horaires.';

  @override
  String todaySuffix(Object day) {
    return '$day (aujourd\'hui)';
  }

  @override
  String aboutText(Object hours) {
    return 'Cuisine marocaine, italienne, américaine et asiatique. Commandez en livraison ou réservez votre table, tous les jours de $hours.';
  }

  @override
  String version(Object version) {
    return 'Version $version';
  }

  @override
  String get close => 'Fermer';

  @override
  String get logOutQuestion => 'Se déconnecter ?';

  @override
  String get cartWillBeCleared => 'Votre panier sera vidé.';

  @override
  String get cancel => 'Annuler';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get myCart => 'Mon panier';

  @override
  String get myOrders => 'Mes commandes';

  @override
  String get aboutApp => 'À propos de Gourmet Elite';

  @override
  String get welcomeBackShort => 'Bon retour';

  @override
  String get memberLabel => 'Membre Gourmet Elite';

  @override
  String get openNow => 'Ouvert';

  @override
  String get closedNow => 'Fermé';

  @override
  String closesAt(Object time) {
    return 'Ferme à $time • livraison et tables disponibles';
  }

  @override
  String opensAt(Object time) {
    return 'Ouvre à $time • vous pouvez commander pour plus tard';
  }

  @override
  String get orderNow => 'Commander';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get lightMode => 'Mode clair';

  @override
  String get free => 'Gratuit';

  @override
  String get size => 'Taille';

  @override
  String get chooseOne => 'Choisir 1';

  @override
  String get extras => 'Suppléments';

  @override
  String get optional => 'Facultatif';

  @override
  String get noteForKitchen => 'Note pour la cuisine';

  @override
  String get noteHint => 'Sans oignon, plus de sauce, bien cuit...';

  @override
  String get popular => 'Populaire';

  @override
  String ratings(Object count, Object rating) {
    return '$rating · $count avis';
  }

  @override
  String minutes(Object count) {
    return '$count min';
  }

  @override
  String get included => 'Inclus';

  @override
  String moreFrom(Object category) {
    return 'Plus de cuisine $category';
  }

  @override
  String addToCart(Object price, Object quantity) {
    return 'Ajouter $quantity · $price';
  }

  @override
  String itemRemoved(Object name) {
    return '$name retiré';
  }

  @override
  String get undo => 'ANNULER';

  @override
  String get chooseDeliveryTime => 'Veuillez choisir une heure de livraison';

  @override
  String deliveryTimeUnavailable(Object hours) {
    return 'Cette heure de livraison n\'est plus disponible. Nous livrons de $hours.';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get orderConfirmed => 'Commande confirmée !';

  @override
  String deliveryOn(Object date, Object time) {
    return 'Livraison le $date à $time';
  }

  @override
  String get yourCart => 'Votre panier';

  @override
  String get cartEmpty => 'Votre panier est vide';

  @override
  String get cartEmptyHint =>
      'Ajoutez des plats du menu pour commander une livraison.';

  @override
  String get browseMenu => 'Voir le menu';

  @override
  String get checkout => 'Commande';

  @override
  String homeDelivery(Object items) {
    return 'Livraison à domicile • $items';
  }

  @override
  String get yourOrder => 'Votre commande';

  @override
  String get deliveryTime => 'Heure de livraison';

  @override
  String get deliveryLeadNote =>
      'La préparation de la livraison prend au moins 45 min.';

  @override
  String get deliveryDetails => 'Détails de livraison';

  @override
  String get addressHint => 'Adresse (rue, immeuble, appartement)';

  @override
  String get enterAddress => 'Veuillez saisir votre adresse de livraison';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get notesHint => 'Notes (sans oignons, sonner deux fois...)';

  @override
  String get summary => 'Récapitulatif';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get deliveryFee => 'Frais de livraison';

  @override
  String get total => 'Total';

  @override
  String get chooseDeliveryDateTime =>
      'Choisissez une date et une heure de livraison';

  @override
  String placeOrder(Object price) {
    return 'Commander • $price';
  }

  @override
  String get ordersSubtitle => 'Vos livraisons et réservations';

  @override
  String get noOrdersYet => 'Pas encore de commandes';

  @override
  String get noReservationsYet => 'Pas encore de réservations';

  @override
  String get deliveries => 'Livraisons';

  @override
  String get reservations => 'Réservations';

  @override
  String get couldNotLoadHistory => 'Impossible de charger votre historique';

  @override
  String deliveryWhen(Object when) {
    return 'Livraison • $when';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'En attente',
      'confirmed': 'Confirmée',
      'delivered': 'Livrée',
      'cancelled': 'Annulée',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String seatingName(String seating) {
    String _temp0 = intl.Intl.selectLogic(seating, {
      'Indoor': 'Intérieur',
      'Terrace': 'Terrasse',
      'VIP': 'Salon VIP',
      'other': '$seating',
    });
    return '$_temp0';
  }

  @override
  String guestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get chooseReservationTime =>
      'Veuillez choisir une heure pour votre réservation';

  @override
  String timeUnavailable(Object hours) {
    return 'Cette heure n\'est plus disponible. Nous sommes ouverts de $hours.';
  }

  @override
  String get tableReserved => 'Table réservée !';

  @override
  String dateAt(Object date, Object time) {
    return '$date à $time';
  }

  @override
  String underName(Object name) {
    return 'Au nom de $name';
  }

  @override
  String get bookATableSubtitle => 'Réservez votre place chez Gourmet Elite';

  @override
  String get when => 'Quand';

  @override
  String get tablesLeadNote =>
      'Les tables se réservent au moins 30 min à l\'avance.';

  @override
  String get guests => 'Personnes';

  @override
  String get numberOfGuests => 'Nombre de personnes';

  @override
  String moreThanGuests(Object count) {
    return 'Pour plus de $count personnes, appelez le restaurant.';
  }

  @override
  String get seating => 'Emplacement';

  @override
  String get yourDetails => 'Vos coordonnées';

  @override
  String get specialRequestsHint =>
      'Demandes spéciales (anniversaire, allergies, chaise haute...)';

  @override
  String get chooseDateTime => 'Choisissez une date et une heure';

  @override
  String get confirmReservation => 'Confirmer la réservation';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get personalInfo => 'Informations personnelles';

  @override
  String get name => 'Nom';

  @override
  String get email => 'E-mail';

  @override
  String get phone => 'Téléphone';

  @override
  String get address => 'Adresse';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get guest => 'Invité';

  @override
  String get profilePhoto => 'Photo de profil';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get photoFailed => 'Impossible de charger cette photo';

  @override
  String get notifications => 'Notifications';

  @override
  String get notSet => 'Non renseigné';

  @override
  String get profileUpdated => 'Profil mis à jour';

  @override
  String get yourName => 'Votre nom';

  @override
  String get phoneOptional => 'Téléphone (facultatif)';

  @override
  String get addressOptional => 'Adresse de livraison (facultatif)';

  @override
  String get addressHintShort => 'Rue, immeuble, ville';

  @override
  String get saveChanges => 'Enregistrer';
}
