
class CategoryEntity {
  final String categoryId;
  final String name;
  final String? description;
  final bool isSystem;

  const CategoryEntity({
    required this.categoryId,
    required this.name,
    this.description,
    required this.isSystem,
  });
}
