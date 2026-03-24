import 'package:latlong2/latlong.dart';

enum UserActivityLevel { low, medium, high }

class MapUser {
  const MapUser({
    required this.id,
    required this.username,
    required this.locationName,
    required this.avatarUrl,
    required this.previewImageUrl,
    required this.position,
    required this.activityLevel,
    required this.hasStory,
    this.bio = '',
    this.mood = '😊',
    this.isOnline = false,
    this.followersCount = 0,
    this.distanceMeters = 0,
    this.tags = const [],
  });

  final String id;
  final String username;
  final String locationName;
  final String avatarUrl;
  final String previewImageUrl;
  final LatLng position;
  final UserActivityLevel activityLevel;
  final bool hasStory;
  final String bio;
  final String mood;
  final bool isOnline;
  final int followersCount;
  final int distanceMeters;
  final List<String> tags;
}
