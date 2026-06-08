import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('categories')),
          actions: [
            IconButton(icon: const Icon(Icons.search), onPressed: () {}),
            IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12,
              mainAxisSpacing: 12, childAspectRatio: 1.1),
            itemCount: state.categories.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) return _AddCategoryCard(loc: loc);
              final cat = state.categories[i - 1];
              return _CategoryCard(category: cat);
            },
          ),
        ),
      ),
    );
  }
}

class _AddCategoryCard extends StatelessWidget {
  final AppLocalizations loc;
  const _AddCategoryCard({required this.loc});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/add-category'),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider, width: 1.5,
            style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).cardTheme.color,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 32, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(loc.translate('addNew'),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                color: AppColors.primary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Color(category.color).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.category_outlined, color: Color(category.color), size: 22),
          ),
          const Spacer(),
          Text(category.name, style: Theme.of(context).textTheme.titleSmall),
          Text('${category.itemCount} ${loc.translate("items")}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
        ],
      ),
    );
  }
}

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});
  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _selectedColor = 0xFF2196F3;

  final List<int> _colors = [
    0xFFE53935, 0xFF43A047, 0xFF1E88E5, 0xFFFDD835, 0xFF8E24AA
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('addCategory'))),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: Color(_selectedColor).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.camera_alt_outlined,
                    color: Color(_selectedColor), size: 28),
                ),
              ),
              const SizedBox(height: 24),
              Text(loc.translate('labelColor'),
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _colors.map((c) => GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: Container(
                    width: 40, height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: Color(c), shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedColor == c
                            ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: _selectedColor == c ? [
                        BoxShadow(color: Color(c).withOpacity(0.5), blurRadius: 8)
                      ] : [],
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
              Text(loc.translate('categoryName'),
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(hintText: 'e.g. Body Parts'),
              ),
              const SizedBox(height: 16),
              Text(loc.translate('description'),
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(hintText: loc.translate('addDescription')),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  state.addCategory(Category(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'New Category',
                    color: _selectedColor,
                    description: _descCtrl.text,
                  ));
                  context.pop();
                },
                icon: const Icon(Icons.check),
                label: Text(loc.translate('saveCategory')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    super.dispose();
  }
}
