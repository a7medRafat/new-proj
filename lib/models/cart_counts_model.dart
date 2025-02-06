class CartCountsModel {
  int? itemsCount = 0;
  num? amount = 0;

  CartCountsModel({
    this.itemsCount,
    this.amount,
  });

  CartCountsModel.fromJson(Map<String, dynamic> json) {
    itemsCount = json['items_count'];
    amount = json['amount'];
  }
}
