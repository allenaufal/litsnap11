/// Jawaban pengguna untuk satu soal, dipakai di layar pembahasan.
class JawabanKuis {
  final String soal;
  final List<String> pilihan;
  final int kunci;
  final int dipilih;

  const JawabanKuis({
    required this.soal,
    required this.pilihan,
    required this.kunci,
    required this.dipilih,
  });

  bool get benar => kunci == dipilih;
}
