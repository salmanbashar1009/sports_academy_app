import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
import '../../../routes/app_pages.dart';

class IndividualAnalysisScreen extends StatelessWidget {
  const IndividualAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Get.back();
        }, icon: Icon(Icons.arrow_back,color: Colors.black,)),

      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            Text('🏟️ Select a Match to View Analytics',style: context.textTheme.titleMedium,),
            SizedBox(height: 10,),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Color(0xff2F7FA6).withOpacity(0.1),
              ),
              child: Column(
                children: [
                  IconTextRow(
                    icon: Icons.sports_football,
                    text: 'vs Galway Hurling Club',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.calendar_month,
                    text: 'Date: Oct 15, 2026',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.location_on_outlined,
                    text: 'vs Galway Hurling Club',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.calendar_month   ,
                    text: 'Type: League Match',
                  ),
                  SizedBox(height: 20,),
                  Utils.primaryButton(
                      context: context,
                      backgroundColor:AppColors.secondaryColor,
                      radius: 16.r,
                      title: 'View Analytics',
                      fontSize: 16.sp,
                      textColor: AppColors.primaryColor,
                      onTap: (){
                       Get.dialog(
                         AlertDialog(
                          scrollable: true,
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Player performance analytics for the selected match.',style: context.textTheme.titleMedium,),
                              SizedBox(height: 10,),
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Color(0xff2F7FA6).withOpacity(.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('🤾‍♀️ Player Analytics Dashboard',style: context.textTheme.titleMedium!.copyWith(
                                      fontWeight: FontWeight.w500
                                    ),),
                                    SizedBox(height: 10,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('Goals',style: context.textTheme.bodyLarge!.copyWith(
                                                color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Container(
                                                padding: EdgeInsets.all(10),
                                                height: 40,
                                                width: 100,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Color(0xff1E546E)
                                                  )
                                                ),
                                                child: Text('2',style: context.textTheme.bodyMedium,),
                                              ),
                                              SizedBox(height: 10,),
                                              Text('Conversions Scored',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Container(
                                                padding: EdgeInsets.all(10),
                                                height: 40,
                                                width: 100,
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                        color: Color(0xff1E546E)
                                                    )
                                                ),
                                                child: Text('2',style: context.textTheme.bodyMedium,),
                                              ),
                                              SizedBox(height: 10,),
                                              Text('Yellow Cards',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Text('2',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 10,),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('Pick & Go',style: context.textTheme.bodyLarge!.copyWith(
                                                color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Container(
                                                padding: EdgeInsets.all(10),
                                                height: 40,
                                                width: 100,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Color(0xff1E546E)
                                                  )
                                                ),
                                                child: Text('2',style: context.textTheme.bodyMedium,),
                                              ),
                                              SizedBox(height: 10,),
                                              Text('Penalties Scored',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Container(
                                                padding: EdgeInsets.all(10),
                                                height: 40,
                                                width: 100,
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                        color: Color(0xff1E546E)
                                                    )
                                                ),
                                                child: Text('2',style: context.textTheme.bodyMedium,),
                                              ),
                                              SizedBox(height: 10,),
                                              Text('Red Cards',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),
                                              SizedBox(height: 10,),
                                              Text('2',style: context.textTheme.bodyLarge!.copyWith(
                                                  color: Color(0xff1E546E)
                                              ),),

                                            ],
                                          ),
                                        ),

                                      ],
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                         )
                       );
                      }
                  ),

                  SizedBox(height: 30,),

                  IconTextRow(
                    icon: Icons.sports_football,
                    text: 'vs Galway Hurling Club',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.calendar_month,
                    text: 'Date: Oct 15, 2026',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.location_on_outlined,
                    text: 'vs Galway Hurling Club',
                  ),
                  SizedBox(height: 10,),
                  IconTextRow(
                    icon: Icons.calendar_month   ,
                    text: 'Type: League Match',
                  ),
                  SizedBox(height: 20,),
                  Utils.primaryButton(
                      context: context,
                      backgroundColor:AppColors.secondaryColor,
                      radius: 16.r,
                      title: 'View Analytics',
                      fontSize: 16.sp,
                      textColor: AppColors.primaryColor,
                      onTap: (){
                        // Get.toNamed(Routes.profileDetails);
                      }
                  ),






                ],
              ),
            ),
            SizedBox(height: 20,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Color(0xff2F7FA6).withOpacity(0.1),
              ),
              child: Column(
               children: [
                 Text('Attendance Percentage0',style: context.textTheme.titleMedium,),
                 Text('88%',style: context.textTheme.titleMedium!.copyWith(
                   color: Color(0xff1E546E)
                 ),),
               ],
              ),
            ),
            SizedBox(height: 20,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Color(0xff2F7FA6).withOpacity(0.1),
              ),
              child: Column(
                children: [
                  Text('Last Active',style: context.textTheme.titleMedium,),
                  Text('2 days ago',style: context.textTheme.titleMedium!.copyWith(
                      color: Color(0xff1E546E)
                  ),),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IconTextRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const IconTextRow({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 10),
        Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

