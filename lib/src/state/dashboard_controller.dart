import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:mochioboy/src/data/models_api.dart';
import '../data/mochi_api.dart';

class DashboardData {
  final MochiState? state;
  final List<TempPoint> history;
  final bool loading;
  final String? error;

  const DashboardData({
    required this.state,
    required this.history,
    required this.loading,
    required this.error,
  });

  DashboardData copyWith({
    MochiState? state,
    List<TempPoint>? history,
    bool? loading,
    String? error,
  }) {
    return DashboardData(
      state: state ?? this.state,
      history: history ?? this.history,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  static const empty = DashboardData(
    state: null,
    history: <TempPoint>[],
    loading: false,
    error: null,
  );
}

final apiProvider = Provider<MochiApi>((ref) {
  // GANTI sesuai environment kamu:
  // Android Emulator -> http://10.0.2.2:8000
  // iOS Simulator/Desktop -> http://localhost:8000
  // HP fisik -> http://IP_LAPTOP_KAMU:8000
  return MochiApi('http://10.0.2.2:8000');
});

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardData>((ref) {
  return DashboardController(ref.read(apiProvider));
});

class DashboardController extends StateNotifier<DashboardData> {
  final MochiApi api;
  Timer? _poller;

  DashboardController(this.api) : super(DashboardData.empty) {
    refresh();
    _poller = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  Future<void> refresh() async {
    try {
      state = state.copyWith(loading: true, error: null);
      final s = await api.getState();
      final h = await api.getTempHistory(minutes: 60);
      state = state.copyWith(state: s, history: h, loading: false, error: null);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }
}