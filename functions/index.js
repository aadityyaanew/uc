const { onCall, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const auth = admin.auth();

// Default admin secret for initial setup (can also be passed or set in environment)
const BOOTSTRAP_SECRET = process.env.ADMIN_BOOTSTRAP_SECRET || "uc_admin_secure_2026";

/**
 * Helper: Check if caller is authenticated and has admin privileges
 */
async function assertIsAdmin(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  // Check custom claim
  if (request.auth.token && request.auth.token.role === "admin") {
    return true;
  }

  // Fallback: check firestore user profile
  const userDoc = await db.collection("users").doc(request.auth.uid).get();
  if (userDoc.exists && userDoc.data().role === "admin") {
    return true;
  }

  throw new HttpsError(
    "permission-denied",
    "Only users with the 'admin' role can perform this operation."
  );
}

/**
 * 1. Bootstrap First Admin
 * Allows setting current logged-in user as Admin using the bootstrap secret
 */
exports.bootstrapAdmin = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "You must be signed in.");
  }

  const { secretKey } = request.data || {};
  const callerUid = request.auth.uid;

  // Verify secret
  if (secretKey !== BOOTSTRAP_SECRET) {
    throw new HttpsError("permission-denied", "Invalid bootstrap secret key.");
  }

  // Set Firebase Auth custom claims
  await auth.setCustomUserClaims(callerUid, { role: "admin" });

  // Update Firestore user document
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
 * 2. Set Custom User Role (Admin, Partner, Customer)
 */
exports.setUserRole = onCall({ cors: true }, async (request) => {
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

  // Update Auth Custom Claims
  const userRecord = await auth.getUser(targetUid);
  const currentClaims = userRecord.customClaims || {};
  await auth.setCustomUserClaims(targetUid, {
    ...currentClaims,
    role: role,
  });

  // Update Firestore document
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

/**
 * 3. Verify Service Partner
 */
exports.verifyPartner = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const { partnerUid, status, notes } = request.data;
  // status: 'verified', 'pending', 'rejected'
  if (!partnerUid || !status) {
    throw new HttpsError(
      "invalid-argument",
      "partnerUid and status ('verified', 'pending', 'rejected') are required."
    );
  }

  const isVerified = status === "verified";

  // Update Auth Custom Claims
  const userRecord = await auth.getUser(partnerUid);
  const currentClaims = userRecord.customClaims || {};
  await auth.setCustomUserClaims(partnerUid, {
    ...currentClaims,
    role: "partner",
    verified: isVerified,
  });

  // Update Firestore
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

/**
 * 4. List All Users (with Auth data + Firestore metadata)
 */
exports.listAllUsers = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  const maxResults = request.data?.maxResults || 100;
  const listResult = await auth.listUsers(maxResults);

  // Fetch corresponding Firestore user docs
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
 * 5. Toggle User Disabled / Enabled status
 */
exports.toggleUserDisabled = onCall({ cors: true }, async (request) => {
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

/**
 * 6. Get Admin Overview Statistics
 */
exports.getAdminStats = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

  // Aggregate Firestore counts
  const usersSnap = await db.collection("users").get();
  let totalUsers = 0;
  let totalCustomers = 0;
  let totalPartners = 0;
  let pendingPartners = 0;
  let verifiedPartners = 0;

  usersSnap.forEach((doc) => {
    totalUsers++;
    const data = doc.data();
    if (data.role === "partner") {
      totalPartners++;
      if (data.isVerified || data.partnerStatus === "verified") {
        verifiedPartners++;
      } else {
        pendingPartners++;
      }
    } else {
      totalCustomers++;
    }
  });

  // Bookings count
  let totalBookings = 0;
  let activeBookings = 0;
  let totalRevenue = 0;

  try {
    const bookingsSnap = await db.collection("bookings").get();
    bookingsSnap.forEach((doc) => {
      totalBookings++;
      const data = doc.data();
      if (data.status === "in_progress" || data.status === "confirmed") {
        activeBookings++;
      }
      if (data.totalAmount || data.price) {
        totalRevenue += Number(data.totalAmount || data.price || 0);
      }
    });
  } catch (_) {}

  // Services count
  let totalServices = 0;
  try {
    const servicesSnap = await db.collection("services").get();
    totalServices = servicesSnap.size;
  } catch (_) {}

  return {
    success: true,
    stats: {
      totalUsers,
      totalCustomers,
      totalPartners,
      pendingPartners,
      verifiedPartners,
      totalBookings,
      activeBookings,
      totalRevenue,
      totalServices,
    },
  };
});
