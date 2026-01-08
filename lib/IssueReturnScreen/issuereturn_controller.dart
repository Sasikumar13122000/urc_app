import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../user_session.dart';

class IssueReturnController extends GetxController {
  final plantController = TextEditingController();
  final reservationController = TextEditingController();
  final wbsController = TextEditingController();
  final materialController = TextEditingController();
  final resQtyController = TextEditingController();
  final issueQtyController = TextEditingController();
  final remarksController = TextEditingController();
  final pendingQtyController = TextEditingController();

  final plantList = <String>[""].obs;
  final plantListname = <String>[""].obs;
  final selectedPlant = ''.obs;
  var UsernameList = <String>[].obs;
  var selectedUser = ''.obs;

  final location = ''.obs;


  var wbsList = [].obs;
  var filteredWbsList = [].obs;


  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    print(" Session UsernameList before assign: ${UserSession().userNameList}");

    plantList.assignAll(UserSession().plantList);
    plantListname.assignAll(UserSession().plantNameList);
    UsernameList.assignAll(UserSession().userNameList);
    print(" Controller UsernameList after assign: $UsernameList");


  }

  void selectPlant() async {
    if (plantList.length != plantListname.length) {
      Get.snackbar('Error', 'Plant list and names mismatch');
      return;
    }

    String? selected = await Get.dialog<String>(
      SimpleDialog(
        title: const Text("Select Plant"),
        children: List.generate(plantList.length, (index) {
          final plantCode = plantList[index];
          final plantName = plantListname[index];
          return SimpleDialogOption(
            onPressed: () => Get.back(result: plantCode),
            child: Text("$plantCode - $plantName"),
          );
        }),
      ),
    );

    if (selected != null) {
      selectedPlant.value = selected;
      plantController.text = selected;
    }
  }

  Future<void> selectReservation() async {
    final plant = selectedPlant.value;

    print("SASASSeelctedvalue ::${selectedPlant.value}");
    if (plant.isEmpty) {
      Get.snackbar('Alert', 'Please select Plant first',
          backgroundColor: Colors.orangeAccent, colorText: Colors.white);
      return;
    }

    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final url = Uri.parse(
          // "https://fiorip.urcc.co.in/sap/bc/integration/masters/getreservation?sap-client=100&plant=$plant");
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getcancelreserv?sap-client=100&plant=$plant");

      print("$url");
      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      final response = await http.get(url, headers: headers);
      Get.back();

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        if (data.isEmpty) {
          Get.snackbar('Info', 'No reservations found for this plant',
              backgroundColor: Colors.orangeAccent, colorText: Colors.white);
          return;
        }

        TextEditingController searchController = TextEditingController();
        List filteredData = List.from(data);

        await Get.dialog(
          AlertDialog(
            title: const Text("Select Reservation"),
            content: StatefulBuilder(
              builder: (context, setState) {
                return SizedBox(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      //  Search bar
                      TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by Reservation / Material / WBS',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            filteredData = data.where((item) {
                              final search = value.toLowerCase();
                              return item["Reservation"]
                                  .toString()
                                  .toLowerCase()
                                  .contains(search) ||
                                  item["Material"]
                                      .toString()
                                      .toLowerCase()
                                      .contains(search) ||
                                  item["Wbs"]
                                      .toString()
                                      .toLowerCase()
                                      .contains(search);
                            }).toList();
                          });
                        },
                      ),
                      const SizedBox(height: 10),

                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            children: filteredData.map((item) {
                              return Card(

                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                elevation: 3,
                                margin:
                                const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  title:

                                  Row(
                                    children: [
                                      Text(
                                        "Res:${item["Reservation"]} Req dt:${
                                            (item["Req_date"] != null && item["Req_date"].toString().length == 8)
                                                ? DateFormat('dd-MM-yyyy').format(
                                              DateTime.parse(item["Req_date"].toString()),
                                            )
                                                : '-'
                                        }",

                                      ),


                                    ],
                                  ),

                                  subtitle: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text("Material: ${item["Material"]}"),
                                      Text("WBS: ${item["Wbs"]}"),
                                      Text(
                                          "Issued Qty: ${item["Withdrawlquan"]} ${item["Uom"]}"),
                                    ],
                                  ),
                                  onTap: () {
                                    reservationController.text =
                                        item["Reservation"] ?? "";
                                    wbsController.text = item["Wbs"] ?? "";
                                    materialController.text =
                                        item["Material"] ?? "";
                                    resQtyController.text =
                                        item["Quantity"] ?? "";
                                    pendingQtyController.text =
                                        item["Withdrawlquan"] ?? "";

                                    location.value = item["Location"] ?? "";

                                    print("SASASlocation$location");

                                    Get.back();
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      } else {
        Get.snackbar('Error',
            'Failed to load reservations (${response.statusCode})',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Something went wrong: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      print("Something went wrong: $e");
    }
  }
  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return "-";
    try {
      final parsedDate = DateFormat("yyyyMMdd").parse(rawDate);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (e) {
      return rawDate;
    }
  }



  Future<void> fetchWbsElements() async {
    try {
      final plant = selectedPlant.value;
      if (plant.isEmpty) {
        Get.snackbar('Alert', 'Please select Plant first',
            backgroundColor: Colors.orangeAccent, colorText: Colors.white);
        return;
      }

      final url = Uri.parse(
          "https://fiorip.urcc.co.in/sap/bc/integration/transcation/getwbselement?sap-client=100&plant=$plant");

      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        wbsList.assignAll(data);
        filteredWbsList.assignAll(data);
      } else {
        Get.snackbar('Error', 'Failed to load WBS elements (${response.statusCode})',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }


  void validateIssueQty() {
    final issueQty = double.tryParse(issueQtyController.text) ?? 0;
    final pendingQty = double.tryParse(pendingQtyController.text) ?? 0;

    if (issueQty > pendingQty) {
      issueQtyController.text = pendingQty.toString();
      issueQtyController.selection = TextSelection.fromPosition(
        TextPosition(offset: issueQtyController.text.length),
      );

      Get.snackbar(
        'Invalid Quantity',
        'Withdraw quantity cannot be greater than Return quantity.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


  Future<void> postIssue() async {

    if (isLoading.value) return;


    try {

      isLoading.value = true;

      final plant = selectedPlant.value;
      final reservation = reservationController.text.trim();
      final material = materialController.text.trim();
      final issueQty = issueQtyController.text.trim();
      final wbs = wbsController.text.trim();
      final remarks = remarksController.text.trim();
      final usernamelist = selectedUser.value;
      final created_by = UserSession().username;


      if (plant.isEmpty || reservation.isEmpty || material.isEmpty || issueQty.isEmpty || wbs.isEmpty  ) {
        Get.snackbar(
          'Error',
          'Please fill all required fields',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }else if(remarks.isEmpty){
        Get.snackbar(
          'Error',
          'Please Enter the Issue',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;

      }

      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      final List<Map<String, dynamic>> postData = [
        {
          "posting_date": today,
          "doc_date": today,
          "reservation": reservation,
          "created_by": "M_APP:$created_by",
          "itemdetails": [
            {
              "res_item": "0001",
              "material": material,
              "plant": plant,
              "stge_loc": location.value,
              "issue_qty": issueQty,
              "wbs_element": wbs,
              // "uom": "NOS",
              "Issue_No": "Mobile_App",
              "Issue_Dat": today,
              "emp_Name":UserSession().username,
              "Remark": "Mobile_App Remark:$remarks"
            }
          ]
        }
      ];

      print("Sending POST Data: ${jsonEncode(postData)}");

      final url = Uri.parse(
        "https://fiorip.urcc.co.in/sap/bc/integration/transcation/returnreservati/postdata?sap-client=100",
      );

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}';

      final getResponse = await http.get(
        url,
        headers: {
          'Authorization': basicAuth,
          'X-CSRF-Token': 'Fetch',
        },
      );

      if (getResponse.statusCode != 200) {
        Get.snackbar(
          'Error',
          'Failed to fetch CSRF token (${getResponse.statusCode})',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        print("GET Response Body: ${getResponse.body}");
        return;
      }

      final csrfToken = getResponse.headers['x-csrf-token'] ?? '';
      if (csrfToken.isEmpty) {
        Get.snackbar(
          'Error',
          'CSRF token not received',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }

      final cookiesHeader = getResponse.headers['set-cookie'] ?? '';
      final sessionCookies = cookiesHeader
          .split(',')
          .where((cookie) =>
      cookie.contains('SAP_SESSIONID') ||
          cookie.contains('sap-usercontext'))
          .join('; ');

      print("CSRF Token: $csrfToken");
      print("Session Cookies: $sessionCookies");

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final postResponse = await http.post(
        url,
        headers: {
          'Authorization': basicAuth,
          'Content-Type': 'application/json',
          'X-CSRF-Token': csrfToken,
          'Cookie': sessionCookies,
        },
        body: jsonEncode(postData),
      );

      Get.back();

      print("POST Response Body: ${postResponse.body}");

      if (postResponse.statusCode == 200) {
        final data = jsonDecode(postResponse.body);

        if (data is List && data.isNotEmpty) {
          final sapMessage = data.first["MESSAGE"] ?? data.first.toString();
          print("SAP Message: $sapMessage");

          if (data.first["SUCCESS"] == "1") {
            Get.defaultDialog(
              title: "Return Successfully",
              middleText: sapMessage,
              backgroundColor: Colors.white,
              titleStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              middleTextStyle: const TextStyle(fontSize: 16),
              textConfirm: "OK",
              confirmTextColor: Colors.white,
              buttonColor: Colors.green,
              radius: 10,
              onConfirm: () {
                Get.back();
                issueQtyController.clear();
                resQtyController.clear();
                pendingQtyController.clear();
                materialController.clear();
                reservationController.clear();
                wbsController.clear();
                remarksController.clear();
              },
            );
          } else {
            Get.snackbar(
              'Error',
              'Issue posting failed: $sapMessage',
              backgroundColor: Colors.redAccent,
              colorText: Colors.white,
            );
          }
        } else {
          print("SAP Response (unexpected structure): $data");
          Get.snackbar(
            'Error',
            'Issue posting failed: unexpected response structure',
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'Error',
          'Failed to post issue. Status: ${postResponse.statusCode}\n${postResponse.body}',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar(
        'Error',
        'Something went wrong: $e',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      print("ERROR: $e");
    } finally {
      isLoading.value = false;
    }
  }

}
