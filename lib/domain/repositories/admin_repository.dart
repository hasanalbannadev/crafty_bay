/// Admin APIs (create / update / delete).
/// The customer app has no admin screens, but these are ready for an admin panel.
abstract class AdminRepository {
  Future<void> createBrand(Map<String, dynamic> data);
  Future<void> updateBrand(String id, Map<String, dynamic> data);
  Future<void> deleteBrand(String id);

  Future<void> createCategory(Map<String, dynamic> data);
  Future<void> updateCategory(String id, Map<String, dynamic> data);
  Future<void> deleteCategory(String id);

  Future<void> createProduct(Map<String, dynamic> data);
  Future<void> updateProduct(String id, Map<String, dynamic> data);
  Future<void> deleteProduct(String id);

  Future<void> createSlide(Map<String, dynamic> data);
  Future<void> deleteSlide(String id);

  /// Reports a finished payment (orders/transaction)
  Future<void> confirmTransaction({
    required String status,
    required String tranId,
    required num amount,
  });

  Future<void> updateOrder(String id, Map<String, dynamic> data);
  Future<void> deleteOrder(String id);
}
