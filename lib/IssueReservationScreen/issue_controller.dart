import 'dart:convert';
import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../user_session.dart';

class IssueController extends GetxController {
  final plantController = TextEditingController();
  final reservationController = TextEditingController();
  final wbsController = TextEditingController();
  final materialController = TextEditingController();
  final resQtyController = TextEditingController();
  final issueQtyController = TextEditingController();
  final pendingQtyController = TextEditingController();
  final remarksController = TextEditingController();

  final plantList = <String>["7001", "7002"].obs;
  final plantListname = <String>["7001", "7002"].obs;
  final selectedPlant = ''.obs;
  final location = ''.obs;

  var UsernameList = <String>[].obs;
  var Usernameemp = <String>[].obs;
  var selectedUser = ''.obs;
  RxBool isWbsEnabled = true.obs;

  double issueQty = 0;

  var wbsList = [].obs;
  var filteredWbsList = [].obs;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    plantList.assignAll(UserSession().plantList);
    plantListname.assignAll(UserSession().plantNameList);
    UsernameList.assignAll(UserSession().userNameList);
    Usernameemp.assignAll(UserSession().empNameList);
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
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getreservation?sap-client=100&plant=$plant");

      print("$url");
      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode('05511:Urcsap@987654321'))}',
        'Content-Type': 'application/json',
      };

      print(url);

      final response = await http.get(url, headers: headers);
      Get.back();
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        print("getreseponse from reservation:$data");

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
                                          "Total Qty: ${item["Quantity"]} ${item["Uom"]} "),
                                    ],
                                  ),
                                  // onTap: () {
                                  //
                                  //
                                  //   reservationController.text = item["Reservation"] ?? "";
                                  //   wbsController.text = item["Wbs"] ?? "";
                                  //   materialController.text = item["Material"] ?? "";
                                  //   resQtyController.text = item["Quantity"]?.toString() ?? "";
                                  //   // pendingQtyController.text = item["Withdrawlquan"]?.toString() ?? "";
                                  //
                                  //   double quantity = double.tryParse(item["Quantity"]?.toString() ?? "0") ?? 0;
                                  //   double withdrawQty = double.tryParse(item["Withdrawlquan"]?.toString() ?? "0") ?? 0;
                                  //    issueQty = quantity - withdrawQty;
                                  //   location.value = item["Location"] ?? "";
                                  //
                                  //   pendingQtyController.text = issueQty.toStringAsFixed(2);
                                  //   issueQtyController.text = issueQty.toStringAsFixed(2);
                                  //
                                  //   Get.back();
                                  // },

                                  onTap: () {
                                    reservationController.text = item["Reservation"] ?? "";
                                    materialController.text = item["Material"] ?? "";
                                    resQtyController.text = item["Quantity"]?.toString() ?? "";

                                    // Quantity calculation
                                    double quantity =
                                        double.tryParse(item["Quantity"]?.toString() ?? "0") ?? 0;
                                    double withdrawQty =
                                        double.tryParse(item["Withdrawlquan"]?.toString() ?? "0") ?? 0;

                                    issueQty = quantity - withdrawQty;
                                    pendingQtyController.text = issueQty.toStringAsFixed(2);
                                    issueQtyController.text = issueQty.toStringAsFixed(2);

                                    location.value = item["Location"] ?? "";

                                    final wbs = item["Wbs"];

                                    if (wbs == null || wbs.toString().trim().isEmpty) {
                                      wbsController.clear();
                                      isWbsEnabled.value = true;
                                    } else {
                                      wbsController.text = wbs;
                                      isWbsEnabled.value = false;
                                    }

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
    }
  }


  Future<void> fetchWbsElements() async {
    try {
      final plant = selectedPlant.value;
      final material = materialController.text.trim();

      if (plant.isEmpty) {
        Get.snackbar('Alert', 'Please select Plant first',
            backgroundColor: Colors.orangeAccent, colorText: Colors.white);
        return;
      } else if (material.isEmpty) {
        Get.snackbar('Alert', 'Please select or Scan the Material first',
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      final url = Uri.parse(
          "https://fiorip.urcc.co.in/sap/bc/integration/transcation/getwbselement?sap-client=100&material=$material&plant=$plant");

      final headers = {
        'Authorization':
        'Basic ${base64Encode(utf8.encode('05511:Urcsap@987654321'))}',
        'Content-Type': 'application/json',
      };

      print(" Fetching WBS elements from: $url");

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        String body = response.body;

        //  Fix malformed JSON: remove line breaks, carriage returns, stray commas
        body = body.replaceAll('\r', '').replaceAll('\n', ' ').trim();

        // Fix numeric values not in quotes
        body = body.replaceAllMapped(
          RegExp(r':\s*([0-9]+\.[0-9]+)\s*,'),
              (m) => ': "${m.group(1)}",',
        );
        body = body.replaceAllMapped(
          RegExp(r':\s*([0-9]+)\s*,'),
              (m) => ': "${m.group(1)}",',
        );
        body = body.replaceAllMapped(
          RegExp(r':\s*([0-9]+(?:\.[0-9]+)?)\s*}'),
              (m) => ': "${m.group(1)}"}',
        );

        body = body.replaceAll(RegExp(r',\s*}'), '}');
        body = body.replaceAll(RegExp(r',\s*]'), ']');

        List<dynamic> data = jsonDecode(body);

        wbsList.assignAll(data);
        filteredWbsList.assignAll(data);

        print("WBS Data received: ${data.length} items");

        double totalStock = 0.0;
        for (var item in data) {
          final stockString = (item['Stock'] ?? '0').toString().trim();
          final stockValue =
              double.tryParse(stockString.replaceAll(',', '')) ?? 0.0;
          totalStock += stockValue;
        }

        // avaliableqtyController.text = totalStock.toStringAsFixed(3);
        // print(" Total Available Qty: $totalStock");
        //
        // overallqty.value = totalStock.toStringAsFixed(3);
        // balqtysum();
        //
        // print("SASASAoverall::$overallqty");
      } else {
        print(" Error Response: ${response.body}");
        Get.snackbar('Error',
            'Failed to load WBS elements (${response.statusCode})',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      print(" Exception in fetchWbsElements: $e");
    }
  }


  void showWbsDialog(BuildContext context) async {
    if (selectedPlant.value.isEmpty) {
      Get.snackbar('Alert', 'Please select Plant first',
          backgroundColor: Colors.orangeAccent, colorText: Colors.white);
      return;
    }

    if (wbsList.isEmpty) {
      await fetchWbsElements();
    }

    TextEditingController searchCtrl = TextEditingController();

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          height: Get.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Select WBS Element (${selectedPlant.value})",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: searchCtrl,
                decoration: InputDecoration(
                  hintText: "Search WBS / Description / Short ID...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onChanged: (value) {
                  final query = value.toLowerCase();
                  if (query.isEmpty) {
                    filteredWbsList.assignAll(wbsList);
                  } else {
                    filteredWbsList.assignAll(
                      wbsList.where((e) =>
                      e['Wbselement']
                          .toString()
                          .toLowerCase()
                          .contains(query) ||
                          e['Description']
                              .toString()
                              .toLowerCase()
                              .contains(query) ||
                          e['Shortid']
                              .toString()
                              .toLowerCase()
                              .contains(query)),
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Obx(
                      () => filteredWbsList.isEmpty
                      ? const Center(
                    child: Text("No matching WBS elements found.",
                        style: TextStyle(color: Colors.grey)),
                  )
                      : ListView.builder(
                    itemCount: filteredWbsList.length,
                    itemBuilder: (context, index) {
                      final item = filteredWbsList[index];
                      final wbs = item['Wbselement'] ?? '';
                      final desc = item['Description'] ?? '';
                      final shortId = item['Shortid'] ?? '';
                      final stock = (item['Stock'] ?? '0').toString().trim();

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          title: Text(
                            wbs,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(desc,
                                  style: const TextStyle(
                                      color: Colors.black87)),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Short ID: $shortId",
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.blueGrey)),
                                  Text("Stock: $stock",
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.green,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                          onTap: () {
                            wbsController.text = wbs;
                            Get.back();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
              //  Footer with total stock
              // const Divider(),
              // Align(
              //   alignment: Alignment.centerRight,
              //   child:
              //   Text(
              //     "Total Available Qty: ${avaliableqtyController.text}",
              //     style: const TextStyle(
              //         fontWeight: FontWeight.bold,
              //         fontSize: 15,
              //         color: Colors.teal),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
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
        'Issue quantity cannot be greater than Pending quantity.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }



  Future<bool> hasInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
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

      if (plant.isEmpty || reservation.isEmpty || material.isEmpty || issueQty.isEmpty || wbs.isEmpty||usernamelist.isEmpty) {
        Get.snackbar(
          'Error',
          'Please fill all required fields',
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
          "plant": plant,
          "reservation": reservation,
          "created_by": "M_APP:$created_by",
          "itemdetails": [
            {
              "res_item": "0001",
              "material": material,
              "stge_loc": location.value,
              "issue_qty": issueQty,
              "wbs_element": wbs,
              // "uom": "NOS",
              "Issue_No": "Mobile_App",
              "Issue_Dat": today,
              "emp_Name": usernamelist,
              "Remark":"Mobile_App Remark :$remarks"
            }
          ]
        }
      ];

      print("Sending POST Data: ${jsonEncode(postData)}");

      final url = Uri.parse(
        "https://fiorip.urcc.co.in/sap/bc/integration/transcation/issuereservatio/postdata?sap-client=100",
      );

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('05511:Urcsap@987654321'))}';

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

      /// STEP 2 — POST Issue Data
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

        // Always print SAP message for debugging
        if (data is List && data.isNotEmpty) {
          final sapMessage = data.first["MESSAGE"] ?? data.first.toString();
          print("SAP Message: $sapMessage");

          if (data.first["SUCCESS"] == "1") {
            Get.defaultDialog(
              title: "Issue Success",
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
                materialController.clear();
                reservationController.clear();
                wbsController.clear();
                resQtyController.clear();
                pendingQtyController.clear();
                remarksController.clear();

               selectedUser.value = '';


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
