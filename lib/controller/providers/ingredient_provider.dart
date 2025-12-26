import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../model/shiprocket_auth_model/wallet_balance_model.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';

class Ingredient {
  final String rawMaterialName;
  final String rawPPItem;
  final String poId;
  final String batchNo;
  final int inputWeight;
  final double outputWeight;
  final String status;
  final String updatedAt;
  final List<Map<String, dynamic>> steps; // 👈 Added this

  Ingredient({
    required this.rawMaterialName,
    required this.rawPPItem,
    required this.poId,
    required this.batchNo,
    required this.inputWeight,
    required this.outputWeight,
    required this.status,
    required this.updatedAt,
    required this.steps,
  });
}

enum LoadingType { getIngredients }

class IngredientProvider extends ChangeNotifier {
  final List<Ingredient> _ingredients = [
    Ingredient(
      rawMaterialName: 'Tomato',
      rawPPItem: 'Tomato Powder',
      poId: 'FEM25P00003',
      batchNo: '',
      inputWeight: 10,
      outputWeight: 8,
      status: 'Completed',
      updatedAt: '19 Apr 2025, 07:57 PM',
      steps: [
        {
          'title': 'step-1 - Powdering',
          'equipment used': 'Mixer',
          'input weight': '20',
          'output weight': '10',
        },
        {
          'title': 'step-2 - Peeling',
          'time taken': '30',
          'input weight': '20',
          'output weight': '10',
          'wastage': '-',
          'equipment used': 'Peeler',
        },
        {
          'title': 'step-3 - Peeling & Cutting',
        },
      ],
    ),
    Ingredient(
      rawMaterialName: 'Carrot',
      rawPPItem: 'Carrot Powder',
      poId: 'FEM25P00005',
      batchNo: '',
      inputWeight: 0,
      outputWeight: 0,
      status: 'Completed',
      updatedAt: '22 Apr 2025, 06:00 PM',
      steps: [
        {
          'title': 'step-1 - Washing',
          'equipment used': 'Washer',
          'input weight': '15',
          'output weight': '14',
        },
        {
          'title': 'step-2 - Cutting',
          'equipment used': 'Cutter',
          'input weight': '14',
          'output weight': '13',
        },
      ],
    ),
  ];

  List<Ingredient> get ingredients => _ingredients;

  void addIngredient({
    required String rawMaterial,
    required String ppItem,
    required String poId,
  }) {
    final newIngredient = Ingredient(
      rawMaterialName: rawMaterial,
      rawPPItem: ppItem,
      poId: poId,
      batchNo: '',
      inputWeight: 0,
      outputWeight: 0,
      status: 'Pending',
      updatedAt: DateTime.now().toString().substring(0, 16),
      steps: [],
    );
    _ingredients.add(newIngredient);
    notifyListeners();
  }

  WalletBalanceModel? walletBalanceModel;
  bool isIngredientLoading = false;

  Future<void> fetchIngredients() async {
    _setLoading(true, LoadingType.getIngredients);

    try {
      final result = await NetworkService.post(
        GwcApi.walletBalanceApiUrl,
        {},
      );
      walletBalanceModel = WalletBalanceModel.fromJson(result);
    } catch (e) {
      debugPrint("Error fetching wallet balance: $e");
    } finally {
      _setLoading(false, LoadingType.getIngredients);
    }
  }

  void _setLoading(bool value, LoadingType type) {
    if (type == LoadingType.getIngredients) isIngredientLoading = value;
    notifyListeners();
  }
}
