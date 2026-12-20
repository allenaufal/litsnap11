import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Pilihan mata pelajaran untuk materi yang disarankan.
const List<String> daftarMapel = [
  'PKn',
  'Kimia',
  'Fisika',
  'Biologi',
  'Sejarah',
  'Matematika',
  'Bahasa Indonesia',
  'Bahasa Inggris',
  'Lainnya',
];

/// Menebak mata pelajaran dari judul materi.
String tebakMapel(String judul) {
  final j = judul.toLowerCase();
  const kata = <String, String>{
    'pkn': 'PKn',
    'kimia': 'Kimia',
    'fisika': 'Fisika',
    'biologi': 'Biologi',
    'sejarah': 'Sejarah',
    'matematika': 'Matematika',
    'bahasa indonesia': 'Bahasa Indonesia',
    'inggris': 'Bahasa Inggris',
  };
  for (final e in kata.entries) {
    if (j.contains(e.key)) return e.value;
  }
  return 'Lainnya';
}

/// Contoh: 21 Des 2026
String formatTanggal(DateTime d) {
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final l = d.toLocal();
  return '${l.day} ${bulan[l.month - 1]} ${l.year}';
}

/// Selisih hari dari hari ini ke tanggal (0 = hari ini, 1 = besok, negatif = lewat).
int selisihHari(DateTime tgl) {
  final now = DateTime.now();
  final hariIni = DateTime(now.year, now.month, now.day);
  final target = DateTime(tgl.year, tgl.month, tgl.day);
  return target.difference(hariIni).inDays;
}

String labelSisa(int d) {
  if (d < 0) return 'Sudah lewat';
  if (d == 0) return 'Hari ini';
  if (d == 1) return 'Besok';
  return '$d hari lagi';
}

/// Satu materi yang disarankan / harus dipelajari.
class MateriDisarankan {
  final String id;
  final String judul;
  final String mapel;
  final String isi;
  final DateTime? tanggalUjian;
  final bool selesai;
  final DateTime? createdAt;

  const MateriDisarankan({
    required this.id,
    required this.judul,
    required this.mapel,
    required this.isi,
    this.tanggalUjian,
    this.selesai = false,
    this.createdAt,
  });

  MateriDisarankan copyWith({bool? selesai}) {
    return MateriDisarankan(
      id: id,
      judul: judul,
      mapel: mapel,
      isi: isi,
      tanggalUjian: tanggalUjian,
      selesai: selesai ?? this.selesai,
      createdAt: createdAt,
    );
  }

  factory MateriDisarankan.fromMap(String id, Map<String, dynamic> data) {
    DateTime? tgl(dynamic v) => v is Timestamp ? v.toDate() : null;
    return MateriDisarankan(
      id: id,
      judul: (data['judul'] ?? '').toString(),
      mapel: (data['mapel'] ?? 'Lainnya').toString(),
      isi: (data['isi'] ?? '').toString(),
      tanggalUjian: tgl(data['tanggalUjian']),
      selesai: data['selesai'] == true,
      createdAt: tgl(data['createdAt']),
    );
  }
}

/// Menyimpan di: users/{uid}/materi_disarankan/{auto-id}
class MateriDisarankanService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? _col() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('materi_disarankan');
  }

  /// Urutan: yang belum selesai dulu, lalu ujian terdekat, lalu yang terbaru.
  static int _urut(MateriDisarankan a, MateriDisarankan b) {
    if (a.selesai != b.selesai) return a.selesai ? 1 : -1;
    final ta = a.tanggalUjian;
    final tb = b.tanggalUjian;
    if (ta != null && tb != null) {
      final c = ta.compareTo(tb);
      if (c != 0) return c;
    } else if (ta != null) {
      return -1;
    } else if (tb != null) {
      return 1;
    }
    final ca = a.createdAt ?? DateTime.now();
    final cb = b.createdAt ?? DateTime.now();
    return cb.compareTo(ca);
  }

  Stream<List<MateriDisarankan>> getAll() {
    final col = _col();
    if (col == null) return Stream.value(<MateriDisarankan>[]);
    return col.snapshots().map((snap) {
      final list =
          snap.docs
              .map((d) => MateriDisarankan.fromMap(d.id, d.data()))
              .toList();
      list.sort(_urut);
      return list;
    });
  }

  Future<MateriDisarankan?> getById(String id) async {
    final col = _col();
    if (col == null) return null;
    final doc = await col.doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return MateriDisarankan.fromMap(doc.id, data);
  }

  Future<void> tambah({
    required String judul,
    required String mapel,
    required String isi,
    DateTime? tanggalUjian,
  }) async {
    final col = _col();
    if (col == null) return;
    await col.add({
      'judul': judul,
      'mapel': mapel,
      'isi': isi,
      'selesai': false,
      'createdAt': FieldValue.serverTimestamp(),
      if (tanggalUjian != null) 'tanggalUjian': Timestamp.fromDate(tanggalUjian),
    });
  }

  /// Menambahkan materi dari daftar materi umum. Mengembalikan false bila sudah ada.
  Future<bool> tambahDariMateri({
    required String judul,
    required String isi,
  }) async {
    final col = _col();
    if (col == null) return false;
    final ada = await col.where('judul', isEqualTo: judul).limit(1).get();
    if (ada.docs.isNotEmpty) return false;
    await tambah(judul: judul, mapel: tebakMapel(judul), isi: isi);
    return true;
  }

  Future<void> ubah(
    String id, {
    required String judul,
    required String mapel,
    required String isi,
    DateTime? tanggalUjian,
  }) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).update({
      'judul': judul,
      'mapel': mapel,
      'isi': isi,
      'tanggalUjian':
          tanggalUjian == null
              ? FieldValue.delete()
              : Timestamp.fromDate(tanggalUjian),
    });
  }

  Future<void> setSelesai(String id, bool selesai) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).update({'selesai': selesai});
  }

  Future<void> hapus(String id) async {
    final col = _col();
    if (col == null) return;
    await col.doc(id).delete();
  }

  /// Menghapus semua materi yang sudah ditandai selesai dipelajari.
  Future<int> hapusSelesai() async {
    final col = _col();
    if (col == null) return 0;
    final snap = await col.where('selesai', isEqualTo: true).get();
    if (snap.docs.isEmpty) return 0;
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
    return snap.docs.length;
  }
}