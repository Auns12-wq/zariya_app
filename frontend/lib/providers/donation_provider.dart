import 'package:flutter/foundation.dart';

class DonationProvider extends ChangeNotifier {
  int _refreshTrigger = 0;
  int get refreshTrigger => _refreshTrigger;

  void refreshHistory() {
    _refreshTrigger++;
    notifyListeners();
  }
}