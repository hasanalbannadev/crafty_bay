/// Admin এর API (create / update / delete)।
/// এই app এর UI তে admin panel নেই, কিন্তু চাইলে পরে panel বানিয়ে সরাসরি use করা যাবে।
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

  /// Payment হয়ে গেছে জানানো (orders/transaction)
  Future<void> confirmTransaction({
    required String status,
    required String tranId,
    required num amount,
  });

  Future<void> updateOrder(String id, Map<String, dynamic> data);
  Future<void> deleteOrder(String id);
}
