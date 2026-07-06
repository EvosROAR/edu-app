/** Bilingual Firestore field: `{ id, en }`. Plain strings are read as Indonesian. */
export function loc(id, en = '') {
  return { id, en };
}

/** Bilingual list field for options etc. */
export function locList(idItems, enItems = []) {
  return { id: idItems, en: enItems };
}
