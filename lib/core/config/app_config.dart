class AppConfig {
  const AppConfig._();

  static const String stockApiBaseUrl = String.fromEnvironment(
    'STOCK_API_BASE_URL',
    defaultValue: 'https://query1.finance.yahoo.com',
  );

  static const String sustainabilityApiBaseUrl = String.fromEnvironment(
    'SUSTAINABILITY_API_BASE_URL',
    defaultValue: '',
  );

  static const String sustainabilityApiKey = String.fromEnvironment(
    'SUSTAINABILITY_API_KEY',
    defaultValue: '',
  );

  static const String sustainabilityApiPath = String.fromEnvironment(
    'SUSTAINABILITY_API_PATH',
    defaultValue: '/api/v1/companies/{symbol}',
  );

  static bool get hasSustainabilityApi =>
      sustainabilityApiBaseUrl.isNotEmpty && sustainabilityApiKey.isNotEmpty;
}
