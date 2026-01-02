import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:lottie/lottie.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../widgets/common_action_buttons.dart';
import '../widgets/common_buttons.dart';
import '../widgets/common_dialog.dart';
import '../widgets/common_search_bar.dart';
import '../widgets/common_text.dart';

class PreProcessedItems extends StatefulWidget {
  const PreProcessedItems({super.key});

  @override
  State<PreProcessedItems> createState() => _PreProcessedItemsState();
}

class _PreProcessedItemsState extends State<PreProcessedItems> {
  String rawMaterialFilter = 'All Raw Materials';
  final TextEditingController controller = TextEditingController();

  final List<String> rawMaterials = [
    'All Raw Materials',
    'Whole Barley',
    'Barnyard',
    'Beans',
    'Tomato',
    'Boiled Rice'
  ];

  final List<Map<String, dynamic>> items = [
    {
      'item': 'Barley Fine Powder',
      'raw': 'Whole Barley',
      'active': false,
      'methods': [
        {'method': 'Washing', 'mandatory': 'Yes'},
        {'method': 'Soaking', 'mandatory': 'Yes'},
        {'method': 'Grinding', 'mandatory': 'Yes'},
        {'method': 'Milk Extraction', 'mandatory': 'Yes'},
        {'method': 'Dehydration', 'mandatory': 'Yes'},
        {'method': 'Powdering', 'mandatory': 'Yes'},
      ],
    },
    {
      'item': 'Barley Milk Powder',
      'raw': 'Whole Barley',
      'active': false,
      'methods': [
        {'method': 'Washing', 'mandatory': 'Yes'},
        {'method': 'Grinding', 'mandatory': 'Yes'},
        {'method': 'Dehydration', 'mandatory': 'Yes'},
      ],
    },
    {
      'item': 'Beans Coarse',
      'raw': 'Beans',
      'active': false,
      'methods': [
        {'method': 'Cleaning', 'mandatory': 'Yes'},
        {'method': 'Cutting', 'mandatory': 'Yes'},
        {'method': 'Powdering', 'mandatory': 'Yes'},
      ],
    },
    {
      'item': 'Blanched Tomato',
      'raw': 'Tomato',
      'active': false,
      'methods': [
        {'method': 'Washing', 'mandatory': 'Yes'},
        {'method': 'Blanching', 'mandatory': 'Yes'},
        {'method': 'Peeling', 'mandatory': 'Yes'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredItems =
        rawMaterialFilter == 'All Raw Materials'
            ? items
            : items.where((item) => item['raw'] == rawMaterialFilter).toList();

    // ✅ Step 2: Apply search filter (case insensitive)
    filteredItems = filteredItems
        .where((m) => m['item']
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
                value: rawMaterialFilter,
                priority: rawMaterials,
                showCheckIcon: false,
                isFullBorder: true,
                onChanged: (val) {
                  setState(() {
                    rawMaterialFilter = val!;
                  });
                },
              ),
            ),
            CommonActionRow(
              buttons: [
                ActionButtonData(
                  icon: Icons.upload_file,
                  title: 'Upload Raw PP Item Excel',
                  onPressed: () {
                    // Upload action
                  },
                ),
                ActionButtonData(
                  icon: Icons.add,
                  title: 'Add Raw PP Item',
                  onPressed: () {
                    showAddOrEditPPItemDialog(context);
                  },
                ),
              ],
            ),
          ],
        ),
        CommonSearchBar(
          controller: controller,
          onChanged: (value) => setState(() {}),
          onClear: () {
            setState(() {
              controller.clear();
            });
          },
        ),
        Expanded(
          child: ListView.separated(
            itemCount: filteredItems.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final method = filteredItems[index];
              return ListTile(
                title: CommonLabelValueText(
                  label: 'Item Pre Process',
                  value: method['item'],
                ),
                subtitle: CommonLabelValueText(
                  label: 'Raw Material',
                  value: method['raw'],
                  fontSize: fontSize12,
                ),
                trailing: CommonActionIconsRow(
                  onEdit: () {
                    showAddOrEditPPItemDialog(context, existingItem: method);
                  },
                  onView: () {
                    showViewMaterialsDialog(context, method);
                  },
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

  void showAddOrEditPPItemDialog(BuildContext context,
      {Map<String, dynamic>? existingItem}) {
    final isEdit = existingItem != null;
    final TextEditingController itemNameController = TextEditingController(
      text: existingItem?['item'] ?? '',
    );

    String selectedRawMaterial =
        existingItem?['raw'] ?? 'Select Raw Material';

    List<Map<String, dynamic>> steps =
    existingItem?['methods'] != null && existingItem!['methods'].isNotEmpty
        ? List<Map<String, dynamic>>.from(existingItem['methods'])
        : [
      {'method': 'Select Preprocess Item', 'mandatory': 'Yes'}
    ];

    final List<String> availableSteps = [
      'Select Preprocess Item',
      'Washing',
      'Soaking',
      'Grinding',
      'Milk Extraction',
      'Dehydration',
      'Powdering',
      'Blanching',
      'Cutting',
      'Peeling',
    ];

    final List<String> rawOptions = [
      'Select Raw Material',
      'Whole Barley',
      'Barnyard',
      'Beans',
      'Tomato',
      'Boiled Rice',
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateDialogState) => Dialog(
            insetPadding: const EdgeInsets.all(30),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'Edit PP Item' : 'Create PP Item',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),

                    // Item + Raw Material
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('PP Item Name'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: itemNameController,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText: 'Enter item name',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Raw Material'),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: rawOptions.contains(selectedRawMaterial)
                                    ? selectedRawMaterial
                                    : 'Select Raw Material',
                                items: rawOptions
                                    .map((raw) => DropdownMenuItem(
                                  value: raw,
                                  child: Text(raw),
                                ))
                                    .toList(),
                                onChanged: (val) {
                                  updateDialogState(
                                          () => selectedRawMaterial = val!);
                                },
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Steps header
                    const Text('PP Steps Configuration',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    Container(
                      color: gBlueColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 8),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              flex: 4,
                              child: Text('PP Steps',
                                  style: TextStyle(color: Colors.white))),
                          Expanded(
                              flex: 3,
                              child: Text('Is Mandatory?',
                                  style: TextStyle(color: Colors.white))),
                          Expanded(
                              flex: 2,
                              child: Center(
                                  child: Text('Action',
                                      style: TextStyle(color: Colors.white)))),
                        ],
                      ),
                    ),

                    // Steps list
                    Column(
                      children: List.generate(steps.length, (index) {
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            color: index.isEven
                                ? Colors.grey.shade100
                                : Colors.white,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: DropdownButtonFormField<String>(
                                  value: availableSteps.contains(
                                      steps[index]['method'])
                                      ? steps[index]['method']
                                      : 'Select Preprocess Item',
                                  items: availableSteps
                                      .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ))
                                      .toList(),
                                  onChanged: (val) {
                                    updateDialogState(() =>
                                    steps[index]['method'] = val!);
                                  },
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<String>(
                                  value: steps[index]['mandatory'] ?? 'Yes',
                                  items: ['Yes', 'No']
                                      .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ))
                                      .toList(),
                                  onChanged: (val) {
                                    updateDialogState(() =>
                                    steps[index]['mandatory'] = val!);
                                  },
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.add,
                                          color: Colors.green),
                                      onPressed: () {
                                        updateDialogState(() {
                                          steps.add({
                                            'method': 'Select Preprocess Item',
                                            'mandatory': 'Yes'
                                          });
                                        });
                                      },
                                    ),
                                    if (steps.length > 1)
                                      IconButton(
                                        icon: const Icon(Icons.remove,
                                            color: Colors.red),
                                        onPressed: () {
                                          updateDialogState(
                                                  () => steps.removeAt(index));
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: gBlueColor),
                        onPressed: () {
                          if (itemNameController.text.trim().isEmpty ||
                              selectedRawMaterial == 'Select Raw Material') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                  Text('Please fill all required fields')),
                            );
                            return;
                          }

                          final newItem = {
                            'item': itemNameController.text.trim(),
                            'raw': selectedRawMaterial,
                            'methods': steps,
                            'active': false,
                          };

                          setState(() {
                            if (isEdit) {
                              final index = items.indexOf(existingItem);
                              items[index] = newItem;
                            } else {
                              items.add(newItem);
                            }
                          });

                          Navigator.pop(context);
                        },
                        child: Text(isEdit ? 'Update' : 'Submit',style: TextStyle(color: gWhiteColor),),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // 👁 View Materials Dialog
  void showViewMaterialsDialog(BuildContext context, Map<String, dynamic> item) {
    final List materials = item['methods'] ?? [];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CommonDialog(
        title: 'Method Items',
        content: materials.isEmpty
            ? const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No Method Items available.'),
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
                                label: Text('Method'),
                              ),
                              DataColumn(
                                label: Text('Mandatory'),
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
                                      materials[i]['method'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      materials[i]['mandatory'],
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
                  ? 'You want to archive this pre-processed item?'
                  : 'You want to unarchive this pre-processed item?',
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
                    ? 'Pre-processed item has been archived successfully!'
                    : 'Pre-processed item has been unarchived successfully!',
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

      setState(() => items[index]['active'] = val);
    }
  }
}
