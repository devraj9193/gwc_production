import 'package:flutter/material.dart';

class SearchFilterProvider<T> extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  SearchFilterProvider() {
    searchController.addListener(() {
      applyAllFilters();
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

  DateTime? selectedDate;

  List<T> originalList = [];
  List<T> filteredList = [];

  late String Function(T) searchFieldExtractor;
  DateTime Function(T)? updatedDateExtractor;
  String Function(T)? courierNameExtractor;
  String Function(T)? statusNameExtractor;

  // ─────────────────────────────────────────────
  void toggleSearchMode() {
    isSearchMode = !isSearchMode;
    searchIcon = isSearchMode ? Icons.close : Icons.search;

    if (!isSearchMode) {
      searchController.clear();
    }

    applyAllFilters();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  void setCourierNames(Set<String> couriers) {
    courierNames = ["All Couriers", ...couriers];
    notifyListeners();
  }

  void setSelectedCourier(String value) {
    selectedCourier = value;
    applyAllFilters();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  void setStatusNames(Set<String> status) {
    statusNames = ["All Status", ...status];
    notifyListeners();
  }

  void setStatus(String status) {
    selectedStatus = status;
    applyAllFilters();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  void setItemNames(Set<String> items) {
    itemNames = ["All Items", ...items];
    notifyListeners();
  }

  void setSelectedItemName(String value) {
    selectedItemName = value;
    applyAllFilters();
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  void setOriginalList(List<T> list) {
    originalList = list;
    filteredList = list;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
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

  // ─────────────────────────────────────────────
  void applyAllFilters() {
    filteredList = originalList.where((item) {
      final matchesSearch = searchFieldExtractor(item)
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesCourier =
          selectedCourier == "All Couriers" ||
              (courierNameExtractor != null &&
                  courierNameExtractor!(item) == selectedCourier);

      final matchesStatus =
          selectedStatus == "All Status" ||
              (statusNameExtractor != null &&
                  statusNameExtractor!(item) == selectedStatus);

      final matchesItem =
          selectedItemName == "All Items" ||
              (itemNameExtractor != null &&
                  itemNameExtractor!(item) == selectedItemName);

      final matchesDate =
          selectedDate == null ||
              (updatedDateExtractor != null &&
                  isSameDate(
                    updatedDateExtractor!(item),
                    selectedDate!,
                  ));

      return matchesSearch &&
          matchesCourier &&
          matchesStatus &&
          matchesItem &&
          matchesDate;
    }).toList();

    notifyListeners();
  }

  // ─────────────────────────────────────────────
  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  String get searchText => searchController.text;

  ///Additional Order Doctor Drop Down Filter
  String selectedDoctor = "All Doctors";
  List<String> doctorNames = ["All Doctors"];

  void setDoctorNames(Set<String> doctors) {
    doctorNames = ["All Doctors", ...doctors];

    if (!doctorNames.contains(selectedDoctor)) {
      selectedDoctor = "All Doctors";
    }

    notifyListeners();
  }

  void setSelectedDoctor(String value) {
    selectedDoctor = value;
    applyAllFilters();
    notifyListeners();
  }
  // ─────────────────────────────────────────────
  /// 🔄 CLEAR ALL FILTERS
  void clearFilters() {
    /// reset search
    searchController.clear();

    /// reset dropdowns
    selectedCourier = "All Couriers";
    selectedStatus = "All Status";
    selectedItemName = "All Items";

    selectedDoctor = "All Doctors";

    /// reset date
    selectedDate = null;

    /// reset UI state
    isSearchMode = false;
    searchIcon = Icons.search;

    /// reset list
    filteredList = List.from(originalList);

    notifyListeners();
  }
}
