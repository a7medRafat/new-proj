class FavoriteLocationModel {
  int? id;
  String? name;
  String? addressLat;
  String? addressLong;

  FavoriteLocationModel(
      {this.id, this.name, this.addressLat, this.addressLong});

  FavoriteLocationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    addressLat = json['address_lat'];
    addressLong = json['address_long'];
  }
}
