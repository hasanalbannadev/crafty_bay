import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/brand_entity.dart';
import '../../../domain/entities/category_entity.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/repository_providers.dart';
import 'admin_resource.dart';

const _brandFields = [
  AdminField('title', 'Title', required: true),
  AdminField('slug', 'Slug', required: true, createOnly: true),
  AdminField('description', 'Description'),
  AdminField('icon', 'Icon URL'),
];

AdminRow _brandRow(BrandEntity b) => AdminRow(
      id: b.id,
      title: b.title,
      subtitle: b.slug,
      values: {
        'title': b.title,
        'slug': b.slug,
        'description': b.description,
        'icon': b.icon,
      },
    );

AdminRow _categoryRow(CategoryEntity c) => AdminRow(
      id: c.id,
      title: c.title,
      subtitle: c.slug,
      values: {
        'title': c.title,
        'slug': c.slug,
        'description': c.description,
        'icon': c.icon,
      },
    );

final brandResource = AdminResource(
  title: 'Brands',
  fields: _brandFields,
  load: (ref) async =>
      (await ref.refresh(brandsProvider.future)).map(_brandRow).toList(),
  refresh: (ref, row) async =>
      _brandRow(await ref.refresh(brandProvider(row.id).future)), // read-brand
  create: (ref, body) => ref.read(adminRepositoryProvider).createBrand(body),
  update: (ref, id, body) => ref.read(adminRepositoryProvider).updateBrand(id, body),
  delete: (ref, id) => ref.read(adminRepositoryProvider).deleteBrand(id),
);

const _categoryFields = [
  AdminField('title', 'Title', required: true),
  AdminField('slug', 'Slug', required: true),
  AdminField('description', 'Description'),
  AdminField('icon', 'Icon URL'),
];

final categoryResource = AdminResource(
  title: 'Categories',
  fields: _categoryFields,
  load: (ref) async =>
      (await ref.refresh(categoriesProvider.future)).map(_categoryRow).toList(),
  refresh: (ref, row) async =>
      _categoryRow(await ref.refresh(categoryProvider(row.id).future)), // read-category
  create: (ref, body) => ref.read(adminRepositoryProvider).createCategory(body),
  update: (ref, id, body) =>
      ref.read(adminRepositoryProvider).updateCategory(id, body),
  delete: (ref, id) => ref.read(adminRepositoryProvider).deleteCategory(id),
);

const _slideFields = [
  AdminField('photo_url', 'Photo URL', required: true),
  AdminField('description', 'Description'),
  AdminField('brand', 'Brand ID (ঐচ্ছিক)'),
];

/// Slide এ update API নেই: শুধু create আর delete
final slideResource = AdminResource(
  title: 'Slides',
  fields: _slideFields,
  load: (ref) async {
    final list = await ref.refresh(slidesProvider.future);
    return list
        .map((s) => AdminRow(
              id: s.id,
              title: s.description.isEmpty ? s.photoUrl : s.description,
              subtitle: s.photoUrl,
            ))
        .toList();
  },
  create: (ref, body) => ref.read(adminRepositoryProvider).createSlide(body),
  delete: (ref, id) => ref.read(adminRepositoryProvider).deleteSlide(id),
);
