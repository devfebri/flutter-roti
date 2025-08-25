import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_putri/app/modules/transaksi/controllers/transaksi_controller.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Test Kode Transaksi',
      home: TestKodeTransaksiPage(),
    );
  }
}

class TestKodeTransaksiPage extends StatelessWidget {
  final TransaksiController controller = Get.put(TransaksiController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Kode Transaksi')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Obx(
              () => TextFormField(
                controller: controller.kodeTransaksiController,
                decoration: InputDecoration(
                  labelText: 'Kode Transaksi',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.receipt_long),
                ),
                readOnly: true,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                controller.loadNextKodeTransaksi();
              },
              child: Text('Load Kode Transaksi'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                controller.showAddTransaksiForm(context);
              },
              child: Text('Test Form Dialog'),
            ),
          ],
        ),
      ),
    );
  }
}
