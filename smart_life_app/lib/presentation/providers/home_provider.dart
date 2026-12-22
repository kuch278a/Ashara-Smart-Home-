import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_life_app/domain/models/home_model.dart';

class HomeState {
  final List<HomeModel> homes;
  final HomeModel? activeHome;
  final String? selectedRoomId;
  final bool isLoading;

  const HomeState({
    this.homes = const [],
    this.activeHome,
    this.selectedRoomId,
    this.isLoading = false,
  });

  HomeState copyWith({
    List<HomeModel>? homes,
    HomeModel? activeHome,
    String? selectedRoomId,
    bool? isLoading,
  }) {
    return HomeState(
      homes: homes ?? this.homes,
      activeHome: activeHome ?? this.activeHome,
      selectedRoomId: selectedRoomId ?? this.selectedRoomId,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier() : super(const HomeState()) {
    _load();
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 300));
    final homes = [
      HomeModel(id: 'home_1', name: 'My Home', location: 'Living'),
    ];
    state = state.copyWith(
      homes: homes,
      activeHome: homes.first,
      isLoading: false,
    );
  }

  void selectHome(HomeModel home) {
    state = state.copyWith(activeHome: home, selectedRoomId: null);
  }

  void selectRoom(String? roomId) {
    state = state.copyWith(selectedRoomId: roomId);
  }

  List<HomeModel> get filteredHomes => state.homes;
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier();
});
