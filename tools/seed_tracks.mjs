// Seeds the `tracks` collection (Web, Mobile, Backend) and assigns
// `trackId` + `order` on legacy courses.
// in CourseListScreen has something real to show.
//
// Usage: same service account setup as the other seed scripts.
//   node seed_tracks.mjs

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
  await db.collection('tracks').doc('web').set({
    title: loc('Pengembangan Web', 'Web Development'),
    description: loc(
      'HTML, CSS, JavaScript, dan framework modern untuk web.',
      'HTML, CSS, JavaScript, and modern frameworks for the web.'
    ),
    iconName: 'web',
    order: 1,
  });

  await db.collection('tracks').doc('mobile').set({
    title: loc('Pengembangan Mobile', 'Mobile Development'),
    description: loc(
      'React Native, Flutter, dan dasar pengembangan aplikasi mobile.',
      'React Native, Flutter, and mobile app development fundamentals.'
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

  console.log('Tracks created (web, mobile, backend).');

  await db.collection('courses').doc('pemrograman-dasar').set(
    {
      trackId: 'web',
      order: 1,
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  const secondCourseRef = db.collection('courses').doc('html-dasar');
  await secondCourseRef.set({
    title: loc('HTML Dasar', 'HTML Basics'),
    description: loc(
      'Struktur dasar setiap halaman web, dari tag hingga elemen semantik.',
      'The basic structure of every web page, from tags to semantic elements.'
    ),
    thumbnailUrl: '',
    tags: ['web', 'beginner'],
    trackId: 'web',
    order: 2,
    lessonCount: 1,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const lesson = secondCourseRef.collection('lessons').doc('struktur-html');
  await lesson.set({
    title: loc('Struktur Dasar HTML', 'Basic HTML Structure'),
    contentMarkdown: loc(
      `# Struktur Dasar HTML

Setiap halaman HTML punya kerangka dasar:

\`\`\`html
<!DOCTYPE html>
<html>
  <head>
    <title>Judul halaman</title>
  </head>
  <body>
    <h1>Halo dunia</h1>
  </body>
</html>
\`\`\`

- \`<head>\` berisi info halaman (tidak tampil di layar)
- \`<body>\` berisi konten yang tampil ke pengguna`,
      `# Basic HTML Structure

Every HTML page has a basic skeleton:

\`\`\`html
<!DOCTYPE html>
<html>
  <head>
    <title>Page title</title>
  </head>
  <body>
    <h1>Hello world</h1>
  </body>
</html>
\`\`\`

- \`<head>\` holds page metadata (not shown on screen)
- \`<body>\` holds visible content`
    ),
    order: 1,
    exerciseCount: 1,
  });

  await lesson.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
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
    points: 10,
    order: 1,
  });

  console.log('Course sequence in "web" track ready: pemrograman-dasar (1) -> html-dasar (2).');
}

seed()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
