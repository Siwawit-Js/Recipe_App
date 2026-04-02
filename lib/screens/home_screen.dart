import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/recipe_provider.dart';
import '../widgets/promo_banner.dart';
import '../widgets/category_pills.dart';
import '../widgets/recipe_card.dart';
import '../widgets/skeleton_card.dart';
import '../widgets/floating_nav.dart';
import 'recipe_detail_screen.dart';
import 'search_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().fetchRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      bottomNavigationBar: FloatingNav(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
      body: IndexedStack(
        index: _navIndex,
        children: const [
          _HomeBody(),
          SearchScreen(),
          SavedScreen(),
          ProfileScreen(),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════
// HOME TAB BODY
// ═══════════════════════════════════════
class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollEndNotification &&
              notification.metrics.extentAfter < 200) {
            context.read<RecipeProvider>().loadMore();
          }
          return false;
        },
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // ═══ 1. Header ═══
              _buildHeader(context),
              const SizedBox(height: 18),

              // ═══ 2. Promo Banner ═══
              const PromoBanner(),
              const SizedBox(height: 22),

              // ═══ 3. Category Pills ═══
              _buildSectionHeader('หมวดหมู่', 'ดูทั้งหมด'),
              const SizedBox(height: 10),
              Consumer<RecipeProvider>(
                builder: (_, provider, __) => CategoryPills(
                  selectedCategory: provider.selectedCategory,
                  onCategorySelected: (cat) => provider.setCategory(cat),
                ),
              ),
              const SizedBox(height: 22),

              // ═══ 4. Recipe Grid ═══
              _buildSectionHeader('สูตรแนะนำ', 'ดูทั้งหมด'),
              const SizedBox(height: 10),
              _RecipeGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'สวัสดีตอนเช้า',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: AppColors.brand),
                  SizedBox(width: 4),
                  Text(
                    'อยากทำอะไรวันนี้?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ไม่มีการแจ้งเตือน')),
            ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                size: 18,
                color: AppColors.brand,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              )),
          Text(action,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              )),
        ],
      ),
    );
  }
}

class _RecipeGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<RecipeProvider>(
      builder: (context, provider, _) {
        if (provider.loading) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonCard(),
            ),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 48, color: AppColors.muted),
                  const SizedBox(height: 12),
                  Text(provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.mid)),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => provider.fetchRecipes(refresh: true),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brand,
                      side: const BorderSide(color: AppColors.brand),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppShape.buttonRadius),
                      ),
                    ),
                    child: const Text('ลองใหม่'),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.recipes.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                children: [
                  Text('🍽️', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 12),
                  Text('ไม่พบสูตรอาหาร',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mid,
                      )),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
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
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RecipeDetailScreen(recipeId: recipe.id),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (provider.loadingMore)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AppColors.brand),
              ),
          ],
        );
      },
    );
  }
}
