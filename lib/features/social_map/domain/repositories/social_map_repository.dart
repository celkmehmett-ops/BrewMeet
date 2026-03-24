import '../entities/map_user.dart';

abstract class SocialMapRepository {
  Future<List<MapUser>> fetchNearbyUsers();
}
