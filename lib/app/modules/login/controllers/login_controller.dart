import 'package:app_putri/app/data/login_provider.dart';
import 'package:app_putri/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

class LoginController extends GetxController {
  TextEditingController txtUsername = TextEditingController();
  TextEditingController txtPassword = TextEditingController();

  void auth() {
    String username = txtUsername.text;
    String password = txtPassword.text;
    if (username.isEmpty || password.isEmpty) {
      Get.snackbar(
        "Error",
        "Username dan Password tidak boleh kosong",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } else {
      EasyLoading.show(status: 'loading...');
      var data = {'username': username, 'password': password};
      LoginProvider().auth(data).then((value) {
        EasyLoading.dismiss();
        if (value.statusCode == 200) {
          // print(value.statusCode);
          var data = value.body['data'];
          // print(data);
          SpUtil.putInt('id', data['id']);
          SpUtil.putString('name', data['name']);
          SpUtil.putString('username', data['username']);
          SpUtil.putString('role', data['role']);
          SpUtil.putString('token', data['token']);
          // SpUtil.putString('foto_url', data['foto_url']);
          // SpUtil.putString('id', data['id'].toString());
          SpUtil.putBool('isLogin', true);
          Get.offAllNamed(Routes.DASHBOARD);
          Get.snackbar(
            "Success",
            "Anda Login Sebagai " + data['name'],
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          // print(data['foto_url']);
        } else {
          // print('ok');

          Get.snackbar(
            "Error",
            "Login Gagal",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        // EasyLoading.dismiss();
      });
    }
  }
}
