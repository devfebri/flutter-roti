import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Lock orientation to portrait only
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    });

    return Scaffold(
      backgroundColor: Colors.green[200],
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 5, top: 5, bottom: 5),
          child: Image.asset("images/logo-unaja.png"),
        ),
        title: const Text(
          'Universitas Adiwangsa Jambi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: Obx(() {
          final name = controller.name.value;
          final role = controller.role.value;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                role,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'images/logo-unaja.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(child: _buildRoleMenu(context, role, controller)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildRoleMenu(
    BuildContext context,
    String? role,
    DashboardController controller,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount =
            constraints.maxWidth > 600
                ? 4
                : constraints.maxWidth > 400
                ? 3
                : 2;
        double childAspectRatio = constraints.maxWidth > 600 ? 1.2 : 1.0;

        switch (role) {
          case 'frontliner':
            return GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                MyMenu(
                  title: "Transaksi Penjualan",
                  icon: Icons.shopping_cart,
                  warna: Colors.blue,
                  onTap: controller.transaksi,
                ),
                MyMenu(
                  title: "Laporan",
                  icon: Icons.analytics,
                  warna: Colors.green,
                  onTap: controller.laporan,
                ),
                MyMenu(
                  title: "Logout",
                  icon: Icons.logout,
                  warna: Colors.grey,
                  onTap: controller.logout,
                ),
              ],
            );
          case 'admin':
            return GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                MyMenu(
                  title: "Data Roti",
                  icon: Icons.bakery_dining,
                  warna: Colors.blue,
                  onTap: controller.roti,
                ),

                MyMenu(
                  title: "Purchase Order",
                  icon: Icons.shopping_cart,
                  warna: Colors.orange,
                  onTap: controller.rotipo,
                ),
                MyMenu(
                  title: "Data Waste",
                  icon: Icons.delete_outline,
                  warna: Colors.red,
                  onTap: controller.waste,
                ),
                MyMenu(
                  title: "Data User",
                  icon: Icons.people,
                  warna: Colors.teal,
                  onTap: controller.user,
                ),
                MyMenu(
                  title: "Laporan",
                  icon: Icons.analytics,
                  warna: Colors.green,
                  onTap: controller.laporan,
                ),
                MyMenu(
                  title: "Logout",
                  icon: Icons.logout,
                  warna: Colors.grey,
                  onTap: controller.logout,
                ),
              ],
            );
          case 'kepalabakery':
            return GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                MyMenu(
                  title: "Purchase Order",
                  icon: Icons.shopping_cart,
                  warna: Colors.orange,
                  onTap: controller.rotipo,
                ),
                MyMenu(
                  title: "Laporan PO",
                  icon: Icons.analytics,
                  warna: Colors.green,
                  onTap: controller.laporanBakery,
                ),
                MyMenu(
                  title: "Logout",
                  icon: Icons.logout,
                  warna: Colors.red,
                  onTap: controller.logout,
                ),
              ],
            );

          case 'kepalatokokios':
            return GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                MyMenu(
                  title: "Purchase Order",
                  icon: Icons.shopping_cart,
                  warna: Colors.blue,
                  onTap: controller.rotipo,
                ),
                MyMenu(
                  title: "Waste",
                  icon: Icons.delete_outline,
                  warna: Colors.red,
                  onTap: controller.waste,
                ),
                MyMenu(
                  title: "Laporan",
                  icon: Icons.analytics,
                  warna: Colors.green,
                  onTap: controller.laporanKios,
                ),
                MyMenu(
                  title: "Logout",
                  icon: Icons.logout,
                  warna: Colors.grey,
                  onTap: controller.logout,
                ),
              ],
            );
          case 'pimpinan':
            return GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                MyMenu(
                  title: "Laporan",
                  icon: Icons.analytics,
                  warna: Colors.green,
                  onTap: controller.laporan,
                ),
                MyMenu(
                  title: "Logout",
                  icon: Icons.logout,
                  warna: Colors.red,
                  onTap: controller.logout,
                ),
              ],
            );
          default:
            return const Center(child: Text('Role Tidak ditemukan'));
        }
      },
    );
  }
}

class MyMenu extends StatelessWidget {
  const MyMenu({
    super.key,
    required this.title,
    required this.icon,
    required this.warna,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final MaterialColor warna;
  final void Function(BuildContext) onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => onTap(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [warna[100]!, warna[50]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: warna[700]),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: warna[700],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
