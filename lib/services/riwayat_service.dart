import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/riwayat_model.dart';

/// Menyimpan & membaca riwayat kuis di: users/{uid}/riwayat/{auto-id}
class RiwayatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? _col() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('riwayat');
  }

  Future<void> simpan({
    required String quizId,
    required String quizTitle,
    required int score,
    required int total,
  }) async {
    final col = _col();
    if (col == null) return;
    await col.add({
      'quizId': quizId,
      'quizTitle': quizTitle,
      'score': score,
      'total': total,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<RiwayatModel>> getRiwayat() {
    final col = _col();
    if (col == null) return Stream.value(<RiwayatModel>[]);
    return col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map((d) => RiwayatModel.fromMap(d.id, d.data()))
                  .toList(),
        );
  }

  /// Mengembalikan satu riwayat yang baru dihapus (fitur "Urungkan").
  Future<void> pulihkan(RiwayatModel r) async {
    final col = _col();
    if (col == null) return;
    final tgl = r.createdAt;
    await col.doc(r.id).set({
      'quizId': r.quizId,
      'quizTitle': r.quizTitle,
      'score': r.score,
      'total': r.total,
      'createdAt':
          tgl != null ? Timestamp.fromDate(tgl) : FieldValue.serverTimestamp(),
    });
  }

  /// Menghapus satu riwayat.
  Future<void> hapus(String id) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).delete();
  }

  /// Menghapus seluruh riwayat. Mengembalikan jumlah yang dihapus.
  Future<int> hapusSemua() async {
    final col = _col();
    if (col == null) return 0;
    var total = 0;
    while (true) {
      final snap = await col.limit(400).get();
      if (snap.docs.isEmpty) break;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
      total += snap.docs.length;
    }
    return total;
  }

  /// Menghapus riwayat yang lebih lama dari [batas]. Mengembalikan jumlah yang dihapus.
  Future<int> hapusSebelum(DateTime batas) async {
    final col = _col();
    if (col == null) return 0;
    var total = 0;
    while (true) {
      final snap =
          await col
              .where('createdAt', isLessThan: Timestamp.fromDate(batas))
              .limit(400)
              .get();
      if (snap.docs.isEmpty) break;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
      total += snap.docs.length;
    }
    return total;
  }
}