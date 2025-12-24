import 'package:flutter/material.dart';
import '../quiz_data.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

// Helper class to store the shuffled state of a single question
class QuizSessionItem {
  final QuizQuestion question;
  final List<String> shuffledOptions;
  final int correctOptionIndex; // The new index of the correct answer after shuffling

  QuizSessionItem({
    required this.question, 
    required this.shuffledOptions, 
    required this.correctOptionIndex
  });
}

class _QuizPageState extends State<QuizPage> {
  // Store the processed questions here (with shuffled answers)
  List<QuizSessionItem> _sessionItems = [];
  
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _startNewQuiz();
  }

  // --- NEW LOGIC: SHUFFLE QUESTIONS AND OPTIONS ---
  void _startNewQuiz() {
    // 1. Get a random set of 10 questions from the master list
    List<QuizQuestion> allQuestions = List.from(masterQuizList);
    allQuestions.shuffle(); // Shuffle the order of questions
    
    int takeCount = allQuestions.length < 10 ? allQuestions.length : 10;
    List<QuizQuestion> selectedQuestions = allQuestions.sublist(0, takeCount);

    // 2. Process each question to shuffle its options
    List<QuizSessionItem> processedItems = selectedQuestions.map((q) {
      // Find the actual text string of the correct answer
      String correctAnswerText = q.options[q.correctIndex];

      // Create a copy of options and shuffle them
      List<String> currentOptions = List.from(q.options);
      currentOptions.shuffle();

      // Find where the correct answer moved to
      int newCorrectIndex = currentOptions.indexOf(correctAnswerText);

      return QuizSessionItem(
        question: q,
        shuffledOptions: currentOptions,
        correctOptionIndex: newCorrectIndex,
      );
    }).toList();
    
    setState(() {
      _sessionItems = processedItems;
      _currentQuestionIndex = 0;
      _score = 0;
      _isFinished = false;
    });
  }

  void _answerQuestion(int selectedIndex) {
    // Check against the NEW correct index (from the shuffled list)
    if (_sessionItems[_currentQuestionIndex].correctOptionIndex == selectedIndex) {
      _score++;
    }

    setState(() {
      if (_currentQuestionIndex < _sessionItems.length - 1) {
        _currentQuestionIndex++;
      } else {
        _isFinished = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kuis Arsitektur"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _sessionItems.isEmpty 
            ? const Center(child: CircularProgressIndicator()) 
            : (_isFinished ? _buildResultScreen() : _buildQuizScreen()),
      ),
    );
  }

  Widget _buildQuizScreen() {
    final sessionItem = _sessionItems[_currentQuestionIndex];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _sessionItems.length,
            minHeight: 10,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.secondary),
          ),
        ),
        const SizedBox(height: 20),
        
        // Question Counter
        Text(
          "Pertanyaan ${_currentQuestionIndex + 1} / ${_sessionItems.length}",
          style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),

        // Question Text
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
            ],
          ),
          child: Text(
            sessionItem.question.text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
          ),
        ),
        const SizedBox(height: 25),

        // Options (Using the shuffled list)
        Expanded(
          child: ListView.separated(
            itemCount: sessionItem.shuffledOptions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildOptionButton(sessionItem.shuffledOptions[index], index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton(String text, int index) {
    return ElevatedButton(
      onPressed: () => _answerQuestion(index),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        alignment: Alignment.centerLeft,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Text(
                String.fromCharCode(65 + index), // A, B, C, D label
                style: TextStyle(
                  fontSize: 12, 
                  color: Theme.of(context).colorScheme.primary, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text, 
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    double percentage = (_score / _sessionItems.length) * 100;
    Color resultColor = percentage >= 70 ? Colors.green : Colors.orange;
    String message = percentage >= 70 ? "Luar Biasa!" : "Terus Belajar!";

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            percentage >= 70 ? Icons.emoji_events_rounded : Icons.menu_book_rounded, 
            size: 100, 
            color: resultColor
          ),
          const SizedBox(height: 24),
          Text(
            message,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            "Skor Anda",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          Text(
            "$_score / ${_sessionItems.length}",
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: resultColor),
          ),
          const SizedBox(height: 40),
          
          ElevatedButton.icon(
            onPressed: _startNewQuiz,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Coba Lagi (Soal Baru)"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Kembali ke Menu Utama"),
          ),
        ],
      ),
    );
  }
}