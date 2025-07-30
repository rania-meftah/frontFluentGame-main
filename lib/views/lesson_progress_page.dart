import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressBloc.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressEvent.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressState.dart';

class LessonProgressPage extends StatefulWidget {
  final int currentLesson;
  const LessonProgressPage({super.key, required this.currentLesson});

  @override
  State<LessonProgressPage> createState() => _LessonProgressPageState();
}

class _LessonProgressPageState extends State<LessonProgressPage> {
  @override
  void initState() {
    super.initState();

    // ⚡ Débloque la leçon et met à jour le BLoC
    context.read<ProgressBloc>().add(CompleteCurrentLesson(widget.currentLesson));

    // ⏱️ Redirection automatique vers la prochaine leçon après 2 secondes
    Future.delayed(const Duration(seconds: 2), () {
      final nextLesson = widget.currentLesson + 1;
      if (nextLesson < 5) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text("Leçon ${nextLesson + 1}")),
              body: Center(child: Text("Bienvenue à la leçon ${nextLesson + 1}")),
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progression"),
        backgroundColor: Colors.cyan,
      ),
      body: BlocBuilder<ProgressBloc, ProgressState>(
        builder: (context, state) {
          if (state is ProgressLoaded) {
            return ListView.builder(
              itemCount: state.lessons.length,
              padding: const EdgeInsets.symmetric(vertical: 20),
              itemBuilder: (context, index) {
                final lesson = state.lessons[index];

                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 400 + (index * 150)),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 20),
                        child: child,
                      ),
                    );
                  },
                  child: GestureDetector(
                    onTap: lesson.isUnlocked
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Lancement ${lesson.title}..."),
                              ),
                            );
                          }
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          AnimatedScale(
                            scale: lesson.isCompleted ? 1.2 : 1.0,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: lesson.isCompleted
                                      ? Colors.amber
                                      : lesson.isUnlocked
                                          ? Colors.green
                                          : Colors.grey.shade400,
                                  width: 4,
                                ),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: CircleAvatar(
                                radius: 45,
                                backgroundColor: Colors.white,
                                backgroundImage: AssetImage(lesson.image),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            lesson.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: lesson.isUnlocked ? Colors.black : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
