import 'package:cooler_alerts/cooler_alerts.dart';
import 'package:flutter/material.dart';
import '../../constants/color.dart';


Future kCoolAlert({
  required String message,
  required BuildContext context,
  required CoolAlertType alert,
  Function(BuildContext)? action,
}) {
  return CoolerAlerts.show(
    width: MediaQuery.of(context).size.width /5,
      backgroundColor: primaryColor,
      confirmBtnColor: accentColor,
      context: context,
      type: alert,
      text: message,
      onConfirmBtnTap: action,
    barrierDismissible: false,
  );
}