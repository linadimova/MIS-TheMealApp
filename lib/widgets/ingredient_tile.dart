import 'package:flutter/material.dart';
import '../models/meal_detail.dart';

class IngredientTile extends StatelessWidget {
  final Ingredient ingredient;
  const IngredientTile({super.key, required this.ingredient});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.check_circle_outline),
      title: Text(ingredient.name),
      subtitle: Text(ingredient.measure),
    );
  }
}
