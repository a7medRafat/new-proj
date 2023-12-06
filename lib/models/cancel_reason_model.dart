class CancelReasonModel {
  int? id;
  int? typeId;
  String? type;
  String? reason;

  CancelReasonModel({this.id, this.typeId, this.type, this.reason});

  CancelReasonModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    typeId = json['type_id'];
    type = json['type'];
    reason = json['reason'];
  }
}
