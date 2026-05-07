class CommandModel {
  final String id;
  final String title;
  final String command;
  final String description;
  final String example;
  final String? output;
  final List<String> tags;
  final String categoryId;

  const CommandModel({
    required this.id,
    required this.title,
    required this.command,
    required this.description,
    required this.example,
    this.output,
    required this.tags,
    required this.categoryId,
  });
}
