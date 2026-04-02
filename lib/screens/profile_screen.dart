import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/saved_provider.dart';
import '../widgets/app_text_field.dart';
import '../widgets/recipe_card_horizontal.dart';
import '../services/strapi_service.dart';
import '../models/recipe.dart';
import 'auth/login_screen.dart';
import 'add_edit_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Recipe> _myRecipes = [];
  bool _loadingRecipes = false;
  Map<String, int> _stats = {'recipes': 0, 'saved': 0, 'reviews': 0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return;
    setState(() => _loadingRecipes = true);
    try {
      final recipes = await StrapiService.getMyRecipes(
          auth.currentUser!.id, token: auth.token!);
      final stats = await StrapiService.getUserStats(auth.currentUser!.id,
          token: auth.token!);
      if (mounted) setState(() => _myRecipes = recipes, );
      if (mounted) setState(() => _stats = stats);
    } catch (_) {}
    if (mounted) setState(() => _loadingRecipes = false);
  }

  void _showEditProfileSheet() {
    final auth = context.read<AuthProvider>();
    final usernameCtrl =
        TextEditingController(text: auth.currentUser?.username);
    final emailCtrl = TextEditingController(text: auth.currentUser?.email);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppShape.bottomSheetRadius),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('แก้ไขโปรไฟล์',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark)),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'ชื่อผู้ใช้',
                  controller: usernameCtrl,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'กรุณากรอกชื่อ' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'อีเมล',
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || !v.contains('@') ? 'อีเมลไม่ถูกต้อง' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final ok = await context.read<AuthProvider>().updateProfile(
                            usernameCtrl.text.trim(),
                            emailCtrl.text.trim(),
                          );
                      if (mounted) Navigator.pop(ctx);
                      if (mounted && ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('อัปเดตโปรไฟล์แล้ว')),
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
                    child: const Text('บันทึก',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordSheet() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppShape.bottomSheetRadius),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('เปลี่ยนรหัสผ่าน',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark)),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'รหัสผ่านปัจจุบัน',
                  controller: currentCtrl,
                  obscureText: true,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'กรุณากรอก' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'รหัสผ่านใหม่',
                  controller: newCtrl,
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'กรุณากรอก';
                    if (v.length < 6) return 'ต้องมีอย่างน้อย 6 ตัวอักษร';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'ยืนยันรหัสผ่านใหม่',
                  controller: confirmCtrl,
                  obscureText: true,
                  validator: (v) =>
                      v != newCtrl.text ? 'รหัสผ่านไม่ตรงกัน' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final ok = await context
                          .read<AuthProvider>()
                          .changePassword(
                            current: currentCtrl.text,
                            newPw: newCtrl.text,
                            confirm: confirmCtrl.text,
                          );
                      if (mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'เปลี่ยนรหัสผ่านสำเร็จ'
                              : context.read<AuthProvider>().error ??
                                  'เกิดข้อผิดพลาด'),
                          backgroundColor:
                              ok ? null : Colors.red[700],
                        ));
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
                    child: const Text('บันทึก',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteRecipe(Recipe recipe, String token) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ลบสูตรอาหาร'),
        content: Text('ต้องการลบ "${recipe.name}" หรือไม่?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ลบ',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await StrapiService.deleteRecipe(recipe.id, token: token);
      await _load();
    }
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ออกจากระบบ'),
        content: const Text('ต้องการออกจากระบบหรือไม่?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ออกจากระบบ',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      context.read<SavedProvider>().clear();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text(
          'โปรไฟล์',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.dark),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.brand,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Profile Header ─────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.brand,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          user?.initials ?? '?',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.username ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _showEditProfileSheet,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        side: const BorderSide(color: AppColors.brand),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppShape.buttonRadius),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                      ),
                      child: const Text('แก้ไขโปรไฟล์',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── Stats Row ──────────────────────
              Row(
                children: [
                  _StatCard(
                      label: 'สูตรของฉัน',
                      value: _stats['recipes'] ?? 0),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'บันทึกแล้ว',
                      value: _stats['saved'] ?? 0),
                  const SizedBox(width: 10),
                  _StatCard(
                      label: 'รีวิวแล้ว',
                      value: _stats['reviews'] ?? 0),
                ],
              ),
              const SizedBox(height: 28),

              // ─── My Recipes ─────────────────────
              const Text(
                'สูตรของฉัน',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark),
              ),
              const SizedBox(height: 12),
              if (_loadingRecipes)
                const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.brand))
              else ...[
                // Add new recipe card
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddEditRecipeScreen()),
                    );
                    _load();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppShape.cardRadius),
                      border: Border.all(
                          color: AppColors.border,
                          width: 1),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add_circle_outline_rounded,
                            color: AppColors.brand, size: 24),
                        SizedBox(width: 12),
                        Text(
                          '＋ เพิ่มสูตรใหม่',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ..._myRecipes.map((recipe) => GestureDetector(
                      onLongPress: () {
                        if (auth.token != null) {
                          _confirmDeleteRecipe(recipe, auth.token!);
                        }
                      },
                      child: RecipeCardHorizontal(
                        recipe: recipe,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditRecipeScreen(
                                  recipe: recipe),
                            ),
                          );
                          _load();
                        },
                      ),
                    )),
              ],
              const SizedBox(height: 28),

              // ─── Settings ───────────────────────
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppShape.cardRadius),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.lock_outline_rounded,
                      label: 'เปลี่ยนรหัสผ่าน',
                      onTap: _showChangePasswordSheet,
                    ),
                    _divider(),
                    _SettingsTile(
                      icon: Icons.language_rounded,
                      label: 'ภาษา',
                      trailing: const Text('ไทย',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.muted)),
                      onTap: () {},
                    ),
                    _divider(),
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      label: 'เกี่ยวกับแอป',
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Cookbook',
                        applicationVersion: '1.0.0',
                        applicationIcon: const Text('🍳',
                            style: TextStyle(fontSize: 32)),
                      ),
                    ),
                    _divider(),
                    _SettingsTile(
                      icon: Icons.logout_rounded,
                      label: 'ออกจากระบบ',
                      labelColor: Colors.red[600]!,
                      onTap: _confirmLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => const Divider(
      height: 1, thickness: 0.5, color: AppColors.border,
      indent: 16, endIndent: 16);
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppShape.cardRadius),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.labelColor,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon,
          color: labelColor ?? AppColors.mid, size: 20),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: labelColor ?? AppColors.dark,
        ),
      ),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.border, size: 20),
      onTap: onTap,
    );
  }
}
