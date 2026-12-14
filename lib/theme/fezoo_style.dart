import 'package:material_ui/material_ui.dart';

abstract final class Stationery {
  static const cover = 'cover.webp';
  static const palace = 'palace.webp';
  static const letter = 'letter.webp';
  static const garden = 'garden.webp';

  static const cocoa = Color(0xff3c2922);
  static const ivory = Color(0xfffff2df);
  static const gold = Color(0xffe8c697);
  static const ink = Color(0xff39261e);
  static const script = TextStyle(fontFamily: 'GreatVibes', height: 1.24);
  static const arabic = TextStyle(fontFamily: 'Amiri', height: 1.5);
  static const caption = TextStyle(
    fontFamily: 'Montserrat',
    letterSpacing: 2.2,
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    fontFamily: 'CormorantGaramond',
    fontSize: 21,
    height: 1.28,
    fontWeight: FontWeight.w500,
    color: ivory,
  );

  static final theme = ThemeData(
    scaffoldBackgroundColor: cocoa,
    fontFamily: body.fontFamily,
    colorScheme: ColorScheme.fromSeed(seedColor: cocoa),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        foregroundColor: ivory,
        side: const BorderSide(color: gold),
        textStyle: caption.copyWith(letterSpacing: 1.5),
      ),
    ),
  );
}
