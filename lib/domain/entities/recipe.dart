class Recipe {
  final String id;
  final String name;
  final String description;
  final String ingredients; // comma-separated list
  final String steps; // instructions

  Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.steps,
  });
}
