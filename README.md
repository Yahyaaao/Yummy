<p align="center">
  <img src="assets/logo/logo.png" width="140" alt="Gourmet Elite logo">
</p>

<h1 align="center">Gourmet Elite</h1>

<p align="center">
  A restaurant app built with Flutter and Firebase: browse the menu, order a delivery and book a table, in English, French and Arabic.
</p>

## Features

- **Accounts:** email and password or Google sign-in, password reset by email, and a session that stays open between launches
- **Menu:** 20 dishes in 5 categories, with search, favorites and a promotions carousel
- **Ordering:** sizes, extras and a note for the kitchen, then a cart and checkout with a delivery time
- **Table booking:** date, time, number of guests and seating area
- **Opening hours:** orders and bookings can only be made for times when the restaurant is open
- **History:** past orders and bookings, updated live from Firestore
- **Profile:** name, phone and address saved to the user's account
- **Three languages:** English, French and Arabic, with a full right-to-left layout in Arabic
- **Dark and light mode**

## Built with

| Purpose | Tools |
| --- | --- |
| App | Flutter, Dart |
| Accounts | Firebase Authentication, `google_sign_in` |
| Database | Cloud Firestore |
| Translations | `flutter_localizations`, `intl` |
| Saved settings | `shared_preferences` |
| Interface | `google_fonts` (bundled fonts), `carousel_slider` |

## Project structure

```
lib/
├── data/       menu, dish options, favorites and profile state
├── l10n/       translations (.arb files) and language switching
├── models/     Dish, CartItem, DishOption, Promo
├── pages/      one folder per screen: splash, auth, home, dish, order, booking, profile
├── services/   Firebase: sign-in, user data, orders and bookings
├── theme/      colors, dark and light mode
├── utils/      validation, opening hours, formatting
└── widgets/    widgets shared between screens
```

Each user's data is stored under their own document:

```
users/{uid}                     profile and favorites
users/{uid}/orders/{id}         deliveries
users/{uid}/reservations/{id}   table bookings
```

The rules in [`firestore.rules`](firestore.rules) only let signed-in users read and write their own data.

## Run it

You need the Flutter SDK (Dart 3.11 or later) and an Android device or emulator.

```bash
git clone https://github.com/Yahyaaao/Yummy.git
cd Yummy
flutter pub get
flutter run
```

Google sign-in only works in builds signed with a key registered in the Firebase project. To use it in your own copy:

1. Create a Firebase project and turn on Email/Password and Google sign-in.
2. Create a Firestore database.
3. Add your debug key's SHA-1 fingerprint to the Android app in Firebase.
4. Run `flutterfire configure`.
5. Deploy the rules with `firebase deploy --only firestore:rules`.

## Tests

```bash
flutter test
```

The tests cover form validation, the profile and favorites logic, the sign-in and sign-up forms, and switching to Arabic.

## Current limits

- This is a learning project. There is no online payment, and orders are not sent to a real restaurant.
- The menu is stored in the app, not in the database.
- It is set up for Android. The iOS version has not been configured or tested.

## Font licenses

Poppins and Playfair Display are used under the SIL Open Font License. The license texts are in [`assets/fonts`](assets/fonts).
