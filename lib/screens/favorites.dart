import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../widgets/recipe_grid.dart';
class FavoriteRecipesScreen extends StatelessWidget {
  final List<Recipe> allRecipes;
  final Set<String> favoriteIds;
  final Function(Recipe) onToggleFavorite;
  final bool Function(Recipe) isFavorite;

  const FavoriteRecipesScreen({
    super.key,
    required this.allRecipes,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final favoriteRecipes = allRecipes
        .where((r) => favoriteIds.contains(r.id.toString()))
        .toList();

    if (favoriteRecipes.isEmpty) {
      return const Center(child: Text("No favorites yet."));
    }

    return  Scaffold(
      appBar: AppBar(title: const Text("Favorites"),),
      body: RecipeGrid(
        recipes: favoriteRecipes,
        onToggleFavorite: onToggleFavorite,
        isFavorite: isFavorite,
        onTap: (recipe) {
          Navigator.pushNamed(
            context,
            "/recipe_detail",
            arguments: recipe.id,
          );
        },
      ),
    );

  }
}
