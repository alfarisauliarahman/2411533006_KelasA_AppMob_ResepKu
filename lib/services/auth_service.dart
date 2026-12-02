import 'package:firebase_auth/firebase_auth.dart';

/// Kontrak autentikasi. Widget hanya mengenal kontrak ini, sehingga
/// widget test dapat memakai FakeAuthService tanpa Firebase.
abstract interface class AuthService {
  /// Mengirim email user setiap kali status login berubah (null = belum login).
  Stream<String?> authStateChanges();

  /// Email user yang sedang login, atau null.
  String? get currentEmail;

  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

/// Error autentikasi dengan pesan yang siap ditampilkan kepada user.
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Implementasi AuthService dengan Firebase Authentication (email/password).
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.email);

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageFor(e.code));
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      // Setelah akun dibuat, Firebase otomatis menganggap user sudah login
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageFor(e.code));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageFor(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Kode error Firebase -> pesan untuk user.
  static String messageFor(String code) {
    return switch (code) {
      'invalid-email' => 'Format email tidak valid.',
      // Firebase versi baru menyamarkan "email tidak terdaftar" dan
      // "password salah" menjadi invalid-credential (lebih aman)
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Email atau password salah.',
      'user-disabled' => 'Akun ini dinonaktifkan.',
      'operation-not-allowed' =>
        'Login email/password belum diaktifkan di Firebase Console.',
      'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
      'weak-password' => 'Password terlalu lemah (minimal 6 karakter).',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
      'network-request-failed' => 'Tidak ada koneksi internet.',
      _ => 'Terjadi kesalahan ($code).',
    };
  }
}
