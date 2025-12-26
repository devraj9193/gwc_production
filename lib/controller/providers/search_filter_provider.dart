import 'package:flutter/material.dart';

class SearchFilterProvider<T> extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  SearchFilterProvider() {
    searchController.addListener(() {
      notifyListeners();
    });
  }

  bool isSearchMode = false;
  IconData searchIcon = Icons.search;

  String selectedCourier = "All";
  List<String> courierNames = ["All"];

  DateTime? selectedDate;

  List<T> originalList = [];
  List<T> filteredList = [];

  late String Function(T) searchFieldExtractor;
  DateTime Function(T)? updatedDateExtractor;
  String Function(T)? courierNameExtractor;

  void toggleSearchMode() {
    isSearchMode = !isSearchMode;
    searchIcon = isSearchMode ? Icons.close : Icons.search;
    if (!isSearchMode) searchController.clear();
    applyAllFilters();
    notifyListeners();
  }

  void setCourierNames(Set<String> couriers) {
    courierNames = ["All", ...couriers];
    notifyListeners();
  }

  void setSelectedCourier(String value) {
    selectedCourier = value;
    applyAllFilters();
    notifyListeners();
  }

  void setOriginalList(List<T> list) {
    originalList = list;
    filteredList = list;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    selectedDate = date;
    applyAllFilters();
    notifyListeners();
  }

  void clearSelectedDate() {
    selectedDate = null;
    applyAllFilters();
    notifyListeners();
  }

  void applyAllFilters() {
    filteredList = originalList.where((item) {
      final matchesSearch = searchFieldExtractor(item)
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesCourier = selectedCourier == "All" ||
          (courierNameExtractor != null &&
              courierNameExtractor!(item) == selectedCourier);

      final matchesDate = selectedDate == null ||
          (updatedDateExtractor != null &&
              isSameDate(updatedDateExtractor!(item), selectedDate!));

      return matchesSearch && matchesCourier && matchesDate;
    }).toList();
    notifyListeners();
  }

  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String get searchText => searchController.text;
}



// import 'package:flutter/material.dart';
//
// class SearchFilterProvider<T> extends ChangeNotifier {
//   final TextEditingController searchController = TextEditingController();
//   SearchFilterProvider() {
//     searchController.addListener(() {
//       notifyListeners(); // Trigger rebuild on every text change
//     });
//   }
//   bool isSearchMode = false;
//   IconData searchIcon = Icons.search;
//   String selectedCourier = "All";
//   List<String> courierNames = ["All"];
//
//   void toggleSearchMode() {
//     isSearchMode = !isSearchMode;
//     searchIcon = isSearchMode ? Icons.close : Icons.search;
//     if (!isSearchMode) searchController.clear();
//     notifyListeners();
//   }
//
//   void setCourierNames(Set<String> couriers) {
//     courierNames = ["All", ...couriers];
//     notifyListeners();
//   }
//
//   void setSelectedCourier(String value) {
//     selectedCourier = value;
//     notifyListeners();
//   }
//
//   String get searchText => searchController.text;
// }
