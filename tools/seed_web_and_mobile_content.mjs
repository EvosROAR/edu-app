// Adds:
//   - `language` field to existing courses (for the tech badge)
//   - "CSS Dasar" course (web track, order 3)
//   - "JavaScript Challenge" course (web track, order 4) — ONE lesson with
//     10 exercises, graduated difficulty: 1-4 easy, 5-7 medium, 8-10 hard
//   - 3 courses in the Mobile Development track: Pengenalan Mobile Dev,
//     React Native Dasar, Flutter Dasar
//
// Usage: node seed_web_and_mobile_content.mjs

import { readFileSync } from 'fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url))
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function seed() {
  // --- Tag existing courses with their language badge ---
  await db.collection('courses').doc('pemrograman-dasar').set(
    { language: 'javascript', updatedAt: FieldValue.serverTimestamp() },
    { merge: true }
  );
  await db.collection('courses').doc('html-dasar').set(
    { language: 'html', updatedAt: FieldValue.serverTimestamp() },
    { merge: true }
  );
  console.log('Existing courses tagged with language badges.');

  // ============================================================
  // WEB TRACK — course 3: CSS Dasar
  // ============================================================
  const cssCourse = db.collection('courses').doc('css-dasar');
  await cssCourse.set({
    title: 'CSS Dasar',
    description: 'Mewarnai dan menata tampilan halaman web dengan CSS.',
    thumbnailUrl: '',
    tags: ['web', 'beginner'],
    trackId: 'web',
    language: 'css',
    order: 3,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const cssLesson = cssCourse.collection('lessons').doc('selector-dan-properti');
  await cssLesson.set({
    title: 'Selector dan Properti',
    contentMarkdown: `# Selector dan Properti

CSS mengatur TAMPILAN elemen HTML. Bentuk dasarnya:

\`\`\`css
h1 {
  color: blue;
  font-size: 24px;
}
\`\`\`

- \`h1\` adalah **selector** — elemen mana yang mau diatur
- \`color\` dan \`font-size\` adalah **properti** — apa yang mau diubah
- \`blue\` dan \`24px\` adalah **value** — nilai dari properti itu`,
    order: 1,
    exerciseCount: 2,
  });

  await cssLesson.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: 'Pada "h1 { color: blue; }", bagian mana yang disebut selector?',
    options: ['h1', 'color', 'blue'],
    correctAnswer: 'h1',
    explanation:
      'Selector menentukan ELEMEN mana yang diatur (di sini "h1"). "color" adalah nama properti, "blue" adalah nilainya.',
    points: 10,
    order: 1,
  });

  await cssLesson.collection('exercises').doc('q2').set({
    type: 'fillBlank',
    question: 'Properti CSS untuk mengubah ukuran teks adalah font-__1__.',
    options: [],
    correctAnswer: 'size',
    explanation: 'font-size mengatur ukuran teks, misal font-size: 16px.',
    points: 10,
    order: 2,
  });

  console.log('Course "CSS Dasar" created.');

  // ============================================================
  // WEB TRACK — course 4: JavaScript Challenge (graduated difficulty)
  // ============================================================
  const jsChallenge = db.collection('courses').doc('javascript-challenge');
  await jsChallenge.set({
    title: 'JavaScript Challenge',
    description:
      '10 soal dari mudah ke sulit — uji pemahamanmu setelah menyelesaikan course sebelumnya.',
    thumbnailUrl: '',
    tags: ['web', 'intermediate', 'challenge'],
    trackId: 'web',
    language: 'javascript',
    order: 4,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const challengeLesson = jsChallenge.collection('lessons').doc('challenge-10-soal');
  await challengeLesson.set({
    title: 'Challenge: 10 Soal',
    contentMarkdown: `# JavaScript Challenge

10 soal berikut disusun dari **mudah ke sulit**:
- Soal 1-4: dasar (variabel, tipe data, operator)
- Soal 5-7: menengah (array, function, loop)
- Soal 8-10: sulit (closure, async, algoritma)

Kerjakan urut — jangan khawatir kalau soal terakhir terasa berat, itu memang dirancang menantang!`,
    order: 1,
    exerciseCount: 10,
  });

  const challengeExercises = [
    // --- EASY (1-4) ---
    {
      id: 'q1',
      type: 'multipleChoice',
      question: 'Manakah cara yang benar untuk mendeklarasikan variabel di JavaScript?',
      options: ['let x = 5;', 'variable x = 5;', 'x := 5;'],
      correctAnswer: 'let x = 5;',
      explanation: 'let (dan const, var) adalah kata kunci untuk deklarasi variabel di JS. "variable" dan ":=" bukan sintaks JavaScript.',
      points: 10,
    },
    {
      id: 'q2',
      type: 'multipleChoice',
      question: 'Berapa hasil dari 5 + "5" di JavaScript?',
      options: ['10', '"55"', 'Error'],
      correctAnswer: '"55"',
      explanation: 'Ketika Number dan String digabung dengan +, JavaScript mengubah angka jadi teks lalu menyambungkannya (concatenation), bukan menjumlahkan secara matematis.',
      points: 10,
    },
    {
      id: 'q3',
      type: 'trueFalse',
      question: '"10" == 10 bernilai true di JavaScript (dengan == bukan ===).',
      options: ['True', 'False'],
      correctAnswer: 'True',
      explanation: '== melakukan "type coercion" (mengubah tipe otomatis) sebelum membandingkan, jadi "10" (String) dianggap sama dengan 10 (Number). === TIDAK melakukan ini, jadi "10" === 10 akan bernilai false.',
      points: 10,
    },
    {
      id: 'q4',
      type: 'fillBlank',
      question: 'Lengkapi: array kosong dideklarasikan dengan let arr = __1__; (isi tanda kurungnya)',
      options: [],
      correctAnswer: '[]',
      explanation: 'Array di JavaScript ditulis dengan tanda kurung siku []. Objek pakai kurung kurawal {}.',
      points: 10,
    },
    // --- MEDIUM (5-7) ---
    {
      id: 'q5',
      type: 'fillBlank',
      question: 'Method array untuk menambah elemen di akhir array adalah arr.__1__(item).',
      options: [],
      correctAnswer: 'push',
      explanation: 'arr.push(item) menambah elemen di akhir array. Lawannya arr.pop() menghapus elemen terakhir.',
      points: 15,
    },
    {
      id: 'q6',
      type: 'multipleChoice',
      question: 'Apa hasil dari [1,2,3].map(x => x * 2)?',
      options: ['[2, 4, 6]', '[1, 2, 3]', '6'],
      correctAnswer: '[2, 4, 6]',
      explanation: '.map() membuat array BARU dengan menjalankan fungsi ke setiap elemen. Di sini setiap angka dikali 2, hasilnya array baru [2, 4, 6] — array asli [1,2,3] tidak berubah.',
      points: 15,
    },
    {
      id: 'q7',
      type: 'trueFalse',
      question: 'Variabel yang dideklarasikan dengan "let" di dalam function bisa diakses dari luar function itu.',
      options: ['True', 'False'],
      correctAnswer: 'False',
      explanation: 'Ini soal "scope". Variabel let/const hanya bisa diakses di dalam blok {} tempat dia dideklarasikan — variabel di dalam function bersifat lokal, tidak bisa diakses dari luar.',
      points: 15,
    },
    // --- HARD (8-10) ---
    {
      id: 'q8',
      type: 'multipleChoice',
      question: 'Fungsi yang "mengingat" variabel dari scope luarnya walau scope itu sudah selesai dijalankan, disebut?',
      options: ['Closure', 'Callback', 'Promise'],
      correctAnswer: 'Closure',
      explanation: 'Closure adalah fungsi yang tetap punya akses ke variabel dari scope tempat dia dibuat, walau scope luar itu sudah selesai dieksekusi. Ini dasar dari banyak pattern JS lanjutan.',
      points: 20,
    },
    {
      id: 'q9',
      type: 'multipleChoice',
      question: 'Kata kunci apa yang dipakai untuk "menunggu" hasil dari operasi asynchronous (misal fetch data)?',
      options: ['await', 'wait', 'pause'],
      correctAnswer: 'await',
      explanation: 'await menghentikan eksekusi sementara sampai Promise selesai, dipakai di dalam function yang ditandai async. "wait" dan "pause" bukan kata kunci JavaScript.',
      points: 20,
    },
    {
      id: 'q10',
      type: 'fillBlank',
      question:
        'Fungsi yang memanggil dirinya sendiri untuk menyelesaikan masalah (misal hitung faktorial) disebut fungsi __1__.',
      options: [],
      correctAnswer: 'rekursif',
      explanation:
        'Fungsi rekursif memanggil dirinya sendiri dengan input yang lebih kecil setiap kali, sampai mencapai "base case" (kondisi berhenti). Contoh klasik: function faktorial(n) { return n <= 1 ? 1 : n * faktorial(n-1); }',
      points: 20,
    },
  ];

  for (let i = 0; i < challengeExercises.length; i++) {
    const ex = challengeExercises[i];
    await challengeLesson.collection('exercises').doc(ex.id).set({
      type: ex.type,
      question: ex.question,
      options: ex.options,
      correctAnswer: ex.correctAnswer,
      explanation: ex.explanation,
      points: ex.points,
      order: i + 1,
    });
  }

  console.log('Course "JavaScript Challenge" created with 10 graduated-difficulty exercises.');

  // ============================================================
  // MOBILE TRACK — course 1: Pengenalan Mobile Development
  // ============================================================
  const mobileIntro = db.collection('courses').doc('pengenalan-mobile-dev');
  await mobileIntro.set({
    title: 'Pengenalan Mobile Development',
    description: 'Konsep dasar sebelum masuk ke framework: native vs cross-platform.',
    thumbnailUrl: '',
    tags: ['mobile', 'beginner'],
    trackId: 'mobile',
    language: 'mobile',
    order: 1,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const mobileLesson = mobileIntro.collection('lessons').doc('native-vs-cross-platform');
  await mobileLesson.set({
    title: 'Native vs Cross-Platform',
    contentMarkdown: `# Native vs Cross-Platform

Ada 2 pendekatan utama membuat aplikasi mobile:

**Native**: kode ditulis khusus per platform.
- Android → Kotlin/Java
- iOS → Swift

**Cross-platform**: satu kode jalan di Android DAN iOS.
- React Native (pakai JavaScript)
- Flutter (pakai Dart) — ini yang dipakai untuk membuat app yang sedang kamu gunakan sekarang!

Cross-platform lebih hemat waktu (1 codebase), native biasanya lebih optimal untuk performa maksimal.`,
    order: 1,
    exerciseCount: 2,
  });

  await mobileLesson.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: 'Bahasa apa yang dipakai untuk development Android secara native?',
    options: ['Kotlin', 'Swift', 'Dart'],
    correctAnswer: 'Kotlin',
    explanation: 'Kotlin (dan Java) adalah bahasa native Android. Swift untuk iOS native. Dart dipakai di Flutter (cross-platform).',
    points: 10,
    order: 1,
  });

  await mobileLesson.collection('exercises').doc('q2').set({
    type: 'trueFalse',
    question: 'Aplikasi cross-platform bisa jalan di Android dan iOS dari satu codebase yang sama.',
    options: ['True', 'False'],
    correctAnswer: 'True',
    explanation: 'Itulah keunggulan utama cross-platform (React Native, Flutter) — satu kode, dua platform, dibanding native yang butuh kode terpisah untuk masing-masing.',
    points: 10,
    order: 2,
  });

  console.log('Course "Pengenalan Mobile Development" created.');

  // ============================================================
  // MOBILE TRACK — course 2: React Native Dasar
  // ============================================================
  const rnCourse = db.collection('courses').doc('react-native-dasar');
  await rnCourse.set({
    title: 'React Native Dasar',
    description: 'Membangun UI mobile dengan komponen React Native.',
    thumbnailUrl: '',
    tags: ['mobile', 'intermediate'],
    trackId: 'mobile',
    language: 'react_native',
    order: 2,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const rnLesson = rnCourse.collection('lessons').doc('komponen-dasar');
  await rnLesson.set({
    title: 'Komponen Dasar',
    contentMarkdown: `# Komponen Dasar React Native

React Native punya komponen bawaan untuk membangun UI:

\`\`\`jsx
import { View, Text } from 'react-native';

function App() {
  return (
    <View>
      <Text>Halo dunia!</Text>
    </View>
  );
}
\`\`\`

- \`<View>\` — seperti \`<div>\` di web, kontainer untuk elemen lain
- \`<Text>\` — WAJIB dipakai untuk menampilkan teks (beda dari web, teks tidak bisa langsung ditaruh di \`<View>\`)`,
    order: 1,
    exerciseCount: 2,
  });

  await rnLesson.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: 'Komponen apa yang WAJIB dipakai untuk menampilkan teks di React Native?',
    options: ['<Text>', '<p>', '<span>'],
    correctAnswer: '<Text>',
    explanation: 'Beda dari HTML web, React Native mengharuskan semua teks dibungkus <Text> — <p> dan <span> adalah tag HTML, tidak berlaku di React Native.',
    points: 10,
    order: 1,
  });

  await rnLesson.collection('exercises').doc('q2').set({
    type: 'fillBlank',
    question: 'Komponen kontainer serbaguna di React Native (mirip <div> di web) adalah <__1__>.',
    options: [],
    correctAnswer: 'View',
    explanation: '<View> adalah kontainer dasar untuk menyusun layout, mirip fungsi <div> di HTML.',
    points: 10,
    order: 2,
  });

  console.log('Course "React Native Dasar" created.');

  // ============================================================
  // MOBILE TRACK — course 3: Flutter Dasar
  // ============================================================
  const flutterCourse = db.collection('courses').doc('flutter-dasar');
  await flutterCourse.set({
    title: 'Flutter Dasar',
    description: 'Widget, State, dan dasar membangun UI dengan Flutter (Dart).',
    thumbnailUrl: '',
    tags: ['mobile', 'intermediate'],
    trackId: 'mobile',
    language: 'flutter',
    order: 3,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const flutterLesson = flutterCourse.collection('lessons').doc('widget-dan-state');
  await flutterLesson.set({
    title: 'Widget dan State',
    contentMarkdown: `# Widget dan State

Di Flutter, SEMUA yang tampil di layar adalah **Widget** — termasuk teks, tombol, bahkan layout/susunan halaman itu sendiri.

\`\`\`dart
class Counter extends StatefulWidget {
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int count = 0;

  void increment() {
    setState(() { count++; });
  }
  // ...
}
\`\`\`

- **StatelessWidget** — tampilannya tetap, tidak ada data yang berubah
- **StatefulWidget** — punya data (\`state\`) yang bisa berubah, dan \`setState()\` memberi tahu Flutter untuk menggambar ulang tampilan setelah data berubah`,
    order: 1,
    exerciseCount: 2,
  });

  await flutterLesson.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: 'Widget mana yang dipakai kalau tampilannya perlu berubah (misal counter angka)?',
    options: ['StatefulWidget', 'StatelessWidget', 'ConstWidget'],
    correctAnswer: 'StatefulWidget',
    explanation: 'StatefulWidget punya "state" (data yang bisa berubah) dan method setState() untuk memberitahu Flutter menggambar ulang. StatelessWidget cocok untuk tampilan yang tidak pernah berubah.',
    points: 10,
    order: 1,
  });

  await flutterLesson.collection('exercises').doc('q2').set({
    type: 'fillBlank',
    question: 'Method yang dipanggil untuk memberi tahu Flutter data sudah berubah dan tampilan perlu digambar ulang adalah __1__().',
    options: [],
    correctAnswer: 'setState',
    explanation: 'setState() membungkus perubahan data dan memberi sinyal ke Flutter framework untuk memanggil ulang method build() dan memperbarui tampilan.',
    points: 10,
    order: 2,
  });

  console.log('Course "Flutter Dasar" created.');
  console.log('\\nAll done! Web track: 4 courses. Mobile track: 3 courses.');
}

seed()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
