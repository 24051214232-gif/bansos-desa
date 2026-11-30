import 'package:flutter_test/flutter_test.dart';
import 'package:sibansos_desa/services/api_client.dart';

void main() {
  test('ApiException menyimpan pesan dan kode status', () {
    final e = ApiException('Email atau password salah.', statusCode: 401);
    expect(e.toString(), 'Email atau password salah.');
    expect(e.statusCode, 401);
  });
}
