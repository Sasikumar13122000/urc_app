import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'picking_controller.dart';
import 'package:intl/intl.dart';
import 'qr_scannerscreen.dart';

class PickingScreen extends StatelessWidget {
  final PickingController controller = Get.put(PickingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "PICKING (Create Reservation)",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF073BC4),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: _showExitDialog,
        ),
      ),
      body: Stack(
        children: [
          // ===== Background Gradient =====
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF073BC4), Color(0xFF3A56E0), Color(0xFFF8FAFC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),



          // ===== Main Content =====
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== Header Card =====
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Header Details",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700)),
                        const SizedBox(height: 5),

                        // Plant Dropdown
                        Text("Plant", style: _labelStyle()),
                        const SizedBox(height: 6),
                        Obx(() {
                          // Remove duplicates safely
                          final uniquePlants = controller.plantList.toSet().toList();
                          final uniquePlantNames = controller.plantListname.toSet().toList();

                          // Pair code and name (safe even if lengths differ)
                          final List<Map<String, String>> plantPairs = [];
                          for (int i = 0; i < uniquePlants.length; i++) {
                            final plant = uniquePlants[i];
                            final name = i < uniquePlantNames.length ? uniquePlantNames[i] : '';
                            plantPairs.add({'code': plant, 'name': name});
                          }

                          return DropdownButtonFormField<String>(
                            value: controller.selectedPlant.value.isEmpty ||
                                !uniquePlants.contains(controller.selectedPlant.value)
                                ? null
                                : controller.selectedPlant.value,
                            items: plantPairs.map((pair) {
                              final code = pair['code'] ?? '';
                              final name = pair['name'] ?? '';
                              return DropdownMenuItem<String>(
                                value: code,
                                child: Text("$code - $name"),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                controller.selectedPlant.value = value;
                                controller.fetchWbsElements();
                              }
                            },
                            decoration: _inputDecoration(),
                            hint: const Text('Select Plant'),
                            isExpanded: true,
                          );
                        }),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField("Date", controller.dateController),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Movement Type",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Obx(() => TextField(
                                      controller: controller.mvtTypeController,
                                      readOnly: true,
                                      style: TextStyle(
                                        color: controller.mvtColor.value,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      decoration: const InputDecoration(
                                        contentPadding:
                                        EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                          borderSide: BorderSide(color: Colors.grey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                          borderSide: BorderSide(color: Colors.blue, width: 2),
                                        ),
                                      ),
                                    )),
                                  ],
                                ),
                              ),
                            ),


                          ],
                        ),

                        // _buildTextField("WBS Element", controller.wbsController),



                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Reservation Details",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700)),
                        const SizedBox(height: 10),

                        // Material (QR)
                        Text("Material (Scan QR Code)", style: _labelStyle()),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.materialController,
                          readOnly: true, // prevent keyboard popup
                          onTap: controller.showMaterialDialog, //  open dialog when tapped
                          decoration: _inputDecoration().copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(Icons.qr_code_scanner, color: Colors.blue.shade700),
                              onPressed: controller.scanQRCode, //  scan when icon tapped
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => controller.showWbsDialog(context),
                          child: AbsorbPointer(
                            child: _buildTextField("WBS Element", controller.wbsController),
                          ),
                        ),

                        _buildTextField("Item Name", controller.itemNameController),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Overall Avail Qty", style: _labelStyle()),
                                    const SizedBox(height: 3),
                                    TextField(
                                      controller: controller.avaliableqtyController,
                                      readOnly: true, //  not editable
                                      decoration: _inputDecoration().copyWith(
                                        filled: true,
                                        fillColor: Colors.grey.shade200,
                                      ),
                                      style: TextStyle(color: Colors.grey.shade700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Already Res Qty", style: _labelStyle()),
                                    const SizedBox(height: 3),
                                    TextField(
                                      controller: controller.pendingqtyController,
                                      readOnly: true, //  not editable
                                      decoration: _inputDecoration().copyWith(
                                        filled: true,
                                        fillColor: Colors.grey.shade200, // light grey background
                                      ),
                                      style: TextStyle(color: Colors.redAccent.shade700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                        Expanded(
                        child: Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        const Text(
                          "Bal Qty",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 3),
                        TextField(
                          controller: controller.balqtyController,
                          keyboardType: TextInputType.number,
                          readOnly: true, //  not editabl
                          style: const TextStyle(
                            color: Colors.green, //  Green text color
                            fontWeight: FontWeight.bold,

                          ),
                          decoration: _inputDecoration().copyWith(
                            filled: true,
                            fillColor: Colors.grey.shade200, // light grey background
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Res Qty",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    TextField(
                                      controller: controller.qtyController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                          borderSide: BorderSide(color: Colors.grey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(Radius.circular(8)),
                                          borderSide: BorderSide(color: Colors.green, width: 2),
                                        ),
                                      ),
                                      onChanged: (_) => controller.validateResQty(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        Text("Storage Location", style: _labelStyle()),
                        const SizedBox(height: 6),
                        Obx(() {
                          return DropdownButtonFormField<String>(
                            value: controller.selectedSloc.value.isEmpty
                                ? null
                                : controller.selectedSloc.value,
                            items: controller.slocList
                                .map((sloc) {
                              final valueKey = "${sloc["Storageloc"]}|${sloc["Name"]}";
                              return DropdownMenuItem<String>(
                                value: valueKey,
                                child: Text("${sloc["Storageloc"]} - ${sloc["Name"]}"),
                              );
                            })
                                .toList(),
                            onChanged: (value) {
                              controller.selectedSloc.value = value ?? '';
                            },
                            decoration: _inputDecoration(),
                            hint: const Text('Select Storage Location'),
                            isExpanded: true,
                          );
                        }),



                        const SizedBox(height: 15),

                        // ===== Create Reservation Button =====
                        Center(
                          child: Obx(() => ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: controller.isLoading.value
                                  ? Colors.grey
                                  : const Color(0xFF073BC4),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 5,
                              shadowColor: Colors.blue.shade200,
                            ),
                            icon: controller.isLoading.value
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : const Icon(Icons.save, size: 22),
                            label: Text(
                              controller.isLoading.value ? 'PROCESSING...' : 'SAVE RESERVATION',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            onPressed:
                            controller.isLoading.value ? null : controller.postReservation,
                          )),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  // ===== Helper Widgets =====
  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle()),
          const SizedBox(height: 3),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: _inputDecoration(),
          ),
        ],
      ),
    );
  }

  void _showExitDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(
          "Exit Picking?",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade700,
          ),
        ),
        content: const Text("Are you sure you want to go back to Dashboard?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text("Cancel", style: TextStyle(color: Colors.grey.shade600)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.offAllNamed('/dashboard_page');
            },
            child: const Text(
              "Yes",
              style: TextStyle(
                color: Color(0xFF073BC4),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====== Inline Style Helpers ======
  TextStyle _labelStyle() => const TextStyle(
    fontWeight: FontWeight.w500,
    color: Colors.black87,
    fontSize: 14,
  );

  InputDecoration _inputDecoration() => InputDecoration(
    filled: true,
    fillColor: Colors.grey.shade50,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.blue.shade700, width: 1.6),
      borderRadius: BorderRadius.circular(10),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );
}
//