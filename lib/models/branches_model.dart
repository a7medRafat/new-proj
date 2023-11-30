class BranchModel {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? logo;
  String? addressLat;
  String? addressLong;
  int? status;
  bool? receiving;
  bool? carDelivering;
  bool? tableBooking;
  bool? favourite;
  bool? hasSpecialOffer;
  int? bookingFees;
  num? rates;
  int? ratesCount;
  int? processingTime;
  String? verifiedEmail;

  BranchModel(
      {this.id,
      this.name,
      this.email,
      this.phone,
      this.logo,
      this.addressLat,
      this.addressLong,
      this.status,
      this.receiving,
      this.carDelivering,
      this.tableBooking,
      this.favourite,
      this.rates,
      this.hasSpecialOffer,
      this.ratesCount,
      this.processingTime,
      this.bookingFees,
      this.verifiedEmail});

  BranchModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    logo = json['logo'];
    addressLat = json['address_lat'];
    addressLong = json['address_long'];
    status = json['status'];
    receiving = json['receiving'];
    carDelivering = json['car_delivering'];
    tableBooking = json['table_booking'];
    bookingFees = json['booking_fees'];
    hasSpecialOffer = json['has_special_offer'];
    verifiedEmail = json['verified_email'];
    favourite = json['favourite'];
    rates = json['rates'];
    ratesCount = json['rates_count'];
    processingTime = json['processing_time'];
  }
}
