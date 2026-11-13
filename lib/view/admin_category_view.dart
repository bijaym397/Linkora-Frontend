import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../models/category_models.dart';
import '../services/category_service.dart';
import '../services/sell_product_service.dart';

class AdminCategoryView extends StatefulWidget {
  const AdminCategoryView({super.key});

  @override
  State<AdminCategoryView> createState() => _AdminCategoryViewState();
}

class _AdminCategoryViewState extends State<AdminCategoryView>
    with SingleTickerProviderStateMixin {
  final CategoryService _categoryService = CategoryService();
  final SellProductService _productService = SellProductService();

  late TabController _tabController;
  String _activeModuleType = 'sell_buy'; // 'sell_buy', 'rental', 'services'
  String? _expandedCategoryId;

  @override
  void initState() {
    super.initState();
    _categoryService.seedAllThreeModulesTaxonomy();

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _activeModuleType = 'sell_buy';
              break;
            case 1:
              _activeModuleType = 'rental';
              break;
            case 2:
              _activeModuleType = 'services';
              break;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showPermissionNotice(BuildContext context, String error) {
    String msg = 'Firestore Notice: ';
    if (error.contains('PERMISSION_DENIED') || error.contains('permission-denied')) {
      msg = 'Firestore Permission Denied. Please enable Read/Write Rules in Firebase Console → Firestore Database → Rules.';
    } else {
      msg += error;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        backgroundColor: AppColors.surfaceDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        content: Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Manage Categories',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.cloud_upload_rounded, color: AppColors.primaryBlue, size: 20),
            label: const Text('Seed 3 Modules', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () async {
              try {
                await _categoryService.seedAllThreeModulesTaxonomy();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Seeded Categories for Sell/Buy, Rental & Services!')),
                );
              } catch (e) {
                if (!mounted) return;
                _showPermissionNotice(context, e.toString());
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF2563EB),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Sell / Buy'),
            Tab(text: 'Rental'),
            Tab(text: 'Services'),
          ],
        ),
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: _categoryService.streamAllCategoriesForAdmin(_activeModuleType),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = (snapshot.hasData && snapshot.data!.isNotEmpty)
              ? snapshot.data!
              : [];

          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder_open_rounded, size: 64, color: Color(0xFF94A3B8)),
                  const SizedBox(height: 16),
                  Text(
                    'No Categories for ${_moduleLabel(_activeModuleType)}',
                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                    icon: const Icon(Icons.cloud_upload, color: Colors.white),
                    label: const Text('Seed Categories Now', style: TextStyle(color: Colors.white)),
                    onPressed: () async {
                      try {
                        await _categoryService.seedAllThreeModulesTaxonomy();
                      } catch (e) {
                        _showPermissionNotice(context, e.toString());
                      }
                    },
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isExpanded = _expandedCategoryId == cat.id;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isExpanded ? cat.badgeColor : const Color(0xFFE2E8F0),
                    width: isExpanded ? 2.0 : 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Category Header Tile
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: cat.badgeColor.withOpacity(cat.isActive ? 1.0 : 0.4),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(cat.iconData, color: Colors.white, size: 24),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              cat.name,
                              style: TextStyle(
                                color: cat.isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration: cat.isActive ? null : TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                          if (!cat.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Disabled',
                                style: TextStyle(color: Color(0xFFEF4444), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        'ID: ${cat.id} • Order: ${cat.sortOrder}',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Active Status Switch Toggle
                          Switch(
                            value: cat.isActive,
                            activeColor: AppColors.primaryBlue,
                            onChanged: (val) async {
                              try {
                                await _categoryService.toggleCategoryActiveStatus(cat.id, val);
                              } catch (e) {
                                if (!mounted) return;
                                _showPermissionNotice(context, e.toString());
                              }
                            },
                          ),
                          // Add Subcategory Button
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue),
                            onPressed: () => _showAddSubcategoryDialog(cat),
                          ),
                          // Delete Category Button
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                            onPressed: () => _deleteCategoryConfirm(cat),
                          ),
                          // Expand / Collapse Arrow
                          IconButton(
                            icon: Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF64748B),
                            ),
                            onPressed: () {
                              setState(() {
                                _expandedCategoryId = isExpanded ? null : cat.id;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    // Subcategories Display Area
                    if (isExpanded) ...[
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: const Color(0xFFF8FAFC),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Subcategories (${cat.name})',
                                  style: const TextStyle(
                                    color: Color(0xFF334155),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Add Subcategory'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primaryBlue,
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: () => _showAddSubcategoryDialog(cat),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            StreamBuilder<List<SubcategoryModel>>(
                              stream: _categoryService.streamSubcategories(cat.id, _activeModuleType),
                              builder: (context, subSnapshot) {
                                if (!subSnapshot.hasData || subSnapshot.data!.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: Text(
                                      'No subcategories added yet. Tap "+ Add Subcategory" to add one.',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                    ),
                                  );
                                }

                                final subcats = subSnapshot.data!;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: subcats.map((subcat) {
                                    return Chip(
                                      avatar: Icon(subcat.iconData, size: 16, color: cat.badgeColor),
                                      label: Text(
                                        subcat.name,
                                        style: const TextStyle(
                                          color: Color(0xFF0F172A),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                                      deleteIcon: const Icon(Icons.cancel, size: 16, color: Color(0xFF94A3B8)),
                                      onDeleted: () async {
                                        try {
                                          await _categoryService.deleteSubcategory(cat.id, subcat.id);
                                        } catch (e) {
                                          if (!mounted) return;
                                          _showPermissionNotice(context, e.toString());
                                        }
                                      },
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),

      // FAB to Add Main Category
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Add ${_moduleLabel(_activeModuleType)} Category', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: _showAddCategoryDialog,
      ),
    );
  }

  String _moduleLabel(String module) {
    if (module == 'rental') return 'Rental';
    if (module == 'services') return 'Services';
    return 'Sell/Buy';
  }

  void _showAddCategoryDialog() {
    final nameController = TextEditingController();
    String selectedIcon = 'car';
    String selectedColor = '#3B82F6';
    String? nameError;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Add ${_moduleLabel(_activeModuleType)} Category',
                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Color(0xFF0F172A)),
                      autofocus: true,
                      onChanged: (val) {
                        if (nameError != null && val.trim().isNotEmpty) {
                          setDialogState(() {
                            nameError = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        hintText: 'e.g. Vehicles, Properties',
                        errorText: nameError,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Select Icon', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['car', 'bike', 'home', 'tv', 'laptop', 'shopping', 'tools', 'work', 'groups'].map((iconName) {
                        final isSel = selectedIcon == iconName;
                        return ChoiceChip(
                          label: Text(iconName),
                          selected: isSel,
                          selectedColor: AppColors.primaryBlue.withOpacity(0.2),
                          onSelected: (val) {
                            setDialogState(() {
                              selectedIcon = iconName;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Select Badge Color', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['#3B82F6', '#F59E0B', '#2563EB', '#10B981', '#8B5CF6', '#EC4899', '#EF4444'].map((colorHex) {
                        final isSel = selectedColor == colorHex;
                        final colorVal = Color(int.parse('FF${colorHex.replaceAll('#', '')}', radix: 16));
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedColor = colorHex;
                            });
                          },
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: colorVal,
                            child: isSel ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          if (name.isEmpty) {
                            setDialogState(() {
                              nameError = 'Category name is required';
                            });
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            final id = '${_activeModuleType}_${name.toLowerCase().replaceAll(' ', '_')}';
                            final newCat = CategoryModel(
                              id: id,
                              name: name,
                              iconName: selectedIcon,
                              colorHex: selectedColor,
                              moduleType: _activeModuleType,
                              sortOrder: DateTime.now().millisecondsSinceEpoch,
                            );
                            await _categoryService.addCategory(newCat);
                            if (!mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Category "$name" created successfully!')),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            Navigator.of(context).pop();
                            _showPermissionNotice(context, e.toString());
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Create', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddSubcategoryDialog(CategoryModel parentCat) {
    final subNameController = TextEditingController();
    String selectedSubIcon = 'laptop';
    String? subNameError;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Add Subcategory to ${parentCat.name}',
                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: subNameController,
                    style: const TextStyle(color: Color(0xFF0F172A)),
                    autofocus: true,
                    onChanged: (val) {
                      if (subNameError != null && val.trim().isNotEmpty) {
                        setDialogState(() {
                          subNameError = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Subcategory Name',
                      hintText: 'e.g. Laptops, Cars, Apartments',
                      errorText: subNameError,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Icon', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['laptop', 'phone', 'audio', 'car', 'bike', 'house', 'code', 'tools', 'shirt'].map((iconName) {
                      final isSel = selectedSubIcon == iconName;
                      return ChoiceChip(
                        label: Text(iconName),
                        selected: isSel,
                        selectedColor: parentCat.badgeColor.withOpacity(0.2),
                        onSelected: (val) {
                          setDialogState(() {
                            selectedSubIcon = iconName;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: parentCat.badgeColor,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final subName = subNameController.text.trim();
                          if (subName.isEmpty) {
                            setDialogState(() {
                              subNameError = 'Subcategory name is required';
                            });
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            final subId = '${parentCat.id}_${subName.toLowerCase().replaceAll(' ', '_')}';
                            final newSubcat = SubcategoryModel(
                              id: subId,
                              categoryId: parentCat.id,
                              moduleType: parentCat.moduleType,
                              name: subName,
                              iconName: selectedSubIcon,
                              sortOrder: DateTime.now().millisecondsSinceEpoch,
                            );
                            await _categoryService.addSubcategory(parentCat.id, newSubcat, parentCat.moduleType);
                            if (!mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Subcategory "$subName" added!')),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            Navigator.of(context).pop();
                            _showPermissionNotice(context, e.toString());
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Add Subcategory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteCategoryConfirm(CategoryModel cat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${cat.name}?'),
        content: const Text('Checking if products depend on this category...'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                final hasListings = await _productService.hasDependantListings(cat.id);
                if (hasListings) {
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.amber.shade900,
                      content: Text('Cannot delete "${cat.name}" because active product listings depend on it. You can disable it instead.'),
                    ),
                  );
                  return;
                }

                await _categoryService.deleteCategory(cat.id);
                if (!mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category "${cat.name}" deleted.')),
                );
              } catch (e) {
                if (!mounted) return;
                Navigator.of(context).pop();
                _showPermissionNotice(context, e.toString());
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
