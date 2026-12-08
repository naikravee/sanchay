
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class UpdateCategoryUseCase {
  final CategoryRepository repository;

  UpdateCategoryUseCase(this.repository);

  Future<void> call(CategoryEntity category) async {
    if (category.categoryId.trim().isEmpty) {
      throw ArgumentError('Category ID cannot be empty.');
    }

    if (category.name.trim().isEmpty) {
      throw ArgumentError('Category name cannot be empty.');
    }

    await repository.updateCategory(category);
  }
}
