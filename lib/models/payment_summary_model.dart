class PaymentSummaryModel {
  num? price;
  num? discount;
  num? extras;
  num? tax = 0;
  num? finalPrice;

  PaymentSummaryModel({this.price, this.discount, this.extras, this.tax});

  PaymentSummaryModel.fromJson(Map<String, dynamic> json) {
    price = json['price'];
    discount = json['discount'];
    extras = json['extra'];
    tax = json['tax'];
    finalPrice = json['final_price'];
  }
}
