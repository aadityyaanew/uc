const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { admin, db, auth } = require("../firebase");
const { assertIsAdmin } = require("../middleware/auth");

/**
 * List All Users
 */
const listAllUsers = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const maxResults = request.data?.maxResults || 100;
  const listResult = await auth.listUsers(maxResults);

  const usersWithProfiles = await Promise.all(
    listResult.users.map(async (userRecord) => {
      let firestoreData = {};
      try {
        const snap = await db.collection("users").doc(userRecord.uid).get();
        if (snap.exists) {
          firestoreData = snap.data();
        }
      } catch (e) {
        console.error("Error reading doc for", userRecord.uid, e);
      }

      return {
        uid: userRecord.uid,
        email: userRecord.email || "",
        displayName: userRecord.displayName || firestoreData.name || "User",
        photoURL: userRecord.photoURL || "",
        disabled: userRecord.disabled,
        role:
          userRecord.customClaims?.role ||
          firestoreData.role ||
          "customer",
        partnerStatus:
          firestoreData.partnerStatus ||
          (firestoreData.role === "partner" ? "pending" : "none"),
        isVerified: !!firestoreData.isVerified,
        creationTime: userRecord.metadata.creationTime,
        lastSignInTime: userRecord.metadata.lastSignInTime,
        phone: userRecord.phoneNumber || firestoreData.phone || "",
      };
    })
  );

  return {
    success: true,
    users: usersWithProfiles,
  };
});

/**
 * Toggle User Disabled / Enabled status
 */
const toggleUserDisabled = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const { targetUid, disabled } = request.data;
  if (!targetUid || disabled === undefined) {
    throw new HttpsError(
      "invalid-argument",
      "targetUid and disabled (boolean) are required."
    );
  }

  await auth.updateUser(targetUid, { disabled: disabled });
  await db.collection("users").doc(targetUid).set(
    {
      disabled: disabled,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return {
    success: true,
    message: `User ${targetUid} has been ${disabled ? "disabled" : "enabled"}.`,
  };
});

module.exports = {
  listAllUsers,
  toggleUserDisabled,
};
