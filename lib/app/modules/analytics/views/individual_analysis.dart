import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IndividualAnalysisScreen extends StatelessWidget {
  const IndividualAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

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
                color: Color(0xff2F7FA61A).withOpacity(0.1),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.sports_football),
                      SizedBox(height: 10,),
                      Text('')
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
