import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../user_session.dart';
import 'qr_scannerscreen.dart';

class PickingController extends GetxController {
  var plantList = <String>[].obs;
  var plantListname = <String>[].obs;
  var username = "".obs;
  var selectedPlant = ''.obs;
  final RxString selectedWbs = ''.obs;
  // Rx<Color> mvtColor = Colors.black.obs;
  var mvtColor = Colors.black.obs;


  final dateController =
  TextEditingController(text: DateFormat('dd-MM-yyyy').format(DateTime.now()));
  final materialController = TextEditingController();
  final itemNameController = TextEditingController();
  final qtyController = TextEditingController();
  final balqtyController = TextEditingController();
  final pendingqtyController = TextEditingController();
  final avaliableqtyController = TextEditingController();
  final wbsController = TextEditingController();
  final mvtTypeController = TextEditingController(text: '221');

  var slocList = <Map<String, dynamic>>[].obs;
  var selectedSloc = ''.obs;
  RxString overallqty = ''.obs;
  RxString alreadyresqty = ''.obs;

  var wbsList = [].obs;
  var filteredWbsList = [].obs;

  final RxBool isLoading = false.obs;


  @override
  void onInit() {
    super.onInit();
    plantList.assignAll(UserSession().plantList);
    plantListname.assignAll(UserSession().plantNameList);
    username.value = UserSession().username;
  }

  void scanQRCode() {
    Get.to(() => QRScannerScreen(onResult: (result) async {
      if (result.isNotEmpty) {
        _parseScannedMaterial(result);
        updateMovementType(result.trim());
        await fetchStorageLocations();
        await fetchPendingQty();
        await fetchWbsElements();
      }
    }));
  }

  void _parseScannedMaterial(String scannedData) {
    try {
      if (scannedData.length < 6) {
        Get.snackbar('Error', 'Invalid scanned format',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      final plant = scannedData.substring(0, 4);
      int materialEnd = 4;
      while (materialEnd < scannedData.length &&
          RegExp(r'[0-9]').hasMatch(scannedData[materialEnd])) {
        materialEnd++;
      }

      final material = scannedData.substring(4, materialEnd);
      final description = materialEnd < scannedData.length
          ? scannedData.substring(materialEnd).trim()
          : '';

      selectedPlant.value = plant;
      materialController.text = material;
      itemNameController.text = description;

      print("Parsed Plant: $plant | Material: $material | Description: $description");
    } catch (e) {
      Get.snackbar('Error', 'Failed to parse scanned data: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> fetchPendingQty() async {
    try {
      final material = materialController.text.trim();
      final plant = selectedPlant.value;

      if (material.isEmpty || plant.isEmpty) {
        Get.snackbar(
          'Error',
          'Material or Plant missing',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }

      final url = Uri.parse(
        'https://fiorip.urcc.co.in/sap/bc/integration/masters/getpendingquan'
            '?sap-client=100&material=$material&plant=$plant',
      );

      print("🔹 Fetching pending qty from: $url");

      const username = '05511';
      const password = 'Urcindus@987654321';
      final basicAuth =
          'Basic ${base64Encode(utf8.encode('$username:$password'))}';

      final response = await http.get(
        url,
        headers: {
          'Authorization': basicAuth,
          'Accept': 'application/json',
        },
      );

      print("🔹 Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        String pendingQty = '0';

        //  Handle both Map and List responses safely
        if (decoded is Map<String, dynamic>) {
          pendingQty = decoded['Pending_quan']?.toString() ?? '0';
        } else if (decoded is List && decoded.isNotEmpty) {
          pendingQty = decoded[0]['Pending_quan']?.toString() ?? '0';
        } else {
          print(" Unexpected response format or empty data");
        }

        //  Update UI controllers
        pendingqtyController.text = pendingQty;
        alreadyresqty.value = pendingQty;

        print(" Pending quantity set: $pendingQty");
        print("SASASALREADY::$alreadyresqty");
      } else {
        print(" Error Response: ${response.body}");
        Get.snackbar(
          'Error',
          'Failed to fetch pending quantity: ${response.statusCode}',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong: $e',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      print(" Exception in fetchPendingQty: $e");
      print("1Something went wrong: $e");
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
        'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      print(" Fetching WBS elements from: $url");

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        String body = response.body;

        // 🩵 Fix malformed JSON: remove line breaks, carriage returns, stray commas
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

        avaliableqtyController.text = totalStock.toStringAsFixed(3);
        print(" Total Available Qty: $totalStock");

        overallqty.value = totalStock.toStringAsFixed(3);
        balqtysum();

        print("SASASAoverall::$overallqty");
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
              const Divider(),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Total Available Qty: ${avaliableqtyController.text}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.teal),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }




  Future<void> fetchStorageLocations() async {
    try {
      final plant = selectedPlant.value;
      final material = materialController.text.trim();

      print("Selected plant ::$plant");
      print("Selected Material::$material");
      if (plant.isEmpty || material.isEmpty) {
        Get.snackbar('Alert', 'Please select plant and scan material first',
            backgroundColor: Colors.orangeAccent, colorText: Colors.white);
        return;
      }

      final url = Uri.parse(
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getlocationdeta?sap-client=100&material=$material&plant=$plant");

      print("SASAQRurl::$url");
      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      final response = await http.get(url, headers: headers);
      print("StorageLoc Response: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        slocList.assignAll(data.map((e) => {
          "Storageloc": e["Storageloc"] ?? "",
          "Name": e["Name"] ?? "",
        }));

        print("getingdataqr::$data");
      } else {
        Get.snackbar('Error', 'Failed to fetch storage locations',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      // Get.snackbar('Error', 'Something went wrong: $e',
      //     backgroundColor: Colors.redAccent, colorText: Colors.white);
      Get.snackbar('Warning', 'Material Stock not Available!',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      print("2Something went wrong:$e");

    }
  }



  Future<void> showMaterialDialog() async {
    try {
      final plant = selectedPlant.value.isEmpty ? "7001" : selectedPlant.value;
      final url = Uri.parse(
          "https://fiorip.urcc.co.in/sap/bc/integration/masters/getmaterialdeta?sap-client=100&plant=$plant");

      print("textfield click ::$url");

      final headers = {
        'Authorization': 'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}',
        'Content-Type': 'application/json',
      };

      final response = await http.get(url, headers: headers);
      print("MaterialList Response: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final RxList<Map<String, dynamic>> filteredList =
        RxList<Map<String, dynamic>>.from(data.cast<Map<String, dynamic>>());

        final TextEditingController searchController = TextEditingController();

        Get.dialog(

          Dialog(

            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

            child: ConstrainedBox(

              constraints: const BoxConstraints(maxHeight: 600),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(

                    mainAxisSize: MainAxisSize.min,

                    children: [
                      // Header
                      Row(

                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Select Material",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () => Get.back(),
                          ),
                        ],
                      ),

                      // Search Field
                      TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: "Search by material or description...",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onChanged: (query) {
                          final lowerQuery = query.toLowerCase();
                          filteredList.assignAll(
                            data.where((item) {
                              final material = (item['Material'] ?? '').toString().toLowerCase();
                              final description = (item['Description'] ?? '').toString().toLowerCase();
                              return material.contains(lowerQuery) || description.contains(lowerQuery);
                            }).cast<Map<String, dynamic>>(),
                          );
                        },
                      ),
                      const SizedBox(height: 10),

                      Obx(() => SizedBox(
                        height: 350,
                        child: filteredList.isEmpty
                            ? const Center(child: Text("No matching results"))
                            : ListView.separated(
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = filteredList[index];

                              final double stock =
                                  double.tryParse(item["Stock"]?.toString() ?? "0") ?? 0;

                              final bool isOutOfStock = stock <= 0;

                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                decoration: BoxDecoration(
                                  // color: isOutOfStock
                                  //     ? Colors.red.shade50
                                  //     : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: ListTile(
                                  title: Text(
                                    item["Material"] ?? "",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: isOutOfStock ? Colors.red : Colors.green,
                                    ),
                                  ),
                                  subtitle: Text(
                                    item["Description"] ?? "",
                                    style: TextStyle(
                                      color: isOutOfStock ? Colors.red : Colors.green[700],
                                    ),
                                  ),
                                  // trailing: Text(
                                  //   "Stock: ${item["Stock"]}",
                                  //   style: TextStyle(
                                  //     fontWeight: FontWeight.bold,
                                  //     color: isOutOfStock ? Colors.red : Colors.green,
                                  //   ),
                                  // ),
                                  onTap: isOutOfStock
                                      ? null
                                      : () async {
                                    final itemCode = item["Material"] ?? "";
                                    final description = item["Description"] ?? "";

                                    materialController.text = itemCode;
                                    itemNameController.text = description;

                                    Get.back();

                                    updateMovementType(itemCode.trim());
                                    await fetchStorageLocations();
                                    await fetchPendingQty();
                                    await fetchWbsElements();
                                  },
                                ),
                              );
                            }

                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to fetch material list (Code: ${response.statusCode})',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong: $e',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,

      );
      print("3Something went wrong:$e");

    }
  }



  void updateMovementType(String material) {
    const specialMaterials = ['1106438', '1106436', '1106434'];

    if (specialMaterials.any((e) => material.contains(e))) {
      mvtTypeController.text = '261';
      mvtColor.value = Colors.redAccent;
      print(" Movement Type set to 261 (Special Material)");
    } else {
      mvtTypeController.text = '221';
      mvtColor.value = Colors.black;
      print(" Movement Type set to 221 (Normal Material)");
    }
  }

  Future<void> postReservation() async {
    if (isLoading.value) return; // Prevent multiple taps

    try {
      isLoading.value = true;

      final plant = selectedPlant.value;
      final material = materialController.text.trim();
      final qty = qtyController.text.trim();
      final wbs = wbsController.text.trim();
      final sloc = selectedSloc.value;
      final mvtType = mvtTypeController.text.trim();
      final date = dateController.text.trim();
      final created_by = UserSession().username;

      if (plant.isEmpty || material.isEmpty || qty.isEmpty || wbs.isEmpty || sloc.isEmpty) {
        Get.snackbar('Error', 'Please fill all required fields',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      final formattedDate = DateFormat('yyyyMMdd').format(
        DateFormat('dd-MM-yyyy').parse(date),
      );

      final Map<String, dynamic> sendata = {
        "movement_type": mvtType,
        "plant": plant,
        "date": formattedDate,
        "wbs_element": wbs,
        "goodsrecipient": "Mobile_App",
        "Created_by":"M_APP:$created_by",
        "itemdetails": [
          {
            "plant": plant,
            "material": material.padLeft(18, '0'),
            "stge_loc": sloc,
            "qunatity": qty,
          }
        ]
      };
      //1110514
      print("Sending data Picking create  :${sendata}");

      final url = Uri.parse(
        "https://fiorip.urcc.co.in/sap/bc/integration/transcation/postreservation/postdata?sap-client=100",
      );

      final basicAuth = 'Basic ${base64Encode(utf8.encode('05511:Urcindus@987654321'))}';

      final getResponse = await http.get(
        url,
        headers: {
          'Authorization': basicAuth,
          'X-CSRF-Token': 'Fetch',
        },
      );

      if (getResponse.statusCode != 200) {
        Get.snackbar('Error', 'Failed to fetch CSRF token (${getResponse.statusCode})',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
        return;
      }

      final csrfToken = getResponse.headers['x-csrf-token'];
      final cookiesHeader = getResponse.headers['set-cookie'] ?? '';
      final sessionCookies = cookiesHeader.split(',').where((cookie) {
        return cookie.contains('SAP_SESSIONID') || cookie.contains('sap-usercontext');
      }).join('; ');

      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);

      final postResponse = await http.post(
        url,
        headers: {
          'Authorization': basicAuth,
          'Content-Type': 'application/json',
          'X-CSRF-Token': csrfToken ?? '',
          'Cookie': sessionCookies,
        },
        body: jsonEncode([sendata]),
      );

      Get.back();
      print("Reservation Response: ${postResponse.body}");

      if (postResponse.statusCode == 200) {
        final data = jsonDecode(postResponse.body);

        if (data is List && data.isNotEmpty) {
          final reservation = data.first;
          final reservationNo = reservation["RESERVATIION"]?.toString() ?? "N/A";
          final message = reservation["MESSAGE"]?.toString() ?? "No message";

          Get.defaultDialog(
            title: "Reservation Success",
            middleText: "Reservation No: $reservationNo\n$message",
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
            },
          );

          clearfinal();
        } else {
          Get.snackbar('Error', 'Invalid response format from SAP',
              backgroundColor: Colors.redAccent, colorText: Colors.white);
        }
      } else {
        Get.snackbar('Error',
            'Failed to create reservation. Status: ${postResponse.statusCode}\n${postResponse.body}',
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar('Error', 'Something went wrong: $e',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false; //   Always reset loading state
    }
  }


  void validateResQty() {
    final resQty = double.tryParse(qtyController.text) ?? 0;
    final balQty = double.tryParse(balqtyController.text) ?? 0;
    print("$resQty");
    print("$balQty");
    if (resQty > balQty) {
      qtyController.text = balQty.toString();
      qtyController.selection = TextSelection.fromPosition(
        TextPosition(offset: qtyController.text.length),
      );

      Get.snackbar(
        'Invalid Quantity',
        'Reserved quantity cannot be greater than Balance quantity.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


  void clearfinal() {
    materialController.clear();
    itemNameController.clear();
    qtyController.clear();
    wbsController.clear();
    balqtyController.clear();
    selectedSloc.value = '';
    pendingqtyController.clear();
    avaliableqtyController.clear();
  }

  void balqtysum() {
    double alreadyQty = double.tryParse(alreadyresqty.value) ?? 0.0;
    double overallQty = double.tryParse(overallqty.value) ?? 0.0;

    double balanceQty = overallQty-alreadyQty;

    balqtyController.text = balanceQty.toStringAsFixed(3);
    print("SASAsbalqty::$balanceQty");

  }

}
