class CouponModel {
  int? id;
  String? code;
  String? dateFrom;
  String? dateTo;
  CouponType? couponType;
  int? value;
  int? status;
  String? title;

  CouponModel(
      {this.id,
      this.code,
      this.dateFrom,
      this.dateTo,
      this.couponType,
      this.value,
      this.status,
      this.title});

  CouponModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    code = json['code'];
    dateFrom = json['date_from'];
    dateTo = json['date_to'];
    couponType = json['coupon_type'] != null
        ? CouponType.fromJson(json['coupon_type'])
        : null;
    value = json['value'];
    status = json['status'];
    title = json['title'];
  }
}

class CouponType {
  int? id;
  String? title;

  CouponType({this.id, this.title});

  CouponType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
  }
}
