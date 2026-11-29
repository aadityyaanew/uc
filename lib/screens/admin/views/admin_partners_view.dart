import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/admin_models.dart';

class AdminPartnersView extends StatelessWidget {
  final List<AdminUser> users;
  final Function(AdminUser user, String status) onUpdateVerification;
  final VoidCallback onGoToUsers;

  const AdminPartnersView({
    super.key,
    required this.users,
    required this.onUpdateVerification,
    required this.onGoToUsers,
  });

  @override
  Widget build(BuildContext context) {
    final partners = users.where((u) => u.role == 'partner').toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Partner Verification Pipeline',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              Text(
                '${partners.length} Total Partners registered',
                style: const TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: partners.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.handshake_outlined, size: 48, color: AppColors.ucMediumGrey),
                        const SizedBox(height: 12),
                        const Text(
                          'No partners registered yet.',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Promote any registered customer to "Service Partner" in the Users tab.',
                          style: TextStyle(color: AppColors.ucMediumGrey, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.ucPurple),
                          onPressed: onGoToUsers,
                          child: const Text('Go to Users Management'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: partners.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final p = partners[index];
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: p.isVerified ? AppColors.ucBorder : Colors.amber.shade300,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: p.isVerified ? AppColors.ucGreenLight : Colors.amber.shade50,
                              radius: 24,
                              child: Icon(
                                p.isVerified ? Icons.check_circle : Icons.pending_actions,
                                color: p.isVerified ? AppColors.ucGreen : Colors.amber.shade900,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        p.displayName,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: p.isVerified ? AppColors.ucGreenLight : Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          p.isVerified ? 'VERIFIED PARTNER' : 'PENDING KYC APPROVAL',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: p.isVerified ? AppColors.ucGreen : Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${p.email} • UID: ${p.uid}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                  ),
                                ],
                              ),
                            ),
                            if (!p.isVerified) ...[
                              ElevatedButton.icon(
                                onPressed: () => onUpdateVerification(p, 'verified'),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Approve KYC'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.ucGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () => onUpdateVerification(p, 'rejected'),
                                icon: const Icon(Icons.close, size: 16),
                                label: const Text('Reject'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ] else ...[
                              OutlinedButton.icon(
                                onPressed: () => onUpdateVerification(p, 'pending'),
                                icon: const Icon(Icons.undo, size: 16),
                                label: const Text('Revoke Verification'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.ucMediumGrey,
                                  side: const BorderSide(color: AppColors.ucBorder),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
