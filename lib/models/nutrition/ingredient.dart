class Ingredient {
  final int id;
  final String name;
  final int energy;

  const Ingredient({
    required this.id,
    required this.name,
    required this.energy,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as int,
      name: json['name'] as String,
      energy: json['energy'] as int,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'energy': energy};
}
