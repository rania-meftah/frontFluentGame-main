import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class LessonFailurePage extends StatefulWidget {
  final String word;
  final List<int> incorrectIndices;
  final int percent;
  final String imageUrl;
  final String recordedFile;
  final VoidCallback onNext;
  final VoidCallback? onRetry;
  final bool canRetry;
  final bool cooldownActive;
  final int cooldownSeconds;

  const LessonFailurePage({
    super.key,
    required this.word,
    required this.incorrectIndices,
    required this.percent,
    required this.imageUrl,
    required this.recordedFile,
    required this.onNext,
    this.onRetry,
    this.canRetry = true,
    this.cooldownActive = false,
    this.cooldownSeconds = 60,
  });

  @override
  State<LessonFailurePage> createState() => _LessonFailurePageState();
}

class _LessonFailurePageState extends State<LessonFailurePage> {
  final player = AudioPlayer();

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Widget _buildWordDisplay() {
    final letters = widget.word.split('');
    return Wrap(
      spacing: 4,
      children: List.generate(letters.length, (index) {
        final isIncorrect = widget.incorrectIndices.contains(index);
        return Text(
          letters[index],
          style: TextStyle(
            fontSize: 42,
            color: isIncorrect ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),
              _buildWordDisplay(),
              const SizedBox(height: 20),
              Image.asset(
                'assets/images/sad_heart.png',
                height: screenHeight * 0.3,
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  "Try again! You can do it!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () => player.play(DeviceFileSource(widget.recordedFile)),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/play_pronunciation.png',
                      height: 60,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "🔊 Listen to your pronunciation",
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text("Try Again"),
                  onPressed: widget.canRetry ? widget.onRetry : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor:
                        widget.canRetry ? Colors.orange : Colors.grey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
