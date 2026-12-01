import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/brand_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/slide_entity.dart';
import '../../domain/usecases/catalog_usecases.dart';
import 'repository_providers.dart';

final slidesProvider = FutureProvider<List<SlideEntity>>(
  (ref) => GetSlidesUseCase(ref.watch(catalogRepositoryProvider))(),
);

final categoriesProvider = FutureProvider<List<CategoryEntity>>(
  (ref) => GetCategoriesUseCase(ref.watch(catalogRepositoryProvider))(),
);

final categoryProvider = FutureProvider.family<CategoryEntity, String>(
  (ref, id) => GetCategoryUseCase(ref.watch(catalogRepositoryProvider))(id),
);

final brandsProvider = FutureProvider<List<BrandEntity>>(
  (ref) => GetBrandsUseCase(ref.watch(catalogRepositoryProvider))(),
);

final brandProvider = FutureProvider.family<BrandEntity, String>(
  (ref, id) => GetBrandUseCase(ref.watch(catalogRepositoryProvider))(id),
);
