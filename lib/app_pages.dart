import 'package:get/get.dart';

import 'DashboardScreen/dashboard_page.dart';
import 'IssueReservationScreen/issue_page.dart';
import 'IssueReturnScreen/issuereturn_page.dart';
import 'LoginScreen/login_page.dart';
import 'PickingScreen/picking_page.dart';


class Routes {
  static const String login = '/login_page';
  static const String dashboard = '/dashboard_page';
  static const String picking = '/picking';
  static const String issue = '/issue';
  static const  String issuereturn = '/issuereturn';

  static final List<GetPage> appRoutes = [
    GetPage(
      name: login,
      page: () => LoginPage(),
    ),
    GetPage(
      name: dashboard,
      page: () => DashboardPage(),
    ),
    GetPage(
      name: picking,
      page: () => PickingScreen(),
    ),
    GetPage(name: issue, page: () => IssueScreen()),
    GetPage(name: issuereturn, page: () => IssueReturnScreen()),
  ];
}