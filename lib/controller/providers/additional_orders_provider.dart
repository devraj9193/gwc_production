import 'dart:convert';
import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../dashboard_screen.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/additional_order_models/get_additional_order_model.dart';
import '../model/send_shipping_model.dart';
import '../model/shiprocket_auth_model/service_ability_model.dart';
import '../../common_widget/button/pack_response_dialog.dart';

enum AdditionalLoadingType { orderList, packing, uploadPdf }

class AdditionalOrdersProvider extends ChangeNotifier {
  /* ------------------------------------------------------------------
   * STATE
   * ----------------------------------------------------------------*/
  bool isLoading = false;
  bool isPacking = false;

  final Set<AdditionalLoadingType> _loadingTypes = {};

  bool isLoadingType(AdditionalLoadingType type) =>
      _loadingTypes.contains(type);

  void setLoading(bool value, AdditionalLoadingType type) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "$error", isError: true);
  }

  final weightController = TextEditingController();
  final lengthController = TextEditingController();
  final breadthController = TextEditingController();
  final heightController = TextEditingController();

  List<AdditionalOrders> orders = [];

  List<AdditionalOrders> pending = [];
  List<AdditionalOrders> packed = [];
  List<AdditionalOrders> manuallyAssigned = [];
  List<AdditionalOrders> dispatched = [];
  List<AdditionalOrders> inTransit = [];
  List<AdditionalOrders> rto = [];
  List<AdditionalOrders> delivered = [];
  List<AdditionalOrders> canceled = [];
  List<AdditionalOrders> incorrectUsers = [];
  List<AdditionalOrders> incorrectPacked = [];
  List<AdditionalOrders> resendOrders = [];

  int incorrectPackedListCount = 0;
  int resendOrdersCount = 0;
  int incorrectUsersListCount = 0;
  int manuallyAssignedListCount = 0;
  int pendingListCount = 0;
  int inTransitCount = 0;
  int packedListCount = 0;
  int dispatchedListCount = 0;
  int rtoListCount = 0;
  int deliveredListCount = 0;
  int canceledListCount = 0;

  /// 🔑 Selected order (navigation + refresh safe)
  AdditionalOrders? selectedOrder;

  /* ------------------------------------------------------------------
   * INTERNAL HELPERS
   * ----------------------------------------------------------------*/
  void _setLoading(bool value, AdditionalLoadingType type) {
    if (type == AdditionalLoadingType.orderList) isLoading = value;
    if (type == AdditionalLoadingType.packing) isPacking = value;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * FETCH LIST (ONLY API CALL)
   * ----------------------------------------------------------------*/
  Future<void> getShipmentList() async {
    _setLoading(true, AdditionalLoadingType.orderList);

    try {
      final data = await NetworkService.get(GwcApi.getAdditionalOrderApiUrl,
          showResponse: false);

      final model = GetAdditionalOrderModel.fromJson(data);

      resendOrders.clear();
      incorrectPacked.clear();
      incorrectUsers.clear();
      inTransit.clear();
      orders.clear();
      pending.clear();
      manuallyAssigned.clear();
      packed.clear();
      dispatched.clear();
      rto.clear();
      delivered.clear();
      canceled.clear();

      if (data['status'] == 200) {
        orders = model.data ?? [];

        for (final order in orders) {
          final status = order.additionalOrderDetails?.status
              ?.trim()
              .toUpperCase();

          final notes = order.notes?.trim();

          final hasNotes = notes != null &&
              notes.isNotEmpty &&
              notes.toLowerCase() != 'null';

          final isNullStatus =
              status == null || status.isEmpty || status == 'NULL';

          // 1. DELIVERED – Always Delivered, ignore notes
          if (status == 'DELIVERED') {
            delivered.add(order);
            continue;
          }

          // 2. IN TRANSIT – Always In Transit, ignore notes
          if (status == 'IN TRANSIT') {
            inTransit.add(order);
            continue;
          }

          // 3. Manually Assigned
          if (hasNotes &&
              notes.toLowerCase().contains('manually assigned') &&
              (status == '1' ||
                  [
                    'NEW',
                    'PENDING',
                    'OUT FOR PICKUP',
                    'PICKUP EXCEPTION',
                    'PICKUP RESCHEDULED',
                    'PICKUP SCHEDULED',
                    'PICKUP GENERATED',
                  ].contains(status))) {
            manuallyAssigned.add(order);
            continue;
          }

          // 4. Resend Orders
          if (hasNotes &&
              notes.toLowerCase().contains('resend order')) {
            resendOrders.add(order);
            continue;
          }

          // 5. Incorrect Users / Incorrect Packed
          if (hasNotes) {
            if (isNullStatus) {
              incorrectUsers.add(order);
            } else {
              incorrectPacked.add(order);
            }
            continue;
          }

          // 6. Pending
          if (isNullStatus) {
            pending.add(order);
          }

          // 7. Packed
          else if ([
            'NEW',
            'PENDING',
            'OUT FOR PICKUP',
            'PICKUP EXCEPTION',
            'PICKUP RESCHEDULED',
            'PICKUP SCHEDULED',
            'PICKUP GENERATED',
          ].contains(status)) {
            packed.add(order);
          }

          // 8. Cancelled
          else if (status == 'CANCELLED') {
            canceled.add(order);
          }

          // 9. RTO
          else if (status.contains('RTO')) {
            rto.add(order);
          }

          // 10. Dispatched
          else {
            dispatched.add(order);
          }
        }

//         for (final order in orders) {
//           final status = order.additionalOrderDetails?.status;
//           final notes = order.notes?.trim();
//
//           if (notes != null &&
//               notes.isNotEmpty &&
//               notes.toLowerCase().contains('manually assigned') &&
//               (status == "1" ||
//                   [
//                     "NEW",
//                     "PENDING",
//                     "OUT FOR PICKUP",
//                     "PICKUP EXCEPTION",
//                     "PICKUP RESCHEDULED",
//                     "PICKUP SCHEDULED",
//                     "PICKUP GENERATED",
//                   ].contains(status))) {
//             manuallyAssigned.add(order);
//             continue;
//           }
//
//           if (notes != null &&
//               notes.isNotEmpty &&
//               notes.toLowerCase().contains('resend order')) {
//             resendOrders.add(order);
//             continue;
//           }
//
//           // 1. Delivered – highest priority
//           if (status == 'DELIVERED') {
//             delivered.add(order);
//           }
//
// // 2. In Transit – second priority
//           else if (status == 'IN TRANSIT') {
//             inTransit.add(order);
//           }
//
//           // 🔴 Incorrect users / Incorrect packed
//           // Notes exists for both tabs.
//           if (notes != null &&
//               notes.isNotEmpty &&
//               notes.toLowerCase() != "null") {
//             // ❌ Incorrect Users
//             // notes exists + status == NULL
//             if (status == "null") {
//               incorrectUsers.add(order);
//             }
//
//             // 📦 Incorrect Packed
//             // notes exists + status != NULL
//             else {
//               incorrectPacked.add(order);
//             }
//
//             // Don't add these orders to any normal status tab
//             continue;
//           }
//
//           // 🟡 Pending
//           if (status == null) {
//             pending.add(order);
//           }
//
//           // 🔵 Packed
//           else if ([
//             "NEW",
//             "PENDING",
//             "OUT FOR PICKUP",
//             "PICKUP EXCEPTION",
//             "PICKUP RESCHEDULED",
//             "PICKUP SCHEDULED",
//             "PICKUP GENERATED",
//           ].contains(status)) {
//             packed.add(order);
//           }
//
//           // 🟢 Delivered
//           else if (status == "DELIVERED") {
//             delivered.add(order);
//           }
//
//           // 🔴 Cancelled
//           else if (status == "CANCELLED") {
//             canceled.add(order);
//           }
//
//           // 🟠 RTO
//           else if (status.contains("RTO")) {
//             rto.add(order);
//           }
//
//           // 🚚 Dispatched
//           else {
//             dispatched.add(order);
//           }
//         }

        // Counts
        incorrectPackedListCount = incorrectPacked.length;
        resendOrdersCount = resendOrders.length;
        incorrectUsersListCount = incorrectUsers.length;
        inTransitCount = inTransit.length;
        pendingListCount = pending.length;
        manuallyAssignedListCount = manuallyAssigned.length;
        packedListCount = packed.length;
        dispatchedListCount = dispatched.length;
        rtoListCount = rto.length;
        deliveredListCount = delivered.length;
        canceledListCount = canceled.length;
      }
    } catch (e, st) {
      log('getShipmentList error', error: e, stackTrace: st);
    } finally {
      _setLoading(false, AdditionalLoadingType.orderList);
    }
  }

  /* ------------------------------------------------------------------
   * SELECTION + REFRESH RESTORE (🔥 MOST IMPORTANT PART)
   * ----------------------------------------------------------------*/

  /// Call when clicking list item
  void setSelectedOrder(AdditionalOrders order) {
    selectedOrder = order;

    /// Persist only ID → refresh safe
    GwcApi.preferences!
        .setString('selected_additional_order_id', order.id.toString());

    notifyListeners();
  }

  /// Called from GoRoute builder (after refresh)
  AdditionalOrders? restoreSelectedOrder() {
    final id = GwcApi.preferences!.getString('selected_additional_order_id');
    if (id == null) return null;

    try {
      return _allOrders.firstWhere(
        (e) => e.id.toString() == id,
      );
    } catch (_) {
      return null;
    }
  }

  /// Merge all lists
  List<AdditionalOrders> get _allOrders => [
        ...pending,
        ...manuallyAssigned,
        ...packed,
        ...dispatched,
        ...inTransit,
        ...rto,
        ...delivered,
        ...canceled,
        ...incorrectUsers,
        ...incorrectPacked,
        ...resendOrders,
      ];

  void removeFromPending(int id) {
    pending.removeWhere((o) => o.id == id);
    pendingListCount = pending.length;
    notifyListeners();
  }

  /* ------------------------------------------------------------------
   * ORDER SUMMARY SECTION
   * ----------------------------------------------------------------*/
  /// DAY WISE
  DateTime? _parseOrderDate(String? value) {
    if (value == null || value.isEmpty || value == "null") {
      return null;
    }

    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }

  List<DailyOrderSummary> getMonthlyOrderSummary(DateTime month) {
    final Map<String, DailyOrderSummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      final key =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final summary = grouped.putIfAbsent(
        key,
        () => DailyOrderSummary(
          date: DateTime(date.year, date.month, date.day),
        ),
      );

      summary.orderCount++;

      final amount = double.tryParse(order.totalAmount ?? '') ?? 0;
      summary.totalAmount += amount;

      for (final product in order.productDetails ?? []) {
        summary.totalQuantity += int.tryParse(product.itemQty ?? '') ?? 0;
      }
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return result;
  }

  List<MonthlyOrderSummary> getYearlyOrderSummary(int year) {
    final Map<int, MonthlyOrderSummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null || date.year != year) {
        continue;
      }

      final summary = grouped.putIfAbsent(
        date.month,
        () => MonthlyOrderSummary(
          month: DateTime(year, date.month),
        ),
      );

      summary.orderCount++;

      summary.totalAmount += double.tryParse(order.totalAmount ?? '') ?? 0;

      for (final product in order.productDetails ?? []) {
        summary.totalQuantity += int.tryParse(product.itemQty ?? '') ?? 0;
      }
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => a.month.compareTo(b.month),
    );

    return result;
  }

  List<UserOrderSummary> getMonthlyUserSummary(DateTime month) {
    final Map<String, UserOrderSummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      final mobile = order.phone?.trim() ?? '';
      final name = order.name?.trim() ?? '';

      if (mobile.isEmpty || mobile.toLowerCase() == 'null') {
        continue;
      }

      final user = grouped.putIfAbsent(
        mobile,
        () => UserOrderSummary(
          mobile: mobile,
          name: name,
        ),
      );

      // ==========================================================
      // USER TOTALS
      // ==========================================================

      user.orderCount++;

      user.totalAmount += double.tryParse(order.totalAmount ?? '') ?? 0;

      // ==========================================================
      // PRODUCT DETAILS
      // ==========================================================

      for (final product in order.productDetails ?? []) {
        final productName = (product.itemName ?? 'Unknown Product').trim();

        final qty = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        user.totalQuantity += qty;

        // Same product should be grouped together
        UserProductSummary? existingProduct;

        for (final item in user.products) {
          if (item.productName == productName) {
            existingProduct = item;
            break;
          }
        }

        if (existingProduct != null) {
          existingProduct.quantity += qty;
          existingProduct.totalAmount += price * qty;
        } else {
          user.products.add(
            UserProductSummary(
              productName: productName,
              quantity: qty,
              totalAmount: price * qty,
            ),
          );
        }
      }
    }

    final result = grouped.values.toList();

    // ==========================================================
    // HIGHEST BOUGHT USER FIRST
    // ==========================================================

    result.sort(
      (a, b) {
        final quantityCompare = b.totalQuantity.compareTo(a.totalQuantity);

        if (quantityCompare != 0) {
          return quantityCompare;
        }

        return b.totalAmount.compareTo(a.totalAmount);
      },
    );

    return result;
  }

  /// ============================================================
  /// REPEAT ORDERS
  /// ============================================================
  ///
  /// Same customer who has placed 2 or more orders.
  ///
  /// Customer identification:
  /// phone number
  ///
  /// Inside each customer:
  /// - Total orders
  /// - Total items
  /// - Total amount
  /// - Products purchased
  /// - Flavor-wise product grouping
  ///
  /// Example:
  ///
  /// John
  /// 9876543210
  /// 3 Orders | 7 Items
  ///
  /// Expanded:
  ///   Gut Health Powder       x3
  ///   Detox Capsule           x2
  ///   Healing Tea - Lemon     x2
  /// ============================================================
  /// ============================================================
  /// REPEAT ORDERS - DATE WISE
  /// ============================================================
  ///
  /// Groups:
  /// Customer
  ///   -> Order Date
  ///      -> Products
  ///
  /// Customer is identified by phone number.
  /// Only customers having 2 or more orders are returned.
  List<RepeatOrderSummary> getRepeatOrderSummary() {
    final Map<String, RepeatOrderSummary> groupedUsers = {};

    for (final order in orders) {
      final rawPhone = order.phone?.trim() ?? '';
      final rawName = order.name?.trim() ?? '';

      if (rawPhone.isEmpty || rawPhone.toLowerCase() == 'null') {
        continue;
      }

      final phone = rawPhone.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );

      if (phone.isEmpty) {
        continue;
      }

      final customerName = rawName.isEmpty || rawName.toLowerCase() == 'null'
          ? 'Unknown Customer'
          : rawName;

      final orderDate = _parseOrderDate(
        order.createdAt,
      );

      if (orderDate == null) {
        continue;
      }

      final user = groupedUsers.putIfAbsent(
        phone,
        () => RepeatOrderSummary(
          phone: rawPhone,
          name: customerName,
        ),
      );

      // ==========================================================
      // CUSTOMER TOTAL
      // ==========================================================

      user.orderCount++;

      user.totalAmount += double.tryParse(
            order.totalAmount ?? '',
          ) ??
          0;

      // ==========================================================
      // DATE GROUP
      // ==========================================================

      final dateKey = '${orderDate.year}-'
          '${orderDate.month.toString().padLeft(2, '0')}-'
          '${orderDate.day.toString().padLeft(2, '0')}';

      RepeatDateSummary? dateSummary;

      for (final item in user.dates) {
        if (item.dateKey == dateKey) {
          dateSummary = item;
          break;
        }
      }

      if (dateSummary == null) {
        dateSummary = RepeatDateSummary(
          dateKey: dateKey,
          date: DateTime(
            orderDate.year,
            orderDate.month,
            orderDate.day,
          ),
        );

        user.dates.add(dateSummary);
      }

      dateSummary.orderCount++;

      dateSummary.totalAmount += double.tryParse(
            order.totalAmount ?? '',
          ) ??
          0;

      // ==========================================================
      // PRODUCTS FOR THIS DATE
      // ==========================================================

      for (final product in order.productDetails ?? []) {
        final productName = (product.itemName ?? 'Unknown Product').trim();

        if (productName.isEmpty) {
          continue;
        }

        final flavorName = (product.flavorName ?? '').trim();

        final quantity = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        user.totalQuantity += quantity;

        dateSummary.totalQuantity += quantity;

        // --------------------------------------------------------
        // SAME PRODUCT + SAME FLAVOR
        // --------------------------------------------------------

        RepeatProductSummary? existingProduct;

        for (final existing in dateSummary.products) {
          final sameProduct = existing.productName == productName;

          final existingFlavor = (existing.flavorName ?? '').trim();

          final sameFlavor = existingFlavor == flavorName;

          if (sameProduct && sameFlavor) {
            existingProduct = existing;
            break;
          }
        }

        if (existingProduct != null) {
          existingProduct.quantity += quantity;

          existingProduct.totalAmount += price * quantity;
        } else {
          dateSummary.products.add(
            RepeatProductSummary(
              productName: productName,
              flavorName: flavorName.isEmpty ? null : flavorName,
              quantity: quantity,
              totalAmount: price * quantity,
            ),
          );
        }
      }
    }

    // ============================================================
    // ONLY REPEAT CUSTOMERS
    // ============================================================

    final repeatUsers = groupedUsers.values
        .where(
          (user) => user.orderCount >= 2,
        )
        .toList();

    // ============================================================
    // LATEST DATE FIRST
    // ============================================================

    for (final user in repeatUsers) {
      user.dates.sort(
        (a, b) => b.date.compareTo(a.date),
      );
    }

    // ============================================================
    // CUSTOMER SORT
    // ============================================================

    repeatUsers.sort(
      (a, b) {
        final orderCompare = b.orderCount.compareTo(
          a.orderCount,
        );

        if (orderCompare != 0) {
          return orderCompare;
        }

        final quantityCompare = b.totalQuantity.compareTo(
          a.totalQuantity,
        );

        if (quantityCompare != 0) {
          return quantityCompare;
        }

        return b.totalAmount.compareTo(
          a.totalAmount,
        );
      },
    );

    return repeatUsers;
  }

  /// ============================================================================
  /// REPEAT PRODUCTS
  /// ============================================================================
  ///
  /// Shows products that were purchased in 2 or more orders.
  ///
  /// Structure:
  ///
  /// Product
  ///   -> Customers
  ///        -> Date-wise orders
  ///
  /// Example:
  ///
  /// Gut Health Powder
  ///   5 Orders | 10 Items | 3 Customers
  ///
  ///   John
  ///      9876543210
  ///      06 Oct 2026 - 2 Orders - 3 Items
  ///      28 Sep 2026 - 1 Order  - 2 Items
  ///
  ///   Kumar
  ///      9876543222
  ///      04 Oct 2026 - 2 Orders - 4 Items
  /// ============================================================================
  List<RepeatProductWiseSummary> getRepeatProductSummary() {
    final Map<String, RepeatProductWiseSummary> groupedProducts = {};

    for (final order in orders) {
      final rawPhone = order.phone?.trim() ?? '';
      final rawName = order.name?.trim() ?? '';

      if (rawPhone.isEmpty || rawPhone.toLowerCase() == 'null') {
        continue;
      }

      // Normalize phone number.
      final phone = rawPhone.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );

      if (phone.isEmpty) {
        continue;
      }

      final customerName = rawName.isEmpty || rawName.toLowerCase() == 'null'
          ? 'Unknown Customer'
          : rawName;

      final orderDate = _parseOrderDate(
        order.createdAt,
      );

      if (orderDate == null) {
        continue;
      }

      // ------------------------------------------------------------------------
      // GROUP PRODUCTS INSIDE THIS ORDER FIRST
      //
      // This prevents orderCount from increasing twice if the same product
      // appears more than once inside the same order.
      // ------------------------------------------------------------------------

      final Map<String, Map<String, dynamic>> orderProducts = {};

      for (final product in order.productDetails ?? []) {
        final productName = (product.itemName ?? 'Unknown Product').trim();

        if (productName.isEmpty) {
          continue;
        }

        final flavorName = (product.flavorName ?? '').trim();

        final productKey =
            flavorName.isEmpty ? productName : '$productName|$flavorName';

        final quantity = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        if (orderProducts.containsKey(productKey)) {
          orderProducts[productKey]!['quantity'] =
              (orderProducts[productKey]!['quantity'] as int) + quantity;

          orderProducts[productKey]!['amount'] =
              (orderProducts[productKey]!['amount'] as double) +
                  (price * quantity);
        } else {
          orderProducts[productKey] = {
            'productName': productName,
            'flavorName': flavorName.isEmpty ? null : flavorName,
            'quantity': quantity,
            'amount': price * quantity,
          };
        }
      }

      // ------------------------------------------------------------------------
      // PROCESS EACH PRODUCT FROM THIS ORDER
      // ------------------------------------------------------------------------

      for (final entry in orderProducts.entries) {
        final data = entry.value;

        final productName = data['productName'] as String;

        final String? flavorName = data['flavorName'] as String?;

        final quantity = data['quantity'] as int;

        final amount = data['amount'] as double;

        final productKey = entry.key;

        // ----------------------------------------------------------------------
        // PRODUCT
        // ----------------------------------------------------------------------

        final productSummary = groupedProducts.putIfAbsent(
          productKey,
          () => RepeatProductWiseSummary(
            productName: productName,
            flavorName: flavorName,
          ),
        );

        // One product occurrence in this order = one order.
        productSummary.orderCount++;

        productSummary.totalQuantity += quantity;
        productSummary.totalAmount += amount;

        // ----------------------------------------------------------------------
        // CUSTOMER
        // ----------------------------------------------------------------------

        RepeatProductCustomerSummary? customerSummary;

        for (final customer in productSummary.customers) {
          if (customer.phone == phone) {
            customerSummary = customer;
            break;
          }
        }

        customerSummary ??= RepeatProductCustomerSummary(
          phone: rawPhone,
          name: customerName,
        );

        if (!productSummary.customers.contains(
          customerSummary,
        )) {
          productSummary.customers.add(
            customerSummary,
          );
        }

        customerSummary.orderCount++;
        customerSummary.totalQuantity += quantity;
        customerSummary.totalAmount += amount;

        // ----------------------------------------------------------------------
        // DATE
        // ----------------------------------------------------------------------

        RepeatProductDateSummary? dateSummary;

        for (final date in customerSummary.dates) {
          if (date.date.year == orderDate.year &&
              date.date.month == orderDate.month &&
              date.date.day == orderDate.day) {
            dateSummary = date;
            break;
          }
        }

        dateSummary ??= RepeatProductDateSummary(
          date: DateTime(
            orderDate.year,
            orderDate.month,
            orderDate.day,
          ),
        );

        if (!customerSummary.dates.contains(
          dateSummary,
        )) {
          customerSummary.dates.add(
            dateSummary,
          );
        }

        dateSummary.orderCount++;
        dateSummary.totalQuantity += quantity;
        dateSummary.totalAmount += amount;
      }
    }

    // --------------------------------------------------------------------------
    // ONLY REPEATED PRODUCTS
    // --------------------------------------------------------------------------

    final result = groupedProducts.values
        .where(
          (product) => product.orderCount >= 2,
        )
        .toList();

    // Latest customer dates first.
    for (final product in result) {
      for (final customer in product.customers) {
        customer.dates.sort(
          (a, b) => b.date.compareTo(a.date),
        );
      }

      // Highest repeat customers first.
      product.customers.sort(
        (a, b) {
          final orderCompare = b.orderCount.compareTo(
            a.orderCount,
          );

          if (orderCompare != 0) {
            return orderCompare;
          }

          return b.totalQuantity.compareTo(
            a.totalQuantity,
          );
        },
      );
    }

    // Highest repeated products first.
    result.sort(
      (a, b) {
        final orderCompare = b.orderCount.compareTo(
          a.orderCount,
        );

        if (orderCompare != 0) {
          return orderCompare;
        }

        final quantityCompare = b.totalQuantity.compareTo(
          a.totalQuantity,
        );

        if (quantityCompare != 0) {
          return quantityCompare;
        }

        return b.totalAmount.compareTo(
          a.totalAmount,
        );
      },
    );

    return result;
  }

  List<ItemOrderSummary> getItemSummaryForDate(DateTime selectedDate) {
    final Map<String, ItemOrderSummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != selectedDate.year ||
          date.month != selectedDate.month ||
          date.day != selectedDate.day) {
        continue;
      }

      for (final product in order.productDetails ?? []) {
        final itemName = (product.itemName ?? 'Unknown Item').trim();

        final flavorName = (product.flavorName ?? '').trim();

        final key = flavorName.isEmpty ? itemName : '$itemName|$flavorName';

        final item = grouped.putIfAbsent(
          key,
          () => ItemOrderSummary(
            itemName: itemName,
            flavorName: flavorName.isEmpty ? null : flavorName,
          ),
        );

        final quantity = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        item.quantity += quantity;

        item.totalAmount += price * quantity;
      }
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.totalAmount.compareTo(a.totalAmount),
    );

    return result;
  }

  /// PRODUCT WISE
  List<ProductOrderSummary> getMonthlyProductSummary(
    DateTime month,
  ) {
    final Map<String, ProductOrderSummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      for (final product in order.productDetails ?? []) {
        final itemName = (product.itemName ?? 'Unknown Item').trim();

        final flavorName = (product.flavorName ?? '').trim();

        final key = flavorName.isEmpty ? itemName : '$itemName|$flavorName';

        final summary = grouped.putIfAbsent(
          key,
          () => ProductOrderSummary(
            itemName: itemName,
            flavorName: flavorName.isEmpty ? null : flavorName,
          ),
        );

        final qty = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        summary.totalQuantity += qty;
        summary.totalAmount += price * qty;
      }
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.totalAmount.compareTo(a.totalAmount),
    );

    return result;
  }

  List<ProductDailySummary> getProductDailySummary(
    DateTime month,
    String itemName,
    String? flavorName,
  ) {
    final Map<String, ProductDailySummary> grouped = {};

    for (final order in orders) {
      final date = _parseOrderDate(order.createdAt);

      if (date == null) continue;

      if (date.year != month.year || date.month != month.month) {
        continue;
      }

      for (final product in order.productDetails ?? []) {
        final currentItem = (product.itemName ?? '').trim();

        final currentFlavor = (product.flavorName ?? '').trim();

        if (currentItem != itemName) continue;

        if ((flavorName ?? '') != currentFlavor) {
          continue;
        }

        final key = '${date.year}-${date.month}-${date.day}';

        final summary = grouped.putIfAbsent(
          key,
          () => ProductDailySummary(
            date: DateTime(
              date.year,
              date.month,
              date.day,
            ),
          ),
        );

        final qty = int.tryParse(product.itemQty ?? '') ?? 0;

        final price = double.tryParse(product.itemPrice ?? '') ?? 0;

        summary.quantity += qty;
        summary.totalAmount += price * qty;
      }
    }

    final result = grouped.values.toList();

    result.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    return result;
  }

  /* ------------------------------------------------------------------
   * PACK / SHIP FLOW
   * ----------------------------------------------------------------*/
  bool _isPreferredCourier(String name) {
    final n = name.toLowerCase().trim();

    return n.contains('xpressbees advantage') ||
        n.contains('amazon') ||
        n.contains('delhivery') ||
        n.contains('blue dart') ||
        n.contains('xpressbees');
  }

  String? _getCourierId(ServiceAbility? serviceAbility) {
    if (serviceAbility == null) {
      return null;
    }

    // 1. First priority: recommended courier ID
    final recommendedId =
        serviceAbility.recommendedCourierCompanyId?.toString().trim();

    if (recommendedId != null &&
        recommendedId.isNotEmpty &&
        recommendedId != 'null') {
      debugPrint("Using recommended courier ID: $recommendedId");
      return recommendedId;
    }

    // 2. Get all available courier partners
    final couriers = serviceAbility.availableCourierCompanies;

    if (couriers.isEmpty) {
      debugPrint("No available courier partners found.");
      return null;
    }

    // 3. Check couriers one by one
    for (int i = 0; i < couriers.length; i++) {
      final courier = couriers[i];

      final courierName = (courier.courierName ?? '').trim();
      final courierNameLower = courierName.toLowerCase();

      final courierId = courier.courierCompanyId?.toString().trim();

      debugPrint(
        "Checking courier [${i + 1}/${couriers.length}]: "
        "$courierName | ID: $courierId",
      );

      // 🚫 Skip AIR courier and check next partner
      if (courierNameLower.contains('air')) {
        debugPrint(
          "Skipping AIR courier: $courierName",
        );
        continue;
      }

      // 🚫 Skip if not one of our preferred couriers
      if (!_isPreferredCourier(courierName)) {
        debugPrint(
          "Skipping non-preferred courier: $courierName",
        );
        continue;
      }

      // 🚫 Skip invalid courier ID
      if (courierId == null || courierId.isEmpty || courierId == 'null') {
        debugPrint(
          "Skipping courier with invalid ID: $courierName",
        );
        continue;
      }

      // ✅ First valid preferred non-AIR courier
      debugPrint(
        "Selected courier: $courierName | ID: $courierId",
      );

      return courierId;
    }

    // ❌ Nothing suitable found
    debugPrint(
      "No eligible preferred non-AIR courier found.",
    );

    return null;
  }

  Future<void> sendStatus(
      BuildContext context, String razorpayId, String pinCode,
      {bool isDialog = false}) async {
    _setLoading(true, AdditionalLoadingType.packing);

    try {
      final response = await NetworkService.post(
        GwcApi.serviceAvailabilityApiUrl,
        {
          "pickup_postcode": "560092",
          "delivery_postcode": pinCode,
          "weight": weightController.text,
          "cod": "0",
        },
      );

      final availability = GetServiceAbilityModel.fromJson(response);

      if (availability.status != 200 || availability.data?.status != "200") {
        DialogHelper.showErrorDialog(context, "Error",
            availability.data?.message ?? "Courier not available");
        return;
      }

      // Select recommended courier or validate the first available partner
      final courierId = _getCourierId(availability.data?.data);

      if (courierId == null) {
        DialogHelper.showErrorDialog(
          context,
          "Courier Not Available",
          "No eligible courier partner found. Please check the "
              "available courier partners and try again.",
        );
        return;
      }

      debugPrint("Selected Courier ID: $courierId");

      await _pickupGenerateStatus(context, courierId, razorpayId, isDialog);
    } catch (e, st) {
      log('sendStatus error', error: e, stackTrace: st);

      DialogHelper.showErrorDialog(context, "Error", e.toString());
    } finally {
      _setLoading(false, AdditionalLoadingType.packing);
    }
  }

  Future<void> _pickupGenerateStatus(
      BuildContext context, String courierId, String id, bool isDialog) async {
    final body = {
      "weight": weightController.text,
      "length": lengthController.text,
      "breadth": breadthController.text,
      "height": heightController.text,
      "courier_id": courierId,
      "additional_razorpay_id": id,
    };

    debugPrint("🚚 Courier ID: $courierId");
    debugPrint("📦 Additional Razorpay ID: $id");

    try {
      final result = await NetworkService.post(GwcApi.packedStatusApiUrl, body);

      if (result['status'] == 200) {
        weightController.clear();
        lengthController.clear();
        breadthController.clear();
        heightController.clear();

        if (isDialog) {
          removeFromPending(int.parse(id));
          Navigator.pop(context);
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const DashboardScreen(index: 1, tapIndex: 1),
            ),
          );
        }

        final model = SendShippingStatusModel.fromJson(result);

        GwcApi().showSnackBar(context, model.data ?? '', isError: false);

        return;
      }

      GwcApi().showSnackBar(
          context, result['message'] ?? "Courier submission failed",
          isError: true);
    } catch (e, st) {
      log('_pickupGenerateStatus error', error: e, stackTrace: st);

      GwcApi().showSnackBar(context, "Courier submission failed: $e",
          isError: true);
    }
  }
  // bool _isPreferredCourier(String name) {
  //   final n = name.toLowerCase();
  //   return n.contains('xpressbees advantage') ||
  //       n.contains('amazon') ||
  //       n.contains('delhivery') ||
  //       n.contains('blue dart');
  // }
  //
  // int _courierPriority(String name) {
  //   final n = name.toLowerCase();
  //
  //   if (n.contains('xpressbees advantage')) return 1;
  //   if (n.contains('amazon')) return 2;
  //   if (n.contains('delhivery')) return 3;
  //   if (n.contains('blue dart')) return 4;
  //
  //   return 999;
  // }
  //
  // // bool _isPreferredCourier(String name) {
  // //   final n = name.toLowerCase();
  // //   return n.contains('delhivery') ||
  // //       n.contains('amazon') ||
  // //       n.contains('blue dart') ||
  // //       n.contains('ekart') ||
  // //       n.contains('dtdc');
  // // }
  // //
  // // int _courierPriority(String name) {
  // //   final n = name.toLowerCase();
  // //
  // //   if (n.contains('delhivery')) return 1;
  // //   if (n.contains('amazon')) return 2;
  // //   if (n.contains('blue dart')) return 3;
  // //   if (n.contains('ekart')) return 4;
  // //   if (n.contains('dtdc')) return 5;
  // //
  // //   return 999;
  // // }
  //
  // Future<void> sendStatus(
  //   BuildContext context,
  //   String razorpayId,
  //   String pinCode, {
  //   bool isDialog = false,
  // }) async {
  //   _setLoading(true, LoadingType.packing);
  //
  //   try {
  //     final response = await NetworkService.post(
  //       GwcApi.serviceAvailabilityApiUrl,
  //       {
  //         "pickup_postcode": "560092",
  //         "delivery_postcode": pinCode,
  //         "weight": weightController.text,
  //         "cod": "0",
  //       },
  //     );
  //
  //     final availability = GetServiceAbilityModel.fromJson(response);
  //
  //     if (availability.status != 200 || availability.data?.status != "200") {
  //       DialogHelper.showErrorDialog(
  //         context,
  //         "Error",
  //         availability.data?.message ?? "Courier not available",
  //       );
  //       return;
  //     }
  //
  //     final couriers = (availability.data?.data?.availableCourierCompanies ??
  //             [])
  //         .where((c) => _isPreferredCourier(c.courierName ?? ''))
  //         .toList()
  //       ..sort((a, b) => _courierPriority(a.courierName ?? '')
  //           .compareTo(_courierPriority(b.courierName ?? '')));
  //
  //     if (couriers.isEmpty) {
  //       DialogHelper.showErrorDialog(
  //           context, "Error", "No suitable courier found");
  //       return;
  //     }
  //
  //     await _pickupGenerateStatus(
  //       context,
  //       couriers,
  //       razorpayId,
  //       isDialog,
  //     );
  //   } catch (e, st) {
  //     log('sendStatus error', error: e, stackTrace: st);
  //     DialogHelper.showErrorDialog(context, "Error", e.toString());
  //   } finally {
  //     _setLoading(false, LoadingType.packing);
  //   }
  // }
  //
  // Future<void> _pickupGenerateStatus(
  //   BuildContext context,
  //   List<AvailableCourierCompany> couriers,
  //   String id,
  //   bool isDialog,
  // ) async {
  //   for (final c in couriers) {
  //     final body = {
  //       "weight": weightController.text,
  //       "length": lengthController.text,
  //       "breadth": breadthController.text,
  //       "height": heightController.text,
  //       "courier_id": c.courierCompanyId ?? '',
  //       "additional_razorpay_id": id,
  //     };
  //
  //     final result = await NetworkService.post(GwcApi.packedStatusApiUrl, body);
  //
  //     if (result['status'] == 200) {
  //       weightController.clear();
  //       lengthController.clear();
  //       breadthController.clear();
  //       heightController.clear();
  //
  //       if (isDialog) {
  //         removeFromPending(int.parse(id));
  //         Navigator.pop(context);
  //       } else {
  //         Navigator.of(context).pushReplacement(
  //           MaterialPageRoute(
  //             builder: (_) => const DashboardScreen(index: 1, tapIndex: 1),
  //           ),
  //         );
  //       }
  //
  //       final model = SendShippingStatusModel.fromJson(result);
  //       GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //       return;
  //     }
  //   }
  //
  //   GwcApi().showSnackBar(
  //     context,
  //     "All courier attempts failed",
  //     isError: true,
  //   );
  // }

  PlatformFile? selectedPdf;

  void setSelectedPdf(PlatformFile? file) {
    selectedPdf = file;
    notifyListeners();
  }

  void clearSelectedPdf() {
    selectedPdf = null;
    notifyListeners();
  }

  Future<void> manualAssignCustomOrder({
    required BuildContext context,
    required String orderId,
    required String awbNumber,
    required String courierPartner,
    required String notes,
    required String tabIndex,
  }) async {
    if (selectedPdf == null) {
      handleError(context, "Please select a PDF label");
      return;
    }

    final pdf = selectedPdf!;

    if (pdf.bytes == null || pdf.bytes!.isEmpty) {
      handleError(context, "Unable to read selected PDF");
      return;
    }

    setLoading(true, AdditionalLoadingType.uploadPdf);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(GwcApi.manualAssignAdditionalOrderApiUrl),
      );

      final token = NetworkService.getHeaderToken();

      if (token != null && token.trim().isNotEmpty) {
        request.headers['Authorization'] = token;
      }

      request.headers['Accept'] = 'application/json';

      // Text fields
      request.fields['order_id'] = orderId.trim();
      request.fields['awb_number'] = awbNumber.trim();
      request.fields['courier_partner'] = courierPartner.trim();
      request.fields['notes'] = notes.trim();

      // PDF label
      request.files.add(
        http.MultipartFile.fromBytes(
          'label',
          pdf.bytes!,
          filename: pdf.name,
        ),
      );

      debugPrint("======================================");
      debugPrint("MANUAL ASSIGN CUSTOM ORDER");
      debugPrint("Order ID   : $orderId");
      debugPrint("AWB Number : $awbNumber");
      debugPrint("Courier    : $courierPartner");
      debugPrint("Notes      : $notes");
      debugPrint("PDF        : ${pdf.name}");
      debugPrint("======================================");

      final streamed = await request.send().timeout(
            const Duration(seconds: 60),
          );

      final response = await http.Response.fromStream(streamed);

      debugPrint("STATUS CODE : ${response.statusCode}");
      debugPrint("RESPONSE    : ${response.body}");

      // Decode response only once
      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (e) {
        debugPrint("JSON decode error: $e");
      }

      final Map<String, dynamic>? responseData =
          decoded is Map<String, dynamic> ? decoded : null;

      final message =
          responseData?['message']?.toString() ?? "Something went wrong";

      final isSuccess =
          (response.statusCode == 200 || response.statusCode == 201) &&
              responseData?['status'] == true;

      if (!isSuccess) {
        if (context.mounted) {
          handleError(context, message);
        }
        return;
      }

      // Extract returned data safely
      final data = responseData?['data'];

      final Map<String, dynamic>? orderData =
          data is Map<String, dynamic> ? data : null;

      final labelUrl = orderData?['label_url']?.toString().trim() ?? '';
      final returnedCourier =
          orderData?['courier_partner']?.toString().trim() ?? '';

      // Clear selected PDF after successful assignment
      clearSelectedPdf();

      if (!context.mounted) return;

      // Close the assignment popup
      Navigator.of(context, rootNavigator: true).pop();

      // Show success message
      GwcApi().showSnackBar(
        context,
        message,
        isError: false,
        isTopRight: true,
      );

      // Navigate to the label page only when the URL is valid
      final parsedLabelUri = Uri.tryParse(labelUrl);

      if (labelUrl.isNotEmpty &&
          parsedLabelUri != null &&
          (parsedLabelUri.scheme == 'https' ||
              parsedLabelUri.scheme == 'http') &&
          parsedLabelUri.host.isNotEmpty) {
        if (await canLaunchUrl(Uri.parse(labelUrl))) {
          launch(labelUrl);
        } else {
          // can't launch url, there is some error
          throw "Could not launch $labelUrl";
        }

        await getShipmentList();

        // final uri = Uri(
        //   path: '/labels',
        //   queryParameters: {
        //     'label': labelUrl,
        //     'title': 'Shipping Label',
        //     'courierName': returnedCourier.isNotEmpty
        //         ? returnedCourier
        //         : courierPartner.trim(),
        //     'from': 'custom',
        //     'tabIndex': '0',
        //   },
        // ).toString();
        //
        // NavigationHelper.goReplace(context, uri);
      } else {
        debugPrint("Label URL missing or invalid: $labelUrl");
      }
    } catch (e, st) {
      log(
        'manualAssignCustomOrder error',
        error: e,
        stackTrace: st,
      );

      if (context.mounted) {
        handleError(context, "Upload failed. Please try again.");
      }
    } finally {
      setLoading(false, AdditionalLoadingType.uploadPdf);
    }
  }
}

class DailyOrderSummary {
  final DateTime date;
  int orderCount;
  double totalAmount;
  int totalQuantity;

  DailyOrderSummary({
    required this.date,
    this.orderCount = 0,
    this.totalAmount = 0,
    this.totalQuantity = 0,
  });
}

class ItemOrderSummary {
  final String itemName;
  final String? flavorName;
  int quantity;
  double totalAmount;

  ItemOrderSummary({
    required this.itemName,
    this.flavorName,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

class ProductOrderSummary {
  final String itemName;
  final String? flavorName;
  int totalQuantity;
  double totalAmount;

  ProductOrderSummary({
    required this.itemName,
    this.flavorName,
    this.totalQuantity = 0,
    this.totalAmount = 0,
  });
}

class ProductDailySummary {
  final DateTime date;
  int quantity;
  double totalAmount;

  ProductDailySummary({
    required this.date,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

class MonthlyOrderSummary {
  final DateTime month;
  int orderCount;
  int totalQuantity;
  double totalAmount;

  MonthlyOrderSummary({
    required this.month,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
  });
}

class UserOrderSummary {
  final String mobile;
  final String name;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  final List<UserProductSummary> products;

  UserOrderSummary({
    required this.mobile,
    required this.name,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
    List<UserProductSummary>? products,
  }) : products = products ?? [];
}

class UserProductSummary {
  final String productName;
  int quantity;
  double totalAmount;

  UserProductSummary({
    required this.productName,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

class RepeatOrderSummary {
  final String phone;
  final String name;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  final List<RepeatDateSummary> dates;

  RepeatOrderSummary({
    required this.phone,
    required this.name,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
    List<RepeatDateSummary>? dates,
  }) : dates = dates ?? [];
}

class RepeatDateSummary {
  final String dateKey;
  final DateTime date;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  final List<RepeatProductSummary> products;

  RepeatDateSummary({
    required this.dateKey,
    required this.date,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
    List<RepeatProductSummary>? products,
  }) : products = products ?? [];
}

class RepeatProductSummary {
  final String productName;
  final String? flavorName;

  int quantity;
  double totalAmount;

  RepeatProductSummary({
    required this.productName,
    this.flavorName,
    this.quantity = 0,
    this.totalAmount = 0,
  });
}

// ============================================================================
// REPEAT PRODUCTS
// ============================================================================

class RepeatProductWiseSummary {
  final String productName;
  final String? flavorName;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  final List<RepeatProductCustomerSummary> customers;

  RepeatProductWiseSummary({
    required this.productName,
    this.flavorName,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
    List<RepeatProductCustomerSummary>? customers,
  }) : customers = customers ?? [];
}

class RepeatProductCustomerSummary {
  final String phone;
  final String name;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  final List<RepeatProductDateSummary> dates;

  RepeatProductCustomerSummary({
    required this.phone,
    required this.name,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
    List<RepeatProductDateSummary>? dates,
  }) : dates = dates ?? [];
}

class RepeatProductDateSummary {
  final DateTime date;

  int orderCount;
  int totalQuantity;
  double totalAmount;

  RepeatProductDateSummary({
    required this.date,
    this.orderCount = 0,
    this.totalQuantity = 0,
    this.totalAmount = 0,
  });
}
