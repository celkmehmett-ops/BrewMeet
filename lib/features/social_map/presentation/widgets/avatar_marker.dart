import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/map_user.dart';

class AvatarMarker extends StatefulWidget {
  const AvatarMarker({
    super.key,
    required this.user,
    required this.isSelected,
    required this.onTap,
  });

  final MapUser user;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<AvatarMarker> createState() => _AvatarMarkerState();
}

class _AvatarMarkerState extends State<AvatarMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;

  bool get _shouldAnimateRing => widget.user.hasStory && widget.isSelected;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _syncRingTicker();
  }

  @override
  void didUpdateWidget(covariant AvatarMarker oldWidget) {
    super.didUpdateWidget(oldWidget);

    final shouldResync = oldWidget.isSelected != widget.isSelected ||
        oldWidget.user.hasStory != widget.user.hasStory;

    if (shouldResync) {
      _syncRingTicker();
    }
  }

  void _syncRingTicker() {
    if (_shouldAnimateRing) {
      if (!_ringController.isAnimating) {
        _ringController.repeat();
      }
    } else {
      _ringController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = switch (widget.user.activityLevel) {
      UserActivityLevel.low => 42.0,
      UserActivityLevel.medium => 52.0,
      UserActivityLevel.high => 62.0,
    };

    final glowColor = widget.user.hasStory ? AppTheme.neonPink : AppTheme.neonBlue;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: widget.isSelected ? 1.1 : 1.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: size + 14,
              height: size + 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(
                      alpha: widget.isSelected ? 0.45 : 0.18,
                    ),
                    blurRadius: widget.isSelected ? 26 : 16,
                    spreadRadius: widget.isSelected ? 3 : 1,
                  ),
                ],
              ),
              child: Center(
                child: widget.user.hasStory
                    ? (_shouldAnimateRing
                        ? _AnimatedStoryRing(
                            controller: _ringController,
                            size: size,
                            child: _AvatarImage(
                              size: size,
                              imageUrl: widget.user.avatarUrl,
                            ),
                          )
                        : _StaticStoryRing(
                            size: size,
                            child: _AvatarImage(
                              size: size,
                              imageUrl: widget.user.avatarUrl,
                            ),
                          ))
                    : _AvatarImage(
                        size: size,
                        imageUrl: widget.user.avatarUrl,
                      ),
              ),
            ),
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2340),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white12),
                ),
                child: Center(
                  child: Text(
                    widget.user.mood,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
            if (widget.user.isOnline)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.background,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStoryRing extends StatelessWidget {
  const _AnimatedStoryRing({
    required this.controller,
    required this.size,
    required this.child,
  });

  final AnimationController controller;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        child: child,
        builder: (context, child) {
          return Transform.rotate(
            angle: controller.value * math.pi * 2,
            child: Container(
              width: size + 8,
              height: size + 8,
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    AppTheme.neonPink,
                    AppTheme.neonPurple,
                    AppTheme.neonBlue,
                    AppTheme.neonPink,
                  ],
                ),
              ),
              child: child!,
            ),
          );
        },
      ),
    );
  }
}

class _StaticStoryRing extends StatelessWidget {
  const _StaticStoryRing({
    required this.size,
    required this.child,
  });

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: size + 8,
        height: size + 8,
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [
              AppTheme.neonPink,
              AppTheme.neonPurple,
              AppTheme.neonBlue,
              AppTheme.neonPink,
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage({
    required this.size,
    required this.imageUrl,
  });

  final double size;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1.4,
          ),
          image: DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.low,
          ),
        ),
      ),
    );
  }
}
