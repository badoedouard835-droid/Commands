import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/learning_models.dart';
import '../services/progress_service.dart';
import 'lesson_view_screen.dart';
import 'quiz_screen.dart';

class ModuleListScreen extends StatefulWidget {
  final CourseLanguage course;

  const ModuleListScreen({super.key, required this.course});

  @override
  State<ModuleListScreen> createState() => _ModuleListScreenState();
}

class _ModuleListScreenState extends State<ModuleListScreen> {
  String? _lastLessonId;
  List<String> _completedLessons = [];

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final last = await ProgressService.getLastLesson(widget.course.id);
    final completed = await ProgressService.getCompletedLessons();
    if (mounted) {
      setState(() {
        _lastLessonId = last;
        _completedLessons = completed;
      });
    }
  }

  void _resume() {
    if (_lastLessonId == null) return;
    
    Lesson? targetLesson;
    for (var mod in widget.course.modules) {
      for (var les in mod.lessons) {
        if (les.id == _lastLessonId) {
          targetLesson = les;
          break;
        }
      }
    }

    if (targetLesson != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LessonViewScreen(lesson: targetLesson!, course: widget.course),
        ),
      ).then((_) => _loadState());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text(widget.course.name),
        backgroundColor: AppTheme.surface,
      ),
      body: Column(
        children: [
          if (_lastLessonId != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: _ResumeCard(onTap: _resume),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: widget.course.modules.length,
              itemBuilder: (context, index) {
                final module = widget.course.modules[index];
                return _ModuleTile(
                  module: module,
                  course: widget.course,
                  completedLessons: _completedLessons,
                  onUpdate: _loadState,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final VoidCallback onTap;
  const _ResumeCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.accentPurple, AppTheme.accentCyan],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentPurple.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continuer l\'apprentissage',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Reprenez là où vous vous êtes arrêté.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final CourseModule module;
  final CourseLanguage course;
  final List<String> completedLessons;
  final VoidCallback onUpdate;

  const _ModuleTile({
    required this.module,
    required this.course,
    required this.completedLessons,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    int moduleCompleted = module.lessons.where((l) => completedLessons.contains(l.id)).length;
    double progress = module.lessons.isEmpty ? 0 : moduleCompleted / module.lessons.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(
          module.title,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              module.description,
              style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.surface2,
              color: course.gradient.first.withValues(alpha: 0.5),
              minHeight: 2,
            ),
          ],
        ),
        iconColor: course.gradient.first,
        children: [
          ...module.lessons.map((lesson) {
            bool isCompleted = completedLessons.contains(lesson.id);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: Icon(
                isCompleted ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 18,
                color: isCompleted ? AppTheme.accentGreen : AppTheme.textMuted,
              ),
              title: Text(
                lesson.title,
                style: GoogleFonts.inter(
                  fontSize: 14, 
                  color: isCompleted ? AppTheme.textMuted : AppTheme.textPrimary,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonViewScreen(lesson: lesson, course: course),
                  ),
                ).then((_) => onUpdate());
              },
            );
          }),
          if (module.quiz != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(quiz: module.quiz!, course: course),
                    ),
                  ).then((_) => onUpdate());
                },
                icon: const Icon(Icons.quiz_rounded),
                label: const Text('Tenter le Quiz'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: course.gradient.first,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
