part of 'product_list_view.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit(super.initialState);

  final database = DatabaseHelper.instance;

  Future<void> getProducts() async {
    emit(state.copyWith(isLoading: true));

    final products = await database.getProducts();

    emit(
      state.copyWith(
        productList: products,
        isLoading: false,
        filteredProducts: products,
      ),
    );
    sortProducts(state.sortType);
  }

  Future<void> deleteProduct(int id) async {
    List<ProductModel> list = List<ProductModel>.from(state.filteredProducts);
    list.removeWhere((element) => element.id == id);
    await database.deleteProduct(id);
    emit(state.copyWith(filteredProducts: list, productList: list));
  }

  void searchProduct(String search) {
    List<ProductModel> list = List<ProductModel>.from(state.productList);

    if (search.isEmpty) {
      emit(state.copyWith(filteredProducts: list));
      sortProducts(state.sortType);
      return;
    }

    final result = list.where((product) {
      return product.name.toLowerCase().contains(search.toLowerCase().trim());
    }).toList();

    emit(state.copyWith(filteredProducts: result));
    sortProducts(state.sortType);
  }

  void sortProducts(ProductSortType sortType) {
    final currentState = state;

    final products = List<ProductModel>.from(currentState.filteredProducts);

    switch (sortType) {
      case ProductSortType.nameAsc:
        products.sort((a, b) => a.name.compareTo(b.name));
        break;

      case ProductSortType.nameDesc:
        products.sort((a, b) => b.name.compareTo(a.name));
        break;

      case ProductSortType.priceLowHigh:
        products.sort((a, b) => a.price.compareTo(b.price));
        break;

      case ProductSortType.priceHighLow:
        products.sort((a, b) => b.price.compareTo(a.price));
        break;

      case ProductSortType.quantityAsc:
        products.sort((a, b) => a.quantity.compareTo(b.quantity));
        break;

      case ProductSortType.quantityDesc:
        products.sort((a, b) => b.quantity.compareTo(a.quantity));
        break;
    }

    emit(state.copyWith(filteredProducts: products, sortType: sortType));
  }

  double getTotalPrice() {
    List<ProductModel> list = List<ProductModel>.from(state.filteredProducts);

    return list.fold<double>(
      0.0,
      (sum, product) => sum + (product.price * product.quantity),
    );
  }
}
