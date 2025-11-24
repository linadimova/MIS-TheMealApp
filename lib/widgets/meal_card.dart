import 'package:flutter/material.dart';
import '../models/meal_summary.dart';

class MealCard extends StatelessWidget {
  final MealSummary meal;
  final VoidCallback onTap;
  const MealCard({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: GridTile(
        footer: Container(
          color: Colors.black54,
          padding: const EdgeInsets.all(6),
          child: Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
        ),
        child: Image.network(meal.thumb, fit: BoxFit.cover),
      ),
    );
  }
}
