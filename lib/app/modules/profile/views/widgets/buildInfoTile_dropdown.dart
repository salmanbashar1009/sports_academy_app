// ignore_for_file: use_super_parameters

import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomInfoDropdown extends StatelessWidget {
  final String title;
  final List<String> options;
  final String initialValue;
  final ValueChanged onChanged;
  final IconData? suffixIcon;
  final double? fontSize;

  const CustomInfoDropdown({
    Key? key,
    required this.title,
    required this.options,
    required this.initialValue,
    required this.onChanged,
    this.suffixIcon,
    this.fontSize,
  }) : super(key: key);


  @override
  Widget build(BuildContext context) {


    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color.fromARGB(255, 0, 0, 0), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          Utils.customDropdownContainer(context: context, value: initialValue, items: options, onChanged:onChanged)
        ],
      ),
    );
  }
}
