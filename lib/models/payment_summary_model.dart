class PaymentSummaryModel {
  int? price;
  int? discount;
  int? extras;
  int? tax;

  PaymentSummaryModel({this.price, this.discount, this.extras, this.tax});

  PaymentSummaryModel.fromJson(Map<String, dynamic> json) {
    price = json['price'];
    discount = json['discount'];
    extras = json['extras'];
    tax = json['tax'];
  }
}
