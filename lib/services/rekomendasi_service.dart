import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Materi yang ditambahkan pengguna ke "Rekomendasi untukmu" di beranda.
class Rekomendasi {
  final String id; // sama dengan ID dokumen di koleksi `materi`
  final String judul;
  final String deskripsi;
  final String isi;
  final DateTime? createdAt;

  const Rekomendasi({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.isi,
    this.createdAt,
  });

  factory Rekomendasi.fromMap(String id, Map<String, dynamic> data) {
    final ts = data['createdAt'];
    return Rekomendasi(
      id: id,
      judul: (data['judul'] ?? '').toString(),
      deskripsi: (data['deskripsi'] ?? '').toString(),
      isi: (data['isi'] ?? '').toString(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}

/// Menyimpan di: users/{uid}/rekomendasi/{idMateri}
class RekomendasiService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? _col() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('rekomendasi');
  }

  /// Daftar rekomendasi, yang terbaru ditambahkan tampil paling atas.
  Stream<List<Rekomendasi>> getAll() {
    final col = _col();
    if (col == null) return Stream.value(<Rekomendasi>[]);
    return col.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => Rekomendasi.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final ca = a.createdAt ?? DateTime.now();
        final cb = b.createdAt ?? DateTime.now();
        return cb.compareTo(ca);
      });
      return list;
    });
  }

  Future<void> tambah({
    required String id,
    required String judul,
    required String deskripsi,
    required String isi,
  }) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).set({
      'judul': judul,
      'deskripsi': deskripsi,
      'isi': isi,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Mengembalikan rekomendasi yang baru dihapus (fitur "Urungkan").
  Future<void> pulihkan(List<Rekomendasi> daftar) async {
    final col = _col();
    if (col == null || daftar.isEmpty) return;
    final batch = _db.batch();
    for (final r in daftar) {
      final tgl = r.createdAt;
      batch.set(col.doc(r.id), {
        'judul': r.judul,
        'deskripsi': r.deskripsi,
        'isi': r.isi,
        'createdAt':
            tgl != null ? Timestamp.fromDate(tgl) : FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> hapus(String id) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).delete();
  }

  /// Menghapus semua rekomendasi. Mengembalikan jumlah yang dihapus.
  Future<int> hapusSemua() async {
    final col = _col();
    if (col == null) return 0;
    final snap = await col.get();
    if (snap.docs.isEmpty) return 0;
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
    return snap.docs.length;
  }
}