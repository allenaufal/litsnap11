import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/rekomendasi_service.dart';
import 'materi_detail_screen.dart';

class MateriListScreen extends StatefulWidget {
  const MateriListScreen({super.key});

  @override
  State<MateriListScreen> createState() => _MateriListScreenState();
}

class _MateriListScreenState extends State<MateriListScreen> {
  final RekomendasiService _service = RekomendasiService();
  StreamSubscription<List<Rekomendasi>>? _sub;
  Set<String> _ids = {};

  @override
  void initState() {
    super.initState();
    // Memantau materi mana saja yang sudah ada di "Rekomendasi untukmu".
    _sub = _service.getAll().listen((list) {
      if (!mounted) return;
      setState(() => _ids = list.map((e) => e.id).toSet());
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _toggle(String id, Map<String, dynamic> data) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_ids.contains(id)) {
        await _service.hapus(id);
        messenger.showSnackBar(
          const SnackBar(content: Text('Dihapus dari Rekomendasi untukmu')),
        );
      } else {
        await _service.tambah(
          id: id,
          judul: (data['judul'] ?? '').toString(),
          deskripsi: (data['deskripsi'] ?? '').toString(),
          isi: (data['isi'] ?? '').toString(),
        );
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Ditambahkan ke Rekomendasi untukmu di beranda'),
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "Daftar Materi",
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('materi').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat materi.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Text(
                'Belum ada materi.',
                style: GoogleFonts.montserrat(color: Colors.black54),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              return _materiCard(
                title: data["judul"] ?? "Tanpa Judul",
                ditambahkan: _ids.contains(doc.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => MateriDetailScreen(
                            title: data["judul"] ?? "",
                            desc: data["deskripsi"] ?? "",
                            isi: data["isi"] ?? "",
                          ),
                    ),
                  );
                },
                onToggle: () => _toggle(doc.id, data),
              );
            },
          );
        },
      ),
    );
  }

  Widget _materiCard({
    required String title,
    required bool ditambahkan,
    required VoidCallback onTap,
    required VoidCallback onToggle,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.fromLTRB(18, 10, 6, 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF7B61FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip:
                  ditambahkan
                      ? 'Hapus dari Rekomendasi untukmu'
                      : 'Tambahkan ke Rekomendasi untukmu',
              icon: Icon(
                ditambahkan ? Icons.bookmark_added : Icons.bookmark_add_outlined,
                color: Colors.white,
              ),
              onPressed: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}