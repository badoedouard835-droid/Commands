import 'package:flutter/material.dart';

class CourseLanguage {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final List<CourseModule> modules;

  CourseLanguage({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.modules,
  });
}

class CourseModule {
  final String id;
  final String title;
  final String description;
  final List<Lesson> lessons;
  final Quiz? quiz;

  CourseModule({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
    this.quiz,
  });
}

class Lesson {
  final String id;
  final String title;
  final String content;
  final String? codeSnippet;
  final String? language;

  Lesson({
    required this.id,
    required this.title,
    required this.content,
    this.codeSnippet,
    this.language,
  });
}

class Quiz {
  final String id;
  final String title;
  final List<Question> questions;

  Quiz({
    required this.id,
    required this.title,
    required this.questions,
  });
}

class Question {
  final String id;
  final String text;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });
}
