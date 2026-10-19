import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/app_string.dart';

class TermsConditionsView extends StatelessWidget {
  const TermsConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          AppStrings.termsConditions,
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0E1E3F),
                    Color(0xFF091329),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryCyan.withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCyan.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primaryCyan.withOpacity(0.4)),
                        ),
                        child: const Text(
                          'OFFICIAL TERMS',
                          style: TextStyle(
                            color: AppColors.primaryCyan,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'Updated Oct 2026',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Linkora Terms of Service',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Please review the terms governing commerce, jobs, and local services on Linkora.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Terms Sections
            _buildTermSection(
              number: '1',
              title: 'Acceptance of Terms',
              icon: Icons.gavel_rounded,
              content:
                  'By accessing or using Linkora, you agree to comply with and be bound by these Terms and Conditions. Linkora connects buyers, sellers, job seekers, and service workers in a unified local ecosystem. If you do not agree with any part of these terms, you may not access the platform.',
            ),

            _buildTermSection(
              number: '2',
              title: 'Account Registration & Security',
              icon: Icons.verified_user_rounded,
              content:
                  'You must provide accurate, verified information during account creation or Google Sign-In. You are solely responsible for maintaining the confidentiality of your account credentials and for all activities conducted under your profile.',
            ),

            _buildTermSection(
              number: '3',
              title: 'Marketplace & Listing Rules',
              icon: Icons.shopping_bag_rounded,
              content:
                  'Sellers must accurately describe products, set transparent prices, and hold full legal ownership of listed items. Prohibited items include illegal goods, weapons, counterfeit items, and hazardous materials. Linkora reserves the right to remove non-compliant listings immediately.',
            ),

            _buildTermSection(
              number: '4',
              title: 'Jobs & Service Worker Marketplace',
              icon: Icons.work_rounded,
              content:
                  'Employers and service requesters must provide fair, non-discriminatory job descriptions and accurate pay rates. Service workers and technicians are independent contractors and must perform services professionally and in good faith.',
            ),

            _buildTermSection(
              number: '5',
              title: 'Privacy & Data Protection',
              icon: Icons.lock_rounded,
              content:
                  'Your privacy is essential to us. Location data is used solely to match you with nearby products, jobs, and services. We do not sell your personal data to third parties. Please refer to our Privacy Policy for full details on data handling.',
            ),

            _buildTermSection(
              number: '6',
              title: 'Prohibited Conduct & Anti-Spam',
              icon: Icons.block_rounded,
              content:
                  'Users are prohibited from engaging in fraudulent transactions, harassment, spam messaging, or impersonation. Violations will result in immediate account suspension and potential referral to relevant legal authorities.',
            ),

            _buildTermSection(
              number: '7',
              title: 'Limitation of Liability & Termination',
              icon: Icons.info_outline_rounded,
              content:
                  'Linkora provides a marketplace platform and is not a direct party to contracts between buyers and sellers or employers and workers. Linkora reserves the right to terminate or suspend access to any user for breach of these terms.',
            ),

            const SizedBox(height: 16),

            // Bottom Accept Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'I Understand & Agree',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTermSection({
    required String number,
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$number. $title',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
