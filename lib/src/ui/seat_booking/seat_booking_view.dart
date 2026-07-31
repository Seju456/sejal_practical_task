import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:sejal_practical_task/src/common/common.dart';

import '../../data/data.dart';

part 'seat_booking_cubit.dart';

part 'seat_booking_state.dart';

class SeatBookingView extends StatefulWidget {
  const SeatBookingView({super.key});

  static Widget builder(BuildContext builderContext) {
    return BlocProvider(
      create: (context) =>
          SeatBookingCubit(SeatBookingState())..generateSeats(),
      child: const SeatBookingView(),
    );
  }

  @override
  State<SeatBookingView> createState() => _SeatBookingViewState();
}

class _SeatBookingViewState extends State<SeatBookingView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Seat Booking"),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: BlocBuilder<SeatBookingCubit, SeatBookingState>(
        builder: (context, state) {
          var selectedSeat = state.seats
              .where((e) => e.status == SeatStatus.selected)
              .toList();

          return SingleChildScrollView(
            child: Padding(
              padding: const .all(20.0),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: state.seats.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (_, index) {
                      final seat = state.seats[index];

                      return SeatWidget(
                        seat: seat,
                        onTap: () => context
                            .read<SeatBookingCubit>()
                            .selectSeat(context, index),
                      );
                    },
                  ),
                  Gap(16),
                  const SeatLegend(),
                  Gap(16),
                  if (selectedSeat.isNotEmpty) ...[
                    BookingSummary(selectedSeat: selectedSeat),
                    Gap(16),
                  ],
                  if (selectedSeat.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff6C63FF), Color(0xff5A4EF5)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xff6C63FF).withValues(alpha: .35),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              context.read<SeatBookingCubit>().bookSeats(),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: .circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.confirmation_number_outlined),
                          label: const Text(
                            "Book Now",
                            style: TextStyle(fontSize: 17, fontWeight: .w600),
                          ),
                        ),
                      ),
                    ),
                    Gap(16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: .vertical(top: Radius.circular(24)),
                          ),
                          builder: (_) => SeatSelectionBottomSheet(
                            onSelect: (int seatCount) {
                              context
                                  .read<SeatBookingCubit>()
                                  .findBestAvailableSeats(
                                    selectedSeatCount: seatCount,
                                    context: context,
                                  );
                              Navigator.pop(context);
                            },
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.auto_awesome,
                        color: Color(0xff6C63FF),
                      ),
                      label: const Text(
                        "Best Available",
                        style: TextStyle(
                          color: Color(0xff6C63FF),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xff6C63FF)),
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SeatWidget extends StatelessWidget {
  final SeatModel seat;
  final VoidCallback onTap;

  const SeatWidget({super.key, required this.seat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = seat.status == SeatStatus.selected;
    final isBooked = seat.status == SeatStatus.booked;

    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: isSelected ? 1.08 : 1,
      child: InkWell(
        borderRadius: .circular(12),
        onTap: isBooked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: .center,
          decoration: BoxDecoration(
            color: context.read<SeatBookingCubit>().seatBackgroundColor(
              seat.status,
            ),
            borderRadius: .circular(14),
            border: Border.all(
              width: 2,
              color: context.read<SeatBookingCubit>().seatColor(seat.status),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            seat.seatNo,
            style: TextStyle(
              fontWeight: .bold,
              fontSize: 14,
              color: context.read<SeatBookingCubit>().seatTextColor(
                seat.status,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(12),
        border: .all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        mainAxisAlignment: .spaceAround,
        children: [
          _LegendItem(
            color: Color(0xff4CAF50),
            title: "Available",
            filled: false,
          ),
          _LegendItem(
            color: Color(0xff6C63FF),
            title: "Selected",
            filled: true,
          ),
          _LegendItem(color: Color(0xffE74C3C), title: "Booked", filled: false),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String title;
  final bool filled;

  const _LegendItem({
    required this.color,
    required this.title,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: filled ? color : color.withValues(alpha: 0.08),
            borderRadius: .circular(4),
            border: .all(color: color, width: 2),
          ),
        ),
        const Gap(10),
        Text(title),
      ],
    );
  }
}

class BookingSummary extends StatelessWidget {
  final List<SeatModel> selectedSeat;

  const BookingSummary({super.key, required this.selectedSeat});

  static const double seatPrice = 250;

  @override
  Widget build(BuildContext context) {
    final total = seatPrice * selectedSeat.length;

    return Container(
      padding: const .all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const .all(8),
                decoration: BoxDecoration(
                  color: const Color(0xffF2F0FF),
                  borderRadius: .circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: Color(0xff6C63FF),
                ),
              ),
              const Gap(12),
              const Text(
                "Booking Summary",
                style: TextStyle(fontSize: 16, fontWeight: .bold),
              ),
            ],
          ),
          const Gap(8),
          Divider(color: Colors.grey.shade300),
          const Gap(8),
          _item(
            Icons.event_seat_outlined,
            "Selected Seats",
            selectedSeat.map((e) => e.seatNo).join(", "),
          ),
          const Gap(8),
          _item(Icons.groups_outlined, "Total Seats", "${selectedSeat.length}"),
          const Gap(8),
          _item(
            Icons.local_offer_outlined,
            "Ticket Price",
            "₹250 x ${selectedSeat.length}",
          ),
          const Gap(8),
          Divider(color: Colors.grey.shade300),
          const Gap(8),
          Container(
            padding: const .symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffF5F4FF),
              borderRadius: .circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Color(0xff6C63FF),
                ),

                const Gap(8),

                const Expanded(
                  child: Text(
                    "Total Amount",
                    style: TextStyle(fontSize: 14, fontWeight: .bold),
                  ),
                ),

                Text(
                  "₹${total.toInt()}",
                  style: const TextStyle(
                    color: Color(0xff6C63FF),
                    fontSize: 18,
                    fontWeight: .bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: .start,
      children: [
        Icon(icon, color: const Color(0xff6C63FF)),
        const Gap(12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
          ),
        ),
        const Gap(12),
        Flexible(
          child: Text(
            value,
            textAlign: .end,
            style: const TextStyle(fontWeight: .w700, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

class SeatSelectionBottomSheet extends StatelessWidget {
  final Function(int seatCount) onSelect;

  const SeatSelectionBottomSheet({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const .fromLTRB(20, 16, 20, 30),
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: .circular(12),
              ),
            ),

            const Gap(8),
            const Text(
              "Select Seats",
              style: TextStyle(fontSize: 18, fontWeight: .bold),
            ),
            const Gap(6),
            Text(
              "Choose seats to auto-select",
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const Gap(20),

            ...List.generate(
              5,
              (index) => _SeatOption(
                seatCount: index + 1,
                onSelect: (seatCount) => onSelect(seatCount),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatOption extends StatelessWidget {
  final int seatCount;
  final Function(int seatCount) onSelect;

  const _SeatOption({required this.seatCount, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const .only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        title: Text(
          "$seatCount ${seatCount == 1 ? "Seat" : "Seats"}",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
        onTap: () => onSelect(seatCount),
      ),
    );
  }
}
