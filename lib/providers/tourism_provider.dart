import 'package:flutter/material.dart';
import '../models/destination_model.dart';
import '../services/api_service.dart';

class TourismProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<Destination> _allDestinations = [];
  List<Destination> _displayDestinations = [];

  List<dynamic> _history = [];

  bool _isLoading = false;

  List<Destination> get destinations => _displayDestinations;

  List<dynamic> get history => _history;
  List<dynamic> get bookingHistory => _history; 

  bool get isLoading => _isLoading;

  Future<void> fetchDestinations() async {
    _isLoading = true;
    notifyListeners();
    try {
      _allDestinations = await _api.getDestinations();
      _displayDestinations = List.from(_allDestinations);
    } catch (e) {
      print("Error: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  void applyFilter({String? category, String? sort}) {
    List<Destination> temp = List.from(_allDestinations);

    if (category != null && category != 'Semua') {
      temp = temp.where((d) => d.category == category).toList();
    }

    if (sort == 'Harga Tertinggi') {
      temp.sort((a, b) => b.price.compareTo(a.price));
    } else if (sort == 'Harga Terendah') {
      temp.sort((a, b) => a.price.compareTo(b.price));
    } else if (sort == 'Terlaris') {
      temp.sort((a, b) => b.soldCount.compareTo(a.soldCount));
    } else if (sort == 'Kurang Diminati') {
      temp.sort((a, b) => a.soldCount.compareTo(b.soldCount));
    }

    _displayDestinations = temp;
    notifyListeners();
  }

  Future<void> fetchHistory(String email) async {
    _isLoading = true;
    notifyListeners();
    try {
      _history = await _api.getHistory(email);
    } catch (e) {
      print(e);
    }
    _isLoading = false;
    notifyListeners();
  }

  void addBooking(Map<String, dynamic> newBooking) {
    _history.add(newBooking);
    notifyListeners();
  }

  void search(String query) {
    if (query.isEmpty) {
      _displayDestinations = List.from(_allDestinations);
    } else {
      _displayDestinations = _allDestinations
          .where(
            (element) =>
                element.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  Future<bool> processBooking(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    bool success = await _api.createBooking(data);

    if (success) {
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }
}
