import 'package:flutter/widgets.dart';
import 'package:game_black/l10n/gen/app_localizations.dart';

export 'package:game_black/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
