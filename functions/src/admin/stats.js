const { onCall } = require("firebase-functions/v2/https");
const { db } = require("../firebase");
const { assertIsAdmin } = require("../middleware/auth");

/**
 * Get Admin Overview Statistics
 */
const getAdminStats = onCall({ cors: true }, async (request) => {
  await assertIsAdmin(request);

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

module.exports = {
  getAdminStats,
};
