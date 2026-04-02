import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/add_recipe_provider.dart';
import '../models/recipe.dart';
import '../services/strapi_service.dart';
import '../widgets/app_text_field.dart';

class AddEditRecipeScreen extends StatefulWidget {
  final Recipe? recipe;

  const AddEditRecipeScreen({super.key, this.recipe});

  @override
  State<AddEditRecipeScreen> createState() => _AddEditRecipeScreenState();
}

class _AddEditRecipeScreenState extends State<AddEditRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // Controllers for text fields
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tipsCtrl = TextEditingController();
  final _prepTimeCtrl = TextEditingController();
  final _cookTimeCtrl = TextEditingController();
  final _servingsCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _fiberCtrl = TextEditingController();

  List<TextEditingController> _stepControllers = [];
  List<TextEditingController> _ingNameControllers = [];
  List<TextEditingController> _ingAmountControllers = [];
  List<TextEditingController> _ingUnitControllers = [];

  List<Map<String, dynamic>> _availableTags = [];
  bool _loadingTags = false;

  static const _categories = [
    {'key': 'thai', 'label': 'อาหารไทย'},
    {'key': 'healthy', 'label': 'สุขภาพ'},
    {'key': 'breakfast', 'label': 'อาหารเช้า'},
    {'key': 'dessert', 'label': 'ของหวาน'},
    {'key': 'drinks', 'label': 'เครื่องดื่ม'},
    {'key': 'curry', 'label': 'แกง/ต้ม'},
    {'key': 'rice', 'label': 'ข้าว'},
    {'key': 'snack', 'label': 'ของว่าง'},
  ];

  static const _difficulties = [
    {'key': 'easy', 'label': 'ง่าย'},
    {'key': 'medium', 'label': 'ปานกลาง'},
    {'key': 'hard', 'label': 'ยาก'},
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<AddRecipeProvider>();
    if (widget.recipe != null) {
      provider.loadFromRecipe(widget.recipe!);
    } else {
      provider.reset();
    }
    _syncFromProvider(provider);
    _loadTags();
  }

  void _syncFromProvider(AddRecipeProvider p) {
    _nameCtrl.text = p.name;
    _descCtrl.text = p.description;
    _tipsCtrl.text = p.tips;
    _prepTimeCtrl.text = p.prepTimeMinutes == 0 ? '' : '${p.prepTimeMinutes}';
    _cookTimeCtrl.text = p.cookTimeMinutes == 0 ? '' : '${p.cookTimeMinutes}';
    _servingsCtrl.text = '${p.servings}';
    _caloriesCtrl.text = p.calories == 0 ? '' : '${p.calories}';
    _proteinCtrl.text = p.proteinG == 0 ? '' : '${p.proteinG}';
    _carbsCtrl.text = p.carbsG == 0 ? '' : '${p.carbsG}';
    _fatCtrl.text = p.fatG == 0 ? '' : '${p.fatG}';
    _fiberCtrl.text = p.fiberG == 0 ? '' : '${p.fiberG}';

    _stepControllers = p.steps.map((s) => TextEditingController(text: s)).toList();
    _ingNameControllers = p.ingredients.map((i) => TextEditingController(text: i.name)).toList();
    _ingAmountControllers = p.ingredients.map((i) => TextEditingController(text: i.amount)).toList();
    _ingUnitControllers = p.ingredients.map((i) => TextEditingController(text: i.unit)).toList();
  }

  Future<void> _loadTags() async {
    setState(() => _loadingTags = true);
    try {
      final auth = context.read<AuthProvider>();
      _availableTags = await StrapiService.getTags(token: auth.token);
    } catch (_) {}
    if (mounted) setState(() => _loadingTags = false);
  }

  void _disposeControllers() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _tipsCtrl.dispose();
    _prepTimeCtrl.dispose();
    _cookTimeCtrl.dispose();
    _servingsCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _fiberCtrl.dispose();
    for (final c in _stepControllers) { c.dispose(); }
    for (final c in _ingNameControllers) { c.dispose(); }
    for (final c in _ingAmountControllers) { c.dispose(); }
    for (final c in _ingUnitControllers) { c.dispose(); }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _flushToProvider(AddRecipeProvider p) {
    p.name = _nameCtrl.text;
    p.description = _descCtrl.text;
    p.tips = _tipsCtrl.text;
    p.prepTimeMinutes = int.tryParse(_prepTimeCtrl.text) ?? 0;
    p.cookTimeMinutes = int.tryParse(_cookTimeCtrl.text) ?? 0;
    p.servings = int.tryParse(_servingsCtrl.text) ?? 1;
    p.calories = int.tryParse(_caloriesCtrl.text) ?? 0;
    p.proteinG = double.tryParse(_proteinCtrl.text) ?? 0;
    p.carbsG = double.tryParse(_carbsCtrl.text) ?? 0;
    p.fatG = double.tryParse(_fatCtrl.text) ?? 0;
    p.fiberG = double.tryParse(_fiberCtrl.text) ?? 0;
    for (int i = 0; i < p.steps.length; i++) {
      if (i < _stepControllers.length) p.steps[i] = _stepControllers[i].text;
    }
    for (int i = 0; i < p.ingredients.length; i++) {
      if (i < _ingNameControllers.length) {
        p.ingredients[i].name = _ingNameControllers[i].text;
        p.ingredients[i].amount = _ingAmountControllers[i].text;
        p.ingredients[i].unit = _ingUnitControllers[i].text;
      }
    }
  }

  Future<void> _pickImage(AddRecipeProvider p) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppShape.bottomSheetRadius),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.brand),
              title: const Text('เลือกจากคลัง'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded,
                  color: AppColors.brand),
              title: const Text('ถ่ายภาพ'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      p.update(() => p.pickedImage = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final p = context.read<AddRecipeProvider>();
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return;
    _flushToProvider(p);
    final ok = await p.saveRecipe(
      existing: widget.recipe,
      token: auth.token!,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(p.error ?? 'บันทึกล้มเหลว'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยกเลิกการแก้ไข'),
        content: const Text('ต้องการออกโดยไม่บันทึกหรือไม่?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ไม่')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ออก',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AddRecipeProvider>();
    final isEdit = widget.recipe != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _onWillPop()) nav.pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.brand),
            onPressed: () async {
              final nav = Navigator.of(context);
              if (await _onWillPop()) nav.pop();
            },
          ),
          title: Text(
            isEdit ? 'แก้ไขสูตร' : 'เพิ่มสูตรใหม่',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.dark),
          ),
          actions: [
            TextButton(
              onPressed: p.saving ? null : _save,
              child: p.saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.brand))
                  : const Text('บันทึก',
                      style: TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              // ═══ 1. รูปภาพ ═══════════════════
              _sectionCard(
                title: 'รูปภาพ',
                child: GestureDetector(
                  onTap: () => _pickImage(p),
                  child: Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.border,
                          style: BorderStyle.solid,
                          width: 1.5),
                    ),
                    child: p.pickedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(p.pickedImage!,
                                fit: BoxFit.cover,
                                width: double.infinity),
                          )
                        : (widget.recipe?.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  StrapiService.imageUrl(
                                      widget.recipe!.imageUrl),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (_, __, ___) =>
                                      _imagePlaceholder(),
                                ),
                              )
                            : _imagePlaceholder()),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 2. ข้อมูลทั่วไป ══════════════
              _sectionCard(
                title: 'ข้อมูลทั่วไป',
                child: Column(
                  children: [
                    AppTextField(
                      label: 'ชื่อสูตร *',
                      hint: 'เช่น ผัดไทยกุ้งสด',
                      controller: _nameCtrl,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'กรุณาระบุชื่อสูตร'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'คำอธิบาย',
                      hint: 'อธิบายสูตรอาหารนี้...',
                      controller: _descCtrl,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    _dropdownField(
                      label: 'หมวดหมู่',
                      value: p.category,
                      items: _categories,
                      onChanged: (v) {
                        if (v != null) p.update(() => p.category = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    _dropdownField(
                      label: 'ระดับความยาก',
                      value: p.difficulty,
                      items: _difficulties,
                      onChanged: (v) {
                        if (v != null) p.update(() => p.difficulty = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'เวลาเตรียม (นาที)',
                            hint: '0',
                            controller: _prepTimeCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'เวลาทำ (นาที)',
                            hint: '30',
                            controller: _cookTimeCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'จำนวนที่เสิร์ฟ',
                            hint: '2',
                            controller: _servingsCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'แคลอรี (kcal)',
                            hint: '0',
                            controller: _caloriesCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 3. สารอาหาร (collapsible) ════
              _sectionCard(
                title: '',
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text(
                    'สารอาหาร (ไม่บังคับ)',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark),
                  ),
                  children: [
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'โปรตีน (g)',
                            controller: _proteinCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'คาร์บ (g)',
                            controller: _carbsCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'ไขมัน (g)',
                            controller: _fatCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'ใยอาหาร (g)',
                            controller: _fiberCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _toggleChip('กลูเตนฟรี', p.isGlutenFree,
                            (v) => p.update(() => p.isGlutenFree = v)),
                        const SizedBox(width: 8),
                        _toggleChip('มังสวิรัติ', p.isVegetarian,
                            (v) => p.update(() => p.isVegetarian = v)),
                        const SizedBox(width: 8),
                        _toggleChip('วีแกน', p.isVegan,
                            (v) => p.update(() => p.isVegan = v)),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 4. วัตถุดิบ ══════════════════
              _sectionCard(
                title: 'วัตถุดิบ',
                child: Column(
                  children: [
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: p.ingredients.length,
                      onReorder: (old, newIdx) {
                        _ingNameControllers
                            .insert(newIdx > old ? newIdx - 1 : newIdx,
                                _ingNameControllers.removeAt(old));
                        _ingAmountControllers
                            .insert(newIdx > old ? newIdx - 1 : newIdx,
                                _ingAmountControllers.removeAt(old));
                        _ingUnitControllers
                            .insert(newIdx > old ? newIdx - 1 : newIdx,
                                _ingUnitControllers.removeAt(old));
                        p.reorderIngredient(old, newIdx);
                      },
                      itemBuilder: (ctx, i) => _ingredientRow(ctx, i, p),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        _ingNameControllers.add(TextEditingController());
                        _ingAmountControllers.add(TextEditingController());
                        _ingUnitControllers.add(TextEditingController());
                        p.addIngredient();
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('＋ เพิ่มวัตถุดิบ'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        side: const BorderSide(color: AppColors.brand),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppShape.buttonRadius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 5. วิธีทำ ════════════════════
              _sectionCard(
                title: 'วิธีทำ',
                child: Column(
                  children: [
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: p.steps.length,
                      onReorder: (old, newIdx) {
                        _stepControllers.insert(newIdx > old ? newIdx - 1 : newIdx,
                            _stepControllers.removeAt(old));
                        p.reorderStep(old, newIdx);
                      },
                      itemBuilder: (ctx, i) => _stepRow(ctx, i, p),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        _stepControllers.add(TextEditingController());
                        p.addStep();
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('＋ เพิ่มขั้นตอน'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        side: const BorderSide(color: AppColors.brand),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppShape.buttonRadius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 6. เคล็ดลับ ══════════════════
              _sectionCard(
                title: 'เคล็ดลับ',
                child: AppTextField(
                  label: 'เคล็ดลับการทำ',
                  hint: 'เพิ่มเคล็ดลับหรือข้อแนะนำ...',
                  controller: _tipsCtrl,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 12),

              // ═══ 7. แท็ก ══════════════════════
              if (_availableTags.isNotEmpty)
                _sectionCard(
                  title: 'แท็ก',
                  child: _loadingTags
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.brand))
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _availableTags.map((tag) {
                            final id = tag['id'] as int;
                            final label = tag['label'] as String;
                            final scheme = tag['color_scheme'] as String;
                            final selected = p.selectedTagIds.contains(id);
                            final colors = AppColors.tagColors[scheme] ??
                                AppColors.tagColors['orange']!;
                            return GestureDetector(
                              onTap: () => p.toggleTag(id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? colors[0]
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                      AppShape.buttonRadius),
                                  border: Border.all(
                                    color: selected
                                        ? colors[1]
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? colors[1]
                                        : AppColors.mid,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: AppColors.muted),
        SizedBox(height: 8),
        Text('แตะเพื่อเพิ่มรูปภาพ',
            style: TextStyle(fontSize: 13, color: AppColors.muted)),
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppShape.cardRadius),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String value,
    required List<Map<String, String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.dark)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShape.inputRadius),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShape.inputRadius),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShape.inputRadius),
              borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
            ),
          ),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e['key'],
                    child: Text(e['label']!,
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.dark)),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _ingredientRow(BuildContext ctx, int i, AddRecipeProvider p) {
    return Padding(
      key: ValueKey('ing_$i'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.drag_handle_rounded,
              color: AppColors.muted, size: 18),
          const SizedBox(width: 6),
          Expanded(
            flex: 4,
            child: TextFormField(
              controller: _ingNameControllers[i],
              decoration: _inlineDeco(hint: 'วัตถุดิบ'),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: _ingAmountControllers[i],
              decoration: _inlineDeco(hint: 'ปริมาณ'),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: _ingUnitControllers[i],
              decoration: _inlineDeco(hint: 'หน่วย'),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded,
                color: AppColors.muted, size: 18),
            onPressed: () {
              _ingNameControllers[i].dispose();
              _ingAmountControllers[i].dispose();
              _ingUnitControllers[i].dispose();
              _ingNameControllers.removeAt(i);
              _ingAmountControllers.removeAt(i);
              _ingUnitControllers.removeAt(i);
              p.removeIngredient(i);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(BuildContext ctx, int i, AddRecipeProvider p) {
    return Padding(
      key: ValueKey('step_$i'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(top: 10, right: 8),
            decoration: const BoxDecoration(
              color: AppColors.brand,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('${i + 1}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: _stepControllers[i],
              minLines: 1,
              maxLines: 4,
              decoration: _inlineDeco(hint: 'อธิบายขั้นตอน...'),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.drag_handle_rounded,
              color: AppColors.muted, size: 18),
          IconButton(
            icon: const Icon(Icons.close_rounded,
                color: AppColors.muted, size: 18),
            onPressed: () {
              _stepControllers[i].dispose();
              _stepControllers.removeAt(i);
              p.removeStep(i);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _toggleChip(String label, bool active, ValueChanged<bool> onTap) {
    return GestureDetector(
      onTap: () => onTap(!active),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.brand : AppColors.surface,
          borderRadius: BorderRadius.circular(AppShape.buttonRadius),
          border: Border.all(
              color: active ? AppColors.brand : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.mid,
          ),
        ),
      ),
    );
  }

  InputDecoration _inlineDeco({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
      filled: true,
      fillColor: AppColors.bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.brand, width: 1),
      ),
    );
  }
}
