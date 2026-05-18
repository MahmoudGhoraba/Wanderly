import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';

part 'locale_provider.g.dart';

/// Supported app languages. Add more as needed.
class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.label,
    required this.flag,
  });

  final String code;  // BCP-47 / ISO 639-1
  final String label;
  final String flag;

  Locale get locale => Locale(code);
}

const kSupportedLanguages = <SupportedLanguage>[
  SupportedLanguage(code: 'en', label: 'English', flag: '🇬🇧'),
  SupportedLanguage(code: 'ar', label: 'العربية', flag: '🇸🇦'),
  SupportedLanguage(code: 'fr', label: 'Français', flag: '🇫🇷'),
  SupportedLanguage(code: 'de', label: 'Deutsch', flag: '🇩🇪'),
  SupportedLanguage(code: 'es', label: 'Español', flag: '🇪🇸'),
  SupportedLanguage(code: 'tr', label: 'Türkçe', flag: '🇹🇷'),
];

SupportedLanguage? languageByCode(String code) {
  try {
    return kSupportedLanguages.firstWhere((l) => l.code == code);
  } catch (_) {
    return null;
  }
}

/// Watches the logged-in user's [preferredLanguage] and exposes a [Locale].
/// Returns null to use the system locale.
@Riverpod(keepAlive: true)
Locale? appLocale(AppLocaleRef ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  final code = user?.preferredLanguage ?? '';
  if (code.isEmpty) return null;
  return Locale(code);
}
