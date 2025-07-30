import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/services/leaderboard_service.dart';
import 'leaderboard_event.dart';
import 'leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardService service;

  LeaderboardBloc(this.service) : super(LeaderboardInitial()) {
    on<LoadLeaderboard>((event, emit) async {
      emit(LeaderboardLoading());
      try {
        final data = await service.getLeaderboard(period: event.period);
        emit(LeaderboardLoaded(data));
      } catch (e) {
        print("❌ Erreur dans LeaderboardBloc: $e");
        emit(LeaderboardError("Erreur : ${e.toString()}"));
      }
    });
  }
}
