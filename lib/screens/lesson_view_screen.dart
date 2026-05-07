import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/learning_models.dart';
import '../services/progress_service.dart';

class LessonViewScreen extends StatefulWidget {
  final Lesson lesson;
  final CourseLanguage course;

  const LessonViewScreen({super.key, required this.lesson, required this.course});

  @override
  State<LessonViewScreen> createState() => _LessonViewScreenState();
}

class _LessonViewScreenState extends State<LessonViewScreen> {
  @override
  void initState() {
    super.initState();
    _saveCurrentProgress();
  }

  Future<void> _saveCurrentProgress() async {
    await ProgressService.saveLastLesson(widget.course.id, widget.lesson.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text(widget.lesson.title),
        backgroundColor: AppTheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.lesson.title,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.lesson.content,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppTheme.textPrimary,
                height: 1.6,
              ),
            ),
            if (widget.lesson.codeSnippet != null) ...[
              const SizedBox(height: 30),
              Text(
                'Exemple de code :',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Text(
                  widget.lesson.codeSnippet!,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    color: widget.course.gradient.first,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  await ProgressService.markLessonAsCompleted(widget.lesson.id);
                  if (mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.course.gradient.first,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Terminer et Valider'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
