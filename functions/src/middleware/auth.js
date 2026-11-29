const { HttpsError } = require("firebase-functions/v2/https");
const { db } = require("../firebase");

const BOOTSTRAP_SECRET = process.env.ADMIN_BOOTSTRAP_SECRET || "uc_admin_secure_2026";

async function assertIsAdmin(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  // 1. Check custom claim in token
  if (request.auth.token && request.auth.token.role === "admin") {
    return true;
  }

  // 2. Fallback: check Firestore user profile document
  const userDoc = await db.collection("users").doc(request.auth.uid).get();
  if (userDoc.exists && userDoc.data().role === "admin") {
    return true;
  }

  throw new HttpsError(
    "permission-denied",
    "Only users with the 'admin' role can perform this operation."
  );
}

module.exports = {
  assertIsAdmin,
  BOOTSTRAP_SECRET,
};
