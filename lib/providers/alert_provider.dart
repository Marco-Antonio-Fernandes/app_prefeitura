import 'package:flutter/material.dart';

enum AlertType { success, error, warning, info }

class AlertData {
  final String message;
  final AlertType type;

  const AlertData({required this.message, required this.type});
}

class AlertProvider extends ChangeNotifier {
  AlertData? _alert;
  bool _visible = false;

  AlertData? get alert => _alert;
  bool get visible => _visible;

  void showAlert(String message, {AlertType type = AlertType.info}) {
    _alert = AlertData(message: message, type: type);
    _visible = true;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      _visible = false;
      _alert = null;
      notifyListeners();
    });
  }
}
