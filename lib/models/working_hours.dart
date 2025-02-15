import 'package:json_annotation/json_annotation.dart';

part 'working_hours.g.dart';

@JsonSerializable()
class WorkingHours {
  int? id;

  @JsonKey(name: 'day_of_week')
  String? dayOfWeek;

  @JsonKey(name: 'opening_time')
  String? openingTime;

  @JsonKey(name: 'closing_time')
  String? closingTime;

  WorkingHours({
    this.id,
    this.dayOfWeek,
    this.openingTime,
    this.closingTime,
  });

  factory WorkingHours.fromJson(Map<String, dynamic> json) =>
      _$WorkingHoursFromJson(json);

  Map<String, dynamic> toJson() => _$WorkingHoursToJson(this);
}
