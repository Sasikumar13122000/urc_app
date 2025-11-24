import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:urc_app/IssueReturnScreen/issuereturn_controller.dart';

class IssueReturnScreen extends StatelessWidget {
  final IssueReturnController controller = Get.put(IssueReturnController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ISSUE (Issue Return)",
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

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF073BC4), Color(0xFF3A56E0), Color(0xFFF8FAFC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Positioned(
            top: -50,
            right: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),


          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        const SizedBox(height: 10),


                        Text("Plant", style: _labelStyle()),
                        const SizedBox(height: 6),
                        Obx(() {
                          // Remove duplicates safely and ensure both lists match
                          final uniquePlants = controller.plantList.toSet().toList();
                          final uniquePlantNames = controller.plantListname.toSet().toList();

                          // Ensure equal length before pairing
                          final itemCount = (uniquePlants.length <= uniquePlantNames.length)
                              ? uniquePlants.length
                              : uniquePlantNames.length;

                          return DropdownButtonFormField<String>(
                            value: controller.selectedPlant.value.isEmpty ||
                                !uniquePlants.contains(controller.selectedPlant.value)
                                ? null
                                : controller.selectedPlant.value,
                            items: List.generate(itemCount, (index) {
                              final plantCode = uniquePlants[index];
                              final plantName = uniquePlantNames[index];
                              return DropdownMenuItem<String>(
                                value: plantCode,
                                child: Text("$plantCode - $plantName"),
                              );
                            }),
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

                        const SizedBox(height: 5),


                        Text("Reservation", style: _labelStyle()),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.reservationController,
                          readOnly: true,
                          decoration: _inputDecoration().copyWith(
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: controller.selectReservation,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        _buildTextField("WBS Element", controller.wbsController,
                            readOnly: true),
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

                        _buildTextField("Material", controller.materialController,
                            readOnly: true),
                        Row(
                          children: [
                            // Total Res Qty (read-only)
                            Expanded(
                              child: _buildTextField(
                                "Reserved Qty",
                                controller.resQtyController,
                                readOnly: true,
                              ),
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: _buildTextField(
                                "Withdraw Res Qty",
                                controller.pendingQtyController,
                                readOnly: true,
                              ),
                            ),
                          ],
                        ),

                        // _buildTextField("Issue Qty", controller.issueQtyController,
                        //     keyboardType: TextInputType.number),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Return Qty",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 3),
                              TextField(
                                controller: controller.issueQtyController,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => controller.validateIssueQty(),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: "",
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),



                        const SizedBox(height: 10),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Cancel Reason",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 3),
                              TextField(
                                controller: controller.remarksController,
                                onChanged: (_) => controller.validateIssueQty(),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: "",
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        Obx(() => Center(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: controller.isLoading.value
                                  ? Colors.grey
                                  : const Color(0xFF073BC4),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 6,
                              shadowColor: Colors.blue.shade200,
                            ),
                            icon: controller.isLoading.value
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.keyboard_return, size: 22),
                            label: Text(
                              controller.isLoading.value ? 'POSTING...' : 'POST ISSUE RETURN',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            onPressed: controller.isLoading.value
                                ? null
                                : () {
                              controller.postIssue();
                            },
                          ),
                        ))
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


  Widget _buildTextField(String label, TextEditingController controller,
      {bool readOnly = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle()),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: keyboardType,
            decoration: _inputDecoration().copyWith(
              filled: true,
              fillColor: Colors.grey.shade200, // light grey background
            ),          ),
        ],
      ),
    );
  }

  void _showExitDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(
          "Exit Issue Reservation?",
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
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );
}
