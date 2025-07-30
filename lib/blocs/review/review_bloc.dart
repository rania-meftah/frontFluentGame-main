import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/review/review_event.dart';
import 'package:my_flutter_app/blocs/review/review_state.dart';
import 'package:my_flutter_app/models/AnswerReview.model.dart';
import 'package:my_flutter_app/repositories/review_repository.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewRepository repository;

  ReviewBloc(this.repository) : super(ReviewInitial()) {
    on<FetchReviewEvent>(_onFetchReview);
  }

  Future<void> _onFetchReview(
    FetchReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewLoading());
    try {
      final reviews = await repository.fetchReviews(lessonId: event.lessonId);
      emit(ReviewLoaded(reviews: reviews));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }
}
