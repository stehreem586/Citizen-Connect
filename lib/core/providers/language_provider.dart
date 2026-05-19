import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Using NotifierProvider (Riverpod 2.0+)
final languageProvider = NotifierProvider<LanguageNotifier, Locale>(LanguageNotifier.new);

class LanguageNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    return const Locale('en');
  }

  void toggleLanguage() {
    state = state.languageCode == 'en' ? const Locale('ur') : const Locale('en');
  }

  void setLanguage(Locale locale) {
    state = locale;
  }
}
