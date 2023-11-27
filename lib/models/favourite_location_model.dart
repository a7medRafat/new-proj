class FavouriteLocationModel {
  int? id;
  String? name;
  String? addressLat;
  String? addressLong;

  FavouriteLocationModel(
      {this.id, this.name, this.addressLat, this.addressLong});

  FavouriteLocationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    addressLat = json['address_lat'];
    addressLong = json['address_long'];
  }
}
