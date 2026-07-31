part of 'seat_booking_view.dart';

class SeatBookingState extends Equatable {
  final List<SeatModel> seats;

  @override
  List<Object?> get props => [seats];

  const SeatBookingState({this.seats = const []});

  SeatBookingState copyWith({List<SeatModel>? seats}) {
    return SeatBookingState(seats: seats ?? this.seats);
  }
}
