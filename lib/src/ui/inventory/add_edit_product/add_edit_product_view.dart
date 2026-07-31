import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:sejal_practical_task/src/common/validator.dart';

import '../../../data/data.dart';

part 'add_edit_product_cubit.dart';

part 'add_edit_product_state.dart';

class AddEditProductView extends StatefulWidget {
  const AddEditProductView({super.key});

  static Widget builder(BuildContext builderContext) {
    var arg =
        ModalRoute.of(builderContext)?.settings.arguments as ProductModel?;

    return BlocProvider(
      create: (context) =>
          AddEditProductCubit(AddEditProductState(productModel: arg)),
      child: const AddEditProductView(),
    );
  }

  @override
  State<AddEditProductView> createState() => _AddEditProductViewState();
}

class _AddEditProductViewState extends State<AddEditProductView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final product = context.read<AddEditProductCubit>().state.productModel;

      if (product != null) {
        nameController.text = product.name;
        quantityController.text = product.quantity.toString();
        priceController.text = product.price.toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProductModel? productModel = context
        .select<AddEditProductCubit, ProductModel?>(
          (value) => value.state.productModel,
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(productModel != null ? "Edit Product" : "Add Product"),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: BlocListener<AddEditProductCubit, AddEditProductState>(
          listener: (BuildContext context, AddEditProductState state) {
            if (state.isSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    productModel != null
                        ? "Product Edited Successfully"
                        : "Product Added Successfully",
                  ),
                ),
              );

              Navigator.pop(context, true);
            }

            if (state.errorMessage != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMessage ?? "")));
            }
          },
          child: Padding(
            padding: const .all(20),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  const Text(
                    "Product Information",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Gap(8),
                  Text(
                    "Fill in the details below",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Gap(25),
                  ProductTextField(
                    controller: nameController,
                    label: "Product Name",
                    hint: "Enter product name",
                    icon: Icons.inventory_2_outlined,
                    validator: (value) => Validator.productName(value),
                  ),

                  const Gap(16),

                  ProductTextField(
                    controller: quantityController,
                    label: "Quantity",
                    hint: "Enter quantity",
                    icon: Icons.numbers,
                    keyboardType: TextInputType.number,
                    validator: (value) => Validator.productQuantity(value),
                  ),

                  const Gap(16),

                  ProductTextField(
                    controller: priceController,
                    label: "Price",
                    hint: "Enter price",
                    icon: Icons.currency_rupee,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) => Validator.productPrice(value),
                  ),

                  const Gap(30),

                  BlocSelector<AddEditProductCubit, AddEditProductState, bool>(
                    selector: (state) => state.isAddEditLoading,
                    builder: (context, loading) {
                      return SaveButton(
                        isLoading: loading,
                        onPress: () {
                          if (formKey.currentState!.validate()) {
                            context.read<AddEditProductCubit>().saveProduct(
                              quantity: int.parse(quantityController.text),
                              price: double.parse(priceController.text),
                              name: nameController.text,
                            );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final Function(String?) validator;

  const ProductTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(label, style: const TextStyle(fontWeight: .w600, fontSize: 15)),

        const Gap(8),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: (value) => validator(value),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xff6C63FF)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const .symmetric(vertical: 18),
            border: OutlineInputBorder(
              borderRadius: .circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: .circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: .circular(16),
              borderSide: const BorderSide(color: Color(0xff6C63FF), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class SaveButton extends StatelessWidget {
  final VoidCallback onPress;
  final bool isLoading;

  const SaveButton({super.key, required this.onPress, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff6C63FF), Color(0xff5A4EF5)],
          ),
          borderRadius: .circular(16),
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPress,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: .center,
                  children: const [
                    Icon(Icons.save, color: Colors.white),
                    Gap(10),
                    Text(
                      "Save Product",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: .w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
