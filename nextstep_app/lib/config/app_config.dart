class AppConfig {
  static const appName = 'NextStep';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://painzoonfitness.rf.gd',
  );
}
