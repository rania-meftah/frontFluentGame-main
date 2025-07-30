abstract class LeaderboardEvent {}

class LoadLeaderboard extends LeaderboardEvent {
  final String period; // today, month, all

  LoadLeaderboard({this.period = "all"});
}
