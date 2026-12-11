import 'package:capiz_connect/core/localization/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('English and Filipino strings are available', () {
    const english = AppLocalizations(Locale('en'));
    const filipino = AppLocalizations(Locale('fil'));

    expect(english.text('home'), 'Home');
    expect(filipino.text('community'), 'Komunidad');
    expect(filipino.text('missingKey'), 'missingKey');
  });

  test('Delegate supports only configured app locales', () async {
    expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
    expect(AppLocalizations.delegate.isSupported(const Locale('fil')), isTrue);
    expect(AppLocalizations.delegate.isSupported(const Locale('ja')), isFalse);

    final localized = await AppLocalizations.delegate.load(const Locale('fil'));
    expect(localized.text('close'), 'Isara');
  });
}
