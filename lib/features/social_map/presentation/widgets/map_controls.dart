import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_theme.dart';

class MapControls extends StatelessWidget {
  const MapControls({
    super.key,
    required this.controller,
    required this.homeCenter,
  });

  final MapController controller;
  final LatLng homeCenter;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ControlBtn(
          icon: Icons.add_rounded,
          tooltip: 'Zoom In',
          onTap: () => controller.move(
            controller.camera.center,
            (controller.camera.zoom + 1).clamp(3.0, 18.0),
          ),
        ),
        const SizedBox(height: 6),
        _ControlBtn(
          icon: Icons.remove_rounded,
          tooltip: 'Zoom Out',
          onTap: () => controller.move(
            controller.camera.center,
            (controller.camera.zoom - 1).clamp(3.0, 18.0),
          ),
        ),
        const SizedBox(height: 12),
        _ControlBtn(
          icon: Icons.my_location_rounded,
          tooltip: 'My Location',
          accentColor: AppTheme.neonBlue,
          onTap: () => controller.move(homeCenter, 13.5),
        ),
      ],
    );
  }
}

class _ControlBtn extends StatelessWidget {
  const _ControlBtn({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.accentColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: const Color(0xDD131B2C),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: accentColor?.withValues(alpha: 0.45) ?? Colors.white12,
              ),
              boxShadow: accentColor != null
                  ? [
                      BoxShadow(
                        color: accentColor!.withValues(alpha: 0.25),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: accentColor ?? Colors.white.withValues(alpha: 0.85),
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
