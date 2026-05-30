import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';

class QuizService {
  static const String _baseUrl      = 'https://opentdb.com/api.php';
  static const String _translateUrl = 'https://api.mymemory.translated.net/get';

  // ── Dekodaj HTML entities ─────────────────────────────────────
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

  // ── Tradiksyon ────────────────────────────────────────────────
  static Future<String> _translate(String text) async {
    try {
      final uri = Uri.parse(
        '$_translateUrl?q=${Uri.encodeComponent(text)}&langpair=en|fr',
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return text;

      final data       = jsonDecode(response.body);
      final translated = data['responseData']['translatedText'] as String;

      return translated.isEmpty ? text : translated;
    } catch (_) {
      return text;
    }
  }

  static Future<List<String>> _translateList(List<String> texts) async {
    return Future.wait(texts.map((t) => _translate(t)));
  }

  // ── Fetch + dekode + tradui ───────────────────────────────────
  static Future<List<Question>> fetchQuestions({
    int amount = 10,
    String difficulty = 'medium',
  }) async {
    final uri = Uri.parse(
      '$_baseUrl?amount=$amount&difficulty=$difficulty&type=multiple',
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final int responseCode = data['response_code'];

      if (responseCode == 1) {
        throw Exception('Pas assez de questions disponibles.');
      }
      if (responseCode == 5) {
        throw Exception('Trop de requêtes. Réessayez dans 5 secondes.');
      }

      final List results = data['results'];
      final List<Question> questions = [];

      for (final json in results) {
        // 1. Dekode HTML anvan tradiksyon
        final rawQuestion  = _decode(json['question']       ?? '');
        final rawCorrect   = _decode(json['correct_answer'] ?? '');
        final rawIncorrect = List<String>.from(
          (json['incorrect_answers'] ?? []).map((e) => _decode(e)),
        );
        final rawCategory  = _decode(json['category']       ?? 'Inconnue');

        // 2. Tradui apre dekodaj
        final translatedQuestion  = await _translate(rawQuestion);
        final translatedCorrect   = await _translate(rawCorrect);
        final translatedIncorrect = await _translateList(rawIncorrect);
        final translatedCategory  = await _translate(rawCategory);

        questions.add(Question(
          category:         translatedCategory,
          difficulty:       json['difficulty'] ?? 'medium',
          questionText:     translatedQuestion,
          correctAnswer:    translatedCorrect,
          incorrectAnswers: translatedIncorrect,
        ));
      }

      return questions;

    } catch (e) {
      throw Exception('Impossible de charger les questions : $e');
    }
  }
}