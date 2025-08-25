import 'package:get/get.dart';

class LoginProvider extends GetConnect {
  Future<Response> auth(var data) {
    var myHeader = {'Accept': 'application/json'};
    return post(
      'https://webputri.padepokan-it.my.id/api/proses_login_API',
      data,
      headers: myHeader,
    );
  }
}
