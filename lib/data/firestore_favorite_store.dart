import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';

/// Implementasi FavoriteStore di Cloud Firestore per akun:
/// users/{uid}/favorites/{recipeId} (Modul 10, Latihan 3).
class FirestoreFavoriteStore implements FavoriteStore {
  FirestoreFavoriteStore({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>>? _collection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  @override
  Future<List<Favorite>> getAll() async {
    final col = _collection();
    if (col == null) return [];
    final query = col.orderBy('saved_at', descending: true);
    try {
      final snapshot = await query
          .get(const GetOptions(source: Source.serverAndCache))
          .timeout(const Duration(seconds: 4));
      return snapshot.docs.map((doc) => Favorite.fromMap(doc.data())).toList();
    } catch (_) {
      final snapshot = await query.get(const GetOptions(source: Source.cache));
      return snapshot.docs.map((doc) => Favorite.fromMap(doc.data())).toList();
    }
  }

  @override
  Future<void> insert(Favorite favorite) async {
    final col = _collection();
    if (col == null) return;
    await col.doc('${favorite.recipe.id}').set(favorite.toMap());
  }

  @override
  Future<void> delete(int id) async {
    final col = _collection();
    if (col == null) return;
    await col.doc('$id').delete();
  }

  @override
  Future<void> updateNote(int id, String note) async {
    final col = _collection();
    if (col == null) return;
    await col.doc('$id').update({'note': note});
  }

  @override
  Future<void> incrementCooked(int id) async {
    final col = _collection();
    if (col == null) return;
    await col.doc('$id').update({'cooked_count': FieldValue.increment(1)});
  }

  @override
  Future<void> deleteAll() async {
    final col = _collection();
    if (col == null) return;
    final snapshot = await col.get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
