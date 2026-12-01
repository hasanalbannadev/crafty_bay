class CategoryEntity {
  final String id, title, slug, description, icon;
  final String? parentId;

  const CategoryEntity({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.icon,
    this.parentId,
  });
}
