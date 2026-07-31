part of 'add_edit_product_view.dart';

class AddEditProductCubit extends Cubit<AddEditProductState> {
  AddEditProductCubit(super.initialState);

  final database = DatabaseHelper.instance;

  Future<void> saveProduct({
    required String name,
    required int quantity,
    required double price,
  }) async {
    try {
      emit(state.copyWith(isAddEditLoading: true));
      final exists = await database.isProductExists(name);

      if (exists) {
        emit(
          state.copyWith(
            errorMessage: "Product name already exists.",
            isAddEditLoading: false,
          ),
        );
        return;
      }

      final product = ProductModel(
        name: name,
        quantity: quantity,
        price: price,
      );

      if (state.productModel != null) {
        await database.updateProduct(
          product.copyWith(id: state.productModel?.id),
        );
      } else {
        await database.addProduct(product);
      }
      emit(state.copyWith(isAddEditLoading: false, isSuccess: true));
    } catch (e) {
      emit(state.copyWith(isAddEditLoading: false, errorMessage: e.toString()));
    }
  }
}
