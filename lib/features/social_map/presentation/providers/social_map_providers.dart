import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_social_map_repository.dart';
import '../../domain/entities/map_user.dart';
import '../../domain/repositories/social_map_repository.dart';

class SocialMapState {
  const SocialMapState({
    this.selectedUserId,
    this.activeTabIndex = 2,
  });

  final String? selectedUserId;
  final int activeTabIndex;

  SocialMapState copyWith({
    String? selectedUserId,
    bool clearSelection = false,
    int? activeTabIndex,
  }) {
    return SocialMapState(
      selectedUserId: clearSelection ? null : selectedUserId ?? this.selectedUserId,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
    );
  }
}

class SocialMapController extends Notifier<SocialMapState> {
  @override
  SocialMapState build() => const SocialMapState();

  void selectUser(String userId) {
    state = state.copyWith(selectedUserId: userId);
  }

  void clearSelection() {
    state = state.copyWith(clearSelection: true);
  }

  void setTab(int index) {
    state = state.copyWith(activeTabIndex: index);
  }
}

final socialMapRepositoryProvider = Provider<SocialMapRepository>(
  (ref) => MockSocialMapRepository(),
);

final socialMapUsersProvider = FutureProvider<List<MapUser>>((ref) async {
  final repository = ref.watch(socialMapRepositoryProvider);
  return repository.fetchNearbyUsers();
});

final socialMapControllerProvider =
    NotifierProvider<SocialMapController, SocialMapState>(SocialMapController.new);

final selectedMapUserProvider = Provider<MapUser?>((ref) {
  final users = ref.watch(socialMapUsersProvider).valueOrNull ?? const <MapUser>[];
  final selectedId = ref.watch(socialMapControllerProvider).selectedUserId;

  if (selectedId == null) {
    return null;
  }

  for (final user in users) {
    if (user.id == selectedId) {
      return user;
    }
  }

  return null;
});

final onlineUsersCountProvider = Provider<int>((ref) {
  final users = ref.watch(socialMapUsersProvider).valueOrNull ?? const <MapUser>[];
  return users.where((u) => u.isOnline).length;
});

final nearbyUsersCountProvider = Provider<int>((ref) {
  final users = ref.watch(socialMapUsersProvider).valueOrNull ?? const <MapUser>[];
  return users.length;
});

final isPremiumUserProvider = Provider<bool>((ref) {
  // TODO: auth/subscription servisine bağlanacak.
  return false;
});
