class AdminUser {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'admin', 'partner', 'customer'
  final String partnerStatus; // 'verified', 'pending', 'rejected', 'none'
  final bool isVerified;
  final bool disabled;
  final String? phone;
  final String? createdAt;
  final String? lastSignInAt;

  const AdminUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.partnerStatus = 'none',
    this.isVerified = false,
    this.disabled = false,
    this.phone,
    this.createdAt,
    this.lastSignInAt,
  });

  factory AdminUser.fromMap(Map<String, dynamic> map, {String? uid}) {
    return AdminUser(
      uid: uid ?? map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? map['name'] ?? 'User',
      role: map['role'] ?? 'customer',
      partnerStatus:
          map['partnerStatus'] ?? (map['role'] == 'partner' ? 'pending' : 'none'),
      isVerified: map['isVerified'] == true,
      disabled: map['disabled'] == true,
      phone: map['phone'] ?? '',
      createdAt: map['creationTime'] ?? map['createdAt']?.toString(),
      lastSignInAt: map['lastSignInTime'],
    );
  }

  AdminUser copyWith({
    String? role,
    String? partnerStatus,
    bool? isVerified,
    bool? disabled,
  }) {
    return AdminUser(
      uid: uid,
      email: email,
      displayName: displayName,
      role: role ?? this.role,
      partnerStatus: partnerStatus ?? this.partnerStatus,
      isVerified: isVerified ?? this.isVerified,
      disabled: disabled ?? this.disabled,
      phone: phone,
      createdAt: createdAt,
      lastSignInAt: lastSignInAt,
    );
  }
}

class AdminStats {
  final int totalUsers;
  final int totalCustomers;
  final int totalPartners;
  final int pendingPartners;
  final int verifiedPartners;
  final int totalBookings;
  final int activeBookings;
  final double totalRevenue;
  final int totalServices;

  const AdminStats({
    this.totalUsers = 0,
    this.totalCustomers = 0,
    this.totalPartners = 0,
    this.pendingPartners = 0,
    this.verifiedPartners = 0,
    this.totalBookings = 0,
    this.activeBookings = 0,
    this.totalRevenue = 0.0,
    this.totalServices = 0,
  });

  factory AdminStats.fromMap(Map<String, dynamic> map) {
    return AdminStats(
      totalUsers: (map['totalUsers'] as num?)?.toInt() ?? 0,
      totalCustomers: (map['totalCustomers'] as num?)?.toInt() ?? 0,
      totalPartners: (map['totalPartners'] as num?)?.toInt() ?? 0,
      pendingPartners: (map['pendingPartners'] as num?)?.toInt() ?? 0,
      verifiedPartners: (map['verifiedPartners'] as num?)?.toInt() ?? 0,
      totalBookings: (map['totalBookings'] as num?)?.toInt() ?? 0,
      activeBookings: (map['activeBookings'] as num?)?.toInt() ?? 0,
      totalRevenue: (map['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      totalServices: (map['totalServices'] as num?)?.toInt() ?? 0,
    );
  }
}
