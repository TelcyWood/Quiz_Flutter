import 'question.dart';

class Partie {
  // ── Attributs privés ─────────────────────────────────────────
  final List<Question> _questions;
  int _currentIndex;
  int _score;

  // ── Constructeur ──────────────────────────────────────────────
  Partie(List<Question> questions)
      : _questions = questions,
        _currentIndex = 0,
        _score = 0;

  // ── Getters ───────────────────────────────────────────────────
  int      get score          => _score;
  int      get currentIndex   => _currentIndex;
  int      get totalQuestions => _questions.length;
  bool     get isFinished     => _currentIndex >= _questions.length;

  Question get currentQuestion => _questions[_currentIndex];

  // ── Méthodes ──────────────────────────────────────────────────
  bool repondre(String reponse) {
    final estCorrecte = reponse == currentQuestion.correctAnswer;
    if (estCorrecte) _score++;
    return estCorrecte;
  }

  void questionSuivante() {
    if (!isFinished) _currentIndex++;
  }
}