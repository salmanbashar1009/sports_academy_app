// ignore_for_file: use_super_parameters

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

class PlayerWidget1 extends StatelessWidget {
  final String number;
  final String? imageUrl;
  final bool isAsset;
  final bool isHighlighted;
  final double? top;
  final double? left;
  final double? right;
  final bool? isSlot;

  const PlayerWidget1({
    Key? key,
    required this.number,
    this.imageUrl,
    this.isAsset = true,
    this.isHighlighted = false,
    this.top,
    this.left,
    this.right,
    this.isSlot,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.r,
      height: 50.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isHighlighted ? Colors.yellow : Colors.white,
          width: isHighlighted ? 3 : 2,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: Colors.yellow.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // Player image or placeholder
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: imageUrl != null && Utils.isValidImageUrl(imageUrl)
                ? ClipOval(
                    child: isAsset
                        ? Image.asset(
                            imageUrl!,
                            width: 50.r,
                            height: 50.r,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            imageUrl!,
                            width: 50.r,
                            height: 50.r,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildPlaceholder();
                            },
                          ),
                  )
                : _buildPlaceholder(),
          ),
          // Jersey number badge
          isSlot == true
              ? Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      number,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 50.r,
      height: 50.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // color: Colors.white.withAlpha(20),
      ),
      child: Icon(Icons.person, color: Colors.grey[600], size: 30.sp),
    );
  }
}

class Player {
  final String name;
  final int number;
  final String imageUrl;

  Player({required this.name, required this.number, required this.imageUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          number == other.number;

  @override
  int get hashCode => name.hashCode ^ number.hashCode;
}
