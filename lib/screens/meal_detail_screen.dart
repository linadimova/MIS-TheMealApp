import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../models/meal_detail.dart';
import '../widgets/ingredient_tile.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetail? preload;
  const MealDetailScreen({super.key, required this.mealId, this.preload});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final api = ApiService();
  Future<MealDetail>? _future;

  @override
  void initState() {
    super.initState();
    if (widget.preload != null && widget.preload!.id == widget.mealId) {
      _future = Future.value(widget.preload);
    } else {
      _future = api.fetchMealDetail(widget.mealId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe')),
      body: FutureBuilder<MealDetail>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.hasData) {
            return const Center(child: Text('Неуспешно вчитување'));
          }

          final meal = snap.data!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16/9,
                  child: Image.network(meal.thumb, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(meal.name, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 10),
                      Text(meal.instructions),
                      const SizedBox(height: 20),
                      Text("Ingredients:", style: Theme.of(context).textTheme.titleMedium),
                      ...meal.ingredients.map((i) => IngredientTile(ingredient: i)),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );

  }
}
