import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../models/nutrition.dart';
import '../providers/auth_provider.dart';
import '../providers/detail_provider.dart';
import '../providers/saved_provider.dart';
import '../providers/review_provider.dart';
import '../services/strapi_service.dart';
import '../widgets/attribute_grid.dart';
import '../widgets/macro_bar.dart';
import '../widgets/ingredient_row.dart';
import '../widgets/step_item.dart';
import '../widgets/review_card.dart';
import '../widgets/star_rating.dart';
import '../widgets/tag_pill.dart';
import 'cooking_mode_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetailProvider>().loadRecipe(widget.recipeId);
    });
  }

  String _categoryLabel(String? cat) {
    switch (cat) {
      case 'thai':      return 'อาหารไทย';
      case 'breakfast': return 'อาหารเช้า';
      case 'healthy':   return 'สุขภาพ';
      case 'dessert':   return 'ของหวาน';
      case 'drinks':    return 'เครื่องดื่ม';
      case 'curry':     return 'แกง/ต้ม';
      case 'rice':      return 'ข้าว';
      default:          return cat ?? '';
    }
  }

  String _categoryEmoji(String? cat) {
    switch (cat) {
      case 'thai':      return '🍜';
      case 'breakfast': return '🥞';
      case 'healthy':   return '🥗';
      case 'dessert':   return '🍰';
      case 'drinks':    return '🥤';
      default:          return '🍽️';
    }
  }

  String _formatCount(int count) =>
      count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}k' : '$count';

  void _showReviewSheet() {
    int selectedRating = 5;
    final commentCtrl = TextEditingController();
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเข้าสู่ระบบก่อนรีวิว')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppShape.bottomSheetRadius)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('เขียนรีวิว',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.dark)),
                  const SizedBox(height: 16),
                  StarRating(
                    rating: selectedRating.toDouble(),
                    interactive: true,
                    size: 32,
                    onChanged: (r) => setModalState(() => selectedRating = r),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: commentCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'แชร์ประสบการณ์การทำสูตรนี้...',
                      hintStyle: const TextStyle(
                          fontSize: 13, color: AppColors.muted),
                      filled: true,
                      fillColor: AppColors.bg,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppShape.inputRadius),
                        borderSide:
                            const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppShape.inputRadius),
                        borderSide:
                            const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        final nav = Navigator.of(ctx);
                        final scaffold = ScaffoldMessenger.of(context);
                        final detail = context.read<DetailProvider>();
                        final ok = await context.read<ReviewProvider>().addReview(
                              widget.recipeId,
                              selectedRating,
                              commentCtrl.text.trim(),
                              auth.token!,
                            );
                        nav.pop();
                        if (ok) {
                          detail.loadRecipe(widget.recipeId);
                          scaffold.showSnackBar(
                            const SnackBar(content: Text('ส่งรีวิวแล้ว ✓')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppShape.buttonRadius),
                        ),
                      ),
                      child: const Text('ส่งรีวิว',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DetailProvider>(
      builder: (context, provider, _) {
        if (provider.loading) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: Center(
                child: CircularProgressIndicator(color: AppColors.brand)),
          );
        }

        if (provider.error != null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(backgroundColor: AppColors.bg),
            body: Center(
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
                    onPressed: () =>
                        provider.loadRecipe(widget.recipeId),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brand,
                      side: const BorderSide(color: AppColors.brand),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppShape.buttonRadius),
                      ),
                    ),
                    child: const Text('ลองใหม่'),
                  ),
                ],
              ),
            ),
          );
        }

        final recipe = provider.recipe;
        if (recipe == null) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: Center(child: Text('ไม่พบข้อมูล')),
          );
        }

        final hasImage =
            recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty;
        final auth = context.watch<AuthProvider>();
        final saved = context.watch<SavedProvider>();
        final isSaved = saved.isSaved(recipe.id);

        return Scaffold(
          backgroundColor: AppColors.surface,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // ═══ 1. Hero SliverAppBar ═══
                  SliverAppBar(
                    expandedHeight: 240,
                    pinned: true,
                    backgroundColor: AppColors.heroPurple,
                    leading: _circleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    actions: [
                      // Bookmark
                      _circleButton(
                        icon: isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isSaved ? AppColors.brand : null,
                        onTap: () {
                          if (!auth.isLoggedIn) return;
                          if (isSaved) {
                            final sid = saved.savedIdFor(recipe.id);
                            if (sid >= 0) {
                              saved.unsave(sid, recipe.id, auth.token!);
                            }
                          } else {
                            saved.save(recipe.id, auth.currentUser!.id,
                                auth.token!);
                          }
                        },
                      ),
                      // More options
                      _circleButton(
                        icon: Icons.more_horiz_rounded,
                        onTap: () => _showMoreSheet(context, auth, recipe.id),
                      ),
                      const SizedBox(width: 8),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        color: AppColors.heroPurple,
                        child: Stack(
                          children: [
                            const Positioned(top: 60,  left: 30,  child: Text('✦', style: TextStyle(fontSize: 13, color: Color(0xFFa78bfa)))),
                            const Positioned(top: 80,  right: 50, child: Text('✧', style: TextStyle(fontSize: 16, color: Color(0xFFa78bfa)))),
                            const Positioned(top: 120, left: 60,  child: Text('✦', style: TextStyle(fontSize: 10, color: Color(0xFFa78bfa)))),
                            const Positioned(bottom: 80,  right: 30, child: Text('✧', style: TextStyle(fontSize: 14, color: Color(0xFFa78bfa)))),
                            const Positioned(bottom: 100, left: 40,  child: Text('✦', style: TextStyle(fontSize: 8,  color: Color(0xFFa78bfa)))),
                            const Positioned(top: 100, right: 80, child: Text('✧', style: TextStyle(fontSize: 10, color: Color(0xFFa78bfa)))),
                            Center(
                              child: hasImage
                                  ? CachedNetworkImage(
                                      imageUrl: StrapiService.imageUrl(recipe.imageUrl),
                                      width: 140,
                                      height: 140,
                                      fit: BoxFit.contain,
                                      placeholder: (_, __) => Text(
                                        _categoryEmoji(recipe.category),
                                        style: const TextStyle(fontSize: 72),
                                      ),
                                      errorWidget: (_, __, ___) => Text(
                                        _categoryEmoji(recipe.category),
                                        style: const TextStyle(fontSize: 72),
                                      ),
                                    )
                                  : Text(
                                      _categoryEmoji(recipe.category),
                                      style: const TextStyle(fontSize: 72),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ═══ 2. Detail Card ═══
                  SliverToBoxAdapter(
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppShape.bottomSheetRadius),
                            topRight: Radius.circular(AppShape.bottomSheetRadius),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // a) Name + category
                            Text(recipe.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.dark,
                                )),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 12, color: AppColors.brand),
                                const SizedBox(width: 4),
                                Text(
                                  _categoryLabel(recipe.category),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.muted),
                                ),
                              ],
                            ),
                            if (recipe.tags.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: recipe.tags
                                    .map((t) => TagPill(
                                          label: t.label,
                                          colorScheme: t.colorScheme,
                                        ))
                                    .toList(),
                              ),
                            ],
                            const SizedBox(height: 12),

                            // b) Rating row
                            Row(
                              children: [
                                StarRating(rating: recipe.rating),
                                const SizedBox(width: 6),
                                Text(recipe.rating.toStringAsFixed(1),
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.dark)),
                                const SizedBox(width: 4),
                                Text(
                                  '(${_formatCount(recipe.reviewCount)} รีวิว)',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.muted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // c) Attribute grid
                            AttributeGrid(
                              cookTimeMinutes: recipe.totalTimeMinutes,
                              calories: recipe.calories,
                              difficulty: recipe.difficulty,
                              servings: provider.servings,
                              proteinG: recipe.proteinG,
                              isGlutenFree: recipe.isGlutenFree,
                            ),
                            const SizedBox(height: 18),

                            // d) Serving stepper
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('จำนวนที่เสิร์ฟ',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.dark)),
                                Row(
                                  children: [
                                    _stepperButton(
                                        icon: Icons.remove,
                                        onTap: provider.decrementServings),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Text('${provider.servings}',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.dark)),
                                    ),
                                    _stepperButton(
                                        icon: Icons.add,
                                        onTap: provider.incrementServings),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // e) Macro bar
                            MacroBar(
                              nutrition: Nutrition(
                                proteinG: recipe.proteinG,
                                carbsG: recipe.carbsG,
                                fatG: recipe.fatG,
                                calories: recipe.calories,
                              ),
                            ),
                            const SizedBox(height: 22),

                            // f) Ingredients
                            const Text('วัตถุดิบ',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.dark)),
                            const SizedBox(height: 10),
                            ...recipe.ingredients.map((ing) => IngredientRow(
                                  ingredient: ing,
                                  currentServings: provider.servings,
                                  baseServings: recipe.servings,
                                )),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () =>
                                  ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('เพิ่มวัตถุดิบแล้ว ✓')),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.brand,
                                side: const BorderSide(color: AppColors.brand),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      AppShape.buttonRadius),
                                ),
                              ),
                              child: const Text(
                                  'เพิ่มในรายการช้อปปิ้ง'),
                            ),
                            const SizedBox(height: 22),

                            // g) Steps
                            const Text('วิธีทำ',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.dark)),
                            const SizedBox(height: 10),
                            ...List.generate(
                              recipe.steps.length,
                              (i) => StepItem(
                                  number: i + 1, text: recipe.steps[i]),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: recipe.steps.isNotEmpty
                                    ? () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => CookingModeScreen(
                                              recipeName: recipe.name,
                                              steps: recipe.steps,
                                            ),
                                          ),
                                        )
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brand,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppShape.buttonRadius),
                                  ),
                                ),
                                child: const Text('เริ่ม Cooking Mode',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // h) Tips
                            if (recipe.tips.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFDE7),
                                  borderRadius:
                                      BorderRadius.circular(AppShape.cardRadius),
                                  border: Border.all(
                                      color: const Color(0xFFFFF9C4)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('💡',
                                        style: TextStyle(fontSize: 18)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(recipe.tips,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.mid,
                                              height: 1.5)),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                            ],

                            // i) Gallery
                            if (recipe.gallery.isNotEmpty) ...[
                              const Text('แกลเลอรี',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dark)),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 100,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: recipe.gallery.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (_, i) => ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: StrapiService.imageUrl(
                                          recipe.gallery[i]),
                                      width: 140,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                            ],

                            // j) Reviews
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('รีวิว',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.dark)),
                                OutlinedButton(
                                  onPressed: _showReviewSheet,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.brand,
                                    side: const BorderSide(
                                        color: AppColors.brand),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppShape.buttonRadius),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 6),
                                  ),
                                  child: const Text('เขียนรีวิว',
                                      style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (recipe.reviews.isEmpty)
                              const Text('ยังไม่มีรีวิว',
                                  style: TextStyle(
                                      fontSize: 13, color: AppColors.muted))
                            else
                              ...recipe.reviews
                                  .map((r) => ReviewCard(review: r)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // ═══ 3. Sticky CTA ═══
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  color: AppColors.surface,
                  padding: EdgeInsets.fromLTRB(
                      16, 12, 16,
                      12 + MediaQuery.of(context).padding.bottom),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: recipe.steps.isNotEmpty
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CookingModeScreen(
                                    recipeName: recipe.name,
                                    steps: recipe.steps,
                                  ),
                                ),
                              )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppShape.buttonRadius),
                        ),
                      ),
                      child: const Text('เริ่มทำสูตรนี้',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMoreSheet(BuildContext context, AuthProvider auth, int recipeId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppShape.bottomSheetRadius)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share_outlined, color: AppColors.mid),
              title: const Text('แชร์'),
              onTap: () => Navigator.pop(ctx),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: AppColors.mid),
              title: const Text('รายงาน'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(
      {required IconData icon, VoidCallback? onTap, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: color ?? AppColors.dark),
      ),
    );
  }

  Widget _stepperButton(
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.brand,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
