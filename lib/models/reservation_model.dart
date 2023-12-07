import 'package:jai/models/branch_model.dart';
import 'package:jai/models/cancel_reason_model.dart';

class ReservationModel {
  int? id;
  String? name;
  String? phone;
  int? membersCount;
  String? date;
  int? shiftId;
  String? shift;
  int? tablePositionId;
  String? tablePosition;
  BranchModel? branch;
  int? tableId;
  String? timeFrom;
  String? timeTo;
  int? reservationFees;
  String? notes;
  int? statusId;
  String? status;
  CancelReasonModel? cancelReason;
  DateTime? createdAt;

  ReservationModel(
      {this.id,
      this.name,
      this.phone,
      this.membersCount,
      this.date,
      this.shiftId,
      this.shift,
      this.tablePositionId,
      this.tablePosition,
      this.branch,
      this.tableId,
      this.timeFrom,
      this.timeTo,
      this.reservationFees,
      this.notes,
      this.statusId,
      this.status,
      this.createdAt,
      this.cancelReason});

  ReservationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    membersCount = json['members_count'];
    date = json['date'];
    shiftId = json['shift_id'];
    shift = json['shift'];
    tablePositionId = json['table_position_id'];
    tablePosition = json['table_position'];
    branch =
        json['branch'] != null ? BranchModel.fromJson(json['branch']) : null;
    tableId = json['table_id'];
    timeFrom = json['time_from'];
    timeTo = json['time_to'];
    reservationFees = json['reservation_fees'];
    notes = json['notes'];
    statusId = json['status_id'];
    status = json['status'];
    cancelReason = cancelReason != null
        ? CancelReasonModel.fromJson(json['cancel_reason'])
        : null;
    createdAt = DateTime.parse(json['created_at']);
  }
}
