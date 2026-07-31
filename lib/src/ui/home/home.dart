import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:sejal_practical_task/src/app/routes_name.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static Widget builder(BuildContext builderContext) {
    return HomeView();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const .all(20),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              "Choose a task to continue",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
            const Gap(20),
            Expanded(
              child: ListView(
                children: [
                  HomeCard(
                    title: "Inventory Manager",
                    subtitle: "Offline CRUD Operations",
                    icon: Icons.inventory_2_outlined,
                    color: Colors.blue,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutesName.productListView),
                  ),

                  const Gap(20),
                  HomeCard(
                    title: "Seat Booking",
                    subtitle: "Greedy Algorithm",
                    icon: Icons.event_seat_outlined,
                    color: Colors.orange,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutesName.seatBookingView),
                  ),
                  const Gap(20),
                  HomeCard(
                    title: "UI Animation",
                    subtitle: "Flutter Animation",
                    icon: Icons.auto_awesome_outlined,
                    color: const Color(0xff6C63FF),
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutesName.animationView),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const HomeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: .circular(12),
      elevation: 4,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: .circular(12),
        onTap: onTap,
        child: Padding(
          padding: const .all(12),
          child: Row(
            children: [
              Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: .circular(12),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const Gap(18),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: .bold),
                    ),
                    const Gap(4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: color,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
