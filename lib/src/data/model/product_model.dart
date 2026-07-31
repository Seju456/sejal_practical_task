import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
part 'product_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.none)
class ProductModel extends Equatable {
  final int? id;
  final String name;
  final int quantity;
  final double price;

  const ProductModel({
     this.id,
    required this.name,
    this.quantity = 0,
    this.price = 0,
  });

  @override
  List<Object?> get props => [id, name,quantity, price];

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  ProductModel copyWith({
    int? id,
    String? name,
    int? quantity,
    double? price,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }
}
