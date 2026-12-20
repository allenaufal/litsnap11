class Materi {
  final String title;
  final String content;
  final String? image;

  Materi({required this.title, required this.content, this.image});
}

List<Materi> materiList = [
  Materi(
    title: "Pengenalan Pengetahuan Umum",
    content:
        "Pengetahuan umum adalah informasi dasar yang penting di kehidupan sehari-hari...\n\n"
        "Materi ini akan membahas beberapa kategori pengetahuan umum seperti geografi, sejarah, dan logika.",
    image: "assets/images/materi1.jpg",
  ),
  Materi(
    title: "Tips Belajar Efektif",
    content:
        "Ada beberapa metode belajar yang terbukti efektif seperti teknik pomodoro, active recall, dan spaced repetition...",
    image: "assets/images/materi2.jpg",
  ),
];
