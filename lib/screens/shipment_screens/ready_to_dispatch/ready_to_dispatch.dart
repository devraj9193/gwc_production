import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../controller/model/error_model.dart';
import '../../../controller/model/send_packed_model.dart';
import '../../../controller/repository/customer_status_repo.dart/customer_status_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../common_widget/button/button_widget.dart';
import '../../../widgets/widgets.dart';

class ReadyToDispatch extends StatefulWidget {
  final String? patientId;
  const ReadyToDispatch({
    Key? key,
    this.patientId,
  }) : super(key: key);

  @override
  State<ReadyToDispatch> createState() => _ReadyToDispatchState();
}

class _ReadyToDispatchState extends State<ReadyToDispatch> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 3.w),
      child: ButtonWidget(
        text: 'Ready for Dispatch',
        onPressed: () {dispatchDialog(context);},
        isLoading: false,
        radius: 5,
        font: fontMedium,
      ),
    );
  }

  void dispatchDialog(BuildContext context) {
    showDialog(
        barrierDismissible: false,
        barrierColor: gWhiteColor.withOpacity(0.8),
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (_, setstate) {
            dispatchProgressState = setstate;
            return Center(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: lightTextColor, width: 1),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      "Ready To Dispatch",
                      style: TextStyle(
                        color: newBlackColor,
                        fontFamily: fontBold,
                        fontSize: fontSize15,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text('Are you sure?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: fontBook,
                          color: newBlackColor,
                          fontSize: fontSize12,
                        )),
                    SizedBox(height: 5.h),
                    (showDispatchProgress)
                        ? Center(child: buildCircularIndicator())
                        : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(false),
                          child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 5.w, vertical: 1.5.h),
                              decoration: BoxDecoration(
                                color: gWhiteColor,
                                borderRadius: BorderRadius.circular(8),
                                border:
                                Border.all(color: lightTextColor),
                              ),
                              child: Text("No",
                                  style: TextStyle(
                                    color: newBlackColor,
                                    fontFamily: fontMedium,
                                    fontSize: fontSize12,
                                  ))),
                        ),
                        SizedBox(width: 5.w),
                        GestureDetector(
                          onTap: () async {
                            readyToDispatch();
                          },
                          child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 5.w, vertical: 1.5.h),
                              decoration: BoxDecoration(
                                color: gSecondaryColor,
                                borderRadius: BorderRadius.circular(8),
                                // border: Border.all(color: gMainColor),
                              ),
                              child: Text("Yes",
                                  style: TextStyle(
                                    color: whiteTextColor,
                                    fontFamily: fontMedium,
                                    fontSize: fontSize12,
                                  ))),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            );
          });
        });
  }

  bool showDispatchProgress = false;

  var dispatchProgressState;

  void readyToDispatch() async {
    dispatchProgressState(() {
      showDispatchProgress = true;
    });

    print("---------Send readyToDispatch Details---------");

    final Map<String, dynamic> m = {
      'patient_id': widget.patientId ?? '',
      'ready_to_dispatch': "1",
    };

    print("M : $m");

    final result = await repository.sendDispatchRepo(m);

    if (result.runtimeType == SendPackedModel) {
      SendPackedModel model = result as SendPackedModel;
      dispatchProgressState(() {
        showDispatchProgress = false;
      });
      context.go('/dash?index=0&tapIndex=2');
      // Navigator.of(context).pushReplacement(MaterialPageRoute(
      //   builder: (context) => const DashboardScreen(index: 0, tapIndex: 2),
      // ));
    } else {
      dispatchProgressState(() {
        showDispatchProgress = false;
      });
      ErrorModel response = result as ErrorModel;
      GwcApi().showSnackBar(context, response.message!, isError: true);
    }

    dispatchProgressState(() {
      showDispatchProgress = false;
    });
  }

  final CustomerStatusRepo repository = CustomerStatusRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
