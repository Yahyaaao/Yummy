import 'package:flutter_test/flutter_test.dart';

import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/data/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/main.dart';
import 'package:gourmet_elite/pages/splash/splash_page.dart';
import 'package:gourmet_elite/services/user_service.dart';
import 'package:gourmet_elite/utils/validators.dart';
import 'package:gourmet_elite/widgets/gold_widgets.dart';

void main() {
  group('validators', () {
    test('validateEmail', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('   '), isNotNull);
      expect(validateEmail('sara'), isNotNull);
      expect(validateEmail('sara@mail'), isNotNull);
      expect(validateEmail('sara@mail.com'), isNull);
      expect(validateEmail('  sara@mail.com  '), isNull);
    });

    test('validatePhone', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('123'), isNotNull);
      expect(validatePhone('abc12345678'), isNotNull);
      expect(validatePhone('0612345678'), isNull);
      expect(validatePhone('+212 6 12 34 56 78'), isNull);
    });

    test('validateRequired', () {
      expect(validateRequired(null, 'msg'), 'msg');
      expect(validateRequired('  ', 'msg'), 'msg');
      expect(validateRequired('ok', 'msg'), isNull);
    });
  });

  group('UserProfile', () {
    test('initials', () {
      expect(const Profile(name: 'Sara Benali').initials, 'SB');
      expect(const Profile(name: 'sara').initials, 'S');
      expect(const Profile(name: '  ').initials, '?');
    });

    test('signIn guesses the name from the e-mail', () {
      UserProfile.signIn('sara.benali@mail.com');
      expect(UserProfile.current.value.name, 'Sara Benali');
      expect(UserProfile.current.value.email, 'sara.benali@mail.com');
    });
  });

  test('only the edited profile fields are saved', () {
    const before = Profile(name: 'Sara', email: 'sara@mail.com');
    expect(UserService.profileChanges(before, before), isEmpty);
    expect(
      UserService.profileChanges(before, before.copyWith(name: 'Sara B')),
      {'name': 'Sara B'}, // an empty phone or address is not sent
    );
    expect(
      UserService.profileChanges(before, before.copyWith(photo: 'abc')),
      {'photo': 'abc'},
    );
  });

  test('Favorites.toggle adds then removes', () {
    expect(Favorites.contains('Tajine'), isFalse);
    Favorites.toggle('Tajine');
    expect(Favorites.contains('Tajine'), isTrue);
    Favorites.toggle('Tajine');
    expect(Favorites.contains('Tajine'), isFalse);
  });

  testWidgets('app opens on the splash, then the sign-in page', (tester) async {
    await tester.pumpWidget(const MyFirst());
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('GOURMET ELITE'), findsOneWidget);
    expect(find.text('Email Address'), findsNothing);

    await openSignIn(tester);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('empty sign-in shows validation errors', (tester) async {
    await tester.pumpWidget(const MyFirst());
    await openSignIn(tester);

    final signIn = find.text('Sign In');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets("create account: empty form shows errors", (tester) async {
    await tester.pumpWidget(const MyFirst());
    await openSignIn(tester);
    final link = find.text("Create Account");
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.tap(find.text("Create Account"));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text("CREATE ACCOUNT"), findsOneWidget);

    final button = find.widgetWithText(GoldButton, "Create Account");
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text("Please enter your name"), findsOneWidget);
    expect(find.text("Please enter a password"), findsOneWidget);
    expect(find.text("Please accept the terms to continue"), findsOneWidget);
  });

  testWidgets("switching to Arabic translates and flips to right-to-left", (
    tester,
  ) async {
    await tester.pumpWidget(const MyFirst());
    await openSignIn(tester);
    expect(find.text("WELCOME BACK"), findsOneWidget);

    await tester.runAsync(() => LanguageController.change(const Locale("ar")));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text("مرحبًا بعودتك"), findsOneWidget);
    expect(find.text("تسجيل الدخول"), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.text("تسجيل الدخول")),
    );
    expect(direction, TextDirection.rtl);

    // back to English for the other tests
    await tester.runAsync(() => LanguageController.change(const Locale("en")));
    await tester.pump();
  });
}

/// Waits for the splash to finish and the sign-in page to fade in.
Future<void> openSignIn(WidgetTester tester) async {
  await tester.pump(SplashPage.showFor);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}
