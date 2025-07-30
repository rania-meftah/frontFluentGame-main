abstract class ReviewEvent {}

class FetchReviewEvent extends ReviewEvent {
  final String lessonId;

  FetchReviewEvent({required this.lessonId});
}
