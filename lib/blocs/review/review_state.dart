import 'package:my_flutter_app/models/AnswerReview.model.dart';

abstract class ReviewState {}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewLoaded extends ReviewState {
  final List<AnswerReview> reviews;

  ReviewLoaded({required this.reviews});
}

class ReviewError extends ReviewState {
  final String message;

  ReviewError({required this.message});
}
