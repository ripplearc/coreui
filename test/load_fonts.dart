import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Manually loads fonts for golden tests without relying on golden_toolkit.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadMaterialIcons();
  final robotoLoader = FontLoader('Roboto')
    ..addFont(rootBundle.load('test/assets/fonts/Roboto-Regular.ttf'))
    ..addFont(rootBundle.load('test/assets/fonts/Roboto-Medium.ttf'))
    ..addFont(rootBundle.load('test/assets/fonts/Roboto-Bold.ttf'));

  await Future.wait([
    robotoLoader.load(),
  ]);
}

/// Loads the package's Roboto, the family `CoreTheme` asks for, so text
/// widths are a phone's and not those of the test font's square glyphs.
Future<void> loadPackageRoboto() async {
  final roboto = FontLoader('packages/ripplearc_coreui/Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(rootBundle.load('test/assets/fonts/Roboto-$weight.ttf'));
  }
  await roboto.load();
}

Future<void> loadMaterialIcons() async {
  try {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await iconLoader.load();
  } catch (e) {
    // Fallback to empty font to prevent crashes
    final fallbackLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(Uint8List(0).buffer)));
    await fallbackLoader.load();
  }
}
