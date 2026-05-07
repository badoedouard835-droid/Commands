import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/learning_models.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz;
  final CourseLanguage course;

  const QuizScreen({super.key, required this.quiz, required this.course});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _showExplanation = false;
  int? _selectedOptionIndex;

  void _onOptionSelected(int index) {
    if (_selectedOptionIndex != null) return;

    setState(() {
      _selectedOptionIndex = index;
      _showExplanation = true;
      if (index == widget.quiz.questions[_currentQuestionIndex].correctOptionIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
        _showExplanation = false;
      });
    } else {
      _showResultDialog();
    }
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('Quiz Terminé !', style: GoogleFonts.inter(color: Colors.white)),
        content: Text(
          'Votre score est de $_score / ${widget.quiz.questions.length}',
          style: GoogleFonts.inter(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.quiz.questions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text(widget.quiz.title),
        backgroundColor: AppTheme.surface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / widget.quiz.questions.length,
              backgroundColor: AppTheme.surface2,
              color: widget.course.gradient.first,
            ),
            const SizedBox(height: 30),
            Text(
              'Question ${_currentQuestionIndex + 1}/${widget.quiz.questions.length}',
              style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Text(
              question.text,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 30),
            ...List.generate(question.options.length, (index) {
              final isCorrect = index == question.correctOptionIndex;
              final isSelected = index == _selectedOptionIndex;
              
              Color borderColor = AppTheme.border;
              Color bgColor = AppTheme.surface;

              if (_showExplanation) {
                if (isCorrect) {
                  borderColor = AppTheme.accentGreen;
                  bgColor = AppTheme.accentGreen.withValues(alpha: 0.1);
                } else if (isSelected) {
                  borderColor = Colors.redAccent;
                  bgColor = Colors.redAccent.withValues(alpha: 0.1);
                }
              } else if (isSelected) {
                borderColor = widget.course.gradient.first;
              }

              return GestureDetector(
                onTap: () => _onOptionSelected(index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Text(
                        String.fromCharCode(65 + index) + '.',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: isSelected ? widget.course.gradient.first : AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          question.options[index],
                          style: GoogleFonts.inter(color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (_showExplanation) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  question.explanation,
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.course.gradient.first,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _currentQuestionIndex == widget.quiz.questions.length - 1 ? 'Terminer' : 'Suivant',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
