import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedDifficulty;

  static const List<Map<String, String>> _difficulties = [
    {'key': 'easy', 'label': 'ง่าย'},
    {'key': 'medium', 'label': 'ปานกลาง'},
    {'key': 'hard', 'label': 'ยาก'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Reset search state on entry
      final provider = context.read<RecipeProvider>();
      provider.setSearch('');
      provider.setDifficulty(null);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    context.read<RecipeProvider>().setSearch(query);
  }

  void _onDifficultyTap(String key) {
    setState(() {
      if (_selectedDifficulty == key) {
        _selectedDifficulty = null;
      } else {
        _selectedDifficulty = key;
      }
    });
    context.read<RecipeProvider>().setDifficulty(_selectedDifficulty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.dark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'ค้นหาสูตรอาหาร',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ═══ Search TextField ═══
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppShape.buttonRadius),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.dark,
                ),
                decoration: InputDecoration(
                  hintText: 'ค้นหาสูตรอาหาร...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.muted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.muted,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.muted,
                            size: 18,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          // ═══ Difficulty Filter Chips ═══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text(
                  'ระดับความยาก',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mid,
                  ),
                ),
                const SizedBox(width: 12),
                ..._difficulties.map((d) {
                  final isSelected = _selectedDifficulty == d['key'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _onDifficultyTap(d['key']!),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brand
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(
                              AppShape.buttonRadius),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.brand
                                : AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          d['label']!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.mid,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ═══ Results Grid ═══
          Expanded(
            child: Consumer<RecipeProvider>(
              builder: (context, provider, _) {
                // Loading
                if (provider.loading) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.brand),
                  );
                }

                // Error
                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 48, color: AppColors.muted),
                        const SizedBox(height: 12),
                        Text(provider.error!,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.mid)),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => provider.fetchRecipes(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.brand,
                            side:
                                const BorderSide(color: AppColors.brand),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppShape.buttonRadius),
                            ),
                          ),
                          child: const Text('ลองใหม่'),
                        ),
                      ],
                    ),
                  );
                }

                // Empty
                if (provider.recipes.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🍽️', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text(
                          'ไม่พบสูตรอาหาร',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mid,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Results
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: provider.recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = provider.recipes[index];
                    return RecipeCard(
                      recipe: recipe,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailScreen(
                                recipeId: recipe.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
