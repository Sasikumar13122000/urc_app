import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:urc_app/LoginScreen/login_controller.dart';
import 'dashboard_controller.dart';

class DashboardPage extends StatelessWidget {
  final LoginController authController = Get.find<LoginController>();
  final DashboardController dashboardController = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ===== Gradient Background =====
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3A56E0), Color(0xFF3A56E0), Color(0xFFF8FAFC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ===== Decorative Circles =====
          Positioned(
            top: -40,
            right: -30,
            child: _buildCircle(120, 0.1),
          ),
          Positioned(
            bottom: 60,
            left: -40,
            child: _buildCircle(180, 0.1),
          ),
          Positioned(
            top: 180,
            left: -20,
            child: _buildCircle(100, 0.05),
          ),

          // ===== Main Content =====
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== Header (Title + Menu) =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Text(
                        "Dashboard",
                        style: GoogleFonts.openSans(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      PopupMenuButton(
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: Row(
                              children: const [
                                Icon(Icons.person, color: Color(0xFF4361EE)),
                                SizedBox(width: 10),
                                Text('Profile'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            child: Row(
                              children: const [
                                Icon(Icons.logout, color: Colors.red),
                                SizedBox(width: 10),
                                Text('Logout'),
                              ],
                            ),
                            onTap: () => authController.logout(),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // ===== Date & Time (Dynamic) =====
                  Obx(() => Text(
                    dashboardController.getFormattedDate(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  )),

                  const SizedBox(height: 24),

                  // ===== Welcome Card =====
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF073BC4), Color(0xFF3A56E0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4361EE).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          radius: 28,
                          child: const Icon(Icons.person_outline, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome back,",
                                style: GoogleFonts.openSans(color: Colors.white70, fontSize: 14),
                              ),
                              Obx(() => Text(
                                '${authController.username.value} - ${authController.usernameemp.value}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Select Plant",
                    style: GoogleFonts.openSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    final uniquePlants = dashboardController.plantList.toSet().toList();
                    final uniquePlantNames = dashboardController.plantListname.toSet().toList();

                    final List<Map<String, String>> plantPairs = [];
                    for (int i = 0; i < uniquePlants.length; i++) {
                      final plant = uniquePlants[i];
                      final name = i < uniquePlantNames.length ? uniquePlantNames[i] : '';
                      plantPairs.add({'code': plant, 'name': name});
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DropdownButtonFormField<String>(
                        value: dashboardController.selectedPlant.value.isEmpty ||
                            !uniquePlants.contains(dashboardController.selectedPlant.value)
                            ? null
                            : dashboardController.selectedPlant.value,
                        items: plantPairs.map((pair) {
                          final code = pair['code'] ?? '';
                          final name = pair['name'] ?? '';
                          return DropdownMenuItem<String>(
                            value: code,
                            child: Text(
                              "$code - $name",
                              style: GoogleFonts.openSans(
                                fontSize: 15,
                                color: const Color(0xFF1E293B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            dashboardController.selectedPlant.value = value;
                            dashboardController.fetchDashboardValue(dashboardController.selectedPlant.value);
                          }
                        },
                        decoration: InputDecoration(
                          contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          hintText: "Select Plant",
                          hintStyle: GoogleFonts.openSans(
                            color: Colors.grey[500],
                            fontSize: 15,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFF3A56E0), width: 1.5),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF3A56E0)),
                        dropdownColor: Colors.white,
                        isExpanded: true,
                      ),
                    );
                  }),


                  const SizedBox(height: 15),

                  Obx(() => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Color(0xFF073BC4),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Current Closing Value",
                          style: GoogleFonts.openSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            // color: Color(0xFF1E293B),
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          dashboardController.dashboardValue.value.isEmpty
                              ? '—'
                              : "₹ ${dashboardController.dashboardValue.value} INR",
                          style: GoogleFonts.openSans(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            // color: Color(0xFF3A56E0),
                            color: Colors.white,

                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 20),


                  // ===== Cards Section =====
                  _buildDashboardCard(
                    title: 'PICKING (Create Reservation)',
                    color: const Color(0xFF4361EE),
                    icon: Icons.add_circle_outline,
                    onTap: () => Get.offNamed('/picking'),
                  ),


                  _buildDashboardCard(
                    title: 'Issue Reservation',
                    color: const Color(0xFF06D6A0),
                    icon: Icons.assignment_outlined,
                    onTap: ()
                       => Get.offNamed('/issue'),


                  ),
                  _buildDashboardCard(
                    title: 'Issue Return Reservation',
                    color: const Color(0xFF118AB2),
                    icon: Icons.assignment_return_outlined,
                    onTap: ()
                => Get.offNamed('/issuereturn'),

                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== Circle Decoration Helper =====
  Widget _buildCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }

  // ===== Dashboard Card Builder =====
  Widget _buildDashboardCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  title,
                  style:  GoogleFonts.openSans(
                    color: Color(0xFF1E293B),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.arrow_forward_ios, color: color, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
