// Unit test pemetaan kode error Firebase menjadi pesan untuk user.
import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/services/auth_service.dart';

void main() {
  test('kredensial salah tidak membocorkan apakah email terdaftar', () {
    const expected = 'Email atau password salah.';
    expect(FirebaseAuthService.messageFor('invalid-credential'), expected);
    expect(FirebaseAuthService.messageFor('wrong-password'), expected);
    expect(FirebaseAuthService.messageFor('user-not-found'), expected);
  });

  test('kode lain mendapat pesan masing-masing', () {
    expect(
      FirebaseAuthService.messageFor('email-already-in-use'),
      contains('sudah terdaftar'),
    );
    expect(
      FirebaseAuthService.messageFor('weak-password'),
      contains('minimal 6'),
    );
    expect(
      FirebaseAuthService.messageFor('network-request-failed'),
      'Tidak ada koneksi internet.',
    );
  });

  test('kode yang tidak dikenal tetap menghasilkan pesan', () {
    expect(
      FirebaseAuthService.messageFor('kode-baru'),
      'Terjadi kesalahan (kode-baru).',
    );
  });
}
