import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExerciseMultiSelectContainer extends StatefulWidget {
  const ExerciseMultiSelectContainer({super.key});

  @override
  _ExerciseMultiSelectContainerState createState() => _ExerciseMultiSelectContainerState();
}

class _ExerciseMultiSelectContainerState extends State<ExerciseMultiSelectContainer> {
  final Set<String> _selected = {};

  final List<String> exercises = [
    'Squat',
    'Bench Press',
    'Deadlift',
    'Sumo squat',
    'Bench Press',
    'Deadlift',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Color(0xFFFFF0E6),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF9F5),
            Color(0xFFFFE5D9).withAlpha(78)
          ]
        )
      ),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 10.h,
        children: exercises.map((exercise) {
          final isSelected = _selected.contains(exercise);
          final isDimmed = !isSelected && _selected.isNotEmpty;

          return GestureDetector(
            // onTap: () => setState(() {
            //   if (isSelected) {
            //     _selected.remove(exercise);
            //   } else {
            //     _selected.add(exercise);
            //   }
            // }),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 180),
              padding: EdgeInsets.all(8.r),

              decoration: BoxDecoration(
                color: AppColors.primaryColor, //isSelected ? Colors.white : Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(4.r),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  )
                ]
                    : null,
              ),
              child: Text(
                exercise,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.black
                      : isDimmed
                      ? Colors.grey.shade500
                      : Colors.black87,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}