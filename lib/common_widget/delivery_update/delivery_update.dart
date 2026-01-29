import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart';

import '../../../controller/repository/delivery_update_repo/delivery_update_repo.dart';
import '../../../controller/repository/ship_rocket_repository/ship_track_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../controller/services/ship_rocket_service/ship_track_service.dart';
import '../../../controller/model/delivery_update_model/send_delivery_update_model.dart';
import '../../../controller/model/error_model.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_order_details_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/widgets.dart';
import '../../../dashboard_screen.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../utils/navigation_helper.dart';

class DeliveryUpdate extends StatefulWidget {
  final String? userName;
  final String? userId;
  final List<Orders>? label;
  final String? address;
  final String? addressNo;
  const DeliveryUpdate({
    Key? key,
    this.userName,
    this.label,
    this.address,
    this.addressNo,
    this.userId,
  }) : super(key: key);

  @override
  State<DeliveryUpdate> createState() => _DeliveryUpdateState();
}

class _DeliveryUpdateState extends State<DeliveryUpdate> {
  TextEditingController pickUpPersonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getOrderDetailsList();
  }

  bool isLoading = false;

  late final ShipRocketService shipRocketService =
      ShipRocketService(shipRocketRepository: repository);

  OrderDetails? orderDetails;

  String? mainFestId,
      courierName,
      totalShipments,
      awbNumber,
      customerAddress,
      customerName,
      customerPhone,
      pickUpDate,
      pickUpTime;
  List<Product> productsList = [];

  getOrderDetailsList() async {
    setState(() {
      isLoading = true;
    });
    final result = await shipRocketService
        .getShipRocketOrderDetailsService(widget.label![0].orderId.toString());
    print("result: $result");

    if (result.runtimeType == ShipRocketOrderDetailsModel) {
      print("Ticket List");
      ShipRocketOrderDetailsModel model = result as ShipRocketOrderDetailsModel;

      setState(() {
        orderDetails = model.data;

        productsList = model.data.data.products;

        mainFestId = model.data.data.shipments.manifestId;
        courierName = model.data.data.shipments.courier;
        totalShipments = model.data.data.shipments.quantity.toString();
        awbNumber = model.data.data.shipments.awb;
        customerAddress =
            "${model.data.data.others.billingAddress} ${model.data.data.others.billingAddress2}";
        customerName = model.data.data.others.billingName;
        customerPhone = model.data.data.others.billingPhone;
        pickUpDate = DateFormat("dd-MM-yyyy").format(DateTime.now());
        pickUpTime = DateFormat("HH:mm").format(DateTime.now());
      });
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
      setState(() {
        isLoading = false;
      });
    }
    setState(() {
      isLoading = false;
    });
    print(result);
  }

  final ShipRocketRepository repository = ShipRocketRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: buildAppBar(() {
                NavigationHelper.goBack(
                  context,
                  fallback: '/shipping-details',
                );
              },),
            ),
            SizedBox(height: 1.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: SelectableText(
                "Delivery Update",
                style: ProfileScreenText().headingText(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: isLoading
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 30.h),
                        child: buildCircularIndicator(),
                      )
                    : buildGwcMainFest(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  buildGwcMainFest() {
    GlobalKey<SfSignaturePadState> signaturePadKey = GlobalKey();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.maxFinite,
          margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
          padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
          decoration: BoxDecoration(
            color: gWhiteColor,
            border: Border.all(color: gBlackColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 4.h,
                    child: const Image(
                      image: AssetImage("assets/images/Gut wellness logo.png"),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          SelectableText(
                            "Fembuddy Manifest",
                            style: TextStyle(
                              fontFamily: fontMedium,
                              color: newBlackColor,
                              fontSize: fontSize12,
                            ),
                          ),
                          SelectableText(
                            "Generated on: ${DateFormat("MMM dd, yyyy").format(DateTime.now())}, ${DateFormat("hh:mm a").format(DateTime.now())}",
                            style: TextStyle(
                              fontFamily: fontBook,
                              color: newBlackColor,
                              fontSize: fontSize09,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  profileTiles("Seller : ", 'Fembuddy Private Limited'),
                  profileTiles(
                    "Manifest ID : ",
                    mainFestId ?? '',
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  profileTiles("Courier : ", courierName ?? ''),
                  profileTiles(
                    "Total shipments to dispatch : ",
                    totalShipments ?? '',
                  ),
                ],
              ),
              Container(
                height: 1,
                width: double.maxFinite,
                margin: EdgeInsets.only(top: 2.h, bottom: 1.h),
                decoration: const BoxDecoration(
                  color: gBlackColor,
                ),
              ),
              SizedBox(
                width: double.maxFinite,
                child: DataTable(
                  headingTextStyle: AllListText().otherText(),
                  headingRowHeight: 4.h,
                  dataRowMinHeight: 4.h,
                  // horizontalMargin: 7.w,
                  border: const TableBorder(
                    horizontalInside: BorderSide(
                      color: gBlackColor,
                    ),
                  ),
                  columns: const [
                    DataColumn(label: SelectableText('S.no')),
                    DataColumn(label: SelectableText('Order no')),
                    DataColumn(label: SelectableText('Awb no')),
                    DataColumn(label: SelectableText('Contents')),
                    // DataColumn(label: SelectableText('')),
                  ],
                  rows: List.generate(productsList.length, (index) {
                    return DataRow(
                      cells: [
                        DataCell(
                          SelectableText(
                            "${index + 1}",
                            style: AllListText().otherText(),
                          ),
                        ),
                        DataCell(
                          SelectableText(
                            "${productsList[index].orderId}",
                            maxLines: 3,
                            textAlign: TextAlign.start,
                            style: AllListText().otherText(),
                          ),
                          placeholder: true,
                        ),
                        DataCell(
                          SelectableText(
                            awbNumber ?? '',
                            style: AllListText().otherText(),
                          ),
                        ),
                        DataCell(
                          SelectableText(
                            productsList[index].description ?? '',
                            maxLines: 3,
                            textAlign: TextAlign.start,
                            style: AllListText().otherText(),
                          ),
                          placeholder: true,
                        ),
                        // DataCell(
                        //   SelectableText(
                        //     "",
                        //     maxLines: 3,
                        //     textAlign: TextAlign.start,
                        //     overflow: TextOverflow.ellipsis,
                        //     style: AllListText().otherText(),
                        //   ),
                        //   placeholder: true,
                        // ),
                      ],
                    );
                  }),
                ),
              ),
              Container(
                height: 1,
                width: double.maxFinite,
                margin: EdgeInsets.only(top: 0.h, bottom: 3.h),
                decoration: const BoxDecoration(
                  color: gBlackColor,
                ),
              ),
              buildDotLine(),
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  child: SelectableText(
                    "To Be Filled By $courierName Logistics Executive",
                    style: TextStyle(
                      fontFamily: fontBold,
                      color: newBlackColor,
                      fontSize: fontSize13,
                    ),
                  ),
                ),
              ),
              buildDotLine(),
              Padding(
                padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 1.h),
                child: buildTextField(
                    "Customer Address : ", customerAddress ?? ''),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: buildTextField(
                          "Customer Name : ", customerName ?? ''),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: buildTextField(
                          "Customer Phone : ", customerPhone ?? ''),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child:
                          buildTextField("Pick Up Date : ", pickUpDate ?? ''),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child:
                          buildTextField("Pick Up Time : ", pickUpTime ?? ''),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 1.h),
              buildLabelTextField("PickUp Person ", isMandatory: true),
              Container(
                height: 7.h,
                margin: EdgeInsets.only(top: 1.5.h, bottom: 2.5.h),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      offset: const Offset(2, 3),
                      blurRadius: 5,
                    ),
                  ],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextFormField(
                  textCapitalization: TextCapitalization.words,
                  controller: pickUpPersonController,
                  style: LoginScreen().mainTextField(),
                  cursorColor: gPrimaryColor,
                  validator: (value) {
                    if (value!.isEmpty ||
                        !RegExp(r"^[a-z A-Z]").hasMatch(value)) {
                      return 'Please enter your Name';
                    } else {
                      return null;
                    }
                  },
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter Person name",
                    contentPadding: EdgeInsets.only(left: 2.w),
                    hintStyle: LoginScreen().hintTextField(),
                  ),
                  textInputAction: TextInputAction.next,
                  textAlign: TextAlign.start,
                  keyboardType: TextInputType.name,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
                  ],
                ),
              ),
              buildLabelTextField("PickUp Person Sign ", isMandatory: true),
              Container(
                height: 15.h,
                width: double.maxFinite,
                margin: EdgeInsets.only(top: 1.5.h, bottom: 8.h),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      offset: const Offset(2, 3),
                      blurRadius: 5,
                    ),
                  ],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SfSignaturePad(
                  key: signaturePadKey,
                  minimumStrokeWidth: 2,
                  maximumStrokeWidth: 3,
                  strokeColor: gBlackColor,
                  backgroundColor: gWhiteColor,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: SelectableText(
                    "Fembuddy Pvt Ltd, 32, Kruthi Arcade, 5th Main Rd, Tatanagar, Devinagar, Bengaluru, Karnataka Bangalore,Karnataka-560092.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 1.5,
                      fontFamily: fontBook,
                      color: newBlackColor,
                      fontSize: fontSize11,
                    )),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SelectableText(
                    "Contact : ",
                    style: TextStyle(
                      fontFamily: fontMedium,
                      height: 1.5,
                      color: newBlackColor,
                      fontSize: fontSize11,
                    ),
                  ),
                  SelectableText(
                    "9207341525",
                    style: TextStyle(
                      fontFamily: fontBook,
                      height: 1.5,
                      color: newBlackColor,
                      fontSize: fontSize10,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
        Center(
          child: IntrinsicWidth(
            child: GestureDetector(
              onTap: (statusLoading)
                  ? null
                  : () async {
                      if (pickUpPersonController.text.isEmpty) {
                        GwcApi().showSnackBar(context, "Please Enter Name",
                            isError: true);
                      } else {
                        print("--- Delivery Update ---");

                        ui.Image image =
                            await signaturePadKey.currentState!.toImage();

                        final byteData = await image.toByteData(
                            format: ui.ImageByteFormat.png);

                        final Uint8List imageBytes = byteData!.buffer
                            .asUint8List(
                                byteData.offsetInBytes, byteData.lengthInBytes);

                        // final String fileName =
                        //     "$path/${pickUpPersonController.text} sign.png";
                        //
                        // File? file = File(fileName);

                        print("Sign : $imageBytes");

                        // final String path =
                        //     (await getApplicationSupportDirectory()).path;
                        //
                        // print("Sign file name : $path");
                        //
                        // if (file != null) {
                        //   signFile = await http.MultipartFile.fromPath(
                        //       "sign", file.path);
                         sendStatus(imageBytes);
                        // } else {
                        //   GwcApi().showSnackBar(context, "Please Enter Sign",
                        //       isError: true);
                        // }
                      }
                    },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
                margin: EdgeInsets.symmetric(vertical: 6.h),
                decoration: BoxDecoration(
                  color: gSecondaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: (statusLoading)
                    ? buildThreeBounceIndicator(color: gWhiteColor)
                    : SelectableText(
                        'Submit',
                        style: LoginScreen().buttonText(gWhiteColor),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  profileTiles(String title, String subTitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          title,
          style: AllListText().otherText(),
        ),
        HtmlWidget(
          subTitle,
          textStyle: AllListText().subHeadingText(),
        ),
      ],
    );
  }

  buildTextField(String title, String ans, {bool isRead = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            title,
            style: AllListText().otherText(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HtmlWidget(
                  ans,
                  textStyle: AllListText().subHeadingText(),
                ),
                Container(
                  height: 1,
                  width: double.maxFinite,
                  decoration: const BoxDecoration(
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool statusLoading = false;

  sendStatus(dynamic sign) async {
    setState(() {
      statusLoading = true;
    });

    Map<String, dynamic> bodyParam = {
      "user_id": widget.userId,
      "order_id": widget.label?[0].orderId,
      "mainFestId": mainFestId,
      "courier_name": courierName,
      "total_shipments": totalShipments,
      "awb_number": awbNumber,
      "contents": productsList[0].description,
      "user_name": customerName,
      "user_phone": customerPhone,
      "user_address": customerAddress,
      "pick_up_date": pickUpDate,
      "pick_up_time": pickUpTime,
      "pick_up_person_name": pickUpPersonController.text.toString(),
    };

    print("Send Data : $bodyParam");

    final result = await deliveryUpdateRepo.deliveryUpdateRepo(bodyParam,sign);

    if (result.runtimeType == SubmitDeliveryUpdateModel) {
      SubmitDeliveryUpdateModel model = result as SubmitDeliveryUpdateModel;
      setState(() {
        statusLoading = false;
      });
      GwcApi().showSnackBar(context, model.message, isError: false);
      // context.go('/dash?index=0&tapIndex=2');
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ct) => const DashboardScreen(index: 0,tapIndex: 2,)
        ),
      );
    } else {
      setState(() {
        statusLoading = false;
      });
      ErrorModel response = result as ErrorModel;
      GwcApi().showSnackBar(context, response.message!, isError: true);
    }
  }

  final DeliveryUpdateRepo deliveryUpdateRepo = DeliveryUpdateRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
