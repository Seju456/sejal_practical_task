import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../common/common.dart';

part 'seat_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SeatModel extends Equatable {
  final String seatNo;
  final SeatStatus status;

  const SeatModel({required this.seatNo, this.status = SeatStatus.available});

  @override
  List<Object?> get props => [seatNo, status];

  Map<String, dynamic> toJson() => _$SeatModelToJson(this);

  factory SeatModel.fromJson(Map<String, dynamic> json) =>
      _$SeatModelFromJson(json);

  SeatModel copyWith({String? seatNo, SeatStatus? status}) {
    return SeatModel(
      seatNo: seatNo ?? this.seatNo,
      status: status ?? this.status,
    );
  }
}
