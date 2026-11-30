class AppConfig {
  AppConfig._();

  /// Alamat API Laravel.
  ///
  /// - Emulator Android : http://10.0.2.2:8000/api
  /// - Simulator iOS    : http://127.0.0.1:8000/api
  /// - HP fisik         : http://IP-KOMPUTER:8000/api  (satu jaringan Wi-Fi)
  ///
  /// Bisa diganti saat menjalankan:
  ///   flutter run --dart-define=API_URL=http://192.168.1.10:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const String appName = 'SiBansos Desa';
}
