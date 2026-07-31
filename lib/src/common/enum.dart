enum ProductSortType {
  nameAsc,
  nameDesc,
  priceLowHigh,
  priceHighLow,
  quantityAsc,
  quantityDesc,
}

enum SeatStatus {
  available(1),
  selected(2),
  booked(3);

  final int value;

  const SeatStatus(this.value);
}
