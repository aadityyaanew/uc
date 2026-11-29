const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { admin, db, auth } = require("../firebase");
const { assertIsAdmin, BOOTSTRAP_SECRET } = require("../middleware/auth");

/**
 * Bootstrap First Admin
 */
const bootstrapAdmin = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "You must be signed in.");
  }

  const { secretKey } = request.data || {};
  const callerUid = request.auth.uid;

  if (secretKey !== BOOTSTRAP_SECRET) {
    throw new HttpsError("permission-denied", "Invalid bootstrap secret key.");
  }

  await auth.setCustomUserClaims(callerUid, { role: "admin" });

  await db.collection("users").doc(callerUid).set(
    {
      role: "admin",
      isAdmin: true,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return {
    success: true,
    message: `User ${callerUid} successfully granted 'admin' privileges.`,
  };
});

/**
 * Set Custom User Role (Admin, Partner, Customer)
 */
const setUserRole = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const { targetUid, role } = request.data;
  if (!targetUid || !role) {
    throw new HttpsError(
      "invalid-argument",
      "Both targetUid and role ('admin', 'partner', 'customer') are required."
    );
  }

  const validRoles = ["admin", "partner", "customer"];
  if (!validRoles.includes(role)) {
    throw new HttpsError(
      "invalid-argument",
      `Role must be one of: ${validRoles.join(", ")}`
    );
  }

  const userRecord = await auth.getUser(targetUid);
  const currentClaims = userRecord.customClaims || {};
  await auth.setCustomUserClaims(targetUid, {
    ...currentClaims,
    role: role,
  });

  await db.collection("users").doc(targetUid).set(
    {
      role: role,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return {
    success: true,
    message: `Role for ${userRecord.email || targetUid} set to ${role}.`,
  };
});

module.exports = {
  bootstrapAdmin,
  setUserRole,
};
