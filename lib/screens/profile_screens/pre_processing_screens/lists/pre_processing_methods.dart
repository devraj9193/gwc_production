import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:lottie/lottie.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';
import '../widgets/common_action_buttons.dart';
import '../widgets/common_buttons.dart';
import '../widgets/common_dialog.dart';
import '../widgets/common_search_bar.dart';
import '../widgets/common_text.dart';

class PreProcessingMethods extends StatefulWidget {
  const PreProcessingMethods({super.key});

  @override
  State<PreProcessingMethods> createState() => _PreProcessingMethodsState();
}

class _PreProcessingMethodsState extends State<PreProcessingMethods> {
  String categoryFilter = 'All Categories';
  final TextEditingController controller = TextEditingController();

  final TextEditingController nameController = TextEditingController();
  String selectedCategory = '';

  final List<String> categories = [
    'All Categories',
    'General',
    'Mixing',
    'Prep Process',
    'Thermal Processing'
  ];

  List<String> get pureCategories =>
      categories.where((c) => c != 'All Categories').toList();

  final List<Map<String, dynamic>> methods = [
    {'method': 'Blanching', 'category': 'General', 'active': true},
    {'method': 'Blend', 'category': 'Mixing', 'active': false},
    {'method': 'Coarse Powdering', 'category': 'Mixing', 'active': false},
    {'method': 'Cutting', 'category': 'Prep Process', 'active': false},
    {'method': 'Dehydration', 'category': 'Mixing', 'active': false},
    {'method': 'Fine Powdering', 'category': 'Mixing', 'active': false},
    {'method': 'Grinding', 'category': 'General', 'active': true},
    {'method': 'Milk Extraction', 'category': 'General', 'active': true},
    {'method': 'Peeling', 'category': 'Prep Process', 'active': false},
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredMethods =
        categoryFilter == 'All Categories'
            ? methods
            : methods.where((m) => m['category'] == categoryFilter).toList();

    // ✅ Step 2: Apply search filter (case insensitive)
    filteredMethods = filteredMethods
        .where((m) => m['method']
            .toString()
            .toLowerCase()
            .contains(controller.text.toLowerCase()))
        .toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width:
                  MediaQuery.of(context).size.shortestSide < 600 ? 40.w : 20.w,
              child: CommonDropdown(
                label: '',
                value: categoryFilter,
                priority: categories,
                showCheckIcon: false,
                isFullBorder: true,
                onChanged: (val) {
                  setState(() {
                    categoryFilter = val!;
                  });
                },
              ),
            ),
            CommonActionRow(
              buttons: [
                ActionButtonData(
                  icon: Icons.upload_file,
                  title: 'Upload Pre Process Excel',
                  onPressed: () {
                    // Upload action
                  },
                ),
                ActionButtonData(
                  icon: Icons.add,
                  title: 'Add Pre Process',
                  onPressed: () {
                    showAddOrEditDialog(context);
                  },
                ),
              ],
            ),
          ],
        ),
        CommonSearchBar(
          controller: controller,
          onChanged: (_) => setState(() {}),
          onClear: () => setState(controller.clear),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: filteredMethods.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final method = filteredMethods[index];
              return ListTile(
                title: CommonLabelValueText(
                  label: 'Method',
                  value: method['method'],
                ),
                subtitle: CommonLabelValueText(
                  label: 'Category',
                  value: method['category'],
                  fontSize: fontSize12,
                ),
                trailing: CommonActionIconsRow(
                  onEdit: () => showAddOrEditDialog(context,
                      isEdit: true, categoryIndex: index),
                  switchValue: method['active'],
                  onToggle: (val) => _handleToggle(context, index, val),
                  activeColor: gBlueColor,
                  inactiveColor: gGreyColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 🟢 Add/Edit Dialog
  void showAddOrEditDialog(BuildContext context,
      {bool isEdit = false, int? categoryIndex}) {
    final formKey = GlobalKey<FormState>();

    if (isEdit && categoryIndex != null) {
      final category = methods[categoryIndex];
      nameController.text = category['method'];
      selectedCategory = category['category'];
    } else {
      nameController.clear();
      selectedCategory = "";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CommonDialog(
        title: isEdit
            ? 'Edit Pre Process Category'
            : 'Create Pre Process Category',
        primaryButtonText: isEdit ? 'Update' : 'Create',
        isButtons: true,
        onPrimaryPressed: () {
          if (!formKey.currentState!.validate()) return;

          final name = nameController.text.trim();
          final desc = selectedCategory;

          setState(() {
            if (isEdit && categoryIndex != null) {
              methods[categoryIndex]['name'] = name;
              methods[categoryIndex]['category'] = desc;
            } else {
              methods.add({
                'method': name,
                'category': desc,
                'active': false,
              });
            }
          });

          Navigator.pop(context);
        },
        content: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Name",
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize13,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: nameController,
                borderType: TextFieldBorderType.full,
                hintText: "Enter Category Name",
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'category name required';
                  }
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              Text(
                "Category",
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize13,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 1.h),
              CommonDropdown(
                height: 7.h,
                label: 'select category',
                value: selectedCategory,
                priority: pureCategories,
                showCheckIcon: false,
                isFullBorder: true,
                onChanged: (val) {
                  setState(() {
                    selectedCategory = val!;
                  });
                },
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'please select category';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Handle archive/unarchive toggle with confirmation
  Future<void> _handleToggle(BuildContext context, int index, bool val) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Icon(Icons.info_outline_rounded,
            color: kNumberCircleAmber, size: 8.h),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure?',
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize16,
                  color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
                )),
            SizedBox(height: 1.h),
            Text(
              val
                  ? 'You want to archive this pre-process?'
                  : 'You want to unarchive this pre-process?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize13,
                color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              ),
            ),
          ],
        ),
        actions: [
          ButtonWidget(
            text: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
            isLoading: false,
            color: Colors.grey.shade100,
            // buttonWidth: 8.w,
            radius: 5,
            textColor: gBlackColor,
          ),
          ButtonWidget(
            text: 'OK',
            onPressed: () => Navigator.pop(context, true),
            isLoading: false,
            color: gSecondaryColor,
            // buttonWidth: 8.w,
            radius: 5,
          ),
        ],
      ),
    );

    if (proceed == true) {
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: SizedBox(
            height: 10.h,
            child: Lottie.asset("assets/lottie/loading_tick.json"),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(val ? 'Archived!' : 'Unarchived!',
                  style: TextStyle(
                    fontFamily: fontBold,
                    fontSize: fontSize16,
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
                  )),
              SizedBox(height: 1.h),
              Text(
                val
                    ? 'Pre-process has been archived successfully!'
                    : 'Pre-process has been unarchived successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize13,
                  color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                ),
              ),
            ],
          ),
          actions: [
            ButtonWidget(
              text: 'OK',
              onPressed: () => Navigator.pop(context),
              isLoading: false,
              color: gPrimaryColor,
              // buttonWidth: 6.w,
              radius: 5,
            ),
          ],
        ),
      );

      setState(() => methods[index]['active'] = val);
    }
  }
}
