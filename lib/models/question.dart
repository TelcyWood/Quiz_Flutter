class Question {
  final String _category;
  final String _difficulty;
  final String _questionText;
  final String _correctAnswer;
  final List<String> _incorrectAnswers;

  Question({
    required String category,
    required String difficulty,
    required String questionText,
    required String correctAnswer,
    required List<String> incorrectAnswers,
  })  : _category = category,
        _difficulty = difficulty,
        _questionText = questionText,
        _correctAnswer = correctAnswer,
        _incorrectAnswers = incorrectAnswers;

  // ── Constructeur nommé fromJson ───────────────────────────────
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      category:         _decode(json['category']      ?? 'Inconnue'),
      difficulty:       json['difficulty']             ?? 'medium',
      questionText:     _decode(json['question']       ?? ''),
      correctAnswer:    _decode(json['correct_answer'] ?? ''),
      incorrectAnswers: List<String>.from(
        (json['incorrect_answers'] ?? []).map((e) => _decode(e)),
      ),
    );
  }

  // ── Décodage HTML entities ────────────────────────────────────
  static String _decode(String text) {
    return text
        .replaceAll('&quot;',  '"')
        .replaceAll('&#039;',  "'")
        .replaceAll('&amp;',   '&')
        .replaceAll('&lt;',    '<')
        .replaceAll('&gt;',    '>')
        .replaceAll('&eacute;','é')
        .replaceAll('&egrave;','è')
        .replaceAll('&agrave;','à')
        .replaceAll('&ccedil;','ç')
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&hellip;','…')
        .replaceAll('&deg;',   '°')
        .replaceAll('&times;', '×')
        .replaceAll('&divide;','÷');
  }

  // ── Getters ───────────────────────────────────────────────────
  String get category       => _category;
  String get difficulty     => _difficulty;
  String get questionText   => _questionText;
  String get correctAnswer  => _correctAnswer;
  List<String> get incorrectAnswers => _incorrectAnswers;

  List<String> get allAnswers {
    final answers = [..._incorrectAnswers, _correctAnswer];
    answers.shuffle();
    return answers;
  }
}