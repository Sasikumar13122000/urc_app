import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../user_session.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var username = ''.obs;
  var usernameemp = ''.obs;
  var plantList = <String>[].obs;
  var plantname = <String>[].obs;
  var Usernamelist = <String>[].obs;
  var Usernameempname = <String>[].obs;

  Future<bool> login(String username, String password) async {
    try {
      isLoading.value = true;

      // const String url =
      //     "https://fiorip.urcc.co.in/sap/bc/integration/masters/getuserdetail?sap-client=100";
      const String url =
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getuserscreen?sap-client=100";

      // String url =
      //     '${UserSession().url}/getuserdetail?sap-client=${UserSession().client}';


      print('SASASAloginurl :${url}');
      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode("05511:Urcindus@987654321"))}',
        // 'Authorization': 'Basic ${base64Encode(utf8.encode('${UserSession().authusername}:${UserSession().authpassword}'))}',
        'Content-Type': 'application/json',
      };

      final response = await http.get(Uri.parse(url), headers: headers);
      print("API Status: ${response.statusCode}");



      if (response.statusCode == 200) {
        final List<dynamic> users = jsonDecode(response.body);
        final matchingUsers = users.where((u) =>
        u["Username"].toString().trim().toLowerCase() ==
            username.trim().toLowerCase() &&
            u["Password"].toString().trim() == password.trim());
        Usernamelist.value =
            users.map((u) => u["Username"].toString()).toList();

        Usernameempname.value =
            users.map((u) => u["Empname"].toString()).toList();

        print("Usernamelis ::$Usernamelist");
        print("Usernamelis ::$Usernameempname");

        if (matchingUsers.isNotEmpty) {
          final user = matchingUsers.firstWhere(
                (u) => (u["Empname"]?.toString().trim().isNotEmpty ?? false),
            orElse: () => matchingUsers.first,
          );
          this.username.value = user["Username"];
          this.usernameemp.value = user["Empname"];
          plantList.value = users
              .where((u) => u["Username"] == this.username.value)
              .map((u) => u["Plant"].toString())
              .toList();
          plantname.value = users
              .where((u) => u["Username"] == this.username.value)
              .map((u) => u["Name"].toString())
              .toList();

          UserSession().setUserData(
            this.username.value,
            this.usernameemp.value,
            plantList,
            plantname,
            users.map((u) => u["Username"].toString()).toList(),
            users.map((u) => u["Empname"].toString()).toList(),
          );

          print("Login success: ${this.username.value}, Plants: ${plantList.join(", ")}");
          print("Login success: ${this.username.value}, Plantslocation: ${plantname.join(", ")}");
          print("Login success: , Plantslocation: ${Usernamelist.join(", ")}");
          print("Login success: , Plantslocation: ${Usernameempname.join(", ")}");
          isLoading.value = false;
          return true;
        } else {
          print("Invalid username or password");
          isLoading.value = false;
          return false;
        }
      } else {
        print("API Error: ${response.statusCode}");
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print("Login exception: $e");
      isLoading.value = false;
      return false;
    }
  }

  void logout() {
    UserSession().clear();
    username.value = '';
    plantList.clear();
    Get.offAllNamed('/login_page');
  }
}
