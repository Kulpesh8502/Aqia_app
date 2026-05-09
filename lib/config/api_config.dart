import 'keys.dart' as keys;

/// API configuration. Set your key in lib/config/keys.dart or use:
/// flutter run --dart-define=OPENAI_API_KEY=sk-...
class ApiConfig {
  static String get openAiApiKey {
    const fromEnv = String.fromEnvironment(
      'OPENAI_API_KEY',
      defaultValue: '',
    );
    if (fromEnv.isNotEmpty) return fromEnv;
    return keys.openAiApiKey;
  }

  static bool get hasOpenAiKey => openAiApiKey.isNotEmpty;
}
