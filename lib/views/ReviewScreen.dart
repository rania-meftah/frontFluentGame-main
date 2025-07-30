import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/review/review_bloc.dart';
import 'package:my_flutter_app/blocs/review/review_event.dart';
import 'package:my_flutter_app/blocs/review/review_state.dart';
import 'package:my_flutter_app/models/AnswerReview.model.dart';
import 'package:my_flutter_app/repositories/review_repository.dart';

class ReviewScreen extends StatelessWidget {
  final String lessonId; // ✅ Nouveau champ

  const ReviewScreen({super.key, required this.lessonId});

  int calculateScore(double accuracy, int retryCount) {
    if (accuracy < 80) return 0;
    if (retryCount == 1) return 100;
    if (retryCount == 2) return 80;
    if (retryCount == 3) return 60;
    if (retryCount == 4) return 40;
    return 20;
  }

  @override
  Widget build(BuildContext context) {
    final repository = ReviewRepository();

    return BlocProvider(
      create:
          (_) =>
              ReviewBloc(repository)
                ..add(FetchReviewEvent(lessonId: lessonId)), // ✅ Corrigé ici
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Lesson Review'),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            bottom: const TabBar(
              labelColor: Colors.cyan,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.cyan,
              tabs: [
                Tab(text: '🌟 Perfect on First Try'),
                Tab(text: '🔁 Repeated Attempts'),
              ],
            ),
          ),
          body: Column(
            children: [
              const SizedBox(height: 12),
              Image.asset('assets/images/review.png', height: 100),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<ReviewBloc, ReviewState>(
                  builder: (context, state) {
                    if (state is ReviewLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is ReviewError) {
                      return Center(child: Text("Error: ${state.message}"));
                    } else if (state is ReviewLoaded) {
                      final corrects =
                          state.reviews
                              .where((r) => r.retryCount == 1)
                              .toList();
                      final incorrects =
                          state.reviews.where((r) => r.retryCount > 1).toList();

                      return TabBarView(
                        children: [
                          _buildReviewList(corrects, true),
                          _buildReviewList(incorrects, false),
                        ],
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Continue",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewList(List<AnswerReview> reviews, bool isCorrectList) {
    if (reviews.isEmpty) {
      return const Center(child: Text("No words found."));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        final score = calculateScore(review.accuracy, review.retryCount);

        return Card(
          color: isCorrectList ? Colors.green[50] : Colors.red[50],
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            title: Text(
              review.word,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  review.retryCount == 1
                      ? "🌟 Pronounced correctly on the first try"
                      : "🔁 Mastered after ${review.retryCount} attempts",
                  style: TextStyle(
                    color:
                        review.retryCount == 1 ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text("🔁 Attempts: ${review.retryCount}"),
                Text("🎯 Score: $score%"),
                if (!isCorrectList && review.phonemeErrors.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "🔤 Incorrect phonemes: ${review.phonemeErrors.join(', ')}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
            trailing: Icon(
              isCorrectList
                  ? Icons.check_circle
                  : Icons.replay_circle_filled_outlined,
              color: isCorrectList ? Colors.green : Colors.red,
              size: 28,
            ),
          ),
        );
      },
    );
  }
}
