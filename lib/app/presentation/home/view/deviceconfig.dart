import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxp2_common/lib.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';

import '../../../constant/colors.dart';
import '../../common/widgets/item_interest_widget.dart';

class DeviceConfigData extends StatefulWidget {
  const DeviceConfigData({super.key});

  @override
  State<DeviceConfigData> createState() => _DeviceConfigState();
}

class _DeviceConfigState extends State<DeviceConfigData> {
  @override
  void initState() {
    super.initState();
    getDeviceConfigData();
  }

  Future<void> getDeviceConfigData() async {
    context.read<DeviceConfigBloc>().add(DeviceConfigFetched());
  }

  @override
  Widget build(BuildContext context) {
    return deviceConfigWidget();
  }

  Widget placeholder() {
    // Light shimmer style - minimal placeholder since height is 0
    return Shimmer.fromColors(
        baseColor: AppColors.surfaceVariant,
        highlightColor: AppColors.surface,
        child: const SizedBox(
          height: 0,
        ));
  }

  Widget deviceConfigWidget() {
    return BlocBuilder<DeviceConfigBloc, DeviceConfigState>(
        builder: (context, state) {
      if (state.status == DeviceConfigStatus.initial) {
        return placeholder();
      }

      if (state.status == DeviceConfigStatus.loading) {
        return placeholder();
      }

      if (state.status == DeviceConfigStatus.error) {
        return placeholder();
      }

      return placeholder();
    });
  }
}
