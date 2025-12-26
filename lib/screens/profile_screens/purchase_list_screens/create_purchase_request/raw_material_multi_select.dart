import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../../controller/model/create_purchase_model/get_vendor_raw_material_list_model.dart';
import '../../../../controller/model/create_purchase_model/items_row_model.dart';

class SelectedMaterial {
  final VendorRawMaterial material;
  final String category;

  SelectedMaterial({required this.material, required this.category});
}

class RawMaterialMultiSelect extends StatefulWidget {
  final Map<String, List<VendorRawMaterial>> materialMap;
  final List<ItemRow> selectedItemsAlready;

  const RawMaterialMultiSelect({
    Key? key,
    required this.materialMap,
    required this.selectedItemsAlready,
  }) : super(key: key);

  @override
  State<RawMaterialMultiSelect> createState() => _RawMaterialMultiSelectState();
}

class _RawMaterialMultiSelectState extends State<RawMaterialMultiSelect> {
  final Set<VendorRawMaterial> selectedItems = {};
  final Map<VendorRawMaterial, String> selectedItemsWithCategory = {};
  String searchQuery = '';
  late final Set<String> alreadySelectedNames;

  @override
  void initState() {
    super.initState();
    alreadySelectedNames = widget.selectedItemsAlready
        .map((e) => e.selectedItem?.split(' - ').last ?? '')
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final bool isAllEmpty =
    widget.materialMap.values.every((list) => list.isEmpty);

    return Container(
      height: 80.h,
      padding: const EdgeInsets.all(16),
      child: widget.materialMap.isEmpty || isAllEmpty
          ? const Center(
        child: Text(
          "No Items",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : Column(
        children: [
          const Text('Select Materials',
              style:
              TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search material...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) =>
                setState(() => searchQuery = value.toLowerCase()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    selectedItems.clear();
                    selectedItemsWithCategory.clear();
                    widget.materialMap.forEach((category, list) {
                      for (var mat in list) {
                        if (!alreadySelectedNames
                            .contains(mat.rawMaterialName)) {
                          selectedItems.add(mat);
                          selectedItemsWithCategory[mat] = category;
                        }
                      }
                    });
                  });
                },
                icon: const Icon(Icons.select_all),
                label: const Text("Select All"),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  selectedItems.clear();
                  selectedItemsWithCategory.clear();
                }),
                icon: const Icon(Icons.deselect),
                label: const Text("Clear All"),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              children: widget.materialMap.entries.map((entry) {
                final category = entry.key;
                final materials = entry.value.where((material) {
                  final name =
                      material.rawMaterialName?.toLowerCase() ?? '';
                  return name.contains(searchQuery);
                }).toList();

                if (materials.isEmpty) return const SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      color: Colors.blue.shade100,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        category,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    ...materials.map((material) {
                      final isDisabled = alreadySelectedNames
                          .contains(material.rawMaterialName);
                      final isSelected = selectedItems.contains(material);
                      return CheckboxListTile(
                        value: isSelected,
                        title: Text(
                          material.rawMaterialName ?? '',
                          style: TextStyle(
                            color:
                            isDisabled ? Colors.grey : Colors.black,
                            decoration: isDisabled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        onChanged: isDisabled
                            ? null
                            : (checked) {
                          setState(() {
                            if (checked == true) {
                              selectedItems.add(material);
                              selectedItemsWithCategory[material] =
                                  category;
                            } else {
                              selectedItems.remove(material);
                              selectedItemsWithCategory
                                  .remove(material);
                            }
                          });
                        },
                      );
                    }),
                  ],
                );
              }).toList(),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(
              context,
              selectedItems.map((mat) {
                final category = selectedItemsWithCategory[mat] ?? '';
                return SelectedMaterial(material: mat, category: category);
              }).toList(),
            ),
            child: const Text('Add Selected'),
          )
        ],
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import '../../model/create_purchase_model/get_vendor_raw_material_list_model.dart';
// import 'create_purchase_request.dart';
//
// class RawMaterialMultiSelect extends StatefulWidget {
//   final Map<String, List<VendorRawMaterial>> materialMap;
//   final List<ItemRow> selectedItemsAlready;
//
//   const RawMaterialMultiSelect({
//     Key? key,
//     required this.materialMap,
//     required this.selectedItemsAlready,
//   }) : super(key: key);
//
//   @override
//   State<RawMaterialMultiSelect> createState() => _RawMaterialMultiSelectState();
// }
//
// class _RawMaterialMultiSelectState extends State<RawMaterialMultiSelect> {
//   final Set<VendorRawMaterial> selectedItems = {};
//   String searchQuery = '';
//   late final Set<String> alreadySelectedNames;
//
//   @override
//   void initState() {
//     super.initState();
//     alreadySelectedNames = widget.selectedItemsAlready
//         .map((e) => e.selectedItem?.split(' - ').last ?? '')
//         .toSet();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isAllEmpty =
//         widget.materialMap.values.every((list) => list.isEmpty);
//
//     return Container(
//       height: 80.h,
//       padding: const EdgeInsets.all(16),
//       child: widget.materialMap.isEmpty || isAllEmpty
//           ? const Center(
//               child: Text(
//                 "No Items",
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//             )
//           : Column(
//               children: [
//                 const Text('Select Materials',
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 12),
//                 TextField(
//                   decoration: const InputDecoration(
//                     hintText: 'Search material...',
//                     prefixIcon: Icon(Icons.search),
//                     border: OutlineInputBorder(),
//                   ),
//                   onChanged: (value) =>
//                       setState(() => searchQuery = value.toLowerCase()),
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     TextButton.icon(
//                       onPressed: () {
//                         setState(() {
//                           selectedItems.clear();
//                           widget.materialMap.forEach((category, list) {
//                             for (var mat in list) {
//                               if (!alreadySelectedNames
//                                   .contains(mat.rawMaterialName)) {
//                                 // mat.category?.categoryName = category;
//                                 selectedItems.add(mat);
//                               }
//                             }
//                           });
//                         });
//                       },
//                       icon: const Icon(Icons.select_all),
//                       label: const Text("Select All"),
//                     ),
//                     TextButton.icon(
//                       onPressed: () => setState(() => selectedItems.clear()),
//                       icon: const Icon(Icons.deselect),
//                       label: const Text("Clear All"),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 Expanded(
//                   child: ListView(
//                     children: widget.materialMap.entries.map((entry) {
//                       final category = entry.key;
//                       final materials = entry.value.where((material) {
//                         final name =
//                             material.rawMaterialName?.toLowerCase() ?? '';
//                         return name.contains(searchQuery);
//                       }).toList();
//
//                       if (materials.isEmpty) return const SizedBox();
//
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Container(
//                             color: Colors.blue.shade100,
//                             width: double.infinity,
//                             padding: const EdgeInsets.all(12),
//                             child: Text(
//                               category,
//                               style: const TextStyle(
//                                   fontWeight: FontWeight.bold, fontSize: 16),
//                             ),
//                           ),
//                           ...materials.map((material) {
//                             final isDisabled = alreadySelectedNames
//                                 .contains(material.rawMaterialName);
//                             final isSelected = selectedItems.contains(material);
//                             return CheckboxListTile(
//                               value: isSelected,
//                               title: Text(
//                                 material.rawMaterialName ?? '',
//                                 style: TextStyle(
//                                   color:
//                                       isDisabled ? Colors.grey : Colors.black,
//                                   decoration: isDisabled
//                                       ? TextDecoration.lineThrough
//                                       : null,
//                                 ),
//                               ),
//                               onChanged: isDisabled
//                                   ? null
//                                   : (checked) {
//                                       setState(() {
//                                         // material.category?.categoryName = category;
//                                         if (checked == true) {
//                                           selectedItems.add(material);
//                                         } else {
//                                           selectedItems.remove(material);
//                                         }
//                                       });
//                                     },
//                             );
//                           }),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () =>
//                       Navigator.pop(context, selectedItems.toList()),
//                   child: const Text('Add Selected'),
//                 )
//               ],
//             ),
//     );
//   }
// }
