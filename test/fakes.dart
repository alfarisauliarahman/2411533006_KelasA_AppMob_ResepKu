import 'dart:async';
import 'dart:convert';

import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/auth_service.dart';

import 'fixtures.dart';

/// FavoriteStore di memori: pengganti SQLite pada widget test.
class MemoryFavoriteStore implements FavoriteStore {
  MemoryFavoriteStore([List<Favorite> initial = const []])
    : _rows = [...initial];

  final List<Favorite> _rows;

  @override
  Future<List<Favorite>> getAll() async {
    // Salinan baru, terbaru di atas (sama seperti query di FavoriteDatabase)
    return [..._rows]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  @override
  Future<void> insert(Favorite favorite) async {
    _rows.removeWhere((f) => f.recipe.id == favorite.recipe.id);
    _rows.add(favorite);
  }

  @override
  Future<void> updateNote(int id, String note) async {
    final index = _rows.indexWhere((f) => f.recipe.id == id);
    if (index >= 0) _rows[index] = _rows[index].copyWith(note: note);
  }

  @override
  Future<void> incrementCooked(int id) async {
    final index = _rows.indexWhere((f) => f.recipe.id == id);
    if (index >= 0) {
      _rows[index] = _rows[index].copyWith(
        cookedCount: _rows[index].cookedCount + 1,
      );
    }
  }

  @override
  Future<void> deleteAll() async => _rows.clear();

  @override
  Future<void> delete(int id) async {
    _rows.removeWhere((f) => f.recipe.id == id);
  }
}

/// Favorit contoh: resep pertama di fixtures.dart (Classic Margherita Pizza).
Favorite sampleFavorite({String note = ''}) {
  final json =
      (jsonDecode(recipesJson)['recipes'] as List).first
          as Map<String, dynamic>;
  return Favorite(
    recipe: Recipe.fromJson(json),
    savedAt: DateTime(2026, 10, 1),
    note: note,
  );
}

/// AuthService tiruan: tanpa Firebase. Password yang benar hanya [password].
class FakeAuthService implements AuthService {
  FakeAuthService({String? signedInAs, this.password = 'rahasia123'})
    : _email = signedInAs;

  final String password;
  final _changes = StreamController<String?>.broadcast();
  String? _email;
  String? lastResetEmail;

  @override
  Stream<String?> authStateChanges() async* {
    yield _email; // status saat ini dikirim lebih dulu, seperti Firebase
    yield* _changes.stream;
  }

  @override
  String? get currentEmail => _email;

  void _set(String? email) {
    _email = email;
    _changes.add(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (password != this.password) {
      throw AuthException('Email atau password salah.');
    }
    _set(email);
  }

  @override
  Future<void> register(String email, String password) async => _set(email);

  @override
  Future<void> sendPasswordReset(String email) async {
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async => _set(null);
}
