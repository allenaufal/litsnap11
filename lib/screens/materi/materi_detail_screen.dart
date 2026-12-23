import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ai/tanya_ai_screen.dart';

class MateriDetailScreen extends StatelessWidget {
  final String title;
  final String desc;
  final String isi;

  const MateriDetailScreen({
    super.key,
    required this.title,
    required this.desc,
    required this.isi,
  });

  void _bukaAi(BuildContext context, {String? awal}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => TanyaAiScreen(
              judulMateri: title,
              isiMateri: isi,
              pertanyaanAwal: awal,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            color: const Color(0xFF4A90E2),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF4A90E2)),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton:
          isi.isEmpty
              ? null
              : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton.extended(
                    heroTag: 'rangkum',
                    onPressed:
                        () => _bukaAi(context, awal: 'Rangkum materi ini'),
                    icon: const Icon(Icons.summarize),
                    label: const Text('Rangkum'),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton.extended(
                    heroTag: 'tanya',
                    onPressed: () => _bukaAi(context),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Tanya AI'),
                  ),
                ],
              ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: SingleChildScrollView(
            // Ruang agar tombol AI tidak menutupi isi.
            padding: const EdgeInsets.only(bottom: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A90E2),
                  ),
                ),
                const SizedBox(height: 10),

                Text(
                  desc,
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  "Penjelasan:",
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  isi.isNotEmpty ? isi : "Belum ada isi materi.",
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7B61FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return DraggableScrollableSheet(
                            initialChildSize: 0.95,
                            maxChildSize: 0.95,
                            minChildSize: 0.95,
                            builder: (context, scrollController) {
                              return Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(25),
                                  ),
                                ),
                                child: SingleChildScrollView(
                                  controller: scrollController,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF4A90E2),
                                        ),
                                      ),
                                      const SizedBox(height: 15),

                                      Text(
                                        isi.isNotEmpty
                                            ? isi
                                            : "Belum ada isi materi.",
                                        style: GoogleFonts.montserrat(
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                    child: Text(
                      "Selengkapnya",
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
