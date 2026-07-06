// One-time migration: wrap legacy plain-string content fields into
// `{ id, en }` maps. Existing text becomes Indonesian; `en` stays empty
// until you translate via the admin UI or seed scripts.
//
// Usage (same service account as other tools/ scripts):
//   node migrate_content_i18n.mjs

import { readFileSync } from 'fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url))
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

function wrapString(value) {
  if (value == null) return { id: '', en: '' };
  if (typeof value === 'object' && ('id' in value || 'en' in value)) return value;
  return { id: String(value), en: '' };
}

function wrapList(value) {
  if (value == null) return { id: [], en: [] };
  if (typeof value === 'object' && !Array.isArray(value) && Array.isArray(value.id)) {
    return value;
  }
  if (Array.isArray(value)) return { id: value, en: [] };
  return { id: [], en: [] };
}

async function migrateTracks() {
  const snap = await db.collection('tracks').get();
  for (const doc of snap.docs) {
    const d = doc.data();
    await doc.ref.set(
      {
        title: wrapString(d.title),
        description: wrapString(d.description),
      },
      { merge: true }
    );
  }
  console.log(`Migrated ${snap.size} tracks.`);
}

async function migrateCourses() {
  const snap = await db.collection('courses').get();
  for (const doc of snap.docs) {
    const d = doc.data();
    await doc.ref.set(
      {
        title: wrapString(d.title),
        description: wrapString(d.description),
      },
      { merge: true }
    );

    const lessons = await doc.ref.collection('lessons').get();
    for (const lessonDoc of lessons.docs) {
      const ld = lessonDoc.data();
      await lessonDoc.ref.set(
        {
          title: wrapString(ld.title),
          contentMarkdown: wrapString(ld.contentMarkdown),
        },
        { merge: true }
      );

      const exercises = await lessonDoc.ref.collection('exercises').get();
      for (const exDoc of exercises.docs) {
        const ed = exDoc.data();
        await exDoc.ref.set(
          {
            question: wrapString(ed.question),
            options: wrapList(ed.options),
            correctAnswer: wrapString(ed.correctAnswer),
            explanation: wrapString(ed.explanation ?? ''),
          },
          { merge: true }
        );
      }
    }
  }
  console.log(`Migrated ${snap.size} courses (with lessons & exercises).`);
}

async function main() {
  await migrateTracks();
  await migrateCourses();
  console.log('Migration complete. Add English translations via admin forms or seed scripts.');
}

main()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
