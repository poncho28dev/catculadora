/// Preferencia de idioma persistida localmente (Dart puro, sin imports de Flutter).
enum AppLanguagePreference {
  system(localeCode: null, nativeLabel: 'Sistema'),
  es(localeCode: 'es', nativeLabel: 'Español'),
  en(localeCode: 'en', nativeLabel: 'English'),
  pt(localeCode: 'pt', nativeLabel: 'Português'),
  fr(localeCode: 'fr', nativeLabel: 'Français'),
  ja(localeCode: 'ja', nativeLabel: '日本語');

  const AppLanguagePreference({
    required this.localeCode,
    required this.nativeLabel,
  });

  /// Código ISO 639-1 (`es`, `en`, `pt`, `fr`, `ja`) o `null` para seguir el SO.
  final String? localeCode;

  /// Nombre nativo del idioma para reconocimiento inmediato en cualquier idioma.
  final String nativeLabel;
}
