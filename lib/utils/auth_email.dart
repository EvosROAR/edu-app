/// Normalizes emails before Firebase Auth calls (trim + lowercase).
String normalizeAuthEmail(String email) => email.trim().toLowerCase();
