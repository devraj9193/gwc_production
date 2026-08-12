import 'package:intl/intl.dart';

bool hasValue(String? value) =>
    value != null && value != "null" && value.trim().isNotEmpty;

String tabNameFromIndex({
  required String? index,
  required Map<String, int> tabMap,
  required String defaultTab,
}) {
  final idx = int.tryParse(index ?? '0') ?? 0;

  return tabMap.entries
      .firstWhere(
        (e) => e.value == idx,
        orElse: () => MapEntry(defaultTab, 0),
      )
      .key;
}

class ItemNameFormatter {
  static String format(String? name) {
    if (name == null || name.trim().isEmpty) return '-';

    const Map<String, String> replacements = {
      "Acid Healer Combo 1kg":
      "500g Ash gourd Drink Mix + 500g Pomegranate Podi",
      "Gas, Bloat & Indigestion Combo 480g":
      "500g Cumin Podi Drink + 500g Kalonji Mix",
      "Constipation Healer Combo 1kg":
      "500g Dry Fruit blend + 500 g Flax seed podi",
      "Gas, Bloat & Indigestion Combo 1Kg":
      "500g Cumin Podi + 500g Kalonji Mix",
    };

    String result = name;

    replacements.forEach((key, value) {
      if (result.contains(key)) {
        result = result.replaceFirst(key, value);
      }
    });

    return result;
  }
}

class SafeString {
  /// Returns empty string if value is null
  static String value(dynamic data) {
    if (data == null) return '-';
    if (data.toString().toLowerCase() == 'null') return '-';
    return data.toString();
  }

  String capitalizeFirst(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  String formatProdDate(String? date) {
    if (date == null || date == "null" || date.trim().isEmpty) return '';

    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return '';
    }
  }
}

class ValidationUtils {

  /// 🔹 Common Required Validator
  String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    }
    return null;
  }

  /// 🔹 Name
  String? nameValidator(String? val) {
    if (val == null || val.trim().isEmpty) {
      return "Enter Name";
    } else if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(val)) {
      return "Only alphabets allowed";
    }
    return null;
  }

  /// 🔹 Email
  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter Email";
    }
    final emailRegex =
    RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return "Enter valid Email";
    }
    return null;
  }

  /// 🔹 Company Email (@fembuddy.com only)
  String? companyEmailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter Company Email";
    }

    final emailRegex =
    RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value)) {
      return "Enter valid Email";
    }

    if (!value.toLowerCase().endsWith("@fembuddy.com")) {
      return "Email must be @fembuddy.com";
    }

    return null;
  }

  /// 🔹 Phone
  String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter Phone Number';
    } else if (value.length != 10) {
      return 'Phone number must be 10 digits';
    }
    return null;
  }

  /// 🔹 Age
  String? ageValidator(String? val) {
    if (val == null || val.isEmpty) {
      return "Enter Age";
    } else if (!RegExp(r'^\d+$').hasMatch(val)) {
      return "Age must be numbers only";
    } else if (val.length > 3) {
      return "Age must be max 3 digits";
    }
    return null;
  }

  /// 🔹 PinCode
  String? pinCodeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter Pin Code';
    } else if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Pin Code must be numbers only';
    } else if (value.length != 6) {
      return 'Pin Code must be 6 digits';
    }
    return null;
  }

  /// 🔹 House / Flat No
  String? houseValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter Flat/House Number';
    }
    return null;
  }

  /// 🔹 Address
  String? addressValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter Address';
    } else if (value.trim().length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }

  /// 🔹 Common Text Validator (City, State, Country)
  String? textOnlyValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    } else if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return "$fieldName must contain only alphabets";
    }
    return null;
  }

  /// 🔹 City
  String? cityValidator(String? value) {
    return textOnlyValidator(value, "City");
  }

  /// 🔹 State
  String? stateValidator(String? value) {
    return textOnlyValidator(value, "State");
  }

  /// 🔹 Country
  String? countryValidator(String? value) {
    return textOnlyValidator(value, "Country");
  }
}

String getInitials(String? name) {
  if (name == null || name.trim().isEmpty) return "?";

  final parts = name.trim().split(RegExp(r'\s+'));

  if (parts.length == 1) {
    // Maheshwari -> M
    return parts[0][0].toUpperCase();
  } else {
    // Menaka Devi -> MD
    // A B C -> AB
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class CommonDateUtils {
  CommonDateUtils._();

  // ──────────────────────────────────────────────
  /// Parse API date WITHOUT timezone conversion
  ///
  /// Supported formats:
  /// 1) 2026-01-04T19:44:17.000000Z
  /// 2) 2026-03-03
  /// 3) 22-Oct-2025 10:26 AM
  /// 4) 31/01/2026
  /// 5) 31/01/2026 18:30
  /// 6) 08-06-2026 12:09:40
  static DateTime? parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty || value == "null") {
      return null;
    }

    final v = value.trim();

    try {
      return DateFormat('dd-MM-yyyy HH:mm:ss').parseStrict(v);
    } catch (_) {}

    try {
      return DateFormat('yyyy-MM-dd').parseStrict(v);
    } catch (_) {}

    try {
      return DateFormat('dd/MM/yyyy HH:mm').parseStrict(v);
    } catch (_) {}

    try {
      return DateFormat('dd/MM/yyyy').parseStrict(v);
    } catch (_) {}

    try {
      return DateFormat('dd-MMM-yyyy hh:mm a').parseStrict(v);
    } catch (_) {}

    try {
      return DateTime.parse(v);
    } catch (_) {}

    return null;
  }

  // ──────────────────────────────────────────────
  /// Example:
  /// 2026-01-04T19:44:17.000000Z
  /// → 04 Jan 2026, 07:44 PM
  static String formatApiDate(String? value) {
    final date = parseApiDate(value);
    if (date == null) return 'PENDING';

    final v = value ?? "";

    if (!v.contains(':')) {
      return DateFormat('dd MMM yyyy').format(date);
    }

    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  // ──────────────────────────────────────────────
  /// Example:
  /// 08-06-2026 12:09:40
  /// → 08 JUN 2026
  static String formatDisplayDate(String? value) {
    final date = parseApiDate(value);
    if (date == null) return "-";

    return DateFormat('dd MMM yyyy')
        .format(date)
        .toUpperCase();
  }

  // ──────────────────────────────────────────────
  /// Example:
  /// 08-06-2026 12:09:40
  /// → 08 Jun 2026
  static String formatDisplayDateNormal(String? value) {
    final date = parseApiDate(value);
    if (date == null) return "-";

    return DateFormat('dd MMM yyyy').format(date);
  }

  // ──────────────────────────────────────────────
  /// Example:
  /// 08-06-2026 12:09:40
  /// → 12:09 PM
  static String formatTime(String? value) {
    final date = parseApiDate(value);
    if (date == null) return "-";

    return DateFormat('hh:mm a').format(date);
  }

  // ──────────────────────────────────────────────
  /// Convert DateTime to API format
  /// Example:
  /// DateTime.now() → 2026-06-08
  static String formatToApi(DateTime? date) {
    if (date == null) return "";

    return DateFormat('yyyy-MM-dd').format(date);
  }
}

class StatusUtils{
  /// API -> UI
  String formatStatusForUI(String? apiStatus) {
    if (apiStatus == null || apiStatus.isEmpty) return "";

    return apiStatus
        .split('_')
        .map((e) => e[0].toUpperCase() + e.substring(1))
        .join(' ');
  }

  /// UI -> API
  String formatStatusForApi(String? uiStatus) {
    if (uiStatus == null || uiStatus.isEmpty) return "";

    return uiStatus.toLowerCase().replaceAll(' ', '_');
  }
}
