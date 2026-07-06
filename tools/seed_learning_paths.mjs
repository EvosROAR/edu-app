// Seeds learning tracks (web, mobile, backend) and starter courses for each.
// Bilingual content via loc() — matches Flutter LocalizedString shape.
//
// Prerequisites: tools/serviceAccountKey.json (not committed).
//   node tools/seed_learning_paths.mjs
//
// Also run (if not yet): node tools/seed_tracks.mjs
//                         node tools/seed_web_and_mobile_content.mjs

import { readFileSync } from 'fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { loc, locList } from './i18n_content.mjs';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url))
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function upsertCourse(courseId, data, lessonId, lessonData, exercises) {
  const courseRef = db.collection('courses').doc(courseId);
  await courseRef.set(
    { ...data, updatedAt: FieldValue.serverTimestamp() },
    { merge: true }
  );
  const lessonRef = courseRef.collection('lessons').doc(lessonId);
  await lessonRef.set(lessonData, { merge: true });
  for (const ex of exercises) {
    await lessonRef.collection('exercises').doc(ex.id).set(ex.data, { merge: true });
  }
}

async function seed() {
  // --- Tracks ---
  await db.collection('tracks').doc('web').set({
    title: loc('Pengembangan Web', 'Web Development'),
    description: loc(
      'HTML, CSS, JavaScript, dan framework modern untuk web.',
      'HTML, CSS, JavaScript, and modern web frameworks.'
    ),
    iconName: 'web',
    order: 1,
  });

  await db.collection('tracks').doc('mobile').set({
    title: loc('Pengembangan Mobile', 'Mobile Development'),
    description: loc(
      'React Native, Flutter, dan dasar aplikasi mobile.',
      'React Native, Flutter, and mobile app fundamentals.'
    ),
    iconName: 'mobile',
    order: 2,
  });

  await db.collection('tracks').doc('backend').set({
    title: loc('Pengembangan Backend', 'Backend Development'),
    description: loc(
      'Server, API, database, dan logika di balik aplikasi.',
      'Servers, APIs, databases, and the logic behind apps.'
    ),
    iconName: 'backend',
    order: 3,
  });

  console.log('Tracks: web, mobile, backend');

  // --- WEB: ensure intro course exists ---
  await upsertCourse(
    'web-fundamentals',
    {
      title: loc('Dasar Web', 'Web Fundamentals'),
      description: loc(
        'Cara kerja web: browser, HTTP, dan struktur halaman.',
        'How the web works: browsers, HTTP, and page structure.'
      ),
      thumbnailUrl: '',
      tags: ['web', 'beginner'],
      trackId: 'web',
      language: 'html',
      order: 1,
      lessonCount: 1,
      published: true,
      createdAt: FieldValue.serverTimestamp(),
    },
    'how-the-web-works',
    {
      title: loc('Cara Kerja Web', 'How the Web Works'),
      contentMarkdown: loc(
        `# Cara Kerja Web

Browser meminta halaman ke **server** lewat protokol **HTTP**.

\`\`\`
Browser  --HTTP GET-->  Server
Browser  <--HTML------  Server
\`\`\`

- **Frontend** = yang tampil di browser (HTML/CSS/JS)
- **Backend** = server yang memproses data & logika`,
        `# How the Web Works

The browser requests a page from a **server** using **HTTP**.

\`\`\`
Browser  --HTTP GET-->  Server
Browser  <--HTML------  Server
\`\`\`

- **Frontend** = what runs in the browser (HTML/CSS/JS)
- **Backend** = server that processes data and logic`
      ),
      order: 1,
      exerciseCount: 2,
    },
    [
      {
        id: 'q1',
        data: {
          type: 'multipleChoice',
          question: loc(
            'Protokol apa yang dipakai browser untuk meminta halaman?',
            'Which protocol does the browser use to request a page?'
          ),
          options: locList(['HTTP', 'FTP', 'SMTP'], ['HTTP', 'FTP', 'SMTP']),
          correctAnswer: loc('HTTP', 'HTTP'),
          explanation: loc(
            'HTTP (HyperText Transfer Protocol) adalah standar komunikasi web.',
            'HTTP (HyperText Transfer Protocol) is the standard web protocol.'
          ),
          points: 10,
          order: 1,
        },
      },
      {
        id: 'q2',
        data: {
          type: 'trueFalse',
          question: loc(
            'Backend berjalan di server, bukan di browser pengguna.',
            'The backend runs on a server, not in the user\'s browser.'
          ),
          options: locList(['True', 'False'], ['True', 'False']),
          correctAnswer: loc('True', 'True'),
          explanation: loc(
            'Backend menangani data & logika di server; frontend di perangkat pengguna.',
            'Backend handles data and logic on the server; frontend runs on the user device.'
          ),
          points: 10,
          order: 2,
        },
      },
    ]
  );

  // --- MOBILE: ensure intro course exists ---
  await upsertCourse(
    'mobile-fundamentals',
    {
      title: loc('Dasar Mobile', 'Mobile Fundamentals'),
      description: loc(
        'Perbedaan native vs cross-platform dan alur build app.',
        'Native vs cross-platform and how mobile apps are built.'
      ),
      thumbnailUrl: '',
      tags: ['mobile', 'beginner'],
      trackId: 'mobile',
      language: 'mobile',
      order: 1,
      lessonCount: 1,
      published: true,
      createdAt: FieldValue.serverTimestamp(),
    },
    'native-vs-cross',
    {
      title: loc('Native vs Cross-Platform', 'Native vs Cross-Platform'),
      contentMarkdown: loc(
        `# Native vs Cross-Platform

**Native**: Kotlin/Swift — performa optimal, dua codebase.

**Cross-platform**: React Native / Flutter — satu codebase, dua platform.

App yang kamu pakai sekarang dibuat dengan **Flutter** (Dart).`,
        `# Native vs Cross-Platform

**Native**: Kotlin/Swift — best performance, two codebases.

**Cross-platform**: React Native / Flutter — one codebase, two platforms.

This app is built with **Flutter** (Dart).`
      ),
      order: 1,
      exerciseCount: 1,
    },
    [
      {
        id: 'q1',
        data: {
          type: 'multipleChoice',
          question: loc(
            'Framework apa yang dipakai untuk membuat app ini?',
            'Which framework was used to build this app?'
          ),
          options: locList(['Flutter', 'Django', 'WordPress'], ['Flutter', 'Django', 'WordPress']),
          correctAnswer: loc('Flutter', 'Flutter'),
          explanation: loc(
            'edu_app adalah project Flutter (Dart) cross-platform.',
            'edu_app is a cross-platform Flutter (Dart) project.'
          ),
          points: 10,
          order: 1,
        },
      },
    ]
  );

  // --- BACKEND course 1 ---
  await upsertCourse(
    'backend-dasar',
    {
      title: loc('Backend Dasar', 'Backend Basics'),
      description: loc(
        'Apa itu backend, client-server, dan peran API.',
        'What backend is, client-server, and the role of APIs.'
      ),
      thumbnailUrl: '',
      tags: ['backend', 'beginner'],
      trackId: 'backend',
      language: 'nodejs',
      order: 1,
      lessonCount: 1,
      published: true,
      createdAt: FieldValue.serverTimestamp(),
    },
    'client-server',
    {
      title: loc('Client & Server', 'Client & Server'),
      contentMarkdown: loc(
        `# Client & Server

**Client** (browser/app) mengirim **request**.
**Server** (backend) memproses dan mengembalikan **response**.

Contoh: login → client kirim email/password → server cek database → kirim token/sesi.`,
        `# Client & Server

The **client** (browser/app) sends a **request**.
The **server** (backend) processes it and returns a **response**.

Example: login → client sends email/password → server checks the database → returns token/session.`
      ),
      order: 1,
      exerciseCount: 2,
    },
    [
      {
        id: 'q1',
        data: {
          type: 'multipleChoice',
          question: loc(
            'Siapa yang biasanya menyimpan data pengguna secara permanen?',
            'Who usually stores user data permanently?'
          ),
          options: locList(['Server / database', 'Browser saja', 'CSS file'], ['Server / database', 'Browser only', 'CSS file']),
          correctAnswer: loc('Server / database', 'Server / database'),
          explanation: loc(
            'Database di server menyimpan data jangka panjang; browser hanya cache sementara.',
            'Server databases store long-term data; browsers only cache temporarily.'
          ),
          points: 10,
          order: 1,
        },
      },
      {
        id: 'q2',
        data: {
          type: 'fillBlank',
          question: loc(
            'Singkatan API: Application Programming __1__.',
            'API stands for Application Programming __1__.'
          ),
          options: locList([], []),
          correctAnswer: loc('Interface', 'Interface'),
          explanation: loc(
            'API = Application Programming Interface — kontrak komunikasi antar sistem.',
            'API = Application Programming Interface — a contract between systems.'
          ),
          points: 10,
          order: 2,
        },
      },
    ]
  );

  // --- BACKEND course 2: REST API ---
  await upsertCourse(
    'rest-api-dasar',
    {
      title: loc('REST API Dasar', 'REST API Basics'),
      description: loc(
        'GET, POST, endpoint, dan JSON — fondasi API modern.',
        'GET, POST, endpoints, and JSON — modern API foundations.'
      ),
      thumbnailUrl: '',
      tags: ['backend', 'api'],
      trackId: 'backend',
      language: 'nodejs',
      order: 2,
      lessonCount: 1,
      published: true,
      createdAt: FieldValue.serverTimestamp(),
    },
    'http-methods',
    {
      title: loc('Method HTTP', 'HTTP Methods'),
      contentMarkdown: loc(
        `# Method HTTP

| Method | Kegunaan umum |
|--------|----------------|
| GET    | Ambil data     |
| POST   | Buat data baru |
| PUT    | Update penuh   |
| DELETE | Hapus data     |

Response sering berformat **JSON**.`,
        `# HTTP Methods

| Method | Common use |
|--------|------------|
| GET    | Fetch data |
| POST   | Create new data |
| PUT    | Full update |
| DELETE | Delete data |

Responses are often **JSON**.`
      ),
      order: 1,
      exerciseCount: 2,
    },
    [
      {
        id: 'q1',
        data: {
          type: 'multipleChoice',
          question: loc(
            'Method HTTP mana yang paling cocok untuk mengambil daftar course?',
            'Which HTTP method best fetches a list of courses?'
          ),
          options: locList(['GET', 'POST', 'DELETE'], ['GET', 'POST', 'DELETE']),
          correctAnswer: loc('GET', 'GET'),
          explanation: loc('GET = read-only, tidak mengubah data.', 'GET = read-only, does not modify data.'),
          points: 10,
          order: 1,
        },
      },
      {
        id: 'q2',
        data: {
          type: 'trueFalse',
          question: loc(
            'JSON sering dipakai sebagai format data API.',
            'JSON is commonly used as an API data format.'
          ),
          options: locList(['True', 'False'], ['True', 'False']),
          correctAnswer: loc('True', 'True'),
          explanation: loc(
            'JSON ringan dan mudah dipakai JavaScript, Dart, dan banyak bahasa lain.',
            'JSON is lightweight and easy to use in JavaScript, Dart, and many languages.'
          ),
          points: 10,
          order: 2,
        },
      },
    ]
  );

  // --- BACKEND course 3: Database ---
  await upsertCourse(
    'database-dasar',
    {
      title: loc('Database Dasar', 'Database Basics'),
      description: loc(
        'SQL vs NoSQL dan mengapa Firebase/Firestore dipakai di app ini.',
        'SQL vs NoSQL and why this app uses Firebase/Firestore.'
      ),
      thumbnailUrl: '',
      tags: ['backend', 'database'],
      trackId: 'backend',
      language: 'python',
      order: 3,
      lessonCount: 1,
      published: true,
      createdAt: FieldValue.serverTimestamp(),
    },
    'sql-vs-nosql',
    {
      title: loc('SQL vs NoSQL', 'SQL vs NoSQL'),
      contentMarkdown: loc(
        `# SQL vs NoSQL

**SQL** (PostgreSQL, MySQL): tabel, baris, relasi — cocok untuk transaksi ketat.

**NoSQL** (Firestore, MongoDB): dokumen/fleksibel — cocok untuk realtime & skala cepat.

App ini pakai **Firestore** (NoSQL) untuk sync progress web ↔ mobile.`,
        `# SQL vs NoSQL

**SQL** (PostgreSQL, MySQL): tables, rows, relations — great for strict transactions.

**NoSQL** (Firestore, MongoDB): flexible documents — great for realtime and fast iteration.

This app uses **Firestore** (NoSQL) to sync progress between web and mobile.`
      ),
      order: 1,
      exerciseCount: 2,
    },
    [
      {
        id: 'q1',
        data: {
          type: 'multipleChoice',
          question: loc(
            'Database apa yang dipakai app edu_app ini?',
            'Which database does the edu_app use?'
          ),
          options: locList(['Firestore', 'MySQL', 'SQLite lokal saja'], ['Firestore', 'MySQL', 'SQLite only']),
          correctAnswer: loc('Firestore', 'Firestore'),
          explanation: loc(
            'Progress & konten disimpan di Cloud Firestore (NoSQL).',
            'Progress and content are stored in Cloud Firestore (NoSQL).'
          ),
          points: 10,
          order: 1,
        },
      },
      {
        id: 'q2',
        data: {
          type: 'multipleChoice',
          question: loc(
            'NoSQL lebih fleksibel untuk skema yang sering berubah.',
            'NoSQL is more flexible for schemas that change often.'
          ),
          options: locList(['True', 'False'], ['True', 'False']),
          correctAnswer: loc('True', 'True'),
          explanation: loc(
            'Dokumen NoSQL tidak membutuhkan migrasi tabel besar seperti SQL tradisional.',
            'NoSQL documents avoid large table migrations common in traditional SQL.'
          ),
          points: 10,
          order: 2,
        },
      },
    ]
  );

  console.log('\nDone!');
  console.log('  Web track:    web-fundamentals (+ existing courses if any)');
  console.log('  Mobile track: mobile-fundamentals (+ existing courses if any)');
  console.log('  Backend track: backend-dasar, rest-api-dasar, database-dasar');
  console.log('\nDeploy rules if needed: firebase deploy --only firestore');
}

seed()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
