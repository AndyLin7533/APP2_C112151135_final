import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../services/database_helper.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<CategoryModel> _categories = [];

  List<CategoryModel> get categories => _categories;

  // 順序由 DB sort_order 決定，直接過濾即可
  List<CategoryModel> categoriesForType(String type) =>
      _categories.where((c) => c.type == type).toList();

  CategoryModel? findById(int? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadCategories() async {
    _categories = await _db.getAllCategories();
    notifyListeners();
  }

  Future<void> reorderCategories(List<CategoryModel> reordered) async {
    // 樂觀更新：先更新記憶體中的排序
    final type = reordered.first.type;
    final others = _categories.where((c) => c.type != type).toList();
    _categories = [...others, ...reordered];
    notifyListeners();
    // 持久化到 DB
    await _db.updateCategorySortOrders(reordered.map((c) => c.id!).toList());
  }
}
