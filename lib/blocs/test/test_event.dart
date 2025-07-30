abstract class TestEvent {}

class LoadTestWords extends TestEvent {}

class NextWord extends TestEvent {}

class FinishTest extends TestEvent {
  final List<Map<String, dynamic>> wordResults;
  final String langue;

  FinishTest(this.wordResults, this.langue);
}

class SaveResult extends TestEvent {
  final String wordId;
  final int accuracy;

  SaveResult({required this.wordId, required this.accuracy});
}
