part of 'product_list_view.dart';

class ProductListState extends Equatable {
  final List<ProductModel> productList;
  final List<ProductModel> filteredProducts;
  final bool isLoading;
  final ProductSortType sortType;

  @override
  List<Object?> get props => [productList, isLoading, filteredProducts,sortType];

  const ProductListState({
    this.productList = const [],
    this.isLoading = false,
    this.filteredProducts = const [],
    this.sortType = ProductSortType.nameAsc,
  });

  ProductListState copyWith({
    List<ProductModel>? productList,
    List<ProductModel>? filteredProducts,
    bool? isLoading,
    ProductSortType? sortType,
  }) {
    return ProductListState(
      productList: productList ?? this.productList,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      isLoading: isLoading ?? this.isLoading,
      sortType: sortType ?? this.sortType,
    );
  }
}
