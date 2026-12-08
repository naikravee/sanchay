
import '../repositories/category_repository.dart';

class DeleteCategoryUseCase {
  final CategoryRepository repository;

  DeleteCategoryUseCase(this.repository);

  Future<void> call(String categoryId) async {
    if (categoryId.trim().isEmpty) {
      throw ArgumentError('Category ID cannot be empty.');
    }

    await repository.deleteCategory(categoryId);
  }
}
