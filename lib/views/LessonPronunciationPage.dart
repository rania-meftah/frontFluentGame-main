/* Code complet avec compteur temps réel et image dans la popup */

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:my_flutter_app/repositories/lesson_repository.dart';
import 'package:my_flutter_app/utils.dart';
import 'package:my_flutter_app/views/lesson_failure_page.dart';
import 'package:my_flutter_app/views/lesson_success_page.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../constants.dart';
import '../../models/word_model.dart';
import '../../blocs/lesson/lesson_bloc.dart';
import '../../blocs/lesson/lesson_event.dart';
import '../../blocs/lesson/lesson_state.dart';
import '../views/lesson_completed_page.dart';

class LessonPronunciationPage extends StatefulWidget {
  final String domainId;
  final int lessonNumber;
  final String level;

  const LessonPronunciationPage({
    super.key,
    required this.domainId,
    required this.lessonNumber,
    required this.level,
  });

  @override
  State<LessonPronunciationPage> createState() =>
      _LessonPronunciationPageState();
}

class _LessonPronunciationPageState extends State<LessonPronunciationPage> {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _isRecording = false;
  String? _filePath;
  String? _recordedFilePath;
  List<Map<String, dynamic>> wordResults = [];
  WordModel? _lastFailedWord;
  List<String> _cachedImages = [];
  String? _currentWordId;

  int hearts = 5;
  List<Timer> heartTimers = [];
  List<DateTime?> heartRechargeTimes = List.filled(5, null);
  bool _isOnWaitPage = false;

  Timer? _globalTickTimer;

  @override
  void initState() {
    super.initState();

    // ✅ Vider les résultats de la session précédente
    wordResults = [];

    _initRecorder();

    context.read<LessonBloc>().add(
      LoadLessonWords(widget.domainId, widget.lessonNumber, widget.level),
    );
  }

  Future<void> _initRecorder() async {
    await Permission.microphone.request();
    await _recorder.openRecorder();
  }

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    _filePath = '${dir.path}/lesson_audio.aac';
    await _recorder.startRecorder(
      toFile: _filePath,
      codec: Codec.aacMP4,
      bitRate: 128000,
      sampleRate: 16000,
    );
    setState(() => _isRecording = true);
  }

  Future<void> _stopAndSend(WordModel wordModel) async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _recorder.stopRecorder();
    setState(() => _isRecording = false);

    final file = File(_filePath!);
    if (!await file.exists()) return;

    final player = AudioPlayer();
    await player.play(DeviceFileSource(_filePath!));

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/tests/check-pronunciation'),
      );
      request.fields['word'] = wordModel.word;
      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          _filePath!,
          contentType: MediaType('audio', 'aac'),
        ),
      );

      var streamedResponse = await request.send();
      final responseString = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final formatted = _formatResponse(responseString);

        final existingIndex = wordResults.indexWhere(
          (w) => w['word'] == wordModel.id,
        );

        if (existingIndex != -1) {
          wordResults[existingIndex]['retryCount'] += 1;
          wordResults[existingIndex]['accuracy'] = formatted['correct_percent'];
        } else {
          wordResults.add({
            'word': wordModel.id,
            'text': wordModel.word,
            'accuracy': formatted['correct_percent'],
            'retryCount': 1,
          });
        }

        // ✅ Mise à jour du WordModel pour que finishLesson envoie les bonnes données
        wordModel.accuracy = formatted['correct_percent'];
        if (existingIndex != -1) {
          wordModel.retryCount += 1;
        } else {
          wordModel.retryCount = 1;
        }

        print(
          "📊 MOT mis à jour → ${wordModel.word} | accuracy: ${wordModel.accuracy} | retries: ${wordModel.retryCount}",
        );

        setState(() {
          _recordedFilePath = _filePath;
        });

        _navigateToFeedback(wordModel, formatted);
      }
    } catch (e) {
      debugPrint('Erreur : $e');
    }
  }

  void _useHeart() {
    if (hearts > 0) {
      setState(() {
        final index = 5 - hearts;
        hearts--;
        heartRechargeTimes[index] = DateTime.now().add(
          const Duration(minutes: 6),
        );
      });
      _startHeartRechargeTimer();
    }
  }

  void _startHeartRechargeTimer() {
    final timer = Timer(const Duration(minutes: 6), () {
      if (mounted) {
        setState(() {
          for (int i = 0; i < 5; i++) {
            if (heartRechargeTimes[i] != null &&
                DateTime.now().isAfter(heartRechargeTimes[i]!)) {
              heartRechargeTimes[i] = null;
              hearts++;

              if (_isOnWaitPage && hearts > 0) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;

                  final scaffoldMessenger = ScaffoldMessenger.of(context);

                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.white,
                      duration: const Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(
                        top: 40,
                        left: 16,
                        right: 16,
                      ),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      content: Row(
                        children: [
                          Image.asset('assets/images/heart.png', height: 32),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              "🎉 A heart is ready! Resuming lesson...",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  // ✅ Redirige immédiatement SANS revenir à la racine
                  Future.delayed(const Duration(seconds: 3), () {
                    if (!mounted) return;
                    Navigator.of(
                      context,
                    ).pop(); // Ferme uniquement la page d'attente
                    Future.delayed(
                      const Duration(milliseconds: 300),
                      _retryLastFailedWord,
                    );
                  });
                });
              }

              break; // ne recharge qu’un cœur à la fois
            }
          }
        });
      }
    });

    heartTimers.add(timer);
  }

  void _retryLastFailedWord() {
    if (_lastFailedWord != null) {
      context.read<LessonBloc>().add(RepeatSpecificWord(_lastFailedWord!));
    } else {
      context.read<LessonBloc>().add(RepeatPreviousWord());
    }
  }

  void _showWaitPage() {
    _isOnWaitPage = true;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset("assets/images/empty_heart.png", height: 180),
                    const SizedBox(height: 20),
                    const Text(
                      "Out of Hearts 💔",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.0),
                      child: Text(
                        "Oops! You’ve run out of hearts.\nTake a little break and come back stronger! 💪",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "We’ll bring you back as soon as a heart is ready!",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 30),

                    // ✅ Nouveau bouton pour reprendre l'étape échouée
                    if (hearts > 0 && _lastFailedWord != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Future.delayed(
                            const Duration(milliseconds: 300),
                            _retryLastFailedWord,
                          );
                        },
                        icon: const Icon(Icons.replay),
                        label: const Text("🔁 Pick up where I left off"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _showHeartStatusDialog,
                      icon: const Icon(Icons.timer),
                      label: const Text("⏱ Time before next heart"),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    ).then((_) => _isOnWaitPage = false);
  }

  int _calculateScore() {
    int score = 0;
    for (var result in wordResults) {
      score += (result['accuracy'] as int);
    }
    return (score / wordResults.length).round();
  }

  void _onNext() async {
    final bloc = context.read<LessonBloc>();
    final state = bloc.state;

    if (!mounted || !(state is LessonLoaded || state is LessonLoadedExtended))
      return;

    final words =
        (state is LessonLoaded)
            ? state.words
            : (state as LessonLoadedExtended).words;

    final currentIndex =
        (state is LessonLoaded)
            ? state.currentIndex
            : (state as LessonLoadedExtended).currentIndex;

    final bool isLastWord = currentIndex + 1 >= words.length;

    if (isLastWord) {
      try {
        final repo = LessonRepository();
        final response = await repo.finishLesson(
          words,
          widget.domainId,
          widget.lessonNumber,
        );

        final String lessonId = response['lesson']['id'];
        final int backendScore = response['score'] ?? 0;
        final int correct =
            wordResults.where((w) => w['accuracy'] >= 80).length;
        final int wrong = wordResults.where((w) => w['accuracy'] < 80).length;

        if (!mounted) return;

        // ✅ Ne PAS faire pop() ici
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => LessonCompletedPage(
                  score: backendScore,
                  totalWords: words.length,
                  correctWords: correct,
                  wrongWords: wrong,
                  results: wordResults,
                  lessonNumber: widget.lessonNumber,
                  domain: widget.domainId,
                  lessonId: lessonId, // ✅ envoyé ici
                ),
          ),
        );
      } catch (e) {
        debugPrint("❌ Erreur repository: $e");
      }
    } else {
      Navigator.pop(context);
      await Future.delayed(const Duration(milliseconds: 200));
      bloc.add(NextLessonWord());
    }

    if (mounted) {
      setState(() => _recordedFilePath = null);
    }
  }

  void _onRetry() {
    Navigator.pop(context);
  }

  void _navigateToFeedback(WordModel wordModel, Map<String, dynamic> result) {
    final percent = result['correct_percent'] ?? 0;
    final incorrect = result['incorrect'] ?? [];
    final isCorrect = percent == 100 && incorrect.isEmpty;
    final imageUrl =
        wordModel.images != null && wordModel.images!.isNotEmpty
            ? baseUrl + wordModel.images!.first
            : '';

    if (!isCorrect) {
      _lastFailedWord = wordModel; // <-- Sauvegarde du mot échoué
      _useHeart();
      if (hearts <= 0) {
        _showWaitPage();
        return;
      }
    }

    final page =
        isCorrect
            ? LessonSuccessPage(
              word: wordModel.word,
              recordedFile: _recordedFilePath!,
              onNext: _onNext,
            )
            : LessonFailurePage(
              word: result['text'],
              incorrectIndices: incorrect,
              percent: percent,
              imageUrl: imageUrl,
              recordedFile: _recordedFilePath!,
              onNext: _onNext,
              onRetry: _onRetry,
              canRetry: hearts > 0,
              cooldownActive: false,
              cooldownSeconds: 0,
            );

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Map<String, dynamic> _formatResponse(String response) {
    try {
      final json = jsonDecode(response);
      final incorrect = List<int>.from(json['incorrect_indices'] ?? []);
      final totalLetters = (json['target_text'] ?? '').length;
      final correctCount = totalLetters - incorrect.length;
      final correctPercent =
          totalLetters > 0 ? (correctCount / totalLetters * 100).round() : 0;

      return {
        'text': json['target_text'] ?? '',
        'phonetic': json['target_phonetic'] ?? '',
        'incorrect': incorrect,
        'correct_percent': correctPercent,
        'raw': response,
      };
    } catch (_) {
      return {
        'text': '',
        'phonetic': '',
        'incorrect': [],
        'correct_percent': 0,
        'raw': response,
      };
    }
  }

  Future<List<String>> _filterValidImages(List<String> imagePaths) async {
    List<String> validImages = [];
    for (String img in imagePaths) {
      final url = fixUrl(img); // ✅ correction ici
      try {
        final res = await http.head(Uri.parse(url));
        if (res.statusCode == 200) validImages.add(img);
      } catch (_) {}
    }
    return validImages;
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    for (var t in heartTimers) {
      t.cancel();
    }
    _globalTickTimer?.cancel();
    super.dispose();
  }

  void _showHeartStatusDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final nextRecharge =
                heartRechargeTimes
                    .where((t) => t != null)
                    .cast<DateTime>()
                    .toList()
                  ..sort();

            final waitingHeart =
                nextRecharge.isNotEmpty ? nextRecharge.first : null;
            final remaining =
                waitingHeart != null
                    ? waitingHeart.difference(DateTime.now())
                    : Duration.zero;

            final minutes = remaining.inMinutes
                .remainder(60)
                .toString()
                .padLeft(2, '0');
            final seconds = remaining.inSeconds
                .remainder(60)
                .toString()
                .padLeft(2, '0');

            return AlertDialog(
              title: const Text("❤️ Next Heart Recharge"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset("assets/images/waiting.png", height: 100),
                  const SizedBox(height: 12),
                  if (waitingHeart != null)
                    Text(
                      "⌛ Next heart in $minutes:$seconds",
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'monospace',
                        color: Colors.black87,
                      ),
                    )
                  else
                    const Text(
                      "✅ All hearts are full!",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LessonBloc, LessonState>(
          builder: (context, state) {
            if (state is LessonLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is LessonLoadedExtended) {
              final word = state.currentWord;

              if (_currentWordId != word.id) {
                _currentWordId = word.id;
                _cachedImages = []; // Vide les images quand le mot change
              }
              final isSmall = MediaQuery.of(context).size.width < 600;

              final score = state.progressData['score'] ?? 0;
              final progress = state.progressData['progress'] ?? 0;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ✅ Affichage du score global et progression
                    Text(
                      "Score global : $score | Progression : $progress%",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ❤️ Les cœurs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < hearts
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 📊 Barre de progression
                    Text(
                      '${state.currentIndex + 1} / ${state.words.length}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (state.currentIndex + 1) / state.words.length,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation(Colors.orange),
                    ),
                    const SizedBox(height: 20),

                    // 🧠 Mot affiché + audio
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          word.word,
                          style: TextStyle(
                            fontSize: isSmall ? 32 : 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (word.wordAudio != null &&
                            word.wordAudio!.isNotEmpty)
                          GestureDetector(
                            onTap: () async {
                              final player = AudioPlayer();
                              await player.play(
                                UrlSource(baseUrl + word.wordAudio!),
                              );
                            },
                            child: Image.asset(
                              'assets/images/volume.png',
                              width: 60,
                            ),
                          ),
                      ],
                    ),

                    // 🖼️ Image du mot
                    if (word.images != null && word.images!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Image.network(
                          baseUrl + word.images!.first,
                          height: isSmall ? 180 : 250,
                          fit: BoxFit.contain,
                        ),
                      ),

                    // 🎙️ Micro
                    GestureDetector(
                      onTapDown: (_) => _startRecording(),
                      onTapUp: (_) => _stopAndSend(word),
                      child: Column(
                        children: [
                          Image.asset('assets/images/mic.png', width: 100),
                          const SizedBox(height: 10),
                          Text(
                            _isRecording
                                ? "🎙️ Recording..."
                                : "Press and speak",
                            style: const TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            // 🔁 Fallback pour les anciens états (sans progression)
            if (state is LessonLoaded) {
              final word = state.currentWord;

              // ✅ CORRECTION : pour forcer le changement d’image quand on passe à un nouveau mot
              if (_currentWordId != word.id) {
                _currentWordId = word.id;
                _cachedImages = [];
              }

              final isSmall = MediaQuery.of(context).size.width < 600;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < hearts
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${state.currentIndex + 1} / ${state.totalWords}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (state.currentIndex + 1) / state.totalWords,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation(Colors.orange),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          word!.word,
                          style: TextStyle(
                            fontSize: isSmall ? 32 : 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (word.wordAudio?.isNotEmpty == true)
                          GestureDetector(
                            onTap: () async {
                              final url = fixUrl(word.wordAudio!);
                              print("🎧 Audio URL: $url");
                              await _player.play(UrlSource(url));
                            },
                            child: Image.asset(
                              'assets/images/volume.png',
                              width: 80,
                              height: 80,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_cachedImages.isEmpty)
                      FutureBuilder<List<String>>(
                        future: _filterValidImages(word.images ?? []),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                                  ConnectionState.done &&
                              snapshot.hasData &&
                              snapshot.data!.isNotEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                setState(() {
                                  _cachedImages = snapshot.data!;
                                });
                              }
                            });
                          }
                          return const SizedBox();
                        },
                      )
                    else
                      _buildImage(fixUrl(_cachedImages.first), isSmall),

                    const SizedBox(height: 30),
                    GestureDetector(
                      onTapDown: (_) => _startRecording(),
                      onTapUp: (_) => _stopAndSend(word),
                      child: Column(
                        children: [
                          Image.asset('assets/images/mic.png', width: 100),
                          const SizedBox(height: 10),
                          Text(
                            _isRecording
                                ? "🎙️ Recording..."
                                : "Press and speak",
                            style: const TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is LessonError) {
              return Center(child: Text(state.message));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildImage(String url, bool isSmall) {
    print("🖼️ Image URL: $url");
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Image.network(
        url,
        height: isSmall ? 180 : 250,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text("❌ Image not found"),
      ),
    );
  }
}
