import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pos_models.dart';
import '../services/storage_service.dart';

class ProductNotifier extends AsyncNotifier<List<Product>> {
  final IStorageService _storage = SqlLocalJoinStorageService();

  @override
  Future<List<Product>> build() async {
    await _storage.init();
    return _storage.getProducts();
  }

  Future<void> addProduct(Product product) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _storage.saveProduct(product);
      return _storage.getProducts();
    });
  }

  Future<void> removeProduct(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _storage.deleteProduct(id);
      return _storage.getProducts();
    });
  }

  Future<void> searchProducts(String query) async {
    // Basic local filter example
    state = await AsyncValue.guard(() async {
      final all = await _storage.getProducts();
      return all.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }
}

final productProvider = AsyncNotifierProvider<ProductNotifier, List<Product>>(() {
  return ProductNotifier();
});
  
final storageProvider = Provider<IStorageService>((ref) {
  return SqlLocalJoinStorageService();
});
