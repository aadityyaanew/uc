const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { admin, db, auth } = require("../firebase");
const { assertIsAdmin } = require("../middleware/auth");

/**
 * Verify Service Partner
 */
const verifyPartner = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const { partnerUid, status, notes } = request.data;
  if (!partnerUid || !status) {
    throw new HttpsError(
      "invalid-argument",
      "partnerUid and status ('verified', 'pending', 'rejected') are required."
    );
  }

  const isVerified = status === "verified";

  const userRecord = await auth.getUser(partnerUid);
  const currentClaims = userRecord.customClaims || {};
  await auth.setCustomUserClaims(partnerUid, {
    ...currentClaims,
    role: "partner",
    verified: isVerified,
  });

  await db.collection("users").doc(partnerUid).set(
    {
      role: "partner",
      partnerStatus: status,
      isVerified: isVerified,
      verificationNotes: notes || "",
      verifiedAt: isVerified
        ? admin.firestore.FieldValue.serverTimestamp()
        : null,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return {
    success: true,
    message: `Partner ${userRecord.email || partnerUid} status updated to ${status}.`,
  };
});

module.exports = {
  verifyPartner,
};
