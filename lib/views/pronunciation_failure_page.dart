import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class PronunciationFailurePage extends StatelessWidget {
  final String word;
  final List<int> incorrectIndices;
  final int percent;
  final String imageUrl;
  final String recordedFile;
  final String? wordAudio;
  final VoidCallback onNext;

  const PronunciationFailurePage({
    super.key,
    required this.word,
    required this.incorrectIndices,
    required this.percent,
    required this.imageUrl,
    required this.recordedFile,
    required this.onNext,
    this.wordAudio,
  });

  RichText buildColoredText(String text, List<int> incorrectIndices) {
    final textRunes = text.runes.toList();
    List<InlineSpan> spans = [];

    for (int i = 0; i < textRunes.length; i++) {
      final isIncorrect = incorrectIndices.contains(i);
      spans.add(
        TextSpan(
          text: String.fromCharCode(textRunes[i]),
          style: TextStyle(
            color: isIncorrect ? Colors.red : Colors.black,
            fontSize: 42,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return RichText(text: TextSpan(children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final player = AudioPlayer(); // Ajouté ici pour jouer les deux sons

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: size.height,
        color: Colors.pink[50],
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ligne : Mot coloré + icône audio
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildColoredText(word, incorrectIndices),
                const SizedBox(width: 10),
                if (wordAudio?.isNotEmpty == true)
                  GestureDetector(
                    onTap: () async {
                      await player.play(UrlSource(wordAudio!));
                    },
                    child: Image.asset(
                      'assets/images/volume.png',
                      width: 50,
                      height: 50,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              "❌ $percent% correct letters",
              style: const TextStyle(fontSize: 18, color: Colors.red),
            ),

            const SizedBox(height: 20),
            Image.network(imageUrl, height: size.height * 0.3),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: () async {
                await player.play(DeviceFileSource(recordedFile));
              },
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/play_pronunciation.png',
                    height: 60,
                  ),
                  const Text("Listen to yourself"),
                ],
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton(onPressed: onNext, child: const Text("Next")),
          ],
        ),
      ),
    );
  }
}
