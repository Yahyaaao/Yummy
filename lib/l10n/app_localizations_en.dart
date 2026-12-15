// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get appTagline => 'FINE DINING EXPERIENCE';

  @override
  String get welcomeBack => 'WELCOME BACK';

  @override
  String get signInSubtitle => 'Sign in to continue your dining experience';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordInfo =>
      'Enter your email and we\'ll send you a link to reset your password.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get checkYourInbox => 'Check your inbox';

  @override
  String resetLinkSent(Object email) {
    return 'We sent a reset link to\n$email';
  }

  @override
  String get done => 'Done';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get createAccountTitle => 'CREATE ACCOUNT';

  @override
  String get signUpSubtitle => 'Join us for an unforgettable dining experience';

  @override
  String get fullName => 'Full Name';

  @override
  String get passwordHint => 'At least 6 characters';

  @override
  String get enterName => 'Please enter your name';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get enterNewPassword => 'Please enter a password';

  @override
  String get atLeast6 => 'At least 6 characters';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get confirmYourPassword => 'Please confirm your password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get iAgreeTo => 'I agree to the ';

  @override
  String get termsPrivacy => 'Terms & Privacy Policy';

  @override
  String get acceptTerms => 'Please accept the terms to continue';

  @override
  String get orSignUpWith => 'or sign up with';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String continueWith(Object provider) {
    return 'Continue with $provider';
  }

  @override
  String get errWrongCredentials => 'Wrong email or password';

  @override
  String get errEmailInUse => 'An account already exists with this email';

  @override
  String get errInvalidEmail => 'This email address is not valid';

  @override
  String get errWeakPassword => 'This password is too weak';

  @override
  String get errUserDisabled => 'This account has been disabled';

  @override
  String get errTooManyRequests =>
      'Too many attempts. Please wait a moment and try again';

  @override
  String get errNoInternet => 'No internet connection';

  @override
  String get errEmailSignInDisabled => 'Email sign-in is not enabled yet';

  @override
  String get errGoogleFailed => 'Google sign-in failed. Please try again';

  @override
  String get errGeneric => 'Something went wrong. Please try again';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get enterPhone => 'Please enter your phone number';

  @override
  String get enterValidPhone => 'Please enter a valid phone number';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get openEveryDay => 'Open every day ';

  @override
  String get timesOutsideDisabled =>
      'Times outside opening hours are disabled.';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get today => 'Today';

  @override
  String todayDate(Object date) {
    return 'Today, $date';
  }

  @override
  String addedToCart(Object item) {
    return '$item added to cart!';
  }

  @override
  String get viewCart => 'VIEW CART';

  @override
  String results(int count) {
    return 'Results ($count)';
  }

  @override
  String get myFavorites => 'My Favorites';

  @override
  String get popularDishes => 'Popular Dishes';

  @override
  String get bookATable => 'Book a Table';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get tapHeartToSave => 'Tap ♡ on a dish to save it here';

  @override
  String get browseTheMenu => 'Browse the menu';

  @override
  String get noDishesFound => 'No dishes found';

  @override
  String get showFullMenu => 'Show full menu';

  @override
  String get navHome => 'Home';

  @override
  String get navCart => 'Cart';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get viewAll => 'View All';

  @override
  String get favorites => 'Favorites';

  @override
  String get searchHint => 'Discover your favorite dish...';

  @override
  String noDishCalled(Object query) {
    return 'No dish called \"$query\" on our menu';
  }

  @override
  String get closeMenu => 'Close menu';

  @override
  String get openingHours => 'Opening Hours';

  @override
  String get sameHoursNote =>
      'Delivery and reservations follow the same hours.';

  @override
  String todaySuffix(Object day) {
    return '$day (today)';
  }

  @override
  String aboutText(Object hours) {
    return 'Moroccan, Italian, American and Asian cuisine. Order for home delivery or reserve your table, every day from $hours.';
  }

  @override
  String version(Object version) {
    return 'Version $version';
  }

  @override
  String get close => 'Close';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get cartWillBeCleared => 'Your cart will be cleared.';

  @override
  String get cancel => 'Cancel';

  @override
  String get logOut => 'Log Out';

  @override
  String get myCart => 'My Cart';

  @override
  String get myOrders => 'My Orders';

  @override
  String get aboutApp => 'About Gourmet Elite';

  @override
  String get welcomeBackShort => 'Welcome back';

  @override
  String get memberLabel => 'Gourmet Elite member';

  @override
  String get openNow => 'Open now';

  @override
  String get closedNow => 'Closed now';

  @override
  String closesAt(Object time) {
    return 'Closes at $time • delivery & tables available';
  }

  @override
  String opensAt(Object time) {
    return 'Opens at $time • you can still order for later';
  }

  @override
  String get orderNow => 'Order Now';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get free => 'Free';

  @override
  String get size => 'Size';

  @override
  String get chooseOne => 'Choose 1';

  @override
  String get extras => 'Extras';

  @override
  String get optional => 'Optional';

  @override
  String get noteForKitchen => 'Note for the kitchen';

  @override
  String get noteHint => 'No onion, extra sauce, well done...';

  @override
  String get popular => 'Popular';

  @override
  String ratings(Object count, Object rating) {
    return '$rating · $count ratings';
  }

  @override
  String minutes(Object count) {
    return '$count min';
  }

  @override
  String get included => 'Included';

  @override
  String moreFrom(Object category) {
    return 'More from $category';
  }

  @override
  String addToCart(Object price, Object quantity) {
    return 'Add $quantity · $price';
  }

  @override
  String itemRemoved(Object name) {
    return '$name removed';
  }

  @override
  String get undo => 'UNDO';

  @override
  String get chooseDeliveryTime => 'Please choose a delivery time';

  @override
  String deliveryTimeUnavailable(Object hours) {
    return 'That delivery time is no longer available. We deliver $hours.';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get orderConfirmed => 'Order Confirmed!';

  @override
  String deliveryOn(Object date, Object time) {
    return 'Delivery on $date at $time';
  }

  @override
  String get yourCart => 'Your Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptyHint =>
      'Add some dishes from the menu to order a delivery.';

  @override
  String get browseMenu => 'Browse Menu';

  @override
  String get checkout => 'Checkout';

  @override
  String homeDelivery(Object items) {
    return 'Home delivery • $items';
  }

  @override
  String get yourOrder => 'Your Order';

  @override
  String get deliveryTime => 'Delivery Time';

  @override
  String get deliveryLeadNote => 'Delivery needs at least 45 min to prepare.';

  @override
  String get deliveryDetails => 'Delivery Details';

  @override
  String get addressHint => 'Address (street, building, apartment)';

  @override
  String get enterAddress => 'Please enter your delivery address';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get notesHint => 'Notes (no onions, ring the bell twice...)';

  @override
  String get summary => 'Summary';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get deliveryFee => 'Delivery fee';

  @override
  String get total => 'Total';

  @override
  String get chooseDeliveryDateTime => 'Choose a delivery date and time';

  @override
  String placeOrder(Object price) {
    return 'Place Order • $price';
  }

  @override
  String get ordersSubtitle => 'Your deliveries and table bookings';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get noReservationsYet => 'No reservations yet';

  @override
  String get deliveries => 'Deliveries';

  @override
  String get reservations => 'Reservations';

  @override
  String get couldNotLoadHistory => 'Could not load your history';

  @override
  String deliveryWhen(Object when) {
    return 'Delivery • $when';
  }

  @override
  String status(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'Pending',
      'confirmed': 'Confirmed',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String seatingName(String seating) {
    String _temp0 = intl.Intl.selectLogic(seating, {
      'Indoor': 'Indoor',
      'Terrace': 'Terrace',
      'VIP': 'VIP Lounge',
      'other': '$seating',
    });
    return '$_temp0';
  }

  @override
  String guestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return '$_temp0';
  }

  @override
  String get chooseReservationTime =>
      'Please choose a time for your reservation';

  @override
  String timeUnavailable(Object hours) {
    return 'That time is no longer available. We are open $hours.';
  }

  @override
  String get tableReserved => 'Table Reserved!';

  @override
  String dateAt(Object date, Object time) {
    return '$date at $time';
  }

  @override
  String underName(Object name) {
    return 'Under the name $name';
  }

  @override
  String get bookATableSubtitle => 'Reserve your spot at Gourmet Elite';

  @override
  String get when => 'When';

  @override
  String get tablesLeadNote => 'Tables can be booked at least 30 min ahead.';

  @override
  String get guests => 'Guests';

  @override
  String get numberOfGuests => 'Number of guests';

  @override
  String moreThanGuests(Object count) {
    return 'For more than $count guests, please call the restaurant.';
  }

  @override
  String get seating => 'Seating';

  @override
  String get yourDetails => 'Your Details';

  @override
  String get specialRequestsHint =>
      'Special requests (birthday, allergies, high chair...)';

  @override
  String get chooseDateTime => 'Choose a date and time';

  @override
  String get confirmReservation => 'Confirm Reservation';

  @override
  String get myProfile => 'My Profile';

  @override
  String get personalInfo => 'Personal Info';

  @override
  String get name => 'Name';

  @override
  String get email => 'E-mail';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get guest => 'Guest';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoFailed => 'Couldn\'t load this photo';

  @override
  String get notifications => 'Notifications';

  @override
  String get notSet => 'Not set';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get yourName => 'Your name';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get addressOptional => 'Delivery address (optional)';

  @override
  String get addressHintShort => 'Street, building, city';

  @override
  String get saveChanges => 'Save Changes';
}
