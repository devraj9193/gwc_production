import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/ingredient_provider.dart';
import '../../../dashboard_screen.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/widgets.dart';
import '../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import 'lists/ingredient_list.dart';

class IngredientScreen extends StatefulWidget {
  final int tapIndex;
  const IngredientScreen({super.key, required this.tapIndex});

  @override
  State<IngredientScreen> createState() => _IngredientScreenState();
}

class _IngredientScreenState extends State<IngredientScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 1,
      vsync: this,
    );
  }

  @override
  void dispose() async {
    super.dispose();
    tabController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Padding(
          padding: EdgeInsets.only(
            left: 4.w,
            right: 4.w,
            top: 1.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildAppBar(() {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardScreen(
                          index: 5,
                          tapIndex: 0,
                        ),
                      ),
                    );
                  }),
                  ElevatedButton.icon(
                    onPressed: () {
                      addIngredientDialog(context);
                    },
                    icon: const Icon(
                      Icons.add,
                      color: gSecondaryColor,
                    ),
                    label: Text(
                      "Add Ingredient",
                      style: TextStyle(
                        color: gSecondaryColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gWhiteColor,
                      foregroundColor: gSecondaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                        side: const BorderSide(color: gSecondaryColor),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                    ),
                  )
                ],
              ),
              SizedBox(height: 1.h),
              TabBar(
                tabAlignment: TabAlignment.start,
                controller: tabController,
                labelColor: tapSelectedColor,
                unselectedLabelColor:
                    gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                isScrollable: true,
                labelPadding:
                    EdgeInsets.only(right: 5.w, top: 1.h, bottom: 1.h),
                // indicatorPadding: EdgeInsets.only(right: 25.w),
                labelStyle: TabBarText().selectedText(),
                unselectedLabelStyle: TabBarText().unSelectedText(),
                indicatorColor: tapIndicatorColor,
                tabs: [
                  buildTapCount('Ingredient List', 0),
                ],
              ),
              const CommonDivider(verticalMargin: 0),
              Expanded(
                child: (isLoading)
                    ? Center(
                        child: buildCircularIndicator(),
                      )
                    : TabBarView(
                        controller: tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: const [
                          IngredientList(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void addIngredientDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    String? selectedRawItem;
    String? selectedPPItem;
    String? selectedPO;

    final Map<String, List<String>> ppItemMap = {
    'Item1': ['PP1', 'PP2'],
    'Item2': ['PP3', 'PP4'],
    };

    final Map<String, List<String>> poMap = {
    'Item1': ['PO1', 'PO2'],
    'Item2': ['PO3', 'PO4'],
    };

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateDialogState) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // 🔹 Reduced radius
            ),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Create Ingredient',
                            style: TextStyle(
                              fontSize: fontSize15,
                              fontFamily: fontMedium,
                              color: gBlackColor,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Form(
                        key: formKey,
                        child:Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Select Raw Item",
                                    isRequired: true),
                                CommonDropdown(
                                  label: 'Select Raw Item',
                                  isFullBorder: true,
                                  value: selectedRawItem, showCheckIcon: false,
                                  priority: const ['Item1', 'Item2'],
                                  onChanged: (value) {
                                    updateDialogState(() {
                                      selectedRawItem = value;
                                    });
                                  },
                                  validator: (val) {
                                    if (val == null ||
                                        val.trim().isEmpty) {
                                      return 'Please Select a Raw Item';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Select PP Item",
                                    isRequired: true),
                                CommonDropdown(
                                  label: 'Select PP Item',
                                  isFullBorder: true,
                                  value: selectedPPItem, showCheckIcon: false,
                                  priority: selectedRawItem != null
                                      ? (ppItemMap[selectedRawItem] ?? [])
                                      : [],
                                  onChanged: (value) {
                                    updateDialogState(() {
                                      selectedPPItem = value;
                                    });
                                  },
                                  validator: (val) {
                                    if (val == null ||
                                        val.trim().isEmpty) {
                                      return 'Please Select a PP Item';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabel("Select PO",
                                    isRequired: true),
                                CommonDropdown(
                                  label: 'Select PO',
                                  isFullBorder: true,
                                  value: selectedPO, showCheckIcon: false,
                                  priority: selectedRawItem != null
                                      ? (poMap[selectedRawItem] ?? [])
                                      : [],
                                  onChanged: (value) {
                                    updateDialogState(() {
                                      selectedPO = value;
                                    });
                                  },
                                  validator: (val) {
                                    if (val == null ||
                                        val.trim().isEmpty) {
                                      return 'Please Select a PO';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ButtonWidget(
                          text: 'Add',
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              context.read<IngredientProvider>().addIngredient(
                                rawMaterial: selectedRawItem!,
                                ppItem: selectedPPItem!,
                                poId: selectedPO!,
                              );
                              Navigator.pop(context);
                            }
                          },
                          isLoading: false,
                          // buttonWidth: 6.w,
                          radius: 2,
                          color: gBlueColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildLabel(String text,
      {bool isRequired = false,
        Color clr = gBlackColor,
        double wid = 0,
        double height = 10}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height, horizontal: wid),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: clr,
            fontFamily: fontMedium,
            fontSize: fontSize13,
          ),
          children: isRequired
              ? [
            const TextSpan(
              text: ' *',
              style: TextStyle(color: gSecondaryColor),
            )
          ]
              : [],
        ),
      ),
    );
  }
}
