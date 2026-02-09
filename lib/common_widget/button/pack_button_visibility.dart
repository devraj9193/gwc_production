import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/profile_provider.dart';

class PackButtonVisibility extends StatelessWidget {
  final Widget child;
  const PackButtonVisibility({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final canShow = Provider.of<ProfileProvider>(context).canShowPackButtonCached;
    return canShow ? child : const SizedBox.shrink();
  }
}
