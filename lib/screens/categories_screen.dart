import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import '../models/meal_summary.dart';
import '../screens/meals_by_category_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/meal_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final api = ApiService();
  late Future<List<MealCategory>> _future;

  final List<MealSummary> favorites = [];

  @override
  void initState() {
    super.initState();
    _future = api.fetchCategories();
  }

  void _openRandom() async {
    final random = await api.fetchRandomMeal();
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          mealId: random.id,
          preload: random,
        ),
      ),
    );
  }

  void toggleFavorite(MealSummary meal) {
    setState(() {
      if (favorites.any((f) => f.id == meal.id)) {
        favorites.removeWhere((f) => f.id == meal.id);
      } else {
        favorites.add(meal);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final cats = await _future;
              if (!context.mounted) return;

              showSearch(
                context: context,
                delegate: CategorySearchDelegate(cats),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(
                    favorites: favorites,
                    onToggleFavorite: toggleFavorite,
                  ),
                ),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.casino),
            onPressed: _openRandom,
          ),
        ],
      ),

      body: FutureBuilder<List<MealCategory>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text('Нема категории'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final c = data[i];

              return CategoryCard(
                category: c,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MealsByCategoryScreen(
                        category: c.name,
                        favorites: favorites,
                        onToggleFavorite: toggleFavorite,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
class CategorySearchDelegate extends SearchDelegate<MealCategory?> {
  final List<MealCategory> categories;

  CategorySearchDelegate(this.categories);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final q = query.toLowerCase().trim();

    final filtered = q.isEmpty
        ? categories
        : categories.where((c) => c.name.toLowerCase().contains(q)).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Нема совпаѓања'));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final c = filtered[i];

        return ListTile(
          leading: Image.network(
            c.thumb,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
          title: Text(c.name),
          subtitle: Text(
            c.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => close(context, c),
        );
      },
    );
  }
}
