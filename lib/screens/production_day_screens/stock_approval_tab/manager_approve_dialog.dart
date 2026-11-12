import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../widgets/common_dialog.dart';

class ManagerApproveDialog extends StatefulWidget {
  final Items items;
  final String reqId;

  const ManagerApproveDialog({
    super.key,
    required this.items,
    required this.reqId,
  });

  @override
  State<ManagerApproveDialog> createState() => _ManagerApproveDialogState();
}

class _ManagerApproveDialogState extends State<ManagerApproveDialog>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _approve() async {
    final provider = context.read<ProductionDayProvider>();

    final payload = {
      'requirement_id': widget.reqId,
      'meal_item_id': widget.items.mealItemId.toString(),
      'status': 'manager_approved',
      'reason': '',
      'output_qty': '',
    };

    final success = await provider.submitRejectApprove(
      context: context,
      details: payload,
      thumbnail: null,
    );

    if (success == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProductionDayProvider, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.submitRejectApprove),
        builder: (context, isLoading, _) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: CommonDialog(
                title: 'Confirm Approval',
                radius: 18,
                isButtons: true,
                alignment: Alignment.center,
                primaryButtonText: 'Yes, Approve',
                secondaryButtonText: 'Cancel',
                content: _AnimatedApprovalContent(
                    itemName: widget.items.mealItemName ?? ''),
                // content: Consumer<ProductionDayProvider>(
                //   builder: (context, provider, _) {
                //     return Padding(
                //       padding: const EdgeInsets.symmetric(
                //         vertical: 12,
                //         horizontal: 8,
                //       ),
                //       child: Center(
                //         child: Column(
                //           mainAxisAlignment: MainAxisAlignment.center,
                //           children: [
                //             Container(
                //               width: 68,
                //               height: 68,
                //               decoration: BoxDecoration(
                //                 color: const Color(0xFFEAF7EE),
                //                 shape: BoxShape.circle,
                //                 border: Border.all(
                //                   color: const Color(0xFFD1EED9),
                //                 ),
                //               ),
                //               child: const Icon(
                //                 Icons.check_circle_outline_rounded,
                //                 size: 40,
                //                 color: Color(0xFF36A852),
                //               ),
                //             ),
                //             const SizedBox(height: 20),
                //             Text(
                //               'Are you sure you want to approve this item?',
                //               textAlign: TextAlign.center,
                //               style: TextStyle(
                //                 fontFamily: fontMedium,
                //                 fontSize: fontSize12,
                //                 color: const Color(0xFF30343B),
                //                 height: 1.5,
                //               ),
                //             ),
                //             const SizedBox(height: 8),
                //             Text(
                //               widget.items.mealItemName ?? '',
                //               textAlign: TextAlign.center,
                //               style: TextStyle(
                //                 fontFamily: fontBook,
                //                 fontSize: fontSize11,
                //                 color: const Color(0xFF858B95),
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     );
                //   },
                // ),
                onSecondaryPressed: isLoading
                    ? () {}
                    : () {
                        Navigator.of(context).pop();
                      },
                onPrimaryPressed: isLoading
                    ? () {}
                    : () {
                        _approve();
                      },
              ),
            ),
          );
        });
  }
}

class _AnimatedApprovalContent extends StatefulWidget {
  final String itemName;

  const _AnimatedApprovalContent({
    required this.itemName,
  });

  @override
  State<_AnimatedApprovalContent> createState() =>
      _AnimatedApprovalContentState();
}

class _AnimatedApprovalContentState extends State<_AnimatedApprovalContent>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _iconController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _textSlideAnimation;
  late final Animation<double> _iconScaleAnimation;
  late final Animation<double> _iconFadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.25,
        1,
        curve: Curves.easeOut,
      ),
    );

    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.2,
          1,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _iconScaleAnimation = Tween<double>(
      begin: 0.45,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.elasticOut,
      ),
    );

    _iconFadeAnimation = CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeIn,
    );

    _iconController.forward().then((_) {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF269B50);
    const darkText = Color(0xFF263238);
    const mutedText = Color(0xFF7B8794);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Animated success icon
          AnimatedBuilder(
            animation: _iconController,
            builder: (context, child) {
              return Opacity(
                opacity: _iconFadeAnimation.value,
                child: Transform.scale(
                  scale: _iconScaleAnimation.value,
                  child: child,
                ),
              );
            },
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF0FAF2),
                    Color(0xFFE2F5E7),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFCBEAD3),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: green.withValues(alpha: 0.10),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 52,
                color: green,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Animated confirmation text
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _textSlideAnimation,
              child: Column(
                children: [
                  const Text(
                    'Ready to approve?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Please confirm that you want to approve this item.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: mutedText,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Centered item information card
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 320,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE8EDF0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F5EB),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              color: green,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Item to approve',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mutedText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.itemName.isEmpty
                                      ? 'Selected item'
                                      : widget.itemName,
                                  textAlign: TextAlign.start,
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: darkText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Subtle informational footer
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: mutedText,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Please verify the item before confirming.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
