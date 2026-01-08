import 'package:get/get.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../user_session.dart';

class DashboardController extends GetxController {
  var currentDate = DateTime.now().obs;
  var dashboardValue = ''.obs; // to hold "131074557.79"
  late Timer _timer;
  var plantList = <String>[].obs;
  var plantListname = <String>[].obs;
  var selectedPlant = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      currentDate.value = DateTime.now();
      plantList.assignAll(UserSession().plantList);
      plantListname.assignAll(UserSession().plantNameList);
    });
  }

  String getFormattedDate() {
    final d = currentDate.value;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
  }

  /// Fetches dashboard value based on selected plant
  Future<void> fetchDashboardValue(String plant) async {
    try {
      final formattedDate = DateFormat('ddMMyyyy').format(DateTime.now());
      final url = Uri.parse(
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getdashboardval?sap-client=100&plant=$plant&date=$formattedDate");

      final headers = {
        'Authorization':
        'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      print("Fetching dashboard value from: $url");

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final value = data[0]['Value']?.toString() ?? '0';
          dashboardValue.value = value;
          print("Dashboard Value: $value");
        } else {
          dashboardValue.value = '0';
          print(" No data found for this plant");
        }
      } else {
        print(" Error: ${response.statusCode} - ${response.body}");
        dashboardValue.value = '0.00';
      }
    } catch (e) {
      print(" Exception: $e");
      dashboardValue.value = 'Error';
    }
  }

  @override
  void onClose() {
    _timer.cancel();
    super.onClose();
  }
}
