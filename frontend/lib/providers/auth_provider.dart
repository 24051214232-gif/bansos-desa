import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  static const String _tokenKey = 'auth_token';

  final ApiClient _api = ApiClient.instance;

  Map<String, dynamic>? user;
  bool initializing = true;
  bool loading = false;

  bool get isLoggedIn => user != null;
  bool get isAdmin => user?['role'] == 'admin';
  String get name => (user?['name'] ?? '').toString();
  String get email => (user?['email'] ?? '').toString();
  String? get fotoUrl => user?['foto_url']?.toString();

  /// Dipanggil sekali saat aplikasi dibuka: pulihkan sesi dari token tersimpan.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tokenKey);
    if (saved != null) {
      _api.token = saved;
      try {
        final res = await _api.get('/me');
        user = Map<String, dynamic>.from(res['data'] as Map);
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          await _clearSession();
        }
      }
    }
    initializing = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) {
    return _authenticate('/login', {'email': email, 'password': password});
  }

  Future<void> register({
    required String name,
    required String email,
    required String noHp,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authenticate('/register', {
      'name': name,
      'email': email,
      'no_hp': noHp,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<void> _authenticate(String path, Map<String, dynamic> body) async {
    loading = true;
    notifyListeners();
    try {
      final res = await _api.post(path, body);
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'].toString();
      _api.token = token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      user = Map<String, dynamic>.from(data['user'] as Map);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Unggah foto profil baru lalu perbarui data pengguna.
  Future<void> ubahFoto(List<int> bytes, String filename) async {
    final res = await _api.postFile('/foto-profil', 'foto', bytes, filename);
    user = Map<String, dynamic>.from(res['data'] as Map);
    notifyListeners();
  }

  Future<void> hapusFoto() async {
    final res = await _api.delete('/foto-profil');
    user = Map<String, dynamic>.from(res['data'] as Map);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } catch (_) {
      // Token sudah tidak valid atau offline: tetap keluarkan pengguna.
    }
    await _clearSession();
    notifyListeners();
  }

  Future<void> _clearSession() async {
    _api.token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
