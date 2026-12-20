// Mengisi Firestore dengan data awal LitSnap.
// Aman dijalankan berulang kali: ID dokumen tetap, jadi data hanya ditimpa (tidak dobel).
//
// Mode 1 (Firestore asli): taruh serviceAccountKey.json di folder ini, lalu `npm run seed`
// Mode 2 (Emulator):       FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm run seed

const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");
const data = require("./data.json");

const PROJECT_ID = process.env.GCLOUD_PROJECT || "litsnap-eef54";
const usingEmulator = !!process.env.FIRESTORE_EMULATOR_HOST;

if (usingEmulator) {
  admin.initializeApp({ projectId: PROJECT_ID });
  console.log(`Mode emulator (${process.env.FIRESTORE_EMULATOR_HOST})`);
} else {
  const keyPath = path.join(__dirname, "serviceAccountKey.json");
  if (!fs.existsSync(keyPath)) {
    console.error("serviceAccountKey.json tidak ditemukan di folder seed/. Lihat README langkah 5.");
    process.exit(1);
  }
  admin.initializeApp({ credential: admin.credential.cert(require(keyPath)) });
  console.log("Mode Firestore asli");
}

const db = admin.firestore();

async function main() {
  const batch = db.batch();

  // Hapus dokumen materi versi lama bila pernah ter-seed (agar tidak dobel):
  // ID tanpa angka nol (materi1..materi8) dan versi pertama (field title/description).
  const idLama = ["pengenalan-pengetahuan-umum", "tips-belajar-efektif"];
  for (let i = 1; i <= 9; i++) idLama.push(`materi${i}`);
  for (const lama of idLama) {
    batch.delete(db.collection("materi").doc(lama));
  }

  // Koleksi materi -> sesuai yang dibaca materi_list_screen.dart (judul, deskripsi, isi)
  for (const [id, doc] of Object.entries(data.materi)) {
    batch.set(db.collection("materi").doc(id), doc);
  }

  // quiz/{kategori}/questions/{q01..qnn} -> sesuai QuizQuestion (question, options, correctIndex, order)
  for (const [kategori, quiz] of Object.entries(data.quiz)) {
    const quizRef = db.collection("quiz").doc(kategori);
    batch.set(quizRef, { title: quiz.title, totalQuestions: quiz.questions.length, order: quiz.order ?? 999 });
    quiz.questions.forEach((question, i) => {
      batch.set(quizRef.collection("questions").doc(`q${String(i + 1).padStart(2, "0")}`), question);
    });
  }

  await batch.commit();
  const nQ = Object.values(data.quiz).reduce((n, k) => n + k.questions.length, 0);
  console.log(`Selesai: ${Object.keys(data.materi).length} materi, ${Object.keys(data.quiz).length} kuis, ${nQ} soal.`);
}

main().catch((e) => { console.error(e); process.exit(1); });