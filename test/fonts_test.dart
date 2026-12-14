import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Downloads are off, so this fails if a font file is missing in assets/fonts.
  test('every font the app uses is bundled', () async {
    GoogleFonts.config.allowRuntimeFetching = false;

    for (final weight in [
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) {
      GoogleFonts.poppins(fontWeight: weight);
    }
    GoogleFonts.poppins(
      fontWeight: FontWeight.w500,
      fontStyle: FontStyle.italic,
    );
    for (final weight in [FontWeight.w400, FontWeight.w600, FontWeight.w700]) {
      GoogleFonts.playfairDisplay(fontWeight: weight);
    }

    await GoogleFonts.pendingFonts();
  });
}
