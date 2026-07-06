// Seed script: Course "Pemrograman Dasar" (Coding Basics in Indonesian)
// 3 lessons: Variabel, Percabangan (if/else), Perulangan (loop)
//
// Usage:
//   1. npm install firebase-admin
//   2. Firebase Console > Project Settings (gear icon) > Service accounts
//      > Generate new private key > save as serviceAccountKey.json
//      next to this file (tools/serviceAccountKey.json)
//   3. node seed_course_coding_dasar.mjs

import { readFileSync } from 'fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { loc, locList } from './i18n_content.mjs';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url))
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function seed() {
  const courseRef = db.collection('courses').doc('pemrograman-dasar');

  await courseRef.set({
    title: loc('Pemrograman Dasar', 'Coding Basics'),
    description: loc(
      'Konsep fundamental pemrograman yang berlaku di hampir semua bahasa: variabel, percabangan, dan perulangan.',
      'Fundamental programming concepts that apply across languages: variables, conditionals, and loops.'
    ),
    thumbnailUrl: '',
    tags: ['coding', 'pemula'],
    order: 1,
    lessonCount: 3,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const lesson1 = courseRef.collection('lessons').doc('variabel');
  await lesson1.set({
    title: loc('Variabel', 'Variables'),
    contentMarkdown: loc(
      `# Variabel

Variabel adalah "kotak penyimpanan" untuk data yang bisa dipakai ulang di kode kamu.

\`\`\`
let nama = "Budi";
let umur = 25;
\`\`\`

- \`nama\` menyimpan teks (disebut **string**)
- \`umur\` menyimpan angka (disebut **number**)

Nama variabel bisa apa saja (asal tidak diawali angka), tapi sebaiknya deskriptif — \`umur\` lebih jelas daripada \`x\`.`,
      `# Variables

Variables are "storage boxes" for data you can reuse in your code.

\`\`\`
let name = "Budi";
let age = 25;
\`\`\`

- \`name\` stores text (a **string**)
- \`age\` stores a number

Variable names can be almost anything (not starting with a digit), but descriptive names help — \`age\` is clearer than \`x\`.`
    ),
    order: 1,
    exerciseCount: 2,
  });

  await lesson1.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: loc(
      'Tipe data apa yang cocok untuk menyimpan teks seperti "Budi"?',
      'Which data type fits storing text like "Budi"?'
    ),
    options: locList(
      ['String', 'Number', 'Boolean'],
      ['String', 'Number', 'Boolean']
    ),
    correctAnswer: loc('String', 'String'),
    explanation: loc(
      'String adalah tipe data untuk teks/karakter, ditandai dengan tanda kutip ("..."). Number untuk angka (25, 3.14), Boolean untuk true/false.',
      'String holds text/characters, usually in quotes ("..."). Number is for numeric values; Boolean is for true/false.'
    ),
    points: 10,
    order: 1,
  });

  await lesson1.collection('exercises').doc('q2').set({
    type: 'fillBlank',
    question: loc(
      'Lengkapi: let umur = __1__; (isi dengan angka apapun, misal 25)',
      'Complete: let age = __1__; (any number, e.g. 25)'
    ),
    options: locList([], []),
    correctAnswer: loc('25', '25'),
    explanation: loc(
      'Angka di JavaScript ditulis tanpa tanda kutip — beda dengan teks. "25" (dengan kutip) dianggap String, 25 (tanpa kutip) dianggap Number.',
      'Numbers in JavaScript are written without quotes — unlike text. "25" (quoted) is a String; 25 (unquoted) is a Number.'
    ),
    points: 10,
    order: 2,
  });

  const lesson2 = courseRef.collection('lessons').doc('percabangan');
  await lesson2.set({
    title: loc('Percabangan (if/else)', 'Conditionals (if/else)'),
    contentMarkdown: loc(
      `# Percabangan

Percabangan memungkinkan kode mengambil keputusan berdasarkan kondisi.

\`\`\`
let umur = 20;

if (umur >= 18) {
  console.log("Dewasa");
} else {
  console.log("Belum dewasa");
}
\`\`\`

Kalau kondisi di dalam \`if (...)\` bernilai **true**, blok kode di dalamnya dijalankan. Kalau **false**, blok \`else\` yang dijalankan.`,
      `# Conditionals

Conditionals let code make decisions based on a test.

\`\`\`
let age = 20;

if (age >= 18) {
  console.log("Adult");
} else {
  console.log("Minor");
}
\`\`\`

When the \`if (...)\` condition is **true**, its block runs. When **false**, the \`else\` block runs instead.`
    ),
    order: 2,
    exerciseCount: 2,
  });

  await lesson2.collection('exercises').doc('q1').set({
    type: 'trueFalse',
    question: loc(
      'Kalau kondisi if bernilai false, blok kode di dalam if akan tetap dijalankan.',
      'When an if condition is false, the if block still runs.'
    ),
    options: locList(['Benar', 'Salah'], ['True', 'False']),
    correctAnswer: loc('Salah', 'False'),
    explanation: loc(
      'Blok if hanya jalan kalau kondisinya true. Kalau false, program "lompat" ke blok else (kalau ada) atau lanjut ke baris setelah if/else.',
      'The if block runs only when the condition is true. Otherwise execution skips to else (if any) or continues after the if/else.'
    ),
    points: 10,
    order: 1,
  });

  await lesson2.collection('exercises').doc('q2').set({
    type: 'multipleChoice',
    question: loc(
      'Kata kunci apa yang dipakai untuk kondisi "jika tidak" dalam percabangan?',
      'Which keyword handles the "otherwise" branch in a conditional?'
    ),
    options: locList(['else', 'then', 'loop'], ['else', 'then', 'loop']),
    correctAnswer: loc('else', 'else'),
    explanation: loc(
      '"else" menjalankan kode alternatif ketika kondisi if bernilai false. "then" tidak dipakai di JS/kebanyakan bahasa modern, dan "loop" itu untuk perulangan, bukan percabangan.',
      '"else" runs alternative code when the if condition is false. "then" is not used in JS/modern syntax; "loop" is for repetition, not branching.'
    ),
    points: 10,
    order: 2,
  });

  const lesson3 = courseRef.collection('lessons').doc('perulangan');
  await lesson3.set({
    title: loc('Perulangan (Loop)', 'Loops'),
    contentMarkdown: loc(
      `# Perulangan

Perulangan menjalankan blok kode yang sama berulang kali tanpa perlu menulis ulang.

\`\`\`
for (let i = 1; i <= 5; i++) {
  console.log(i);
}
\`\`\`

Kode di atas akan mencetak angka 1 sampai 5. \`i\` adalah **counter** yang bertambah 1 setiap kali perulangan berjalan, sampai kondisi \`i <= 5\` menjadi false.`,
      `# Loops

Loops run the same block of code repeatedly without rewriting it.

\`\`\`
for (let i = 1; i <= 5; i++) {
  console.log(i);
}
\`\`\`

This prints 1 through 5. \`i\` is a **counter** that increases by 1 each iteration until \`i <= 5\` becomes false.`
    ),
    order: 3,
    exerciseCount: 1,
  });

  await lesson3.collection('exercises').doc('q1').set({
    type: 'fillBlank',
    question: loc(
      'Pada for (let i = 1; i <= 5; i++), berapa kali blok kode di dalamnya dijalankan?',
      'In for (let i = 1; i <= 5; i++), how many times does the loop body run?'
    ),
    options: locList([], []),
    correctAnswer: loc('5', '5'),
    explanation: loc(
      'i mulai dari 1, terus bertambah 1 (i++) selama kondisi i <= 5 masih true. Jadi i bernilai 1, 2, 3, 4, 5 — total 5 kali perulangan sebelum i menjadi 6 dan kondisi berhenti.',
      'i starts at 1 and increments while i <= 5 holds: 1, 2, 3, 4, 5 — five iterations before i becomes 6 and the loop stops.'
    ),
    points: 10,
    order: 1,
  });

  console.log('Seed course "Pemrograman Dasar" berhasil dibuat.');
}

seed()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
