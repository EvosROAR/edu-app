// REFERENCE ONLY — adapt to whatever framework your website uses
// (plain JS, React, Vue, etc). This just shows the exact reads/writes
// your website needs to perform against Firestore for the app <-> web
// sync to work. Uses the Firebase JS SDK v9+ modular API.

import { initializeApp } from "firebase/app";
import {
  getFirestore,
  doc,
  setDoc,
  onSnapshot,
  serverTimestamp,
} from "firebase/firestore";
import { getAuth } from "firebase/auth";

// Must be the SAME config as lib/firebase_options.dart in the Flutter app.
const firebaseConfig = {
  apiKey: "...",
  authDomain: "...",
  projectId: "...",
  storageBucket: "...",
  messagingSenderId: "...",
  appId: "...",
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);

// --- Reading a learner's progress live (mirrors ProgressService.watchCourseProgress) ---
function watchCourseProgress(uid, courseId, onUpdate) {
  const ref = doc(db, "progress", uid, "courseProgress", courseId);
  return onSnapshot(ref, (snap) => onUpdate(snap.exists() ? snap.data() : null));
}

// --- Writing progress from the website (mirrors ProgressService methods) ---
// Always use { merge: true } so you never wipe fields the app wrote.
async function markLessonOpenedOnWeb(uid, courseId, lessonId) {
  const ref = doc(db, "progress", uid, "courseProgress", courseId);
  await setDoc(
    ref,
    { lastLessonId: lessonId, updatedAt: serverTimestamp() },
    { merge: true }
  );
}

async function recordExerciseResultOnWeb(uid, courseId, lessonId, exerciseId, correct, points, completedLessonIds, completedExerciseIds, score, percentComplete) {
  const ref = doc(db, "progress", uid, "courseProgress", courseId);
  await setDoc(
    ref,
    {
      lastLessonId: lessonId,
      lastExerciseId: exerciseId,
      completedLessonIds,
      completedExerciseIds,
      score,
      percentComplete,
      updatedAt: serverTimestamp(),
    },
    { merge: true }
  );
}

// Course/lesson/exercise content should be written by your CMS/admin tool
// (or Firebase console) using the exact same field names as
// lib/models/course_model.dart, lesson_model.dart, exercise_model.dart —
// that's the entire "single source of content" contract.
