// One-off seeding script for local testing.
//
// Usage:
//   1. npm install firebase-admin
//   2. Download a service account key from
//      Firebase Console > Project Settings > Service accounts, save as
//      serviceAccountKey.json next to this file.
//   3. node seed_firestore.mjs
//
// This creates one sample course with two lessons and a mix of exercise
// types, matching the schema the app expects. Delete this data (or the
// project) when you're done testing.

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
  const courseRef = db.collection('courses').doc('intro-to-html');

  await courseRef.set({
    title: loc('Pengenalan HTML', 'Intro to HTML'),
    description: loc(
      'Pelajari blok bangunan setiap halaman web.',
      'Learn the building blocks of every web page.'
    ),
    thumbnailUrl: '',
    tags: ['web', 'beginner'],
    order: 1,
    lessonCount: 2,
    published: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const lesson1 = courseRef.collection('lessons').doc('what-is-html');
  await lesson1.set({
    title: loc('Apa itu HTML?', 'What is HTML?'),
    contentMarkdown: loc(
      '# Apa itu HTML?\n\nHTML (HyperText Markup Language) menyusun konten di web menggunakan **elemen** seperti `<p>`, `<h1>`, dan `<img>`.',
      '# What is HTML?\n\nHTML (HyperText Markup Language) structures content on the web using **elements** like `<p>`, `<h1>`, and `<img>`.'
    ),
    order: 1,
    exerciseCount: 2,
  });

  await lesson1.collection('exercises').doc('q1').set({
    type: 'multipleChoice',
    question: loc(
      'Apa kepanjangan HTML?',
      'What does HTML stand for?'
    ),
    options: locList(
      [
        'HyperText Markup Language',
        'High Text Modeling Language',
        'Home Tool Markup Language',
      ],
      [
        'HyperText Markup Language',
        'High Text Modeling Language',
        'Home Tool Markup Language',
      ]
    ),
    correctAnswer: loc('HyperText Markup Language', 'HyperText Markup Language'),
    explanation: loc(
      'String adalah tipe data untuk teks — di HTML ini nama singkatan bahasa markup.',
      'HTML stands for HyperText Markup Language — the standard markup for web pages.'
    ),
    points: 10,
    order: 1,
  });

  await lesson1.collection('exercises').doc('q2').set({
    type: 'fillBlank',
    question: loc(
      'Tag untuk heading terbesar adalah <__1__>.',
      'The tag used for the largest heading is <__1__>.'
    ),
    options: locList([], []),
    correctAnswer: loc('h1', 'h1'),
    explanation: loc(
      '`<h1>` adalah heading level tertinggi dalam HTML.',
      '`<h1>` is the top-level heading element in HTML.'
    ),
    points: 10,
    order: 2,
  });

  const lesson2 = courseRef.collection('lessons').doc('html-elements');
  await lesson2.set({
    title: loc('Elemen HTML Umum', 'Common HTML Elements'),
    contentMarkdown: loc(
      '# Elemen Umum\n\n- `<p>` paragraf\n- `<a>` tautan\n- `<img>` gambar',
      '# Common Elements\n\n- `<p>` paragraphs\n- `<a>` links\n- `<img>` images'
    ),
    order: 2,
    exerciseCount: 1,
  });

  await lesson2.collection('exercises').doc('q1').set({
    type: 'trueFalse',
    question: loc(
      'Tag <a> digunakan untuk membuat hyperlink.',
      'The <a> tag is used to create hyperlinks.'
    ),
    options: locList(['Benar', 'Salah'], ['True', 'False']),
    correctAnswer: loc('Benar', 'True'),
    explanation: loc(
      'Elemen anchor (`<a>`) menghubungkan halaman atau bagian halaman.',
      'The anchor element (`<a>`) links to other pages or page sections.'
    ),
    points: 10,
    order: 1,
  });

  console.log('Seed complete.');
}

seed().then(() => process.exit(0)).catch((e) => {
  console.error(e);
  process.exit(1);
});
