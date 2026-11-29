import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Material(
      color: const Color(0xFFFBFBFB),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 48 : 20,
          vertical: 40,
        ),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // 1. Logo & Top Bar
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 36,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Image.network(
                      'https://the-cleaning-bee-1.vercel.app/logo-wordmark.png',
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // 2. Navigation Columns (Company, For Customers, For Partners, Social)
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _footerColumn('Company', [
                      'About us',
                      'Investor Relations',
                      'Terms & conditions',
                      'Privacy policy',
                      'Anti-discrimination policy',
                      'ESG Impact',
                      'Careers',
                    ])),
                    Expanded(child: _footerColumn('For customers', [
                      'UC reviews',
                      'Categories near you',
                      'Blog',
                      'Contact us',
                    ])),
                    Expanded(child: _footerColumn('For partners', [
                      'Register as a professional',
                    ])),
                    Expanded(child: _socialAndAppsColumn()),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _footerAccordion('Company', [
                      'About us',
                      'Investor Relations',
                      'Terms & conditions',
                      'Privacy policy',
                      'Anti-discrimination policy',
                      'ESG Impact',
                      'Careers',
                    ]),
                    const Divider(height: 1),
                    _footerAccordion('For customers', [
                      'UC reviews',
                      'Categories near you',
                      'Blog',
                      'Contact us',
                    ]),
                    const Divider(height: 1),
                    _footerAccordion('For partners', [
                      'Register as a professional',
                    ]),
                    const SizedBox(height: 24),
                    _socialAndAppsColumn(),
                  ],
                ),

              const SizedBox(height: 40),
              const Divider(color: AppColors.ucBorder),
              const SizedBox(height: 24),

              // 3. Serving in Cities Directory
              const Text(
                'Serving in',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ucBlack,
                ),
              ),
              const SizedBox(height: 12),

              // India Cities
              _countryCities('India', [
                'Delhi NCR', 'Bengaluru', 'Mumbai', 'Hyderabad', 'Chennai', 'Kolkata',
                'Pune', 'Ahmedabad', 'Jaipur', 'Lucknow', 'Chandigarh', 'Indore',
                'Kochi', 'Surat', 'Nagpur', 'Bhopal', 'Visakhapatnam', 'Vadodara',
                'Ludhiana', 'Agra', 'Nashik', 'Patna', 'Varanasi', 'Amritsar',
                'Coimbatore', 'Jamshedpur', 'Guwahati', 'Raipur', 'Ranchi', 'Mysuru',
              ]),
              const SizedBox(height: 10),

              // International Cities
              _countryCities('UAE', ['Dubai', 'Abu Dhabi', 'Sharjah']),
              const SizedBox(height: 6),
              _countryCities('Singapore', ['Singapore']),
              const SizedBox(height: 6),
              _countryCities('Saudi Arabia', ['Riyadh', 'Jeddah']),
              const SizedBox(height: 6),
              _countryCities('USA', ['Dallas', 'Austin']),

              const SizedBox(height: 32),
              const Divider(color: AppColors.ucBorder),
              const SizedBox(height: 20),

              // 4. Copyright & Disclaimer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '© Copyright 2026 UrbanClap Technologies India Pvt. Ltd. All rights reserved.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Row(
                    children: [
                      _legalLink('Security'),
                      const SizedBox(width: 12),
                      _legalLink('Terms'),
                      const SizedBox(width: 12),
                      _legalLink('Privacy'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  static Widget _footerColumn(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.ucBlack,
          ),
        ),
        const SizedBox(height: 16),
        ...links.map((link) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {},
                child: Text(
                  link,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            )),
      ],
    );
  }

  static Widget _footerAccordion(String title, List<String> links) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.ucBlack,
        ),
      ),
      children: links
          .map((link) => Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  link,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ))
          .toList(),
    );
  }

  static Widget _socialAndAppsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Social links',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.ucBlack,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _socialIcon(Icons.camera_alt_outlined),
            const SizedBox(width: 10),
            _socialIcon(Icons.facebook),
            const SizedBox(width: 10),
            _socialIcon(Icons.share_outlined),
            const SizedBox(width: 10),
            _socialIcon(Icons.play_circle_outline),
          ],
        ),
        const SizedBox(height: 24),
        // App download badges
        _appStoreButton('Download on the', 'App Store', Icons.apple),
        const SizedBox(height: 10),
        _appStoreButton('Get it on', 'Google Play', Icons.play_arrow),
      ],
    );
  }

  static Widget _socialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ucBorder),
      ),
      child: Icon(icon, size: 16, color: AppColors.ucBlack),
    );
  }

  static Widget _appStoreButton(String subtitle, String title, IconData icon) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ucBlack,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 8),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _countryCities(String country, List<String> cities) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.5),
        children: [
          TextSpan(
            text: '$country: ',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ucBlack),
          ),
          TextSpan(text: cities.join(' • ')),
        ],
      ),
    );
  }

  static Widget _legalLink(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        color: Colors.grey.shade600,
        decoration: TextDecoration.underline,
      ),
    );
  }
}
