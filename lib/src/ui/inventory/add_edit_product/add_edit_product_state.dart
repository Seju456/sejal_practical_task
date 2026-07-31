part of 'add_edit_product_view.dart';

class AddEditProductState extends Equatable {
  final bool isAddEditLoading;
  final String? errorMessage;
  final bool isSuccess;
  final ProductModel? productModel;

  @override
  List<Object?> get props => [isAddEditLoading, errorMessage, isSuccess,productModel];

  const AddEditProductState({
    this.isAddEditLoading = false,
    this.errorMessage,
    this.isSuccess = false,
    this.productModel,
  });

  AddEditProductState copyWith({
    bool? isAddEditLoading,
    String? errorMessage,
    bool? isSuccess,
    ProductModel? productModel,
  }) {
    return AddEditProductState(
      isAddEditLoading: isAddEditLoading ?? this.isAddEditLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
      productModel: productModel ?? this.productModel,
    );
  }
}
