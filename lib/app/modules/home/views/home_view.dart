import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Container(
          padding: const EdgeInsets.only(left: 5, top: 5, bottom: 5),
          child: Image.asset("images/logo-unaja.png"),
        ),
        title: const Text(
          "Universitas Adiwangsa Jambi",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    "images/bakery.png",
                    width: 300,
                    height: 250,
                    fit: BoxFit.fill,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Putri Marsaolina Jeaniper Br Siboro\n (213002030013)",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Perancangan Sistem Pemesanan Roti Breadlife Terintegrasi Pada Multi Kios",
                  style: TextStyle(
                    color: Colors.black54,
                    fontFamily: 'Roboto',
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => controller.onTapLogin(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    fixedSize: Size(Get.width - 70, 40),
                  ),
                  // onPressed: () {
                  //   controller.onTapLogin();
                  // },
                  child: Text(
                    "L O G I N",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
