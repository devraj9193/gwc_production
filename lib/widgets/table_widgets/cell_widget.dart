import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../action_buttons/icon_button.dart';
import '../common_dialog.dart';
import '../loading_indicator.dart';

class CellWidget extends StatelessWidget {
  final String? title;
  final Color? textClr;
  final String? text;
  final String? font;
  final bool showWidget;
  final String? trackUrl;
  final VoidCallback? onView;
  final VoidCallback? onNotes;
  final VoidCallback? onCall;
  final VoidCallback? onPoTrack;
  final VoidCallback? onChangeStatus;
  final VoidCallback? onProductLink;
  final VoidCallback? onRemove;
  final VoidCallback? onMarkAsPrimary;
  final VoidCallback? onMarkAsReviewed;
  final bool isLoading;
  final bool isPrimary;
  final Widget? customWidget;

  const CellWidget({
    super.key,
    this.title,
    this.textClr = gBlackColor,
    this.text,
    this.font = fontBook,
    this.showWidget = false,
    this.trackUrl,
    this.onView,
    this.onNotes,
    this.onCall,
    this.onPoTrack,
    this.onChangeStatus,
    this.onProductLink,
    this.onRemove,
    this.onMarkAsPrimary,
    this.onMarkAsReviewed,
    this.isLoading = false,
    this.isPrimary = false,
    this.customWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (customWidget != null) {
      return customWidget!;
    }

    if (showWidget) {
      return Row(
        children: [
          if (onView != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Items",
              icon: Icons.remove_red_eye_rounded,
              onTap: onView!,
            ),
          ],
          if (onChangeStatus != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Change Status",
              icon: Icons.autorenew_rounded,
              onTap: onChangeStatus!,
            ),
          ],
          if ((trackUrl ?? '').isNotEmpty) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Track",
              icon: Icons.track_changes,
              onTap: () async {
                debugPrint("Track url : $trackUrl");
                await launchUrl(
                  Uri.parse(trackUrl!),
                  webOnlyWindowName: '_blank',
                );
              },
            ),
          ],
          if (onNotes != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Notes",
              icon: Icons.note_alt_outlined,
              onTap: onNotes!,
            ),
          ],
          if (onCall != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Call Vendor",
              icon: Icons.call,
              onTap: onCall!,
            ),
          ],
          if (onPoTrack != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "PO Tracking",
              icon: Icons.local_shipping_outlined,
              onTap: onPoTrack!,
            ),
          ],
          if (onProductLink != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "product Link",
              icon: Icons.link_outlined,
              onTap: onProductLink!,
            ),
          ],
          if (onRemove != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Remove",
              icon: Icons.remove_circle_outline_sharp,
              onTap: onRemove!,
            ),
          ],
          if (onMarkAsPrimary != null) ...[
            const SizedBox(width: 8),
            isLoading
                ? LoadingIndicator()
                : IconButtonWidget(
                    msg: isPrimary ? "Primary" : "Mark As Primary",
                    icon: isPrimary ? Icons.star : Icons.star_border,
                    onTap: onMarkAsPrimary!,
                  ),
          ],
          if (onMarkAsReviewed != null) ...[
            const SizedBox(width: 8),
            IconButtonWidget(
              msg: "Mark As Reviewed",
              icon: Icons.check,
              onTap: onMarkAsReviewed!,
            ),
          ],
        ],
      );
    }

    return ExpandableText(
      SafeString.value(text).replaceAll(r'\r\n', '\n'),
      maxLines: 2,
      expandText: 'More',
      collapseText: '',
      linkColor: Colors.blue,
      style: TextStyle(
        fontFamily: font,
        fontSize: fontSize10,
        color: textClr,
      ),
      onLinkTap: () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => CommonDialog(
            title: title ?? '',
            content: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(bottom: 3.h),
                child: Text(
                  SafeString.value(text),
                  style: TextStyle(
                    fontFamily: fontMedium,
                    fontSize: fontSize11,
                    color: gBlackColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
