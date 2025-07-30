import '../../models/word_model.dart';

abstract class TestState {}

class TestInitial extends TestState {}

class TestLoading extends TestState {}

class TestLoaded extends TestState {
  final List<WordModel> words;
  final int currentIndex;
  final List<Map<String, dynamic>> wordResults;

  TestLoaded(this.words, this.currentIndex, this.wordResults);

  bool get isLast => currentIndex >= words.length - 1;

  WordModel? get currentWord {
    if (words.isEmpty || currentIndex >= words.length) return null;
    return words[currentIndex];
  }
}


class TestFinished extends TestState {
  final List<Map<String, dynamic>> wordResults;

  TestFinished(this.wordResults);
}

class TestError extends TestState {
  final String message;

  TestError(this.message);
}

class TestResultState extends TestState {
  final int score;
  final String feedback;
  final String level;

  TestResultState(this.score, this.feedback, this.level);
}
