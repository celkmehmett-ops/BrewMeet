import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/map_user.dart';
import '../providers/social_map_providers.dart';
import '../widgets/avatar_marker.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/heatmap_overlay_layer.dart';
import '../widgets/map_info_card.dart';
import '../widgets/map_controls.dart';
import '../widgets/search_glass_bar.dart';

class SocialMapScreen extends ConsumerWidget {
  const SocialMapScreen({super.key});

  static const bool _performanceMode = true;
  static const LatLng _istanbulCenter = LatLng(41.0259, 28.9744);
  static const List<_MapPlace> _places = [
    _MapPlace(
      'p1',
      'Karaköy Kahvesi',
      'Cafe',
      LatLng(41.0249, 28.9746),
      hasEvent: true,
      eventEmoji: '🎧',
      animateEventPulse: true,
    ),
    _MapPlace('p2', 'Galata Brunch', 'Brunch', LatLng(41.0285, 28.9732)),
    _MapPlace(
      'p3',
      'Moda Coffee Lab',
      'Specialty',
      LatLng(40.9896, 29.0284),
      hasEvent: true,
      eventEmoji: '☕',
      animateEventPulse: true,
    ),
    _MapPlace('p4', 'Cihangir Roastery', 'Roastery', LatLng(41.0328, 28.9876)),
    _MapPlace(
      'p5',
      'Kadıköy Brew Bar',
      'Cafe',
      LatLng(40.9927, 29.0277),
      hasEvent: true,
      eventEmoji: '🎤',
    ),
    _MapPlace('p6', 'Nişantaşı Beans', 'Cafe', LatLng(41.0476, 28.9948)),
    _MapPlace('p7', 'Beşiktaş Morning', 'Breakfast', LatLng(41.0438, 29.0077)),
    _MapPlace('p8', 'Emirgan Chill', 'Garden', LatLng(41.1085, 29.0548)),
    _MapPlace('p9', 'Balat Artisan', 'Bakery', LatLng(41.0329, 28.9498)),
    _MapPlace(
      'p10',
      'Sultanahmet Tea',
      'Tea House',
      LatLng(41.0063, 28.9784),
      hasEvent: true,
      eventEmoji: '🫖',
      animateEventPulse: true,
    ),
    _MapPlace('p11', 'Şişli Corner', 'Cafe', LatLng(41.0605, 28.9872)),
    _MapPlace('p12', 'Ortaköy Terrace', 'View Point', LatLng(41.0472, 29.0254)),
    _MapPlace(
      'p13',
      'Bomonti Social',
      'Co-Work',
      LatLng(41.0608, 28.9818),
      hasEvent: true,
      eventEmoji: '🎶',
    ),
    _MapPlace('p14', 'Üsküdar Sunset', 'Tea Garden', LatLng(41.0234, 29.0159)),
    _MapPlace('p15', 'Fener Local', 'Dessert', LatLng(41.0295, 28.9449)),
    _MapPlace('p16', 'Levent Quick Bite', 'Lunch', LatLng(41.0794, 29.0148)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(socialMapControllerProvider);
    final usersAsync = ref.watch(socialMapUsersProvider);
    final selectedUser = ref.watch(selectedMapUserProvider);
    final isPremiumUser = ref.watch(isPremiumUserProvider);
    final nearbyUsersCount = ref.watch(nearbyUsersCountProvider);

    if (!isPremiumUser) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: usersAsync.when(
                  data: (users) => _NonPremiumClusterMap(
                    users: users,
                    totalCount: nearbyUsersCount,
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
              const Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(color: Color(0x7A0A0F1C)),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: _NonPremiumCountCard(count: nearbyUsersCount),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: FloatingBottomNav(
                      currentIndex: state.activeTabIndex,
                      onTap: (index) {
                        ref.read(socialMapControllerProvider.notifier).setTab(index);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SizedBox.expand(
        child: Stack(
          children: [
            // Harita tam ekran
            Positioned.fill(
              child: ColoredBox(
                color: AppTheme.background,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    usersAsync.when(
                      data: (users) => _MapCanvas(
                        places: _places,
                        users: users,
                        selectedUserId: state.selectedUserId,
                        onMapTap: () {
                          ref.read(socialMapControllerProvider.notifier).clearSelection();
                        },
                        onMarkerTap: (userId) {
                          ref.read(socialMapControllerProvider.notifier).selectUser(userId);
                        },
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(color: Color(0x660A0F1C)),
                      ),
                    ),
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(0, -0.2),
                              radius: 1.05,
                              colors: [
                                Color(0x24000000),
                                Color(0x55000000),
                                Color(0x880A0F1C),
                              ],
                              stops: [0.0, 0.62, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Isı haritası katmanı
                    if (!_performanceMode) const HeatmapOverlayLayer(),
                    // Map kontrolleri
                    Positioned(
                      right: 20,
                      top: 110,
                      child: usersAsync.maybeWhen(
                        data: (_) => MapControls(
                          controller: _MapCanvas._mapController,
                          homeCenter: SocialMapScreen._istanbulCenter,
                        ),
                        orElse: () => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Üstteki arama çubuğu - SafeArea ile güvenli alan
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: SearchGlassBar(),
                ),
              ),
            ),

            // Bilgi kartı
            Positioned(
              left: 20,
              right: 20,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 110),
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    offset: selectedUser == null ? const Offset(0, 0.25) : Offset.zero,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: selectedUser == null ? 0 : 1,
                      child: IgnorePointer(
                        ignoring: selectedUser == null,
                        child: selectedUser == null
                            ? const SizedBox.shrink()
                            : MapInfoCard(user: selectedUser),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Alt navigasyon - SafeArea ile doğru konumlandırma
            Positioned(
              left: 20,
              right: 20,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: FloatingBottomNav(
                    currentIndex: state.activeTabIndex,
                    onTap: (index) {
                      ref.read(socialMapControllerProvider.notifier).setTab(index);
                    },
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

class _NonPremiumClusterMap extends StatefulWidget {
  const _NonPremiumClusterMap({
    required this.users,
    required this.totalCount,
  });

  final List<MapUser> users;
  final int totalCount;

  @override
  State<_NonPremiumClusterMap> createState() => _NonPremiumClusterMapState();
}

class _NonPremiumClusterMapState extends State<_NonPremiumClusterMap> {
  static final MapController _controller = MapController();
  static const double _profileZoomThreshold = 13.2;
  static const int _maxProfileMarkers = 8;

  double _zoom = 11.2;

  List<_ClusterNode> _buildClusters(List<MapUser> users, double zoom) {
    final cellSize = switch (zoom) {
      < 10.5 => 0.13,
      < 11.5 => 0.08,
      < 12.3 => 0.05,
      < 13.2 => 0.03,
      _ => 0.018,
    };

    final Map<String, _ClusterAccumulator> groups = {};

    for (final user in users) {
      final x = (user.position.latitude / cellSize).floor();
      final y = (user.position.longitude / cellSize).floor();
      final key = '$x:$y';

      final existing = groups[key];
      if (existing == null) {
        groups[key] = _ClusterAccumulator(
          latSum: user.position.latitude,
          lngSum: user.position.longitude,
          count: 1,
        );
      } else {
        groups[key] = _ClusterAccumulator(
          latSum: existing.latSum + user.position.latitude,
          lngSum: existing.lngSum + user.position.longitude,
          count: existing.count + 1,
        );
      }
    }

    return groups.values
        .map(
          (e) => _ClusterNode(
            center: LatLng(e.latSum / e.count, e.lngSum / e.count),
            count: e.count,
          ),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final showProfiles = _zoom >= _profileZoomThreshold;
    final visibleProfiles = widget.users.take(_maxProfileMarkers).toList(growable: false);
    final clusters = _buildClusters(widget.users, _zoom);

    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: SocialMapScreen._istanbulCenter,
            initialZoom: _zoom,
            minZoom: 3,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.drag | InteractiveFlag.doubleTapZoom,
            ),
            onPositionChanged: (position, _) {
              final nextZoom = position.zoom;
              if ((nextZoom - _zoom).abs() > 0.09) {
                setState(() {
                  _zoom = nextZoom;
                });
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'dev.futuristic.social.map',
              panBuffer: 0,
              keepBuffer: 1,
            ),
            if (!showProfiles)
              MarkerLayer(
                markers: clusters
                    .map(
                      (cluster) => Marker(
                        width: 54,
                        height: 54,
                        point: cluster.center,
                        child: _ClusterBubble(count: cluster.count),
                      ),
                    )
                    .toList(growable: false),
              )
            else
              MarkerLayer(
                markers: visibleProfiles
                    .map(
                      (user) => Marker(
                        width: 40,
                        height: 40,
                        point: user.position,
                        child: _NonPremiumProfileMarker(user: user),
                      ),
                    )
                    .toList(growable: false),
              ),
          ],
        ),
        Positioned(
          right: 20,
          top: 120,
          child: MapControls(
            controller: _controller,
            homeCenter: SocialMapScreen._istanbulCenter,
          ),
        ),
      ],
    );
  }
}

class _ClusterAccumulator {
  const _ClusterAccumulator({
    required this.latSum,
    required this.lngSum,
    required this.count,
  });

  final double latSum;
  final double lngSum;
  final int count;
}

class _ClusterNode {
  const _ClusterNode({required this.center, required this.count});

  final LatLng center;
  final int count;
}

class _ClusterBubble extends StatelessWidget {
  const _ClusterBubble({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC1C2A45),
          border: Border.all(color: AppTheme.neonBlue.withValues(alpha: 0.7), width: 1.2),
        ),
        alignment: Alignment.center,
        child: Text(
          '$count',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _NonPremiumProfileMarker extends StatelessWidget {
  const _NonPremiumProfileMarker({required this.user});

  final MapUser user;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          user.avatarUrl,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: Color(0xCC22324F),
            child: Icon(Icons.person, size: 18, color: Colors.white70),
          ),
        ),
      ),
    );
  }
}

class _MapCanvas extends StatelessWidget {
  const _MapCanvas({
    required this.places,
    required this.users,
    required this.selectedUserId,
    required this.onMapTap,
    required this.onMarkerTap,
  });

  final List<_MapPlace> places;
  final List<MapUser> users;
  final String? selectedUserId;
  final VoidCallback onMapTap;
  final ValueChanged<String> onMarkerTap;

  static final MapController _mapController = MapController();
  static const int _maxVisiblePlaces = 10;
  static const int _maxVisibleUsers = 8;

  @override
  Widget build(BuildContext context) {
    final visiblePlaces = places.take(_maxVisiblePlaces).toList(growable: false);

    final selectedUser = selectedUserId == null
        ? null
        : users.where((u) => u.id == selectedUserId).firstOrNull;

    final onlineUsers = users.where((u) => u.isOnline && u.id != selectedUserId);

    final visibleUsers = <MapUser>[
      if (selectedUser != null) selectedUser,
      ...onlineUsers.take(selectedUser != null ? _maxVisibleUsers - 1 : _maxVisibleUsers),
    ];

    if (visibleUsers.isEmpty) {
      visibleUsers.addAll(users.take(_maxVisibleUsers));
    }

    return SizedBox.expand(
      child: ClipRect(
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: SocialMapScreen._istanbulCenter,
            initialZoom: 12.4,
            minZoom: 3,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.drag | InteractiveFlag.doubleTapZoom,
            ),
            onTap: (_, __) => onMapTap(),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'dev.futuristic.social.map',
              panBuffer: 0,
              keepBuffer: 1,
            ),
            MarkerLayer(
              markers: visiblePlaces
                  .map(
                    (place) => Marker(
                      width: 56,
                      height: 56,
                      point: place.position,
                      alignment: Alignment.center,
                      child: _PlaceMarker(place: place),
                    ),
                  )
                  .toList(growable: false),
            ),
            MarkerLayer(
              markers: visibleUsers.map((user) {
                final isSelected = selectedUserId == user.id;
                final markerSize = isSelected
                    ? switch (user.activityLevel) {
                        UserActivityLevel.low => 56.0,
                        UserActivityLevel.medium => 66.0,
                        UserActivityLevel.high => 78.0,
                      }
                    : 26.0;

                return Marker(
                  width: markerSize,
                  height: markerSize,
                  point: user.position,
                  alignment: Alignment.center,
                  child: isSelected
                      ? AvatarMarker(
                          user: user,
                          isSelected: true,
                          onTap: () => onMarkerTap(user.id),
                        )
                      : _LiteUserMarker(
                          user: user,
                          onTap: () => onMarkerTap(user.id),
                        ),
                );
              }).toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _NonPremiumCountCard extends StatelessWidget {
  const _NonPremiumCountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xD0162136),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55131B2C),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium_rounded, color: AppTheme.neonOrange, size: 32),
          const SizedBox(height: 10),
          const Text(
            'Premium Feature',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            '$count kişi şu an yakında',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFE5EDFF),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mekanları ve canlı haritayı görmek için Premium gerekli.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xB3FFFFFF),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPlace {
  const _MapPlace(
    this.id,
    this.name,
    this.category,
    this.position, {
    this.hasEvent = false,
    this.eventEmoji = '✨',
    this.animateEventPulse = false,
  });

  final String id;
  final String name;
  final String category;
  final LatLng position;
  final bool hasEvent;
  final String eventEmoji;
  final bool animateEventPulse;
}

class _LiteUserMarker extends StatelessWidget {
  const _LiteUserMarker({
    required this.user,
    required this.onTap,
  });

  final MapUser user;
  final VoidCallback onTap;

  Color get _dotColor {
    if (user.isOnline) {
      return const Color(0xFF58D68D);
    }

    return switch (user.activityLevel) {
      UserActivityLevel.low => const Color(0xFF7082A8),
      UserActivityLevel.medium => AppTheme.neonBlue,
      UserActivityLevel.high => AppTheme.neonPink,
    };
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _dotColor.withValues(alpha: 0.78),
            border: Border.all(color: Colors.white24, width: 1.1),
          ),
        ),
      ),
    );
  }
}

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.place});

  final _MapPlace place;

  bool get _isCafeLike {
    final c = place.category.toLowerCase();
    return c.contains('cafe') || c.contains('coffee') || c.contains('roastery');
  }

  IconData get _icon {
    final c = place.category.toLowerCase();
    if (_isCafeLike || c.contains('tea')) {
      return Icons.local_cafe_rounded;
    }
    if (c.contains('bakery') || c.contains('dessert')) {
      return Icons.bakery_dining_rounded;
    }
    if (c.contains('garden') || c.contains('view')) {
      return Icons.park_rounded;
    }
    return Icons.storefront_rounded;
  }

  Color get _eventPulseColor {
    final c = place.category.toLowerCase();
    if (_isCafeLike) {
      return AppTheme.neonOrange;
    }
    if (c.contains('tea')) {
      return AppTheme.neonPurple;
    }
    if (c.contains('bakery') || c.contains('dessert')) {
      return AppTheme.neonPink;
    }
    return AppTheme.neonBlue;
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xE8192336),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: (_isCafeLike ? AppTheme.neonOrange : AppTheme.neonBlue)
                      .withValues(alpha: 0.58),
                ),
              ),
              child: Icon(
                _icon,
                size: 22,
                color: _isCafeLike ? AppTheme.neonOrange : AppTheme.neonBlue,
              ),
            ),
            if (place.hasEvent)
              Positioned(
                top: -5,
                right: -5,
                child: _PlaceEventBadge(
                  emoji: place.eventEmoji,
                  pulseColor: _eventPulseColor,
                  animate: place.animateEventPulse,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaceEventBadge extends StatelessWidget {
  const _PlaceEventBadge({
    required this.emoji,
    required this.pulseColor,
    required this.animate,
  });

  final String emoji;
  final Color pulseColor;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return _EventBadgeBody(emoji: emoji);
    }

    return _AnimatedPlaceEventBadge(
      emoji: emoji,
      pulseColor: pulseColor,
    );
  }
}

class _AnimatedPlaceEventBadge extends StatefulWidget {
  const _AnimatedPlaceEventBadge({
    required this.emoji,
    required this.pulseColor,
  });

  final String emoji;
  final Color pulseColor;

  @override
  State<_AnimatedPlaceEventBadge> createState() => _AnimatedPlaceEventBadgeState();
}

class _AnimatedPlaceEventBadgeState extends State<_AnimatedPlaceEventBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);

    _scale = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: _EventBadgeBody(emoji: widget.emoji),
        builder: (context, child) {
          return Transform.scale(
            scale: _scale.value,
            child: child,
          );
        },
      ),
    );
  }
}

class _EventBadgeBody extends StatelessWidget {
  const _EventBadgeBody({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: Center(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 10),
        ),
      ),
    );
  }
}
