import 'dart:math';
import 'package:flutter/material.dart';

class LessonSuccessPage extends StatelessWidget {
  final String word;
  final String recordedFile;
  final VoidCallback onNext;

  const LessonSuccessPage({
    super.key,
    required this.word,
    required this.recordedFile,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Liste des images de succès
    final successImages = [
      'assets/images/success_1.png',
      'assets/images/success_2.png',
      'assets/images/success_3.png',
      'assets/images/success_4.png',
      'assets/images/success_5.png',
    ];

    // Choisir une image aléatoire
    final random = Random();
    final selectedImage = successImages[random.nextInt(successImages.length)];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: size.height,
        color: Colors.green[50],
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              word,
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Image.asset(selectedImage, height: 200),
            const SizedBox(height: 20),
            const Text(
              "Great job! You said it perfectly! 🎉",
              style: TextStyle(
                fontSize: 24,
                color: Color.fromARGB(255, 255, 174, 99),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward),
              label: const Text("Next"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 255, 174, 99),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
