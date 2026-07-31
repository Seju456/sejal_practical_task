// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeatModel _$SeatModelFromJson(Map<String, dynamic> json) => SeatModel(
  seatNo: json['seat_no'] as String,
  status:
      $enumDecodeNullable(_$SeatStatusEnumMap, json['status']) ??
      SeatStatus.available,
);

Map<String, dynamic> _$SeatModelToJson(SeatModel instance) => <String, dynamic>{
  'seat_no': instance.seatNo,
  'status': _$SeatStatusEnumMap[instance.status]!,
};

const _$SeatStatusEnumMap = {
  SeatStatus.available: 'available',
  SeatStatus.selected: 'selected',
  SeatStatus.booked: 'booked',
};
