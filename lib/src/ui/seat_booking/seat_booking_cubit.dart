part of 'seat_booking_view.dart';

class SeatBookingCubit extends Cubit<SeatBookingState> {
  SeatBookingCubit(super.initialState);

  final database = DatabaseHelper.instance;

  Future<void> generateSeats() async {
    final List<SeatModel> seats = [];

    for (int i = 0; i < 4; i++) {
      final rowName = String.fromCharCode(65 + i);

      for (int j = 1; j <= 5; j++) {
        seats.add(SeatModel(seatNo: "$rowName$j"));
      }
    }

    emit(state.copyWith(seats: seats));
    // get Booked seats
    await getBookedSeats();
  }

  void selectSeat(BuildContext context, int index) {
    final seats = List<SeatModel>.from(state.seats);

    final seat = seats[index];

    if (seat.status == SeatStatus.booked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This seat is already booked.")),
      );
      return;
    }

    final selectedCount = seats
        .where((seat) => seat.status == SeatStatus.selected)
        .length;

    if (seat.status != SeatStatus.selected && selectedCount >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximum 5 seats can be selected.")),
      );
      return;
    }

    seats[index] = seat.copyWith(
      status: seat.status == SeatStatus.selected
          ? SeatStatus.available
          : SeatStatus.selected,
    );

    emit(state.copyWith(seats: seats));
  }

  Color seatColor(SeatStatus status) {
    switch (status) {
      case SeatStatus.available:
        return const Color(0xff4CAF50);

      case SeatStatus.selected:
        return const Color(0xff6C63FF);

      case SeatStatus.booked:
        return const Color(0xffE74C3C);
    }
  }

  Color seatBackgroundColor(SeatStatus status) {
    switch (status) {
      case SeatStatus.available:
        return const Color(0xff4CAF50).withValues(alpha: 0.08);

      case SeatStatus.selected:
        return const Color(0xff6C63FF);

      case SeatStatus.booked:
        return const Color(0xffE74C3C).withValues(alpha: 0.08);
    }
  }

  Color seatTextColor(SeatStatus status) {
    switch (status) {
      case SeatStatus.available:
        return const Color(0xff2E7D32);

      case SeatStatus.selected:
        return Colors.white;

      case SeatStatus.booked:
        return const Color(0xffE74C3C);
    }
  }

  Future<void> getBookedSeats() async {
    final bookedSeat = await database.getBookedSeats();
    final seats = List<SeatModel>.from(state.seats);

    final updatedSeats = seats.map((seat) {
      if (bookedSeat.contains(seat.seatNo)) {
        return seat.copyWith(status: SeatStatus.booked);
      }

      return seat;
    }).toList();

    emit(state.copyWith(seats: updatedSeats));
  }

  Future<void> bookSeats() async {
    final seats = List<SeatModel>.from(state.seats);

    final selectedSeats = seats
        .where((seat) => seat.status == SeatStatus.selected)
        .toList();

    if (selectedSeats.isEmpty) return;

    await database.bookSeats(selectedSeats.map((e) => e.seatNo).toList());

    final updatedSeats = seats.map((seat) {
      if (seat.status == SeatStatus.selected) {
        return seat.copyWith(status: SeatStatus.booked);
      }

      return seat;
    }).toList();

    emit(state.copyWith(seats: updatedSeats));
  }

  void findBestAvailableSeats({
    required int selectedSeatCount,
    required BuildContext context,
  }) {
    final seats = List<SeatModel>.from(state.seats);
    if (selectedSeatCount < 1 || selectedSeatCount > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select between 1 and 5 seats.")),
      );

      return;
    }

    // Clear  selection
    final clearedSeats = seats.map((seat) {
      if (seat.status == SeatStatus.selected) {
        return seat.copyWith(status: SeatStatus.available);
      }
      return seat;
    }).toList();

    // Try consecutive seats row-wise
    for (int i = 0; i < 4; i++) {
      final rowSeats = clearedSeats.skip(i * 5).take(5).toList();

      List<int> indexes = [];

      for (int j = 0; j < rowSeats.length; j++) {
        if (rowSeats[j].status == SeatStatus.available) {
          indexes.add(j);

          if (indexes.length == selectedSeatCount) {
            for (final index in indexes) {
              final globalIndex = i * 5 + index;

              clearedSeats[globalIndex] = clearedSeats[globalIndex].copyWith(
                status: SeatStatus.selected,
              );
            }

            emit(state.copyWith(seats: clearedSeats));
            return;
          }
        } else {
          indexes.clear();
        }
      }
    }

    // Nearest possible
    List<int> nearest = [];

    for (int i = 0; i < clearedSeats.length; i++) {
      if (clearedSeats[i].status == SeatStatus.available) {
        nearest.add(i);

        if (nearest.length == selectedSeatCount) {
          break;
        }
      }
    }

    if (nearest.length == selectedSeatCount) {
      for (final i in nearest) {
        clearedSeats[i] = clearedSeats[i].copyWith(status: SeatStatus.selected);
      }

      emit(state.copyWith(seats: clearedSeats));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Not enough seats available.")),
    );
  }
}
