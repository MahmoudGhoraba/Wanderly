import 'package:flutter/material.dart';
import 'package:wanderly/core/l10n/generated/app_localizations.dart';

export 'package:wanderly/core/l10n/generated/app_localizations.dart';

/// Shorthand: `context.l10n.reviews` instead of `AppLocalizations.of(context).reviews`
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension CategoryL10n on AppLocalizations {
  String translateCategory(String category) {
    switch (category) {
      case 'All': return this.all;
      case 'Outdoor': return this.outdoor;
      case 'Parks': return this.parks;
      case 'Historic': return this.historic;
      case 'Museums': return this.museums;
      case 'Food': return this.food;
      case 'Cafes': return this.cafes;
      case 'Restaurants': return this.restaurants;
      case 'Shopping': return this.shopping;
      case 'Beaches': return this.beaches;
      case 'Nature': return this.nature;
      case 'Landmarks': return this.landmarks;
      case 'Viewpoints': return this.viewpoints;
      case 'Adventure': return this.adventure;
      case 'Family': return this.family;
      default: return category;
    }
  }
}
