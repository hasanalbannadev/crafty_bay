import '../../../domain/entities/product_entity.dart';
import '../../../domain/usecases/product_usecases.dart';
import '../../providers/repository_providers.dart';
import 'admin_resource.dart';

const _productFields = [
  AdminField('title', 'Title', required: true),
  AdminField('slug', 'Slug', required: true, createOnly: true),
  AdminField('brand', 'Brand ID', required: true),
  AdminField('categories', 'Category IDs (কমা দিয়ে)', kind: FieldKind.list),
  AdminField('current_price', 'Price', kind: FieldKind.number, required: true),
  AdminField('description', 'Description', required: true),
  AdminField('photos', 'Photo URLs (কমা দিয়ে)', kind: FieldKind.list),
  AdminField('colors', 'Colors (কমা দিয়ে)', kind: FieldKind.list),
  AdminField('sizes', 'Sizes (কমা দিয়ে)', kind: FieldKind.list),
];

AdminRow _productRow(ProductEntity p) => AdminRow(
      id: p.id,
      title: p.title,
      subtitle: '\$${p.currentPrice.toStringAsFixed(0)}',
      values: {
        'title': p.title,
        'slug': p.slug,
        'brand': p.brandId,
        'categories': p.categoryIds.join(', '),
        'current_price': p.currentPrice.toStringAsFixed(0),
        'description': p.description,
        'photos': p.photos.join(', '),
        'colors': p.colors.join(', '),
        'sizes': p.sizes.join(', '),
      },
    );

final productResource = AdminResource(
  title: 'Products',
  fields: _productFields,
  load: (ref) async {
    final list = await GetProductsUseCase(ref.read(productRepositoryProvider))(
        count: 100);
    return list.map(_productRow).toList();
  },
  // read-product-by-slug
  refresh: (ref, row) async => _productRow(
      await ref.read(productRepositoryProvider).getProductBySlug(row.values['slug'] ?? '')),
  create: (ref, body) => ref.read(adminRepositoryProvider).createProduct(body),
  update: (ref, id, body) =>
      ref.read(adminRepositoryProvider).updateProduct(id, body),
  delete: (ref, id) => ref.read(adminRepositoryProvider).deleteProduct(id),
);
