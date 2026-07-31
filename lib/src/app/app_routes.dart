import 'package:flutter/material.dart';
import 'package:sejal_practical_task/src/app/routes_name.dart';
import 'package:sejal_practical_task/src/ui/animation/animation_view.dart';
import 'package:sejal_practical_task/src/ui/home/home.dart';
import 'package:sejal_practical_task/src/ui/inventory/add_edit_product/add_edit_product_view.dart';
import 'package:sejal_practical_task/src/ui/inventory/product_list/product_list_view.dart';
import 'package:sejal_practical_task/src/ui/seat_booking/seat_booking_view.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings setting) {
    switch (setting.name) {
      case AppRoutesName.home:
        return MaterialPageRoute(builder: HomeView.builder);
      case AppRoutesName.productListView:
        return MaterialPageRoute(
          builder: ProductListView.builder,
          settings: setting,
        );
      case AppRoutesName.addEditProductView:
        return MaterialPageRoute(
          builder: AddEditProductView.builder,
          settings: setting,
        );
      case AppRoutesName.seatBookingView:
        return MaterialPageRoute(
          builder: SeatBookingView.builder,
          settings: setting,
        );
      case AppRoutesName.animationView:
        return MaterialPageRoute(
          builder: OnboardingScreen.builder,
          settings: setting,
        );
      default:
        return MaterialPageRoute(builder: HomeView.builder);
    }
  }
}
