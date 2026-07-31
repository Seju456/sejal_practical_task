import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:sejal_practical_task/src/app/routes_name.dart';
import 'package:sejal_practical_task/src/common/enum.dart';

import '../../../data/data.dart';

part 'product_list_cubit.dart';

part 'product_list_state.dart';

class ProductListView extends StatefulWidget {
  const ProductListView({super.key});

  static Widget builder(BuildContext builderContext) {
    return BlocProvider(
      create: (context) => ProductListCubit(ProductListState())..getProducts(),
      child: const ProductListView(),
    );
  }

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Products"),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => {showSortBottomSheet(context)},
          ),
        ],
      ),

      body: BlocBuilder<ProductListCubit, ProductListState>(
        builder: (context, state) => Padding(
          padding: .all(20.0),
          child: Column(
            children: [
              TextField(
                onChanged: context.read<ProductListCubit>().searchProduct,
                decoration: InputDecoration(
                  hintText: "Search products...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xff6C63FF),
                      width: 2,
                    ),
                  ),
                ),
              ),

              Gap(16),
              InventorySummary(
                totalPrice: context.read<ProductListCubit>().getTotalPrice(),
                totalProduct: state.productList.length,
              ),
              Gap(16),
              Expanded(
                child: Visibility(
                  visible: state.filteredProducts.isNotEmpty,
                  replacement: Center(
                    child: Visibility(
                      visible: state.isLoading,
                      replacement: ConstrainedBox(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height *.5),child: Text("No data found!")),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  child: ListView.builder(
                    itemCount: state.filteredProducts.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      var productData = state.filteredProducts[index];
                      return ProductTile(
                        product: productData,
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (_) {
                              return AlertDialog(
                                title: const Text("Delete Product"),
                                content: Text(
                                  "Are you sure you want to delete '${productData.name}'?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      context
                                          .read<ProductListCubit>()
                                          .deleteProduct(productData.id!);
                                    },
                                    child: const Text("Delete"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onEdit: () async {
                          final result = await Navigator.pushNamed(
                            context,
                            AppRoutesName.addEditProductView,
                            arguments: productData,
                          );
                  
                          if (result == true) {
                            if (context.mounted) {
                              context.read<ProductListCubit>().getProducts();
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xff6C63FF),
        onPressed: () async {
          final result = await Navigator.pushNamed(
            context,
            AppRoutesName.addEditProductView,
          );

          if (result == true) {
            if (context.mounted) context.read<ProductListCubit>().getProducts();
          }
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: .vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return BlocProvider.value(
          value: context.read<ProductListCubit>(),
          child: BlocBuilder<ProductListCubit, ProductListState>(
            builder: (context, state) {
              return Padding(
                padding: const .all(20),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: .circular(16),
                      ),
                    ),
                    const Gap(8),
                    const Text(
                      "Sort Products",
                      style: TextStyle(fontSize: 22, fontWeight: .bold),
                    ),

                    const Gap(20),

                    RadioGroup<ProductSortType>(
                      groupValue: state.sortType,
                      onChanged: (value) {
                        context.read<ProductListCubit>().sortProducts(
                          value ?? ProductSortType.nameAsc,
                        );
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: ProductSortType.values.map((sortType) {
                          return RadioListTile<ProductSortType>(
                            value: sortType,
                            title: Text(_sortTitle(sortType)),
                            activeColor: const Color(0xff6C63FF),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _sortTitle(ProductSortType type) {
    switch (type) {
      case ProductSortType.nameAsc:
        return "Name (A-Z)";
      case ProductSortType.nameDesc:
        return "Name (Z-A)";
      case ProductSortType.priceLowHigh:
        return "Price (Low → High)";
      case ProductSortType.priceHighLow:
        return "Price (High → Low)";
      case ProductSortType.quantityAsc:
        return "Quantity (Ascending)";
      case ProductSortType.quantityDesc:
        return "Quantity (Descending)";
    }
  }
}

class InventorySummary extends StatelessWidget {
  final int totalProduct;
  final double totalPrice;

  const InventorySummary({
    super.key,
    required this.totalProduct,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(8),
      decoration: BoxDecoration(
        borderRadius: .circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xff6C63FF), Color(0xff8B84FF)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff6C63FF).withValues(alpha: .25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              icon: Icons.inventory_2_outlined,
              title: "Products",
              value: totalProduct.toString(),
            ),
          ),

          Container(
            width: 1,
            height: 55,
            color: Colors.white.withValues(alpha: .25),
          ),

          Expanded(
            child: _SummaryItem(
              icon: Icons.currency_rupee,
              title: "Total Value",
              value: "₹${totalPrice.toStringAsFixed(0)}",
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const Gap(8),
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const Gap(6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: .bold,
          ),
        ),
      ],
    );
  }
}

class ProductTile extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductTile({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const .all(16),
        child: Row(
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: const Color(0xff6C63FF).withValues(alpha: .1),
                borderRadius: .circular(12),
              ),
              child: const Icon(
                Icons.inventory_2_rounded,
                color: Color(0xff6C63FF),
                size: 24,
              ),
            ),
            const Gap(16),

            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: .bold, fontSize: 17),
                  ),
                  const Gap(8),
                  Row(
                    children: [
                      const Icon(Icons.numbers, size: 18, color: Colors.grey),
                      const Gap(4),
                      Text("Qty ${product.quantity}"),
                      const Gap(8),
                      const Icon(
                        Icons.currency_rupee,
                        size: 18,
                        color: Colors.grey,
                      ),
                      Text(
                        product.price.toStringAsFixed(2),
                        style: const TextStyle(fontWeight: .bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "edit") {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: "edit",
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 10),
                      Text("Edit"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: "delete",
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 10),
                      Text("Delete", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
