import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_datasource.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource _r;
  const AdminRepositoryImpl(this._r);

  @override
  Future<void> createBrand(Map<String, dynamic> data) => _r.createBrand(data);
  @override
  Future<void> updateBrand(String id, Map<String, dynamic> data) =>
      _r.updateBrand(id, data);
  @override
  Future<void> deleteBrand(String id) => _r.deleteBrand(id);

  @override
  Future<void> createCategory(Map<String, dynamic> data) =>
      _r.createCategory(data);
  @override
  Future<void> updateCategory(String id, Map<String, dynamic> data) =>
      _r.updateCategory(id, data);
  @override
  Future<void> deleteCategory(String id) => _r.deleteCategory(id);

  @override
  Future<void> createProduct(Map<String, dynamic> data) =>
      _r.createProduct(data);
  @override
  Future<void> updateProduct(String id, Map<String, dynamic> data) =>
      _r.updateProduct(id, data);
  @override
  Future<void> deleteProduct(String id) => _r.deleteProduct(id);

  @override
  Future<void> createSlide(Map<String, dynamic> data) => _r.createSlide(data);
  @override
  Future<void> deleteSlide(String id) => _r.deleteSlide(id);

  @override
  Future<void> confirmTransaction({
    required String status,
    required String tranId,
    required num amount,
  }) =>
      _r.confirmTransaction(status: status, tranId: tranId, amount: amount);

  @override
  Future<void> updateOrder(String id, Map<String, dynamic> data) =>
      _r.updateOrder(id, data);
  @override
  Future<void> deleteOrder(String id) => _r.deleteOrder(id);
}
