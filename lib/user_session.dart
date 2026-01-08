import 'package:get/get_rx/src/rx_types/rx_types.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();

  factory UserSession() => _instance;

  UserSession._internal();

  String username = '';
  String usernameEmp = '';

  List<String> plantList = [];
  List<String> plantNameList = [];
  List<String> userNameList = [];
  List<String> empNameList = [];

  String authusername = '05511';
  String authpassword = 'Urcindus@987654321';
  // String url = 'https://172.16.30.32:44300/sap/bc/integration/masters';//old
  String url = 'https://fiorip.urcc.co.in/sap/bc/integration/masters';
  // String client = '120';//old
  String client = '100';

  void setUserData(
      String username,
      String usernameEmp,
      List<String> plants,
      List<String> plantNames,
      List<String> userNames,
      List<String> empNames,
      ) {
    this.username = username;
    this.usernameEmp = usernameEmp;
    plantList = plants;
    plantNameList = plantNames;
    userNameList = userNames;
    empNameList = empNames;
  }

  /// Clear session when logging out
  void clear() {
    username = '';
    usernameEmp = '';
    plantList = [];
    plantNameList = [];
    userNameList = [];
    empNameList = [];
  }
}

