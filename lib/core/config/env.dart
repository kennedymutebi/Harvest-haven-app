class Env {
  Env._();

  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.example.com/api', // replace when the API is ready
  );

  /// true = fake data, no backend needed
  static const useFakeApi =
      bool.fromEnvironment('USE_FAKE_API', defaultValue: true);
}