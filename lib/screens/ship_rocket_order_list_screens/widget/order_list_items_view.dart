import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_button_visibility.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/repository/ship_rocket_repository/ship_track_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../controller/model/error_model.dart';
import '../../../controller/model/shiprocket_auth_model/assign_courier_model.dart';
import '../../../controller/model/shiprocket_auth_model/pickup_generate_model.dart';
import '../../../controller/model/shiprocket_auth_model/service_ability_model.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_error_model.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../common_widget/button/button_widget.dart';
import '../order_list_item_details.dart';
import 'package:http/http.dart' as http;

class OrdersListItemsView extends StatefulWidget {
  final List<OrderList> item;
  const OrdersListItemsView({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<OrdersListItemsView> createState() => _OrdersListItemsViewState();
}

class _OrdersListItemsViewState extends State<OrdersListItemsView> {
  @override
  Widget build(BuildContext context) {

    final searchProvider = Provider.of<SearchFilterProvider<OrderList>>(context);
    List<OrderList> filteredList = widget.item.where((item) {
      final matchesSearch = item.customerName
          ?.toLowerCase()
          .contains(searchProvider.searchText.toLowerCase()) ??
          false;

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
          .format(DateFormat('dd MMM yyyy, hh:mm a').parse(item.updatedAt.toString()))
          ==
          DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);


      return matchesSearch && matchesDate;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<OrderList>(
            provider: searchProvider,
            isPending: true,
          ),
          filteredList.isNotEmpty
              ? buildList(filteredList)
              : Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Image(
                    image: const AssetImage("assets/images/Group 5295.png"),
                    height: 40.h,
                  ),
                ),
        ],
      ),
    );
  }

  buildList(List<OrderList> pendingList) {
    return ListView.builder(
      scrollDirection: Axis.vertical,
      padding: EdgeInsets.only(top: 2.h),
      physics: const ScrollPhysics(),
      shrinkWrap: true,
      itemCount: pendingList.length,
      itemBuilder: ((context, index) {
        var data = pendingList[index];
        return  buildMainView(data, pendingList);
      }),
    );
  }

  Map<String, bool> isLoadingMap = {};

  buildMainView(OrderList data, List<OrderList> pendingList) {
    DateFormat inputFormat = DateFormat("d MMM yyyy, hh:mm a");
    DateTime dateTime = inputFormat.parse(data.updatedAt.toString());

    double price = double.tryParse(data.total?.split('.').first ?? "0") ?? 0;
    bool isMismatch = !subtotalMapping.containsKey(price);
    print("weight: ${data.total}");
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ct) => OrderListItemDetails(
              item: data,
            ),
          ),
        );
      },
      child: Container(
        decoration: const BoxDecoration(color: gWhiteColor),
        child: Column(
          children: [
            Padding(padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: gWhiteColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: gGreyColor.withOpacity(0.5))),
                    child: Icon(
                      Icons.person,
                      color: gGreyColor.withOpacity(0.5),
                      size: 4.h,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              data.customerName ?? "",
                              style: AllListText().headingText(),
                            ),
                            (data.shipments?.first.weight == "0" ||
                                    data.shipments!.first.weight!.isEmpty)
                                ? Padding(
                                    padding: EdgeInsets.only(
                                        left: 0.5.w, bottom: 0.5.h),
                                    child: Icon(
                                      Icons.error_sharp,
                                      color: gSecondaryColor,
                                      size: 2.5.h,
                                    ),
                                  )
                                : const SizedBox(),
                            (isMismatch)
                                ? Padding(
                                    padding: EdgeInsets.only(
                                        left: 0.5.w, bottom: 0.5.h),
                                    child: Icon(
                                      Icons.error_sharp,
                                      color: Colors.orangeAccent,
                                      size: 2.5.h,
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                        Text(
                          "${data.customerCity ?? " "},${data.customerState ?? " "}.",
                          style: AllListText().subHeadingText(),
                        ),
                        Row(
                          children: [
                            Text(
                              "Status : ",
                              style: AllListText().otherText(),
                            ),
                            Text(
                              data.status ?? '',
                              style: AllListText().subHeadingText(),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Date : ",
                              style: AllListText().otherText(),
                            ),
                            Text(
                              "${DateFormat('dd MMM yyyy').format(dateTime).toString()}, ${DateFormat('hh : mm aa').format(dateTime).toString()}",
                              style: AllListText().subHeadingText(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  (data.shipments?.first.weight == "0" ||
                          data.shipments!.first.weight!.isEmpty ||
                          isMismatch)
                      ? const SizedBox()
                      : PackButtonVisibility(
                        child: ButtonWidget(
                            text: "Pack",
                            onPressed: isLoadingMap[data.id] == true
                                ? () {}
                                : () async {
                                    sendStatus(data, pendingList);
                                  },
                            isLoading: isLoadingMap[data.id] == true,
                            // buttonWidth:
                            //     MediaQuery.of(context).size.shortestSide < 600
                            //         ? 15.w
                            //         : 7.w,
                            radius: 8,
                          ),
                      ),
                  // Column(
                  //   children: [
                  //     Text(
                  //       DateFormat('dd MMM yyyy').format(dateTime).toString(),
                  //       style: AllListText().otherText(),
                  //     ),
                  //     Text(
                  //       DateFormat('hh : mm aa').format(dateTime).toString(),
                  //       style: AllListText().otherText(),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
            const CustomGroupDivider(isLastInGroup: false),
          ],
        ),
      ),
    );
  }

  sendStatus(OrderList item, List<OrderList> pendingList) async {
    setState(() {
      isLoadingMap[item.id.toString()] = true;
    });
    print("---------Send Status---------");

    // Map<String, dynamic> bodyParam = {
    //   "pickup_postcode": 560092,
    //   "delivery_postcode": int.parse(widget.item.customerPincode.toString()),
    //   "weight": totalWeight,
    //   "cod": false
    // };
    print("Weight : ${item.shipments?.first.weight}");
    try {
      final result = await repository.serviceAvailabilityRepo(
          int.parse(item.customerPincode.toString()),
          double.parse("${item.shipments?.first.weight}"));

      if (result.runtimeType == GetServiceAbilityModel) {
        GetServiceAbilityModel model = result as GetServiceAbilityModel;

        List<AvailableCourierCompany> availableCouriers =
            model.data?.data?.availableCourierCompanies ?? [];

        List<AvailableCourierCompany> selectedCouriers = [];

        for (var courier in availableCouriers) {
          String name = courier.courierName?.toLowerCase() ?? "";

          if (name.contains("amazon") ||
              name.contains("blue dart surface") ||
              name.contains("delhivery")) {
            selectedCouriers.add(courier);
          }
        }

        print("Selected Couriers:");
        for (var courier in selectedCouriers) {
          print("${courier.courierCompanyId} - ${courier.courierName}");
        }

        if (selectedCouriers.isNotEmpty) {
          print("Couriers : $selectedCouriers");
          await assignCourierStatus(selectedCouriers, item, pendingList);
        } else {
          setState(() {
            isLoadingMap[item.id.toString()] = false;
          });
          showErrorDialog(
              "Error",
              "No Amazon and Blue dart courier Found for this order",
              item,
              pendingList);
        }

        // // Extract courier details
        // AvailableCourierCompany? selectedCourier;
        //
        // for (var courier in availableCouriers) {
        //   if (courier.courierName.toString() == "Amazon Shipping Surface 1kg") {
        //     selectedCourier = courier;
        //     break;
        //   }
        // }
        //
        // if (selectedCourier == null) {
        //   for (var courier in availableCouriers) {
        //     if (courier.courierName.toString() == "Blue Dart Surface") {
        //       selectedCourier = courier;
        //       break;
        //     }
        //   }
        // }

        // if (selectedCourier != null) {
        //   String courierName = selectedCourier.courierName ?? '';
        //   String courierId = selectedCourier.courierCompanyId ??
        //       ''; // Assuming courier_id is an integer
        //
        //   await assignCourierStatus(courierId);
        // } else {
        //   print("No suitable courier found, skipping API call.");
        // }
      } else {
        setState(() {
          isLoadingMap[item.id.toString()] = false;
        });
        ErrorModel response = result as ErrorModel;
        // showErrorDialog("Error", response.message!);
      }
    } catch (e) {
      setState(() {
        isLoadingMap[item.id.toString()] = false;
      });
      // showErrorDialog("Error", e.toString());
    }
  }

  assignCourierStatus(List<AvailableCourierCompany> courierItems,
      OrderList item, List<OrderList> pendingList) async {
    print("---------Assign Courier Status---------");

    for (var courier in courierItems) {
      try {
        final result = await repository.assignCourierRepo(
            "${item.shipments?.first.id}", courier.courierCompanyId ?? '');

        if (result.runtimeType == AssignCourierModel) {
          AssignCourierModel model = result as AssignCourierModel;
          if (model.data?.response?.data?.awbCodeStatus == "0") {
            showErrorDialog(
                "Error",
                model.data?.response?.data?.awbAssignError ?? '',
                item,
                pendingList);
          } else {
            print("Courier assigned successfully: ${courier.courierName}");
            await pickupGenerateStatus(item, pendingList);
          }
          return; // Stop if successful
        } else {
          print("Assignment failed for: ${courier.courierName}");
          ShipRocketErrorModel model = result as ShipRocketErrorModel;
          setState(() {
            isLoadingMap[item.id.toString()] = false;
          });
          // showErrorDialog("Error", response.message!);
        }
      } catch (e) {
        print("Error assigning ${courier.courierName}: $e");
        // showErrorDialog("Error", e.toString());
      }
    }

    // If none of the couriers worked, show an error popup
    setState(() {
      isLoadingMap[item.id.toString()] = false;
    });
    // showErrorDialog(
    //     "Error", "Both Amazon and Blue Dart courier assignments failed.");
  }

  pickupGenerateStatus(OrderList item, List<OrderList> pendingList) async {
    print("---------Pickup Generate Status---------");

    Map<String, dynamic> bodyParam = {
      "shipment_id": item.shipments?.first.id,
    };
    try {
      final result =
          await repository.pickupGenerateRepo("${item.shipments?.first.id}");

      if (result.runtimeType == PickupGenerateModel) {
        PickupGenerateModel model = result as PickupGenerateModel;
        setState(() {
          isLoadingMap[item.id.toString()] = false;
        });
        showErrorDialog(
            "Success", model.data?.response?.data ?? '', item, pendingList);
      } else {
        ShipRocketErrorModel response = result as ShipRocketErrorModel;
        setState(() {
          isLoadingMap[item.id.toString()] = false;
        });
        showErrorDialog("Error", response.message ?? '', item, pendingList);
        // GwcApi().showSnackBar(context, response.message!, isError: true);
      }
    } catch (e) {
      setState(() {
        isLoadingMap[item.id.toString()] = false;
      });
      showErrorDialog("Error", e.toString(), item, pendingList);
    }
  }

  // Function to show error dialog
  void showErrorDialog(String title, String message, OrderList item,
      List<OrderList> pendingList) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: gWhiteColor,
        title: Text(
          title,
          // textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: 16.dp,
            color: gBlackColor,
          ),
        ),
        content: Text(
          message,
          // textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: 15.dp,
            color: gBlackColor,
          ),
        ),
        actions: [
          ButtonWidget(
            text: "OK",
            onPressed: () {
              if (title == "Success") {
                // Remove the item from the list
                pendingList.remove(item);

                // Call setState to refresh the UI
                setState(() {
                  // Update any necessary state here
                });
                Navigator.pop(context);

                // Navigate to the dashboard or the relevant screen
                // context.go('/dash?index=3&tapIndex=1');

                // Navigator.of(context).pushReplacement(
                //   MaterialPageRoute(
                //     builder: (context) =>
                //         const DashboardScreen(index: 2, tapIndex: 1),
                //   ),
                // );
              } else {
                Navigator.pop(context);
              }
            },
            isLoading: false,
            // buttonWidth: 15.w,
            radius: 8,
          ),
          // TextButton(
          //   onPressed: () {
          //     if (title == "Success") {
          //       Navigator.of(context).pushReplacement(
          //         MaterialPageRoute(
          //           builder: (context) =>
          //               const DashboardScreen(index: 2, tapIndex: 2),
          //         ),
          //       );
          //     } else {
          //       Navigator.pop(context);
          //     }
          //   },
          //   child: Text(
          //     "OK",
          //     style: TextStyle(
          //       fontFamily: fontBook,
          //       fontSize: 15.dp,
          //       color: gBlackColor,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  final ShipRocketRepository repository = ShipRocketRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
