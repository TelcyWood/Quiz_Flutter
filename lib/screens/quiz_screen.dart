import 'package:flutter/material.dart';
import 'dart:io';
import '../models/joueur.dart';
import '../models/partie.dart';
import '../models/question.dart';
import '../services/quiz_service.dart';
import '../widgets/answer_button.dart';
import 'resultat_screen.dart';

class QuizScreen extends StatefulWidget {
  final Joueur joueur;
  final String difficulty;

  const QuizScreen({
    super.key,
    required this.joueur,
    required this.difficulty,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // ── État local ────────────────────────────────────────────────
  late Future<List<Question>> _futureQuestions;
  Partie? _partie;
  String? _selectedAnswer;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _futureQuestions = QuizService.fetchQuestions(
      difficulty: widget.difficulty,
    );
  }

  // ── Logique réponse ───────────────────────────────────────────
  void _repondre(String reponse) {
    if (_answered) return;

    setState(() {
      _selectedAnswer = reponse;
      _answered = true;
      _partie!.repondre(reponse);
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _partie!.questionSuivante();
        _selectedAnswer = null;
        _answered = false;
      });

      if (_partie!.isFinished) {
        widget.joueur.bestScore = _partie!.score;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultatScreen(
              joueur: widget.joueur,
              score: _partie!.score,
              total: _partie!.totalQuestions,
            ),
          ),
        );
      }
    });
  }

  // ── Couleur bouton ────────────────────────────────────────────
  Color _couleurReponse(String reponse) {
    if (!_answered) return const Color(0xFF4F46E5);
    if (reponse == _partie!.currentQuestion.correctAnswer) {
      return Colors.green;
    }
    if (reponse == _selectedAnswer) return Colors.red;
    return const Color(0xFF4F46E5);
  }

  // ── UI ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: FutureBuilder<List<Question>>(
          future: _futureQuestions,
          builder: (context, snapshot) {

            // ── État chargement ──
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Color(0xFF4F46E5),
                    ),
                    SizedBox(height: 16),
                    Text('Chargement des questions...'),
                  ],
                ),
              );
            }

            // ── État erreur ──
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off,
                          size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => setState(() {
                          _futureQuestions = QuizService.fetchQuestions(
                            difficulty: widget.difficulty,
                          );
                        }),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // ── État succès ──
            final questions = snapshot.data!;
            _partie ??= Partie(questions);

            final question = _partie!.currentQuestion;
            final answers = question.allAnswers;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Header : photo + pseudo + score ──
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFF4F46E5),
                        backgroundImage: widget.joueur.photoPath != null
                            ? FileImage(File(widget.joueur.photoPath!))
                            : null,
                        child: widget.joueur.photoPath == null
                            ? Text(
                          widget.joueur.pseudo[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.joueur.pseudo,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_partie!.score} / ${_partie!.totalQuestions}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Barre de progression ──
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _partie!.currentIndex /
                          _partie!.totalQuestions,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      color: const Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Question ${_partie!.currentIndex + 1}'
                        ' sur ${_partie!.totalQuestions}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),

                  // ── Catégorie ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      question.category,
                      style: const TextStyle(
                          color: Color(0xFF4F46E5), fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Texte de la question ──
                  Text(
                    question.questionText,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Boutons réponses ──
                  ...answers.map(
                        (reponse) => AnswerButton(
                      text: reponse,
                      color: _couleurReponse(reponse),
                      onTap: () => _repondre(reponse),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}