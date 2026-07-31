class Validator {
  static String? productName(String? value) {
    value = value?.trim() ?? "";
    if (value.isEmpty) {
      return "Product name is required";
    }
    return null;
  }

  static String? productQuantity(String? value) {
    value = value?.trim() ?? "";
    if (value.isEmpty) {
      return "Quantity is required";
    }
    final quantity = int.tryParse(value);

    if (quantity == null) {
      return "Enter valid quantity";
    }
    if (quantity < 0) {
      return "Quantity must be greater than or equal to 0";
    }
    return null;
  }

  static String? productPrice(String? value) {
    value = value?.trim() ?? "";
    if (value.isEmpty) {
      return "Price is required";
    }
    final price = double.tryParse(value);

    if (price == null) {
      return "Enter valid price";
    }
    if (price <= 0) {
      return "Price must be greater than 0";
    }
    return null;
  }
}
