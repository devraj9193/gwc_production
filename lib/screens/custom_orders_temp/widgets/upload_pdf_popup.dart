import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class UploadPdfPopup extends StatefulWidget {
  final String awbNumber;
  final String name;
  final String id;
  final String tabIndex;
  const UploadPdfPopup(
      {super.key,
      required this.tabIndex,
      required this.awbNumber,
      required this.name,
      required this.id});

  @override
  State<UploadPdfPopup> createState() => _UploadPdfPopupState();
}

class _UploadPdfPopupState extends State<UploadPdfPopup>
    with SingleTickerProviderStateMixin {
  late final TextEditingController awbController;
  String? selectedCourierPartner;

  // late final TextEditingController courierController;
  late final TextEditingController notesController;

  late AnimationController animationController;
  late Animation<double> scaleAnimation;

  List<String> courierPartners = [
    "Blue Dart",
    "Delhivery",
    "Ecom Express",
    "Amazon Shipping",
    "Xpresbees"
  ];

  @override
  void initState() {
    super.initState();
    final awbNumber = widget.awbNumber;

    awbController = TextEditingController(
        text:
            awbNumber.trim().isNotEmpty ? awbNumber : '');
    // courierController = TextEditingController(text: widget.lst.courierPartner);
    notesController = TextEditingController(text: "Manually Assigned");
    // widget.lst.notes

    animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    scaleAnimation =
        CurvedAnimation(parent: animationController, curve: Curves.easeOutBack);

    animationController.forward();
  }

  @override
  void dispose() {
    awbController.dispose();
    // courierController.dispose();
    notesController.dispose();
    animationController.dispose();
    super.dispose();
  }

  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['pdf'], withData: true);

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    if (file.bytes == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to read this PDF")));

      return;
    }

    context.read<CustomOrderTempProviders>().setSelectedPdf(file);
  }

  @override
  Widget build(BuildContext context) {
    return Selector<CustomOrderTempProviders, bool>(
      selector: (_, provider) => provider.isLoading(LoadingType.uploadPdf),
      builder: (context, isLoading, _) {
        return ScaleTransition(
          scale: scaleAnimation,
          child: CommonDialog(
            title: widget.name,
            primaryButtonText: "Assign Order",
            isButtons: true,
            isLoading: isLoading,
            isLabel: true,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    final provider = context.read<CustomOrderTempProviders>();

                    if (awbController.text.trim().isEmpty) {
                      provider.handleError(context, "Please enter AWB number");
                      return;
                    }

                    if (selectedCourierPartner == null ||
                        selectedCourierPartner!.trim().isEmpty) {
                      provider.handleError(
                          context, "Please select courier partner");
                      return;
                    }

                    if (provider.selectedPdf == null) {
                      provider.handleError(
                          context, "Please select shipping label PDF");
                      return;
                    }

                    await provider.manualAssignCustomOrder(
                      context: context,
                      orderId: widget.id.toString(),
                      awbNumber: awbController.text,
                      courierPartner: selectedCourierPartner ?? '',
                      notes: notesController.text,
                      tabIndex: widget.tabIndex,
                    );
                  },
            content: _buildContent(),
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return Consumer<CustomOrderTempProviders>(
      builder: (context, provider, _) {
        final pdf = provider.selectedPdf;

        return Container(
          width: 480,
          constraints: BoxConstraints(maxWidth: 90.w),
          padding: EdgeInsets.all(1.2.w),
          decoration: BoxDecoration(
            color: const Color(0xffFAF8F5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Expanded(
                    child: LabelWidget(
                      text: "AWB Number",
                      isRequired: true,
                      child: CustomTextField(
                        controller: awbController,
                        hintText: "Enter AWB number",
                        prefixIcon: Icons.local_shipping_outlined,
                        keyboardType: TextInputType.streetAddress,
                        textInputAction: TextInputAction.next,
                        borderType: TextFieldBorderType.full,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please Enter AWB number';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabelWidget(
                      text: "Courier Partner",
                      isRequired: true,
                      child: CommonDropdown(
                        label: 'Select Courier Partner',
                        fullWidth: double.maxFinite,
                        isFullBorder: true,
                        value: selectedCourierPartner,
                        priority: courierPartners,
                        validator: (v) =>
                            v == null ? "Select Courier Partner" : null,
                        onChanged: (name) {
                          setState(() {
                            selectedCourierPartner = name;
                          });
                        },
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: LabelWidget(
                  //     text: "Courier Partner",
                  //     isRequired: true,
                  //     child: CustomTextField(
                  //       controller: courierController,
                  //       hintText: "Enter Courier Partner",
                  //       prefixIcon: Icons.business_outlined,
                  //       keyboardType: TextInputType.streetAddress,
                  //       textInputAction: TextInputAction.next,
                  //       borderType: TextFieldBorderType.full,
                  //       validator: (value) {
                  //         if (value == null || value.trim().isEmpty) {
                  //           return 'Please Enter Courier Partner';
                  //         }
                  //         return null;
                  //       },
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              SizedBox(height: 2.5.h),
              LabelWidget(
                text: "Notes",
                isRequired: true,
                child: CustomTextField(
                  controller: notesController,
                  hintText: "Enter Notes",
                  prefixIcon: Icons.notes_outlined,
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please Enter Notes';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 2.h),
              _buildPdfPicker(pdf),
              SizedBox(height: 0.8.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff3B2415),
            Color(0xff6B4329),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Shipping Label",
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "Upload the courier label to manually assign this order",
                  style: GoogleFonts.roboto(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfPicker(PlatformFile? pdf) {
    final hasPdf = pdf != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: hasPdf ? const Color(0xffF3EEE9) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: hasPdf ? const Color(0xff8D674A) : const Color(0xffDED6D0),
          width: hasPdf ? 1.5 : 1,
        ),
      ),
      child: hasPdf ? _selectedPdfView(pdf) : _emptyPdfView(),
    );
  }

  Widget _emptyPdfView() {
    return InkWell(
      onTap: pickPdf,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xffFCFAF8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: .85, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              builder: (_, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xffF0E7DF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.upload_file_rounded,
                  color: Color(0xff6B4329),
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Upload shipping label",
              style: GoogleFonts.roboto(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xff3B2415),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Click to select PDF",
              style: GoogleFonts.roboto(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "PDF only",
              style: GoogleFonts.roboto(
                fontSize: 10,
                color: const Color(0xff96765C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedPdfView(PlatformFile pdf) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xffEBDDD4),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.picture_as_pdf_rounded,
            color: Color(0xffA63D2F),
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "PDF selected",
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xff3B2415),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pdf.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
              if (pdf.size > 0) ...[
                const SizedBox(height: 3),
                Text(
                  _formatBytes(pdf.size),
                  style: GoogleFonts.roboto(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: "Change PDF",
          onPressed: pickPdf,
          icon: const Icon(
            Icons.refresh_rounded,
            size: 20,
            color: Color(0xff6B4329),
          ),
        ),
        IconButton(
          tooltip: "Remove PDF",
          onPressed: () {
            context.read<CustomOrderTempProviders>().clearSelectedPdf();
          },
          icon: const Icon(
            Icons.close_rounded,
            size: 19,
            color: Colors.redAccent,
          ),
        ),
      ],
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return "$bytes B";
    }

    if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    }

    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
}
