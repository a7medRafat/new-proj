class SliderModel {
  int? id;
  String? title;
  String? description;
  String? image;
  String? url;

  SliderModel({this.id, this.title, this.description, this.image, this.url});

  SliderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    image = json['image'];
    url = json['url'];
  }
}
