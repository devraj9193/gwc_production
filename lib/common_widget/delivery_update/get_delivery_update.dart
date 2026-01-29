import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:http/http.dart' as http;
import 'package:image_network/image_network.dart';
import 'package:intl/intl.dart';
import '../../../controller/repository/delivery_update_repo/delivery_update_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../controller/services/delivery_update_service/delivery_update_service.dart';
import '../../../controller/model/delivery_update_model/get_delivery_update_model.dart';
import '../../../controller/model/error_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';
import '../../utils/navigation_helper.dart';

class GetDeliveryUpdate extends StatefulWidget {
  final String userId;
  const GetDeliveryUpdate({Key? key, required this.userId}) : super(key: key);

  @override
  State<GetDeliveryUpdate> createState() => _GetDeliveryUpdateState();
}

class _GetDeliveryUpdateState extends State<GetDeliveryUpdate> {
  TextEditingController pickUpPersonController = TextEditingController();

  DateTime? generateTime;

  @override
  void initState() {
    super.initState();
    getDeliveryDetails();
  }

  bool isLoading = false;

  late final DeliveryUpdateService deliveryUpdateService =
      DeliveryUpdateService(deliveryUpdateRepo: deliveryUpdateRepo);

  GetDeliveryUpdateDetails? getDeliveryUpdateDetails;

  getDeliveryDetails() async {
    setState(() {
      isLoading = true;
    });
    final result =
        await deliveryUpdateService.getDeliveryUpdateService(widget.userId);
    print("result: $result");

    if (result.runtimeType == GetDeliveryUpdateModel) {
      print("getDeliveryUpdateDetails");
      GetDeliveryUpdateModel model = result as GetDeliveryUpdateModel;
      setState(() {
        getDeliveryUpdateDetails = model.data;
        pickUpPersonController = TextEditingController(
            text: getDeliveryUpdateDetails?.pickUpPersonName);

        generateTime = DateFormat("dd-MM-yyyy HH:mm").parse(
            "${getDeliveryUpdateDetails?.pickUpDate} ${getDeliveryUpdateDetails?.pickUpTime}");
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

  final DeliveryUpdateRepo deliveryUpdateRepo = DeliveryUpdateRepo(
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
                            "Generated on: ${DateFormat("MMM dd, yyyy").format(generateTime!)}, ${DateFormat("hh:mm a").format(generateTime!)}",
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
                    getDeliveryUpdateDetails?.mainFestId.toString() ?? '',
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  profileTiles("Courier : ",
                      getDeliveryUpdateDetails?.courierName ?? ''),
                  profileTiles(
                    "Total shipments to dispatch : ",
                    getDeliveryUpdateDetails?.totalShipments ?? '',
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
                  rows: <DataRow>[
                    DataRow(
                      cells: <DataCell>[
                        DataCell(
                          SelectableText(
                            "1",
                            style: AllListText().otherText(),
                          ),
                        ),
                        DataCell(
                          SelectableText(
                            "${getDeliveryUpdateDetails?.orderId}",
                            maxLines: 3,
                            textAlign: TextAlign.start,
                            style: AllListText().otherText(),
                          ),
                          placeholder: true,
                        ),
                        DataCell(
                          SelectableText(
                            getDeliveryUpdateDetails?.awbNumber ?? '',
                            style: AllListText().otherText(),
                          ),
                        ),
                        DataCell(
                          SelectableText(
                            getDeliveryUpdateDetails?.contents ?? '',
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
                    ),
                  ],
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
                    "To Be Filled By ${getDeliveryUpdateDetails?.courierName} Logistics Executive",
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
                child: buildTextField("Customer Address : ",
                    getDeliveryUpdateDetails?.userAddress ?? ''),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: buildTextField("Customer Name : ",
                          getDeliveryUpdateDetails?.userName ?? ''),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: buildTextField("Customer Phone : ",
                          getDeliveryUpdateDetails?.userPhone ?? ''),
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
                      child: buildTextField("Pick Up Date : ",
                          getDeliveryUpdateDetails?.pickUpDate ?? ''),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: buildTextField("Pick Up Time : ",
                          getDeliveryUpdateDetails?.pickUpTime ?? ''),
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
                  readOnly: true,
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
                child: ImageNetwork(
                  image: getDeliveryUpdateDetails?.pickUpPersonSign ?? '',
                  height: 12.h,
                  width: 50.w,
                  duration: 1000,
                  curve: Curves.easeIn,
                  onPointer: true,
                  debugPrint: false,
                  // fullScreen: false,
                  fitAndroidIos: BoxFit.cover,
                  fitWeb: BoxFitWeb.cover,
                  borderRadius: BorderRadius.circular(70),
                  onLoading: const CircularProgressIndicator(
                    color: Colors.indigoAccent,
                  ),
                  onError: const Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  onTap: () {
                    debugPrint("©gabriel_patrick_souza");
                  },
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
            child: Center(
              child: GestureDetector(
                onTap: () async {
                  // await Printing.layoutPdf(
                  //     onLayout: (format) => _generatePdf());
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
                  padding:
                      EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
                  decoration: BoxDecoration(
                    color: gPrimaryColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: gMainColor, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image(
                        height: 4.h,
                        image: const AssetImage(
                            "assets/images/noun-print-1788507.png"),
                        color: gWhiteColor,
                      ),
                      SizedBox(width: 1.w),
                      SelectableText(
                        'Print Label',
                        style: TextStyle(
                          fontFamily: fontMedium,
                          color: gWhiteColor,
                          fontSize: 13.dp,
                        ),
                      ),
                    ],
                  ),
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
}
