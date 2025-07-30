import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/leaderboard/leaderboard_bloc.dart';
import 'package:my_flutter_app/blocs/leaderboard/leaderboard_event.dart';
import 'package:my_flutter_app/blocs/leaderboard/leaderboard_state.dart';
import '../services/leaderboard_service.dart';

class LeaderboardPage extends StatefulWidget {
  final String? initialPeriod;

  const LeaderboardPage({super.key, this.initialPeriod});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  final List<String> periods = ['today', 'month', 'all'];
  late String selectedPeriod;
  late LeaderboardBloc leaderboardBloc;

  @override
  void initState() {
    super.initState();
    selectedPeriod = widget.initialPeriod ?? 'all';
    leaderboardBloc = LeaderboardBloc(LeaderboardService());
    leaderboardBloc.add(LoadLeaderboard(period: selectedPeriod));
  }

  void onPeriodChanged(String newPeriod) {
    setState(() {
      selectedPeriod = newPeriod;
    });
    leaderboardBloc.add(LoadLeaderboard(period: newPeriod));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: leaderboardBloc,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("FluentGame"),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        body: Column(
          children: [
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'today', label: Text("Today")),
                ButtonSegment(value: 'month', label: Text("Month")),
                ButtonSegment(value: 'all', label: Text("All Times")),
              ],
              selected: {selectedPeriod},
              onSelectionChanged:
                  (newSelection) => onPeriodChanged(newSelection.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
                builder: (context, state) {
                  if (state is LeaderboardLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is LeaderboardLoaded) {
                    final children = state.children;
                    if (children.isEmpty) {
                      return const Center(child: Text("Aucun participant"));
                    }

                    final top8 = children.take(8).toList();
                    final podium = top8.take(3).toList();
                    final rest = top8.skip(3).toList();

                    // 🔢 max score pour calcul dynamique
                    double maxScore = podium
                        .map((e) => e.score)
                        .fold(
                          0.0,
                          (prev, el) => el > prev ? el.toDouble() : prev,
                        );

                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (podium.length > 1)
                              buildPodiumItem(
                                podium[1],
                                maxScore,
                                Colors.green,
                              ),
                            if (podium.length > 0)
                              buildPodiumItem(podium[0], maxScore, Colors.blue),
                            if (podium.length > 2)
                              buildPodiumItem(
                                podium[2],
                                maxScore,
                                Colors.amber,
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ...rest.asMap().entries.map((entry) {
                          final index = entry.key;
                          final child = entry.value;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: getAvatarImage(child.avatar),
                              radius: 25,
                            ),
                            title: Text('${index + 4}. ${child.name}'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('${child.score}pt'),
                            ),
                          );
                        }).toList(),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: const Text("Next"),
                          ),
                        ),
                      ],
                    );
                  } else if (state is LeaderboardError) {
                    return Center(child: Text(state.message));
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPodiumItem(dynamic child, double maxScore, Color color) {
    double minHeight = 80;
    double maxHeight = 130;

    double height = minHeight;
    if (maxScore > 0) {
      height = minHeight + ((child.score / maxScore) * (maxHeight - minHeight));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: getAvatarImage(child.avatar),
          ),
          const SizedBox(height: 6),
          Text(child.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Container(
            height: height,
            width: 60,
            alignment: Alignment.center,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "${child.score}pt",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ImageProvider getAvatarImage(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return const AssetImage('assets/avatars/default_avatar.png');
    } else if (avatar.startsWith('http')) {
      return NetworkImage(avatar);
    } else {
      return AssetImage('assets/avatars/$avatar');
    }
  }
}
