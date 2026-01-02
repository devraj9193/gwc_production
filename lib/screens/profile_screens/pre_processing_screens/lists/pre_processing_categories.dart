import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:lottie/lottie.dart';

import '../../../../utils/responsive_helper.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';
import '../widgets/common_action_buttons.dart';
import '../widgets/common_buttons.dart';
import '../widgets/common_dialog.dart';
import '../widgets/common_search_bar.dart';
import '../widgets/common_text.dart';

class PreProcessingCategories extends StatefulWidget {
  const PreProcessingCategories({super.key});

  @override
  State<PreProcessingCategories> createState() =>
      _PreProcessingCategoriesState();
}

class _PreProcessingCategoriesState extends State<PreProcessingCategories> {
  final List<Map<String, dynamic>> categories = [
    {
      'name': 'General',
      'description': 'Test',
      'materials': ['Salt', 'Water', 'Lemon', 'Pepper']
    },
    {'name': 'Mixing', 'description': '', 'materials': []},
    {'name': 'Prep Process', 'description': '', 'materials': []},
    {'name': 'Thermal Processing', 'description': '', 'materials': []},
  ];

  late List<bool> switchStates;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    switchStates = List.generate(categories.length, (_) => false);
  }

  final TextEditingController categoryNameController = TextEditingController();
  final TextEditingController categoryDescriptionController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final filteredCategories = categories
        .asMap()
        .entries
        .where((entry) => entry.value['name']
            .toString()
            .toLowerCase()
            .contains(searchController.text.toLowerCase()))
        .toList();

    return Column(
      children: [
        // ✅ Top action buttons row
        CommonActionRow(
          buttons: [
            ActionButtonData(
              icon: Icons.upload_file,
              title: 'Upload Pre Process Categories Excel',
              onPressed: () {},
            ),
            ActionButtonData(
              icon: Icons.add,
              title: 'Add New Pre Process Category',
              onPressed: () {
                showAddOrEditDialog(context);
              },
            ),
          ],
        ),
        CommonSearchBar(
          controller: searchController,
          onChanged: (value) => setState(() {}),
          onClear: () {
            setState(() {
              searchController.clear();
            });
          },
          width: responsive.isMobile ? 30: 20,
        ),
        // ✅ Category list
        Expanded(
          child: ListView.separated(
              itemCount: filteredCategories.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, filteredIndex) {
                final entry = filteredCategories[filteredIndex];
                final index = entry.key;
                final category = entry.value;
                final isOn = switchStates[index];

                return ListTile(
                  title: CommonLabelValueText(
                    label: 'Name',
                    value: category['name'],
                  ),
                  subtitle: category['description'] != ''
                      ? CommonLabelValueText(
                          label: 'Description',
                          value: category['description'],
                          fontSize: fontSize12,
                        )
                      : null,
                  trailing: CommonActionIconsRow(
                    onEdit: () {
                      showAddOrEditDialog(context,
                          isEdit: true, categoryIndex: index);
                    },
                    onView: () {
                      showViewMaterialsDialog(context, index);
                    },
                    switchValue: isOn,
                    onToggle: (val) async {
                      final proceed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Icon(
                            Icons.info_outline_rounded,
                            color: kNumberCircleAmber,
                            size: 10.h,
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: Text(
                                  'Are you sure?',
                                  style: TextStyle(
                                    fontFamily: fontBold,
                                    fontSize: fontSize16,
                                    color: gBlackColor.withAlpha(
                                        AlphaHelper.fromOpacity(0.8)),
                                  ),
                                ),
                              ),
                              Text(
                                val
                                    ? 'You want to archive this pre-process category?'
                                    : 'You want to unarchive this pre-process category?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: fontMedium,
                                  fontSize: fontSize13,
                                  color: gBlackColor
                                      .withAlpha(AlphaHelper.fromOpacity(0.5)),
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
                                Padding(
                                  padding: EdgeInsets.only(bottom: 2.h),
                                  child: Text(
                                    val
                                        ? 'Archived!'
                                        : 'Unarchived!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: fontBold,
                                      fontSize: fontSize16,
                                      color: gBlackColor.withAlpha(
                                          AlphaHelper.fromOpacity(0.8)),
                                    ),
                                  ),
                                ),
                                Text(
                                  val
                                      ? 'Pre process category has been archived successfully!'
                                      : 'Pre process category has been unarchived successfully!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize13,
                                    color: gBlackColor
                                        .withAlpha(AlphaHelper.fromOpacity(0.5)),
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

                        setState(() {
                          switchStates[index] = val;
                        });
                      }
                    },
                    activeColor: gBlueColor,
                    inactiveColor: gGreyColor,
                  ),
                );
              }),
        ),
      ],
    );
  }

  // 🟢 Add/Edit Dialog
  void showAddOrEditDialog(BuildContext context,
      {bool isEdit = false, int? categoryIndex}) {
    final formKey = GlobalKey<FormState>();

    if (isEdit && categoryIndex != null) {
      final category = categories[categoryIndex];
      categoryNameController.text = category['name'];
      categoryDescriptionController.text = category['description'];
    } else {
      categoryNameController.clear();
      categoryDescriptionController.clear();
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

          final name = categoryNameController.text.trim();
          final desc = categoryDescriptionController.text.trim();

          setState(() {
            if (isEdit && categoryIndex != null) {
              categories[categoryIndex]['name'] = name;
              categories[categoryIndex]['description'] = desc;
            } else {
              categories.add({
                'name': name,
                'description': desc,
                'materials': [],
              });
              switchStates.add(false);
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
                controller: categoryNameController,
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
                "Description",
                style: TextStyle(
                  fontFamily: fontMedium,
                  fontSize: fontSize13,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: categoryDescriptionController,
                borderType: TextFieldBorderType.full,
                hintText: "Enter Category Description...",
                maxLength: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 👁 View Materials Dialog
  void showViewMaterialsDialog(BuildContext context, int index) {
    final category = categories[index];
    final List<String> materials =
        List<String>.from(category['materials'] ?? []);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CommonDialog(
        title: 'Raw Materials For ${category['name']}',
        content: materials.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No raw materials available.'),
              )
            : Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9, // full width
                  margin: const EdgeInsets.all(12),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Scrollbar(
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: SizedBox(
                              // 👇 fixes overflow by limiting height
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: DataTable(
                                  columnSpacing: 40,
                                  headingRowColor:
                                      WidgetStateProperty.all(gWhiteColor),
                                  headingTextStyle: TextStyle(
                                    color: gBlackColor,
                                    fontFamily: fontMedium,
                                    fontSize: fontSize15,
                                  ),
                                  border: TableBorder.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                  columns: const [
                                    DataColumn(
                                      label: Text('#'),
                                    ),
                                    DataColumn(
                                      label: Text('Method'),
                                    ),
                                  ],
                                  rows: List.generate(materials.length, (i) {
                                    final bgColor = i.isEven
                                        ? Colors.grey.shade100
                                        : Colors.white;
                                    return DataRow(
                                      color: WidgetStateProperty.all(bgColor),
                                      cells: [
                                        DataCell(
                                          Text(
                                            '${i + 1}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            materials[i],
                                            style:
                                                const TextStyle(fontSize: 15),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}
