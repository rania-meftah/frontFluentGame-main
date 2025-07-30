import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:my_flutter_app/models/word_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import '../../constants.dart';
import '../../utils.dart'; // ✅ import utils ici
import '../../blocs/test/test_bloc.dart';
import '../../blocs/test/test_event.dart';
import '../../blocs/test/test_state.dart';
import 'pronunciation_success_page.dart';
import 'pronunciation_failure_page.dart';

class PronunciationPage extends StatefulWidget {
  const PronunciationPage({super.key, required List<WordModel> words});

  @override
  State<PronunciationPage> createState() => _PronunciationPageState();
}

class _PronunciationPageState extends State<PronunciationPage> {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _isRecording = false;
  String? _filePath;
  List<String> _cachedImages = [];
  String? _currentWordId;

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) return;
    await _recorder.openRecorder();
  }

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    _filePath = '${dir.path}/audio.aac';
    await _recorder.startRecorder(
      toFile: _filePath,
      codec: Codec.aacMP4,
      bitRate: 128000,
      sampleRate: 16000,
    );
    setState(() => _isRecording = true);
  }

  Future<void> _stopAndSend(WordModel wordModel) async {
    await Future.delayed(const Duration(seconds: 1));
    await _recorder.stopRecorder();
    setState(() => _isRecording = false);

    final file = File(_filePath!);
    if (!await file.exists()) return;
    final bytes = await file.readAsBytes();
    if (bytes.length < 1000) return;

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

        context.read<TestBloc>().add(
          SaveResult(
            wordId: wordModel.id,
            accuracy: formatted['correct_percent'],
          ),
        );

        if (_cachedImages.isEmpty) {
          _cachedImages = await _filterValidImages(wordModel.images ?? []);
        }

        final imageUrl =
            _cachedImages.isNotEmpty ? fixUrl(_cachedImages.first) : '';

        final page =
            formatted['correct_percent'] == 100 &&
                    formatted['incorrect'].isEmpty
                ? PronunciationSuccessPage(
                  word: wordModel.word,
                  imageUrl: imageUrl,
                  recordedFile: _filePath!,
                  onNext: () {
                    context.read<TestBloc>().add(NextWord());
                    Navigator.pop(context);
                  },
                )
                : PronunciationFailurePage(
                  word: formatted['text'],
                  incorrectIndices: formatted['incorrect'],
                  percent: formatted['correct_percent'],
                  imageUrl: imageUrl,
                  recordedFile: _filePath!,
                  onNext: () {
                    context.read<TestBloc>().add(NextWord());
                    Navigator.pop(context);
                  },
                );

        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      }
    } catch (e) {
      print("Error during sending: $e");
    }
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
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestBloc, TestState>(
      builder: (context, state) {
        if (state is TestLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TestLoaded) {
          final word = state.currentWord;

          if (_currentWordId != word?.id) {
            _currentWordId = word?.id;
            _cachedImages = [];
          }

          final size = MediaQuery.of(context).size;
          final isSmall = size.width < 600;

          return Scaffold(
            body: Container(
              width: double.infinity,
              height: size.height,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                        if (snapshot.connectionState == ConnectionState.done &&
                            snapshot.hasData &&
                            snapshot.data!.isNotEmpty) {
                          _cachedImages = snapshot.data!;
                          return _buildImage(
                            fixUrl(_cachedImages.first),
                            isSmall,
                          );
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
                        Image.asset(
                          'assets/images/mic.png',
                          width: isSmall ? 100 : 120,
                          height: isSmall ? 100 : 120,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _isRecording ? '🎙️ Recording...' : 'Tap and speak',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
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
