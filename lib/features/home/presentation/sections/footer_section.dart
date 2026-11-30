
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';

class FooterSection extends StatelessWidget {
  final VoidCallback onBackToTop;
  final ValueChanged<String> onNavigate;

  const FooterSection({
    super.key,
    required this.onBackToTop,
    required this.onNavigate,
  });

  static const String linkedIn =
      'https://www.linkedin.com/in/faraaz-ahmmed/';

  static const String github =
      'https://github.com/faraaz-ahmmed';

  static const List<String> navigationItems = [
    'Home',
    'About',
    'Skills',
    'Projects',
    'Education',
    'Experience',
    'Contact',
  ];

  Future<void> _openLink(
    BuildContext context,
    String url,
  ) async {
    final uri = Uri.tryParse(url);

    if (uri == null || uri.scheme != 'https') return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        _showMessage(context, 'Could not open the link.');
      }
    } catch (_) {
      if (!context.mounted) return;
      _showMessage(context, 'Unable to open the link.');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        top: 40,
        left: isMobile ? 0 : 20,
        right: isMobile ? 0 : 20,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 60,
        vertical: 35,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0A1D3A),
        border: Border(
          top: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          if (isMobile)
            _buildMobileLayout(context)
          else
            _buildDesktopLayout(context),

          const SizedBox(height: 22),

          // Admin Login Link
          _buildAdminLoginLink(context),

          const SizedBox(height: 28),

          const Divider(
            color: AppColors.border,
            height: 1,
          ),

          const SizedBox(height: 20),

          const Text(
            '© 2026 Faraz Ahmad. All rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Built with Flutter 💙',
            style: TextStyle(
              color: AppColors.cyan,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminLoginLink(BuildContext context) {
    return TextButton.icon(
      onPressed: () {
        context.go('/admin/login');
      },
      icon: const Icon(
        Icons.admin_panel_settings_outlined,
        size: 17,
      ),
      label: const Text('Admin Login'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.cyan,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: _buildBrand()),

        Flexible(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 10,
            children: navigationItems.map((item) {
              return _NavigationLink(
                title: item,
                onTap: () => onNavigate(item),
              );
            }).toList(),
          ),
        ),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SocialButton(
              icon: Icons.code_rounded,
              label: 'GitHub',
              onTap: () => _openLink(context, github),
            ),
            const SizedBox(width: 10),
            _SocialButton(
              icon: Icons.business_rounded,
              label: 'LinkedIn',
              onTap: () => _openLink(context, linkedIn),
            ),
          ],
        ),

        _BackToTopButton(onTap: onBackToTop),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildBrand(center: true),

        const SizedBox(height: 22),

        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: navigationItems.map((item) {
            return _NavigationLink(
              title: item,
              onTap: () => onNavigate(item),
            );
          }).toList(),
        ),

        const SizedBox(height: 22),

        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            _SocialButton(
              icon: Icons.code_rounded,
              label: 'GitHub',
              onTap: () => _openLink(context, github),
            ),
            _SocialButton(
              icon: Icons.business_rounded,
              label: 'LinkedIn',
              onTap: () => _openLink(context, linkedIn),
            ),
          ],
        ),

        const SizedBox(height: 15),

        _BackToTopButton(onTap: onBackToTop),
      ],
    );
  }

  Widget _buildBrand({bool center = false}) {
    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        const Text(
          'Faraz Ahmad',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Flutter Developer',
          style: TextStyle(
            color: AppColors.cyan,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Building modern and user-friendly applications.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _NavigationLink extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _NavigationLink({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(
          horizontal: 5,
          vertical: 8,
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.cyan,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _BackToTopButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BackToTopButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: const Icon(
        Icons.keyboard_arrow_up_rounded,
        size: 20,
      ),
      label: const Text('Back to Top'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.cyan,
      ),
    );
  }
}
