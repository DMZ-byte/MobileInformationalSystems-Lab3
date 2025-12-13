import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:lab2mis_196107/services/notification_service.dart';
import '../models/categories.dart';
import '../models/recipe.dart';
import '../screens/recipe.dart';
import '../screens/foodsfromcategories.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import 'favorites.dart';
import '../firebase_options.dart';
import '../services/notification_service.dart';

final NotificationService _notificationService = NotificationService();
final ApiService _apiService = ApiService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());

}

/* ===========================
   ROOT APP (GLOBAL STATE)
   =========================== */

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final Set<String> _favoriteIds = {};
  final List<Recipe> _allRecipes = [];

  @override
  void initState() {
    super.initState();
    _notificationService.initialize();
    _showDailyRecipeReminder();
  }

  void _showDailyRecipeReminder() async {
    try {
      final recipe = await _apiService.randomRecipe();
      _notificationService.showRecipeOfTheDay(
        recipe.id.toString(),
        recipe.name,
      );
    } catch (e) {
      debugPrint('Failed to show daily recipe: $e');
    }
  }


  void toggleFavorite(Recipe recipe) {
    setState(() {
      final recipeIdString = recipe.id.toString();
      if (_favoriteIds.contains(recipeIdString)) {
        _favoriteIds.remove(recipeIdString);
      } else {
        _favoriteIds.add(recipeIdString);
      }
    });
  }

  bool isFavorite(Recipe recipe) {
    return _favoriteIds.contains(recipe.id.toString());
  }

  void cacheRecipes(List<Recipe> recipes) {
    for (final r in recipes) {
      if (!_allRecipes.any((e) => e.id == r.id)) {
        _allRecipes.add(r);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) =>
        const MyHomePage(title: 'Food Categories - 196107'),

        '/recipes': (context) {
          final categoryName =
              ModalRoute.of(context)?.settings.arguments as String? ??
                  'Seafood';

          return FoodsFromCategories(
            category: categoryName,
            onToggleFavorite: toggleFavorite,
            isFavorite: isFavorite,
            onRecipesLoaded: cacheRecipes,
          );
        },

        '/recipe_detail': (context) {
          final recipeId =
          ModalRoute.of(context)?.settings.arguments as int;

          return RecipeDetailScreen(recipeId: recipeId);
        },

        '/favorites': (context) {
          return FavoriteRecipesScreen(
            allRecipes: _allRecipes,
            favoriteIds: _favoriteIds,
            onToggleFavorite: toggleFavorite,
            isFavorite: isFavorite,
          );
        },
      },
    );
  }
}

/* ===========================
   HOME SCREEN
   =========================== */

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService apiService = ApiService();

  late Future<List<Category>> categoryFuture;
  late Future<Recipe> randomRecipe;

  List<Category> _allCategories = [];
  List<Category> _filteredCategories = [];

  @override
  void initState() {
    super.initState();

    categoryFuture = apiService.loadCategoryList().then((categories) {
      _allCategories = categories;
      _filteredCategories = categories;
      return categories;
    });

    randomRecipe = apiService.randomRecipe();
    _searchController.addListener(_filterCategories);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCategories() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredCategories = query.isEmpty
          ? _allCategories
          : _allCategories
          .where((c) => c.name.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ButtonStyle style =
    ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 20));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search categories... 196107',
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search, color: Colors.white70),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, color: Colors.white70),
              onPressed: _searchController.clear,
            ),
          ),
          style: const TextStyle(color: Colors.white, fontSize: 18),
          cursorColor: Colors.white,
        ),
      ),

      body: FutureBuilder<List<Category>>(
        future: categoryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (_filteredCategories.isEmpty) {
            return const Center(child: Text("No matching categories found."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: _filteredCategories.length,
            itemBuilder: (context, index) {
              return CategoryCard(category: _filteredCategories[index]);
            },
          );
        },
      ),

      bottomNavigationBar: FutureBuilder<Recipe>(
        future: randomRecipe,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox.shrink();
          }

          final recipe = snapshot.data!;

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 13),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: style,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RecipeDetailScreen(recipeId: recipe.id),
                          ),
                        );
                      },
                      child: const Text('Random Recipe'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: style,
                    onPressed: () {
                      Navigator.pushNamed(context, '/favorites');
                    },
                    child: const Icon(Icons.favorite),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
