import 'package:flutter/material.dart';
import '../models/meal_summary.dart';

class MealCard extends StatelessWidget {
  final MealSummary meal;
  final VoidCallback onTap;
  final Function(MealSummary) onFavoriteToggle;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: onTap,
          child: GridTile(
            footer: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(6),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            child: Image.network(meal.thumb, fit: BoxFit.cover),
          ),
        ),

        Positioned(
          right: 8,
          top: 8,
          child: GestureDetector(
            onTap: () => onFavoriteToggle(meal),
            child: Icon(
              meal.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: meal.isFavorite ? Colors.red : Colors.white,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }
}
