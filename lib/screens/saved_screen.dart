import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/saved_provider.dart';
import '../widgets/recipe_card_horizontal.dart';
import 'recipe_detail_screen.dart';
import 'search_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return;
    context
        .read<SavedProvider>()
        .fetchSaved(auth.currentUser!.id, auth.token!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text(
          'สูตรที่บันทึกไว้',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Consumer2<SavedProvider, AuthProvider>(
        builder: (context, saved, auth, _) {
          if (saved.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.brand),
            );
          }

          if (saved.saved.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔖', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 16),
                    const Text(
                      'ยังไม่มีสูตรที่บันทึก',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mid,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'บันทึกสูตรที่คุณชอบเพื่อดูได้ทุกเมื่อ',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SearchScreen()),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        side: const BorderSide(color: AppColors.brand),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppShape.buttonRadius),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: const Text('ค้นหาสูตร',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            itemCount: saved.saved.length,
            itemBuilder: (context, index) {
              final item = saved.saved[index];
              return Dismissible(
                key: ValueKey(item.savedId),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red[400],
                    borderRadius:
                        BorderRadius.circular(AppShape.cardRadius),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: Colors.white, size: 24),
                ),
                onDismissed: (_) {
                  if (auth.isLoggedIn) {
                    saved.unsave(
                        item.savedId, item.recipe.id, auth.token!);
                  }
                },
                child: RecipeCardHorizontal(
                  recipe: item.recipe,
                  personalNote: item.note,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecipeDetailScreen(recipeId: item.recipe.id),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
