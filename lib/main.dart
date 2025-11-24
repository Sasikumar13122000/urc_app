import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'LoginScreen/login_controller.dart';
import 'app_pages.dart';

//  Add this class
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final HttpClient client = super.createHttpClient(context);
    // WARNING : This disables SSL certificate validation.
    // Use ONLY for internal testing or development.
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return client;
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  //  Apply HttpOverrides for self-signed SSL (only in debug mode)
  if (kDebugMode) {
    HttpOverrides.global = MyHttpOverrides();
  }

  //  Register the controller before app starts
  Get.put(LoginController());

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Reservation App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: Routes.login,
      getPages: Routes.appRoutes,
      debugShowCheckedModeBanner: false,
    );
  }
}
