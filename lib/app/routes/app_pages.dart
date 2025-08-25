import 'package:get/get.dart';

import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/roti/bindings/roti_binding.dart';
import '../modules/roti/views/roti_view.dart';
import '../modules/rotidetail/bindings/rotidetail_binding.dart';
import '../modules/rotidetail/views/rotidetail_view.dart';
import '../modules/rotipo/bindings/rotipo_binding.dart';
import '../modules/rotipo/views/rotipo_view.dart';
import '../modules/rotipodetail/bindings/rotipodetail_binding.dart';
import '../modules/rotipodetail/views/rotipodetail_view.dart';
import '../modules/stok/bindings/stok_binding.dart';
import '../modules/stok/views/stok_view.dart';
import '../modules/transaksi/bindings/transaksi_binding.dart';
import '../modules/transaksi/views/transaksi_view.dart';
import '../modules/user/bindings/user_binding.dart';
import '../modules/user/views/user_view.dart';
import '../modules/waste/bindings/waste_binding.dart';
import '../modules/waste/views/waste_view.dart';
import '../modules/laporan/bindings/laporan_binding.dart';
import '../modules/laporan/views/laporan_kios_view.dart';
import '../modules/laporan/views/laporan_bakery_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
      children: [
        GetPage(
          name: _Paths.LOGIN,
          page: () => const LoginView(),
          binding: LoginBinding(),
        ),
      ],
    ),
    GetPage(
      name: _Paths.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: _Paths.USER,
      page: () => const UserView(),
      binding: UserBinding(),
    ),
    GetPage(
      name: _Paths.ROTI,
      page: () => const RotiView(),
      binding: RotiBinding(),
    ),
    GetPage(
      name: _Paths.ROTIDETAIL,
      page: () => RotidetailView.fromRoute(),
      binding: RotidetailBinding(),
    ),
    GetPage(
      name: _Paths.ROTIPO,
      page: () => const RotipoView(),
      binding: RotipoBinding(),
    ),
    GetPage(
      name: _Paths.ROTIPODETAIL,
      page: () => RotipodetailView.fromRoute(),
      binding: RotipodetailBinding(),
    ),
    GetPage(
      name: _Paths.WASTE,
      page: () => const WasteView(),
      binding: WasteBinding(),
    ),
    GetPage(
      name: _Paths.TRANSAKSI,
      page: () => const TransaksiView(),
      binding: TransaksiBinding(),
    ),
    GetPage(
      name: _Paths.STOK,
      page: () => const StokView(),
      binding: StokBinding(),
    ),
    GetPage(
      name: _Paths.LAPORAN,
      page: () => const LaporanKiosView(),
      binding: LaporanBinding(),
    ),
    GetPage(
      name: '/laporan-bakery',
      page: () => const LaporanBakeryView(),
      binding: LaporanBinding(),
    ),
  ];
}
