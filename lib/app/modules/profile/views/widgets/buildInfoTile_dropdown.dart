// ignore_for_file: use_super_parameters

import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomInfoDropdown extends StatefulWidget {
  final String title;
  final List<String> options;
  final String initialValue;
  final Function(String) onChanged;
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
  State<CustomInfoDropdown> createState() => _CustomInfoDropdownState();
}

class _CustomInfoDropdownState extends State<CustomInfoDropdown> {
  late String _selectedValue;
  late ProfileController _profileController;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
    _profileController = Get.find<ProfileController>();
    _profileController.handleValueChange(_selectedValue);
  }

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
            widget.title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          DropdownButton<String>(
            value: _selectedValue,
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedValue = newValue;
                });
                widget.onChanged(newValue);
                _profileController.handleValueChange(newValue);
              }
            },
            items: widget.options.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
              );
            }).toList(),
            underline: SizedBox(),
            icon: Icon(
              widget.suffixIcon ?? Icons.expand_more,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}