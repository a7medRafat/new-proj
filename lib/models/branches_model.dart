class BranchModel {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? logo;
  String? addressLat;
  String? addressLong;
  String? status;
  String? receiving;
  String? carDelivering;
  String? tableBooking;
  String? bookingFees;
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
    verifiedEmail = json['verified_email'];
  }
}
