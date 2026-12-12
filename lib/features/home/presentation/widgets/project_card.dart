
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';

class ProjectCard extends StatefulWidget {
  final String title;
  final String description;
  final String image;
  final String githubUrl;
  final List<String> technologies;
  final List<String> screenshots;

  const ProjectCard({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.githubUrl,
    required this.technologies,
    this.screenshots = const [],
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool isHovered = false;

  bool get _hasGithubUrl => widget.githubUrl.trim().isNotEmpty;

  Future<void> _openGithub() async {
    final uri = Uri.tryParse(widget.githubUrl.trim());

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      _showError();
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showError();
      }
    } catch (_) {
      if (mounted) {
        _showError();
      }
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open GitHub repository.'),
      ),
    );
  }

  List<String> get _galleryImages {
    final images = <String>[];

    if (widget.image.trim().isNotEmpty) {
      images.add(widget.image.trim());
    }

    for (final screenshot in widget.screenshots) {
      final value = screenshot.trim();

      if (value.isNotEmpty && !images.contains(value)) {
        images.add(value);
      }
    }

    return images;
  }

  Widget _imageFallback({double? iconSize}) {
    return Container(
      color: AppColors.surface,
      width: double.infinity,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: iconSize ?? 40,
          color: AppColors.cyan,
        ),
      ),
    );
  }

  Widget _buildImage(
    String image, {
    BoxFit fit = BoxFit.cover,
    double? iconSize,
  }) {
    final uri = Uri.tryParse(image);

    final isNetworkImage = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    if (image.trim().isEmpty) {
      return _imageFallback(iconSize: iconSize);
    }

    if (isNetworkImage) {
      return Image.network(
        image,
        fit: fit,
        width: double.infinity,
        errorBuilder: (_, __, ___) =>
            _imageFallback(iconSize: iconSize),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return Container(
            color: AppColors.surface,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.cyan,
                strokeWidth: 2,
              ),
            ),
          );
        },
      );
    }

    return Image.asset(
      image,
      fit: fit,
      width: double.infinity,
      errorBuilder: (_, __, ___) =>
          _imageFallback(iconSize: iconSize),
    );
  }

  void _openProjectDetails() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (context) {
        return ProjectDetailsDialog(
          title: widget.title,
          description: widget.description,
          image: widget.image,
          screenshots: widget.screenshots,
          githubUrl: widget.githubUrl,
          technologies: widget.technologies,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 25 * (1 - value)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          transform: Matrix4.identity()
            ..translateByDouble(
              0,
              isHovered ? -6 : 0,
              0,
              1,
            )
            ..scaleByDouble(
              isHovered ? 1.02 : 1,
              isHovered ? 1.02 : 1,
              1,
              1,
            ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHovered
                  ? AppColors.cyan
                  : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isHovered ? 0.25 : 0.12,
                ),
                blurRadius: isHovered ? 20 : 10,
                offset: Offset(0, isHovered ? 10 : 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _openProjectDetails,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: SizedBox(
                        width: double.infinity,
                        child: AnimatedScale(
                          scale: isHovered ? 1.06 : 1,
                          duration:
                              const Duration(milliseconds: 350),
                          child: _buildImage(widget.image),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 5,
                              runSpacing: 5,
                              children: widget.technologies.map((tech) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tech,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.cyan,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(
                                  Icons.open_in_full,
                                  color: AppColors.cyan,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'Click to view project details',
                                  style: TextStyle(
                                    color: AppColors.cyan,
                                    fontSize: 10,
                                  ),
                                ),
                                const Spacer(),
                                if (_galleryImages.length > 1)
                                  Text(
                                    '${_galleryImages.length} images',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            if (_hasGithubUrl)
                              SizedBox(
                                width: double.infinity,
                                height: 36,
                                child: OutlinedButton.icon(
                                  onPressed: _openGithub,
                                  icon: const Icon(
                                    Icons.code_rounded,
                                    size: 17,
                                  ),
                                  label: const Text(
                                    'View on GitHub',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.cyan,
                                    side: const BorderSide(
                                      color: AppColors.cyan,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// PROJECT DETAILS DIALOG
// ---------------------------------------------------------

class ProjectDetailsDialog extends StatefulWidget {
  final String title;
  final String description;
  final String image;
  final List<String> screenshots;
  final String githubUrl;
  final List<String> technologies;

  const ProjectDetailsDialog({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.screenshots,
    required this.githubUrl,
    required this.technologies,
  });

  @override
  State<ProjectDetailsDialog> createState() =>
      _ProjectDetailsDialogState();
}

class _ProjectDetailsDialogState
    extends State<ProjectDetailsDialog> {
  int selectedIndex = 0;

  bool get _hasGithubUrl => widget.githubUrl.trim().isNotEmpty;

  List<String> get images {
    final result = <String>[];

    if (widget.image.trim().isNotEmpty) {
      result.add(widget.image.trim());
    }

    for (final screenshot in widget.screenshots) {
      final value = screenshot.trim();

      if (value.isNotEmpty && !result.contains(value)) {
        result.add(value);
      }
    }

    return result;
  }

  void _changeImage(int index) {
    if (index < 0 || index >= images.length) return;

    setState(() {
      selectedIndex = index;
    });
  }

  void _previousImage() {
    if (images.isEmpty) return;

    setState(() {
      selectedIndex =
          (selectedIndex - 1 + images.length) % images.length;
    });
  }

  void _nextImage() {
    if (images.isEmpty) return;

    setState(() {
      selectedIndex = (selectedIndex + 1) % images.length;
    });
  }

  Future<void> _openGithub() async {
    final uri = Uri.tryParse(widget.githubUrl.trim());

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      _showGithubError();
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showGithubError();
      }
    } catch (_) {
      if (mounted) {
        _showGithubError();
      }
    }
  }

  void _showGithubError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open GitHub repository.'),
      ),
    );
  }

  Widget _buildGalleryImage(
    String image, {
    BoxFit fit = BoxFit.contain,
  }) {
    final uri = Uri.tryParse(image);

    final isNetworkImage = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    if (image.trim().isEmpty) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 55,
          color: AppColors.cyan,
        ),
      );
    }

    if (isNetworkImage) {
      return Image.network(
        image,
        fit: fit,
        width: double.infinity,
        errorBuilder: (_, __, ___) {
          return const Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 45,
              color: AppColors.cyan,
            ),
          );
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.cyan,
            ),
          );
        },
      );
    }

    return Image.asset(
      image,
      fit: fit,
      width: double.infinity,
      errorBuilder: (_, __, ___) {
        return const Center(
          child: Icon(
            Icons.broken_image_outlined,
            size: 45,
            color: AppColors.cyan,
          ),
        );
      },
    );
  }

  Widget _buildMainImage() {
    if (images.isEmpty) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 60,
          color: AppColors.cyan,
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: _buildGalleryImage(
              images[selectedIndex],
            ),
          ),
        ),
        if (images.length > 1) ...[
          Positioned(
            left: 12,
            child: _galleryArrow(
              icon: Icons.chevron_left,
              onTap: _previousImage,
            ),
          ),
          Positioned(
            right: 12,
            child: _galleryArrow(
              icon: Icons.chevron_right,
              onTap: _nextImage,
            ),
          ),
        ],
      ],
    );
  }

  Widget _galleryArrow({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.background.withValues(alpha: 0.8),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: AppColors.textPrimary,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnails() {
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () => _changeImage(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 76,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppColors.cyan
                      : AppColors.border,
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildGalleryImage(
                  images[index],
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTechnologies() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: widget.technologies.map((tech) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: AppColors.cyan.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            tech,
            style: const TextStyle(
              color: AppColors.cyan,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDetails() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: AppColors.cyan.withValues(alpha: 0.35),
                  ),
                ),
                child: const Text(
                  'Flutter App',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 13,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: 'Close',
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textPrimary,
                  size: 27,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            widget.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 35),
          const Text(
            'TECHNOLOGIES',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          _buildTechnologies(),
          const Spacer(),

          if (_hasGithubUrl)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _openGithub,
                icon: const Icon(Icons.code_rounded),
                label: const Text(
                  'View on GitHub',
                  style: TextStyle(fontSize: 15),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.cyan,
                  side: const BorderSide(
                    color: AppColors.cyan,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.sizeOf(context).width;
          final isDesktop = screenWidth >= 850;

          final dialogContent = isDesktop
              ? Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(12),
                                child: Container(
                                  width: double.infinity,
                                  color: AppColors.surface,
                                  child: _buildMainImage(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildThumbnails(),
                            const SizedBox(height: 8),
                            Text(
                              images.isEmpty
                                  ? 'No images'
                                  : '${selectedIndex + 1} / ${images.length} screens',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      color: AppColors.border,
                    ),
                    Expanded(
                      flex: 6,
                      child: _buildDetails(),
                    ),
                  ],
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 280,
                      child: Container(
                        width: double.infinity,
                        color: AppColors.surface,
                        child: _buildMainImage(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: _buildThumbnails(),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildDetails(),
                      ),
                    ),
                  ],
                );

          return Center(
            child: Container(
              width: 1150,
              height: isDesktop
                  ? MediaQuery.sizeOf(context).height * 0.86
                  : MediaQuery.sizeOf(context).height * 0.90,
              constraints: const BoxConstraints(
                maxWidth: 1150,
                maxHeight: 850,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.cyan.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 35,
                    spreadRadius: 5,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: dialogContent,
            ),
          );
        },
      ),
    );
  }
}
