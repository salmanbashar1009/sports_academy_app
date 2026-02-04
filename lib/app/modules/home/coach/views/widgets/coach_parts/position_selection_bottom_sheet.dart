import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../profile_parts/player_request/controllers/player_request_controller.dart';

class PositionSelectionBottomSheet extends StatelessWidget {
  final PlayerRequestController controller;
  final String sport;
  final PlayerRequest request;

  const PositionSelectionBottomSheet({
    super.key,
    required this.controller,
    required this.sport,
    required this.request,
  });

  Map<String, List<Map<String, String>>> get _sportPositions => {
    "Soccer (Association Football)": [
      { "position": "Goalkeeper" },
      { "position": "Right Back" },
      { "position": "Left Back" },
      { "position": "Center Back" },
      { "position": "Sweeper" },
      { "position": "Defensive Midfielder" },
      { "position": "Central Midfielder" },
      { "position": "Attacking Midfielder" },
      { "position": "Right Winger" },
      { "position": "Left Winger" },
      { "position": "Second Striker" },
      { "position": "Striker" }
    ],

    "Gaelic Football": [
      { "position": "Goalkeeper" },
      { "position": "Right Corner Back" },
      { "position": "Full Back" },
      { "position": "Left Corner Back" },
      { "position": "Right Half Back" },
      { "position": "Center Half Back" },
      { "position": "Left Half Back" },
      { "position": "Midfielder" },
      { "position": "Right Half Forward" },
      { "position": "Center Half Forward" },
      { "position": "Left Half Forward" },
      { "position": "Right Corner Forward" },
      { "position": "Full Forward" },
      { "position": "Left Corner Forward" }
    ],
    "Hurling (Gaelic Hurling)": [
      { "position": "Goalkeeper" },
      { "position": "Right Corner Back" },
      { "position": "Full Back" },
      { "position": "Left Corner Back" },
      { "position": "Right Half Back" },
      { "position": "Center Half Back" },
      { "position": "Left Half Back" },
      { "position": "Midfielder" },
      { "position": "Right Half Forward" },
      { "position": "Center Half Forward" },
      { "position": "Left Half Forward" },
      { "position": "Right Corner Forward" },
      { "position": "Full Forward" },
      { "position": "Left Corner Forward" }
    ],
    "Rugby Union": [
      { "position": "Loosehead Prop" },
      { "position": "Hooker" },
      { "position": "Tighthead Prop" },
      { "position": "Lock" },
      { "position": "Flanker" },
      { "position": "Number Eight" },
      { "position": "Scrum-Half" },
      { "position": "Fly-Half" },
      { "position": "Inside Centre" },
      { "position": "Outside Centre" },
      { "position": "Left Wing" },
      { "position": "Right Wing" },
      { "position": "Fullback" }
    ],
    "Australian Rules Football (AFL)": [
      { "position": "Full Back" },
      { "position": "Centre Half Back" },
      { "position": "Half Back Flank" },
      { "position": "Wing" },
      { "position": "Centre" },
      { "position": "Ruck" },
      { "position": "Rover" },
      { "position": "Ruck Rover" },
      { "position": "Half Forward Flank" },
      { "position": "Centre Half Forward" },
      { "position": "Full Forward" },
      { "position": "Forward Pocket" },
      { "position": "Back Pocket" }
    ]
  };

  List<Map<String, String>> get _getPositions {
    // Try to find a partial match if exact match fails
    
    // Direct match
    if (_sportPositions.containsKey(sport)) {
      return _sportPositions[sport]!;
    }
    
    // Partial flexible matching
    String lowerSport = sport.toLowerCase();
    
    // Check for Hurling first (as it might contain 'gaelic')
    if (lowerSport.contains("hurling")) {
      return _sportPositions["Hurling (Gaelic Hurling)"]!;
    }
    
    // Check for Gaelic Football (or just 'gaelic' which usually implies football if not hurling)
    if (lowerSport.contains("gaelic")) {
      return _sportPositions["Gaelic Football"]!;
    }
    
    // Check for Soccer
    if (lowerSport.contains("soccer") || lowerSport.contains("association")) {
      return _sportPositions["Soccer (Association Football)"]!;
    }
    
    // Rugby
    if (lowerSport.contains("rugby")) {
      return _sportPositions["Rugby Union"]!;
    }
    
    // AFL
    if (lowerSport.contains("afl") || lowerSport.contains("australian")) {
      return _sportPositions["Australian Rules Football (AFL)"]!;
    }

    // Generic 'Football' fallback - prioritize Soccer, but could be Gaelic depending on region.
    // Given the list distinguishes Soccer and Gaelic Football, pure 'Football' usually means Soccer
    if (lowerSport == "football") {
       return _sportPositions["Soccer (Association Football)"]!;
    }
    
    return [];
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('"sport": "$sport"');
    
    final positions = _getPositions;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'Select Position',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101727),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Select a position for ${request.name} in $sport', // Displaying sport here for clarity
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 16.h),
          if (positions.isEmpty)
             Center(
               child: Padding(
                 padding: EdgeInsets.all(20.h),
                 child: Text("No positions found for sport: $sport"),
               ),
             )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: positions.length,
                separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                itemBuilder: (context, index) {
                  final position = positions[index]['position']!;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      position,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF101727),
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey),
                    onTap: () {
                      // Set selected request and position
                      controller.selectedRequest.value = request;
                      controller.selectedPosition.value = position;
                      
                      // Trigger approval with selected position
                      controller.approvePlayerWithPosition();
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
