import 'package:flutter/material.dart';

import '../../controller/model/product_models/products_model.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/product_models/get_raw_item_model.dart';

enum ProductsType { products, getRawLinks }

class ProductsProvider extends ChangeNotifier {
  final Set<ProductsType> _loadingTypes = {};

  bool isLoading(ProductsType type) => _loadingTypes.contains(type);

  void _setLoading(ProductsType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);
    notifyListeners();
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  /// --------------------------------------------------
  /// PRODUCTS
  /// --------------------------------------------------

  List<ProductsList> productsList = [];
  Map<String, List<ProductsList>> productsByCategory = {};

  List<ProductsList> get normalProducts {
    return productsList.where((product) {
      return product.isArchived?.trim() != '1';
    }).toList();
  }

  List<ProductsList> get archivedProducts {
    return productsList.where((product) {
      return product.isArchived?.trim() == '1';
    }).toList();
  }

  Future<void> fetchProducts(BuildContext context) async {
    _setLoading(ProductsType.products, true);

    try {
      final data = await NetworkService.get(GwcApi.getProductsApiUrl());

      if (data["status"] == 200) {
        final model = ProductsModel.fromJson(data);
        productsList = model.data ?? [];
        groupProductsByCategory();
      } else {
        handleError(context, data["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    }

    _setLoading(ProductsType.products, false);
  }

  void groupProductsByCategory() {
    productsByCategory.clear();

    for (var product in productsList) {
      final categoryName = product.category?.name?.trim().isNotEmpty == true
          ? product.category!.name!
          : "Others";

      productsByCategory.putIfAbsent(categoryName, () => []);
      productsByCategory[categoryName]!.add(product);
    }
  }

  /// --------------------------------------------------
  /// GET LINKED RAW ITEMS
  /// --------------------------------------------------
  List<RawItem> linkedRawItems = [];
  List<RawItem> programRawItems = [];
  List<RawItem> retailRawItems = [];

  Future<void> fetchProductsRawLink(BuildContext context, String itemId) async {
    _setLoading(ProductsType.getRawLinks, true);

    try {
      final data = await NetworkService.post(
        GwcApi.getProductsRawLinkApiUrl(itemId),
        {},
      );

      if (data["status"] == true) {
        final model = GetRawItemModel.fromJson(data);

        // clear old data before adding
        linkedRawItems.clear();
        programRawItems.clear();
        retailRawItems.clear();

        linkedRawItems = model.data ?? [];

        for (final item in linkedRawItems) {
          if (item.orderType == "2") {
            retailRawItems.add(item);
          } else {
            programRawItems.add(item);
          }
        }
      } else {
        handleError(context, data["message"] ?? "Something went wrong");
      }
    } catch (e) {
      handleError(context, "Error $e");
    }

    _setLoading(ProductsType.getRawLinks, false);
  }
}
