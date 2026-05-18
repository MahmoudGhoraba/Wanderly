import 'package:flutter/material.dart';
import 'package:wanderly/core/l10n/generated/app_localizations.dart';

export 'package:wanderly/core/l10n/generated/app_localizations.dart';

/// Shorthand: `context.l10n.reviews` instead of `AppLocalizations.of(context).reviews`
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
