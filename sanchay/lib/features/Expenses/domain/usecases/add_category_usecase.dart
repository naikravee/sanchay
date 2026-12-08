
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class AddCategoryUseCase {
  final CategoryRepository repository;

  AddCategoryUseCase(this.repository);

  Future<void> call(CategoryEntity category) async {
    if (category.name.trim().isEmpty) {
      throw ArgumentError('Category name cannot be empty.');
    }

    await repository.addCategory(category);
  }
}
