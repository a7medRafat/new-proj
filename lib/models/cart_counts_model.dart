class CartCountsModel {
  int? itemsCount;
  num? amount;

  CartCountsModel({
    this.itemsCount,
    this.amount,
  });

  CartCountsModel.fromJson(Map<String, dynamic> json) {
    itemsCount = json['items_count'];
    amount = json['amount'];
  }
}
