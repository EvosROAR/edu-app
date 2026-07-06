// Patches existing Firestore content with English translations.
// Indonesian text is preserved in `id`; `en` is filled in.
// Safe to run multiple times (merge: true).
//
// Usage:
//   cd tools
//   node patch_content_en.mjs

import { readFileSync } from 'fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { loc, locList } from './i18n_content.mjs';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url))
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function patchDoc(ref, data) {
  await ref.set(data, { merge: true });
}

async function main() {
  // --- Tracks ---
  await patchDoc(db.collection('tracks').doc('web'), {
    title: loc('Pengembangan Web', 'Web Development'),
    description: loc(
      'HTML, CSS, JavaScript, dan framework modern untuk web.',
      'HTML, CSS, JavaScript, and modern frameworks for the web.'
    ),
  });
  await patchDoc(db.collection('tracks').doc('mobile'), {
    title: loc('Pengembangan Mobile', 'Mobile Development'),
    description: loc(
      'React Native, Flutter, dan dasar pengembangan aplikasi mobile.',
      'React Native, Flutter, and mobile app development fundamentals.'
    ),
  });
  console.log('Tracks patched.');

  // --- pemrograman-dasar ---
  const pd = db.collection('courses').doc('pemrograman-dasar');
  await patchDoc(pd, {
    title: loc('Pemrograman Dasar', 'Coding Basics'),
    description: loc(
      'Konsep fundamental pemrograman yang berlaku di hampir semua bahasa: variabel, percabangan, dan perulangan.',
      'Fundamental programming concepts across languages: variables, conditionals, and loops.'
    ),
  });
  await patchDoc(pd.collection('lessons').doc('variabel'), {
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

Variables are storage for data you reuse in your code.

\`\`\`
let name = "Budi";
let age = 25;
\`\`\`

- \`name\` stores text (**string**)
- \`age\` stores a number (**number**)

Names should be descriptive — \`age\` is clearer than \`x\`.`
    ),
  });
  await patchDoc(pd.collection('lessons').doc('variabel').collection('exercises').doc('q1'), {
    question: loc(
      'Tipe data apa yang cocok untuk menyimpan teks seperti "Budi"?',
      'Which data type fits storing text like "Budi"?'
    ),
    options: locList(['String', 'Number', 'Boolean'], ['String', 'Number', 'Boolean']),
    correctAnswer: loc('String', 'String'),
    explanation: loc(
      'String adalah tipe data untuk teks/karakter, ditandai dengan tanda kutip ("...").',
      'String holds text/characters, usually in quotes ("...").'
    ),
  });
  await patchDoc(pd.collection('lessons').doc('variabel').collection('exercises').doc('q2'), {
    question: loc(
      'Lengkapi: let umur = __1__; (isi dengan angka apapun, misal 25)',
      'Complete: let age = __1__; (any number, e.g. 25)'
    ),
    options: locList([], []),
    correctAnswer: loc('25', '25'),
    explanation: loc(
      'Angka di JavaScript ditulis tanpa tanda kutip.',
      'Numbers in JavaScript are written without quotes.'
    ),
  });
  await patchDoc(pd.collection('lessons').doc('percabangan'), {
    title: loc('Percabangan (if/else)', 'Conditionals (if/else)'),
    contentMarkdown: loc(
      `# Percabangan

Percabangan memungkinkan kode mengambil keputusan berdasarkan kondisi.`,
      `# Conditionals

Conditionals let code make decisions based on a test.`
    ),
  });
  await patchDoc(pd.collection('lessons').doc('percabangan').collection('exercises').doc('q1'), {
    question: loc(
      'Kalau kondisi if bernilai false, blok kode di dalam if akan tetap dijalankan.',
      'When an if condition is false, the if block still runs.'
    ),
    options: locList(['Benar', 'Salah'], ['True', 'False']),
    correctAnswer: loc('Salah', 'False'),
    explanation: loc(
      'Blok if hanya jalan kalau kondisinya true.',
      'The if block runs only when the condition is true.'
    ),
  });
  await patchDoc(pd.collection('lessons').doc('percabangan').collection('exercises').doc('q2'), {
    question: loc(
      'Kata kunci apa yang dipakai untuk kondisi "jika tidak" dalam percabangan?',
      'Which keyword handles the "otherwise" branch?'
    ),
    options: locList(['else', 'then', 'loop'], ['else', 'then', 'loop']),
    correctAnswer: loc('else', 'else'),
    explanation: loc(
      '"else" menjalankan kode alternatif ketika kondisi if bernilai false.',
      '"else" runs alternative code when the if condition is false.'
    ),
  });
  await patchDoc(pd.collection('lessons').doc('perulangan'), {
    title: loc('Perulangan (Loop)', 'Loops'),
    contentMarkdown: loc(
      `# Perulangan

Perulangan menjalankan blok kode yang sama berulang kali.`,
      `# Loops

Loops run the same block of code repeatedly.`
    ),
  });
  await patchDoc(pd.collection('lessons').doc('perulangan').collection('exercises').doc('q1'), {
    question: loc(
      'Pada for (let i = 1; i <= 5; i++), berapa kali blok kode di dalamnya dijalankan?',
      'In for (let i = 1; i <= 5; i++), how many times does the loop body run?'
    ),
    options: locList([], []),
    correctAnswer: loc('5', '5'),
    explanation: loc(
      'i bernilai 1, 2, 3, 4, 5 — total 5 kali perulangan.',
      'i runs 1, 2, 3, 4, 5 — five iterations total.'
    ),
  });

  // --- html-dasar ---
  const html = db.collection('courses').doc('html-dasar');
  await patchDoc(html, {
    title: loc('HTML Dasar', 'HTML Basics'),
    description: loc(
      'Struktur dasar setiap halaman web, dari tag hingga elemen semantik.',
      'The basic structure of every web page, from tags to semantic elements.'
    ),
  });
  await patchDoc(html.collection('lessons').doc('struktur-html'), {
    title: loc('Struktur Dasar HTML', 'Basic HTML Structure'),
    contentMarkdown: loc(
      `# Struktur Dasar HTML

Setiap halaman HTML punya kerangka dasar.`,
      `# Basic HTML Structure

Every HTML page has a basic skeleton.`
    ),
  });
  await patchDoc(html.collection('lessons').doc('struktur-html').collection('exercises').doc('q1'), {
    question: loc(
      'Tag mana yang berisi konten yang tampil di layar pengguna?',
      'Which tag contains content shown on screen?'
    ),
    options: locList(['<head>', '<body>', '<title>'], ['<head>', '<body>', '<title>']),
    correctAnswer: loc('<body>', '<body>'),
    explanation: loc(
      'Hanya isi `<body>` yang dirender sebagai konten halaman.',
      'Only the contents of `<body>` are rendered as page content.'
    ),
  });

  // --- css-dasar (yang kamu lihat di screenshot) ---
  const css = db.collection('courses').doc('css-dasar');
  await patchDoc(css, {
    title: loc('CSS Dasar', 'CSS Basics'),
    description: loc(
      'Mewarnai dan menata tampilan halaman web dengan CSS.',
      'Color and style web pages with CSS.'
    ),
  });
  await patchDoc(css.collection('lessons').doc('selector-dan-properti'), {
    title: loc('Selector dan Properti', 'Selectors and Properties'),
    contentMarkdown: loc(
      `# Selector dan Properti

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
      `# Selectors and Properties

CSS controls how HTML elements LOOK. The basic shape:

\`\`\`css
h1 {
  color: blue;
  font-size: 24px;
}
\`\`\`

- \`h1\` is the **selector** — which element to style
- \`color\` and \`font-size\` are **properties** — what to change
- \`blue\` and \`24px\` are **values** — the property values`
    ),
  });
  await patchDoc(css.collection('lessons').doc('selector-dan-properti').collection('exercises').doc('q1'), {
    question: loc(
      'Pada "h1 { color: blue; }", bagian mana yang disebut selector?',
      'In "h1 { color: blue; }", which part is the selector?'
    ),
    options: locList(['h1', 'color', 'blue'], ['h1', 'color', 'blue']),
    correctAnswer: loc('h1', 'h1'),
    explanation: loc(
      'Selector menentukan ELEMEN mana yang diatur (di sini "h1").',
      'The selector picks WHICH element to style (here "h1").'
    ),
  });
  await patchDoc(css.collection('lessons').doc('selector-dan-properti').collection('exercises').doc('q2'), {
    question: loc(
      'Properti CSS untuk mengubah ukuran teks adalah font-__1__.',
      'The CSS property for text size is font-__1__.'
    ),
    options: locList([], []),
    correctAnswer: loc('size', 'size'),
    explanation: loc(
      'font-size mengatur ukuran teks, misal font-size: 16px.',
      'font-size sets text size, e.g. font-size: 16px.'
    ),
  });

  // --- javascript-challenge ---
  const js = db.collection('courses').doc('javascript-challenge');
  await patchDoc(js, {
    title: loc('JavaScript Challenge', 'JavaScript Challenge'),
    description: loc(
      '10 soal dari mudah ke sulit — uji pemahamanmu setelah menyelesaikan course sebelumnya.',
      '10 questions from easy to hard — test your skills after earlier courses.'
    ),
  });
  await patchDoc(js.collection('lessons').doc('challenge-10-soal'), {
    title: loc('Challenge: 10 Soal', 'Challenge: 10 Questions'),
    contentMarkdown: loc(
      `# JavaScript Challenge

10 soal berikut disusun dari **mudah ke sulit**.`,
      `# JavaScript Challenge

These 10 questions go from **easy to hard**.`
    ),
  });

  const jsExercises = [
    {
      id: 'q1',
      question: loc(
        'Manakah cara yang benar untuk mendeklarasikan variabel di JavaScript?',
        'Which is the correct way to declare a variable in JavaScript?'
      ),
      options: locList(['let x = 5;', 'variable x = 5;', 'x := 5;'], ['let x = 5;', 'variable x = 5;', 'x := 5;']),
      correctAnswer: loc('let x = 5;', 'let x = 5;'),
      explanation: loc(
        'let (dan const, var) adalah kata kunci untuk deklarasi variabel di JS.',
        'let (and const, var) are JavaScript variable declaration keywords.'
      ),
    },
    {
      id: 'q2',
      question: loc('Berapa hasil dari 5 + "5" di JavaScript?', 'What is 5 + "5" in JavaScript?'),
      options: locList(['10', '"55"', 'Error'], ['10', '"55"', 'Error']),
      correctAnswer: loc('"55"', '"55"'),
      explanation: loc(
        'Number + String menghasilkan concatenation, bukan penjumlahan matematis.',
        'Number + String concatenates instead of adding mathematically.'
      ),
    },
    {
      id: 'q3',
      question: loc(
        '"10" == 10 bernilai true di JavaScript (dengan == bukan ===).',
        '"10" == 10 is true in JavaScript (with == not ===).'
      ),
      options: locList(['True', 'False'], ['True', 'False']),
      correctAnswer: loc('True', 'True'),
      explanation: loc('== melakukan type coercion sebelum membandingkan.', '== coerces types before comparing.'),
    },
    {
      id: 'q4',
      question: loc(
        'Lengkapi: array kosong dideklarasikan dengan let arr = __1__;',
        'Complete: an empty array is declared with let arr = __1__;'
      ),
      options: locList([], []),
      correctAnswer: loc('[]', '[]'),
      explanation: loc('Array ditulis dengan tanda kurung siku [].', 'Arrays use square brackets [].'),
    },
    {
      id: 'q5',
      question: loc(
        'Method array untuk menambah elemen di akhir array adalah arr.__1__(item).',
        'The method to add an item at the end of an array is arr.__1__(item).'
      ),
      options: locList([], []),
      correctAnswer: loc('push', 'push'),
      explanation: loc('arr.push(item) menambah di akhir.', 'arr.push(item) appends to the end.'),
    },
    {
      id: 'q6',
      question: loc('Apa hasil dari [1,2,3].map(x => x * 2)?', 'What is [1,2,3].map(x => x * 2)?'),
      options: locList(['[2, 4, 6]', '[1, 2, 3]', '6'], ['[2, 4, 6]', '[1, 2, 3]', '6']),
      correctAnswer: loc('[2, 4, 6]', '[2, 4, 6]'),
      explanation: loc('.map() membuat array baru dengan transformasi tiap elemen.', '.map() returns a new transformed array.'),
    },
    {
      id: 'q7',
      question: loc(
        'Variabel let di dalam function bisa diakses dari luar function itu.',
        'A let variable inside a function can be accessed from outside that function.'
      ),
      options: locList(['True', 'False'], ['True', 'False']),
      correctAnswer: loc('False', 'False'),
      explanation: loc('Variabel di dalam function bersifat lokal (scope).', 'Variables inside a function are locally scoped.'),
    },
    {
      id: 'q8',
      question: loc(
        'Fungsi yang "mengingat" variabel dari scope luarnya disebut?',
        'A function that "remembers" variables from an outer scope is called?'
      ),
      options: locList(['Closure', 'Callback', 'Promise'], ['Closure', 'Callback', 'Promise']),
      correctAnswer: loc('Closure', 'Closure'),
      explanation: loc('Closure tetap punya akses ke variabel scope pembuatnya.', 'A closure keeps access to its outer scope variables.'),
    },
    {
      id: 'q9',
      question: loc(
        'Kata kunci untuk menunggu hasil operasi asynchronous?',
        'Keyword to wait for an asynchronous operation?'
      ),
      options: locList(['await', 'wait', 'pause'], ['await', 'wait', 'pause']),
      correctAnswer: loc('await', 'await'),
      explanation: loc('await dipakai di dalam async function.', 'await is used inside async functions.'),
    },
    {
      id: 'q10',
      question: loc(
        'Fungsi yang memanggil dirinya sendiri disebut fungsi __1__.',
        'A function that calls itself is called a __1__ function.'
      ),
      options: locList([], []),
      correctAnswer: loc('rekursif', 'recursive'),
      explanation: loc('Rekursi memanggil diri sendiri sampai base case.', 'Recursion calls itself until a base case.'),
    },
  ];
  for (const ex of jsExercises) {
    await patchDoc(js.collection('lessons').doc('challenge-10-soal').collection('exercises').doc(ex.id), {
      question: ex.question,
      options: ex.options,
      correctAnswer: ex.correctAnswer,
      explanation: ex.explanation,
    });
  }

  // --- Mobile courses (full EN) ---
  await patchDoc(db.collection('courses').doc('pengenalan-mobile-dev'), {
    title: loc('Pengenalan Mobile Development', 'Introduction to Mobile Development'),
    description: loc(
      'Konsep dasar sebelum masuk ke framework: native vs cross-platform.',
      'Core concepts before frameworks: native vs cross-platform.'
    ),
  });
  await patchDoc(
    db.collection('courses').doc('pengenalan-mobile-dev').collection('lessons').doc('native-vs-cross-platform'),
    {
      title: loc('Native vs Cross-Platform', 'Native vs Cross-Platform'),
      contentMarkdown: loc(
        `# Native vs Cross-Platform

Ada 2 pendekatan utama membuat aplikasi mobile:

**Native**: kode ditulis khusus per platform.
- Android → Kotlin/Java
- iOS → Swift

**Cross-platform**: satu kode jalan di Android DAN iOS.
- React Native (pakai JavaScript)
- Flutter (pakai Dart) — ini yang dipakai untuk membuat app yang sedang kamu gunakan sekarang!

Cross-platform lebih hemat waktu (1 codebase), native biasanya lebih optimal untuk performa maksimal.`,
        `# Native vs Cross-Platform

There are two main approaches to building mobile apps:

**Native**: code written specifically per platform.
- Android → Kotlin/Java
- iOS → Swift

**Cross-platform**: one codebase runs on Android AND iOS.
- React Native (uses JavaScript)
- Flutter (uses Dart) — the framework used to build this app!

Cross-platform saves time (one codebase); native is often better for peak performance.`
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('pengenalan-mobile-dev').collection('lessons').doc('native-vs-cross-platform').collection('exercises').doc('q1'),
    {
      question: loc(
        'Bahasa apa yang dipakai untuk development Android secara native?',
        'Which language is used for native Android development?'
      ),
      options: locList(['Kotlin', 'Swift', 'Dart'], ['Kotlin', 'Swift', 'Dart']),
      correctAnswer: loc('Kotlin', 'Kotlin'),
      explanation: loc(
        'Kotlin (dan Java) adalah bahasa native Android. Swift untuk iOS native. Dart dipakai di Flutter.',
        'Kotlin (and Java) are native Android languages. Swift is for native iOS. Dart is used in Flutter.'
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('pengenalan-mobile-dev').collection('lessons').doc('native-vs-cross-platform').collection('exercises').doc('q2'),
    {
      question: loc(
        'Aplikasi cross-platform bisa jalan di Android dan iOS dari satu codebase yang sama.',
        'A cross-platform app can run on Android and iOS from the same codebase.'
      ),
      options: locList(['Benar', 'Salah'], ['True', 'False']),
      correctAnswer: loc('Benar', 'True'),
      explanation: loc(
        'Itulah keunggulan utama cross-platform — satu kode, dua platform.',
        'That is the main advantage of cross-platform — one codebase, two platforms.'
      ),
    }
  );

  await patchDoc(db.collection('courses').doc('react-native-dasar'), {
    title: loc('React Native Dasar', 'React Native Basics'),
    description: loc(
      'Membangun UI mobile dengan komponen React Native.',
      'Build mobile UI with React Native components.'
    ),
  });
  await patchDoc(
    db.collection('courses').doc('react-native-dasar').collection('lessons').doc('komponen-dasar'),
    {
      title: loc('Komponen Dasar', 'Basic Components'),
      contentMarkdown: loc(
        `# Komponen Dasar React Native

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
        `# React Native Basic Components

React Native provides built-in components for building UI:

\`\`\`jsx
import { View, Text } from 'react-native';

function App() {
  return (
    <View>
      <Text>Hello world!</Text>
    </View>
  );
}
\`\`\`

- \`<View>\` — like a web \`<div>\`, a container for other elements
- \`<Text>\` — REQUIRED for displaying text (unlike the web, text cannot go directly inside \`<View>\`)`
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('react-native-dasar').collection('lessons').doc('komponen-dasar').collection('exercises').doc('q1'),
    {
      question: loc(
        'Komponen apa yang WAJIB dipakai untuk menampilkan teks di React Native?',
        'Which component MUST be used to display text in React Native?'
      ),
      options: locList(['<Text>', '<p>', '<span>'], ['<Text>', '<p>', '<span>']),
      correctAnswer: loc('<Text>', '<Text>'),
      explanation: loc(
        'React Native mengharuskan semua teks dibungkus <Text> — <p> dan <span> adalah tag HTML.',
        'React Native requires all text inside <Text> — <p> and <span> are HTML tags, not RN components.'
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('react-native-dasar').collection('lessons').doc('komponen-dasar').collection('exercises').doc('q2'),
    {
      question: loc(
        'Komponen kontainer serbaguna di React Native (mirip <div> di web) adalah <__1__>.',
        'The general-purpose container in React Native (like web <div>) is <__1__>.'
      ),
      options: locList([], []),
      correctAnswer: loc('View', 'View'),
      explanation: loc(
        '<View> adalah kontainer dasar untuk menyusun layout, mirip <div> di HTML.',
        '<View> is the basic layout container, similar to <div> in HTML.'
      ),
    }
  );

  await patchDoc(db.collection('courses').doc('flutter-dasar'), {
    title: loc('Flutter Dasar', 'Flutter Basics'),
    description: loc(
      'Widget, State, dan dasar membangun UI dengan Flutter (Dart).',
      'Widgets, State, and building UI with Flutter (Dart).'
    ),
  });
  await patchDoc(
    db.collection('courses').doc('flutter-dasar').collection('lessons').doc('widget-dan-state'),
    {
      title: loc('Widget dan State', 'Widgets and State'),
      contentMarkdown: loc(
        `# Widget dan State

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
        `# Widgets and State

In Flutter, EVERYTHING on screen is a **Widget** — text, buttons, even the page layout itself.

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

- **StatelessWidget** — UI stays the same; no changing data
- **StatefulWidget** — holds \`state\` that can change; \`setState()\` tells Flutter to rebuild the UI after data changes`
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('flutter-dasar').collection('lessons').doc('widget-dan-state').collection('exercises').doc('q1'),
    {
      question: loc(
        'Widget mana yang dipakai kalau tampilannya perlu berubah (misal counter angka)?',
        'Which widget is used when the UI needs to change (e.g. a number counter)?'
      ),
      options: locList(['StatefulWidget', 'StatelessWidget', 'ConstWidget'], ['StatefulWidget', 'StatelessWidget', 'ConstWidget']),
      correctAnswer: loc('StatefulWidget', 'StatefulWidget'),
      explanation: loc(
        'StatefulWidget punya state yang bisa berubah dan setState() untuk rebuild UI.',
        'StatefulWidget has mutable state and setState() to rebuild the UI.'
      ),
    }
  );
  await patchDoc(
    db.collection('courses').doc('flutter-dasar').collection('lessons').doc('widget-dan-state').collection('exercises').doc('q2'),
    {
      question: loc(
        'Method yang dipanggil untuk memberi tahu Flutter data sudah berubah dan tampilan perlu digambar ulang adalah __1__().',
        'The method that tells Flutter data changed and the UI must rebuild is __1__().'
      ),
      options: locList([], []),
      correctAnswer: loc('setState', 'setState'),
      explanation: loc(
        'setState() memberi sinyal ke Flutter untuk memanggil ulang build().',
        'setState() signals Flutter to call build() again and refresh the UI.'
      ),
    }
  );

  console.log('English translations patched. Hot-restart the app and switch to English.');
}

main()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
