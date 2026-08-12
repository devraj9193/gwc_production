import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/common_utils.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class ChangeStatusPopup extends StatefulWidget {
  final DlItems notes;
  final DateTime fromDate;
  final DateTime toDate;
  const ChangeStatusPopup(
      {super.key,
      required this.notes,
      required this.fromDate,
      required this.toDate});

  @override
  State<ChangeStatusPopup> createState() => _ChangeStatusPopupState();
}

class _ChangeStatusPopupState extends State<ChangeStatusPopup> {
  final formKey = GlobalKey<FormState>();

  String? selectedStatus;

  @override
  void initState() {
    super.initState();

    selectedStatus =
        StatusUtils().formatStatusForUI(widget.notes.status);
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProcurementProvider, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.changeLogisticsStatus),
        builder: (context, isLoading, _) {
          final provider =
              Provider.of<ProcurementProvider>(context, listen: false);

          return CommonDialog(
            title: "Change Status",
            primaryButtonText: 'Submit',
            isButtons: true,
            isLoading: isLoading,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    if (!formKey.currentState!.validate()) return;

                    final Map<String, String> details = {
                      'id': widget.notes.id.toString(),
                      'status': StatusUtils().formatStatusForApi(selectedStatus),
                    };

                    await provider.changeLogisticsStatus(
                      context: context,
                      logisticsDetails: details,
                      fromDate: widget.fromDate,
                      toDate: widget.toDate,
                    );
                  },
            content: Form(
              key: formKey,
              child: Padding(
                padding:  EdgeInsets.only(bottom: 3.h),
                child: LabelWidget(
                  text: "Category",
                  isRequired: true,
                  child: CommonDropdown(
                    label: 'Select Status',
                    fullWidth: double.maxFinite,
                    isFullBorder: true,
                    value: selectedStatus,
                    priority: provider.logisticsStatus,
                    validator: (v) => v == null ? "Select status" : null,
                    onChanged: (name) {
                      setState(() {
                        selectedStatus = name;
                      });
                    },
                  ),
                ),
              ),
            ),
          );
        });
  }
}
