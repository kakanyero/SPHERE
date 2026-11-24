import 'package:supabase_flutter/supabase_flutter.dart';
//import '../models/product_data.dart';

/// Reads the catalog from Supabase. Put at lib/services/product_service.dart
class ProductService {
  ProductService._();
  static final ProductService instance = ProductService._();

  final SupabaseClient _db = Supabase.instance.client;

  static Product fromRow(Map<String, dynamic> r) => Product(
        id: r['id'] as String,
        name: r['name'] as String,
        image: r['image'] as String,
        price: (r['price'] as num).toDouble(),
        oldPrice: (r['old_price'] as num?)?.toDouble(),
        category: r['category'] as String,
        rating: (r['rating'] as num).toDouble(),
        reviewCount: r['review_count'] as int,
        description: r['description'] as String,
        colors: List<String>.from(r['colors'] ?? const []),
        sizes: List<String>.from(r['sizes'] ?? const []),
      );

  Future<List<Product>> fetchProducts({String? category}) async {
    var query = _db.from('products').select();
    if (category != null && category != 'All') {
      query = query.eq('category', category);
    }
    final rows = await query.order('created_at');
    return rows.map<Product>(fromRow).toList();
  }

  Future<List<String>> fetchCategories() async {
    final rows = await _db.from('categories').select('name').order('sort_order');
    return ['All', ...rows.map<String>((r) => r['name'] as String)];
  }

  /// Name search for the search screen.
  Future<List<Product>> search(String query) async {
    final rows = await _db
        .from('products')
        .select()
        .ilike('name', '%${query.trim()}%');
    return rows.map<Product>(fromRow).toList();
  }
}