/**
 * Urban Company Cloud Functions Entrypoint
 * Modularized for high maintainability and scalability
 */

const { bootstrapAdmin, setUserRole } = require("./src/admin/auth-claims");
const { verifyPartner } = require("./src/admin/partners");
const { listAllUsers, toggleUserDisabled } = require("./src/admin/users");
const { getAdminStats } = require("./src/admin/stats");

module.exports = {
  bootstrapAdmin,
  setUserRole,
  verifyPartner,
  listAllUsers,
  toggleUserDisabled,
  getAdminStats,
};
