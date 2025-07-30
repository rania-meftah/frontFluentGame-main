import 'package:flutter/material.dart';

class PronunciationSuccessPage extends StatelessWidget {
  final String word;
  final String imageUrl;
  final String recordedFile;
  final VoidCallback onNext;

  const PronunciationSuccessPage({
    super.key,
    required this.word,
    required this.imageUrl,
    required this.recordedFile,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: size.height,
        color: Colors.pink[50],
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              word,
              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Image.asset('assets/images/correct.png', height: 200),
            const SizedBox(height: 10),
            const Text(
              "Great job! You pronounced it correctly 🎉",
              style: TextStyle(
                fontSize: 25,
                color: Color.fromARGB(255, 247, 154, 67),
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton(onPressed: onNext, child: const Text("next")),
          ],
        ),
      ),
    );
  }
}
