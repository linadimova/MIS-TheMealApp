import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_summary.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  final String category;
  const MealsByCategoryScreen({super.key, required this.category});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  final api = ApiService();
  late Future<List<MealSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = api.fetchMealsByCategory(widget.category);
  }

  void _openMealSearch() async {
    final picked = await showSearch<MealSummary?>(
      context: context,
      delegate: _MealSearchInCategoryDelegate(category: widget.category, api: api),
    );
    if (picked != null && mounted) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => MealDetailScreen(mealId: picked.id),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search meals in category',
            onPressed: _openMealSearch,
          ),
        ],
      ),
      body: FutureBuilder<List<MealSummary>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Нема јадења за оваа категорија'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final m = items[i];
              return MealCard(
                meal: m,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => MealDetailScreen(mealId: m.id),
                )),
              );
            },
          );
        },
      ),
    );
  }
}

/// Вграден SearchDelegate за пребарување во конкретна категорија
class _MealSearchInCategoryDelegate extends SearchDelegate<MealSummary?> {
  final String category;
  final ApiService api;
  _MealSearchInCategoryDelegate({required this.category, required this.api});

  @override
  List<Widget>? buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) {
    if (query.trim().isEmpty) {
      return const Center(child: Text('Внеси поим за пребарување'));
    }
    return FutureBuilder<List<MealSummary>>(
      future: api.searchMealsInCategory(query, category),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Нема резултати'));
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final m = items[i];
            return InkWell(
              onTap: () => close(context, m),
              child: GridTile(
                footer: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.all(6),
                  child: Text(m.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
                ),
                child: Image.network(m.thumb, fit: BoxFit.cover),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => const SizedBox.shrink();
}
