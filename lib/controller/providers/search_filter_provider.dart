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

  String selectedCourier = "All Couriers";
  List<String> courierNames = ["All Couriers"];

  String selectedStatus = "All Status";
  List<String> statusNames = ["All Status"];

  String selectedItemName = "All Items";
  List<String> itemNames = ["All Items"];

  String Function(T)? itemNameExtractor;

  void setItemNames(Set<String> items) {
    itemNames = ["All Items", ...items];
    notifyListeners();
  }

  void setSelectedItemName(String value) {
    selectedItemName = value;
    applyAllFilters();
    notifyListeners();
  }

  DateTime? selectedDate;

  List<T> originalList = [];
  List<T> filteredList = [];

  late String Function(T) searchFieldExtractor;
  DateTime Function(T)? updatedDateExtractor;
  String Function(T)? courierNameExtractor;
  String Function(T)? statusNameExtractor;

  void toggleSearchMode() {
    isSearchMode = !isSearchMode;
    searchIcon = isSearchMode ? Icons.close : Icons.search;
    if (!isSearchMode) searchController.clear();
    applyAllFilters();
    notifyListeners();
  }

  void setCourierNames(Set<String> couriers) {
    courierNames = ["All Couriers", ...couriers];
    notifyListeners();
  }

  void setSelectedCourier(String value) {
    selectedCourier = value;
    applyAllFilters();
    notifyListeners();
  }


  void setStatusNames(Set<String> status) {
    statusNames = ["All Status", ...status];
    notifyListeners();
  }

  void setStatus(String status) {
    selectedStatus = status;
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

      final matchesCourier = selectedCourier == "All Couriers" ||
          (courierNameExtractor != null &&
              courierNameExtractor!(item) == selectedCourier);

      final matchesStatus = selectedStatus == "All Status" ||
          (statusNameExtractor != null &&
              statusNameExtractor!(item) == selectedStatus);

      final matchesItem = selectedItemName == "All Items" ||
          (itemNameExtractor != null &&
              itemNameExtractor!(item) == selectedItemName);

      final matchesDate = selectedDate == null ||
          (updatedDateExtractor != null &&
              isSameDate(updatedDateExtractor!(item), selectedDate!));

      return matchesSearch &&
          matchesCourier &&
          matchesStatus &&
          matchesItem &&
          matchesDate;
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
