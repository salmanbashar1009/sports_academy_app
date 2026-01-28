import 'package:bikelog_strive_app/app/modules/analytics/views/individual_analysis.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/widget/toggle_button.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/analytics_controller.dart';

class AnalyticsView extends GetView<AnalyticsController> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnalyticsController());
    return Scaffold(
      // appBar: PreferredSize(
      //   preferredSize: Size.fromHeight(70.h),
      //   child: Utils.buildAppBarTitle(
      //     context: context,
      //     title: "Analytics",
      //     //iconPath: 'assets/images/analytics/analytics.png',
      //     iconPath: AppImages.analyticsLogo
      //
      //   ),
      // ),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: Column(
          children: [
            Utils.buildAppBarTitle(
              context: context,
              title: 'Analytics',
              icon: Icons.bar_chart,
              showBackButton: false,
            ),
            TabBar(
              padding: EdgeInsets.symmetric(horizontal: 15),
              dividerColor: Color(0xff6C7278),
              labelStyle: context.textTheme.bodyLarge!.copyWith(
                color: Color(0xff1E546E),
                fontWeight: FontWeight.w500,
              ),
              unselectedLabelStyle: context.textTheme.bodyLarge!.copyWith(
                color: Color(0xff6C7278),
                fontWeight: FontWeight.w500,
              ),
              indicator: BoxDecoration(
                color: Color(0xff2F7FA6).withAlpha(50),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xff1E546E),
                    width: 2,
                  ), // divider line
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              controller: controller.tabController,
              tabs: [
                Tab(text: 'Analytics'),
                Tab(text: 'Fitness Analytics'),
              ],
            ),
          ],
        ),
      ),

      body: TabBarView(
        controller: controller.tabController,
        children: [
          ///Analytics tab
          AnalyticTab(controller: controller),

          ///Fitness Analytics tab
          FitnessAnalyticsTab(controller: controller),
        ],
      ),
    );
  }
}

class AnalyticTab extends StatelessWidget {
  const AnalyticTab({super.key, required this.controller});

  final AnalyticsController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Column(
        children: [
          SizedBox(height: 10),
          AnalyticsToggleButtonWidget(controller: controller),
          SizedBox(height: 10),
          Obx(() {
            if (controller.isOverview.value) {
              // Show loading indicator
              if (controller.isLoading.value) {
                return Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF2F7FA6)),
                  ),
                );
              }

              return Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    // Attendance Rankings Title
                    Text(
                      'Attendance Rankings',
                      style: context.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E546E),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Rankings List
                    Obx(() {
                      final rankings = controller.getAttendanceRankings();

                      if (rankings.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Color(0xffF3F4F6)),
                          ),
                          child: Text(
                            'No attendance data available',
                            style: context.textTheme.bodyMedium!.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: rankings.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final ranking = rankings[index];
                          return _buildRankingCard(context, ranking, index + 1);
                        },
                      );
                    }),
                  ],
                ),
              );
            } else {
              // Individual tab - fetch player list when first shown
              if (controller.playerList.isEmpty &&
                  !controller.isLoadingPlayers.value) {
                controller.fetchPlayerList();
              }

              return Expanded(
                child: Obx(() {
                  // Show loading indicator
                  if (controller.isLoadingPlayers.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2F7FA6),
                      ),
                    );
                  }

                  // Show empty state
                  if (controller.playerList.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No players found',
                              style: context.textTheme.titleMedium!.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Show player list
                  return ListView(
                    padding: EdgeInsets.all(16),
                    children: [
                      Text('Player List', style: context.textTheme.titleMedium),
                      SizedBox(height: 10),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final player = controller.playerList[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(
                                () => IndividualAnalysisScreen(),
                                arguments: {
                                  'playerId': player.player.id,
                                  'playerName': player.displayName,
                                  'playerImageUrl': player.player.imageUrl,
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFF2F7FA6).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Color(0xFF2F7FA6).withOpacity(0.15),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: Color(0xFF2F7FA6),
                                  backgroundImage:
                                      player.player.imageUrl != null &&
                                          player.player.imageUrl!.isNotEmpty
                                      ? NetworkImage(player.player.imageUrl!)
                                      : null,
                                  child:
                                      player.player.imageUrl == null ||
                                          player.player.imageUrl!.isEmpty
                                      ? Text(
                                          player.initials,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                                title: Text(
                                  player.displayName,
                                  style: context.textTheme.bodyLarge,
                                ),
                                subtitle: player.position != null
                                    ? Text(
                                        player.position!,
                                        style: context.textTheme.bodySmall!
                                            .copyWith(color: Colors.grey),
                                      )
                                    : null,
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return SizedBox(height: 6);
                        },
                        itemCount: controller.playerList.length,
                      ),
                    ],
                  );
                }),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildRankingCard(
    BuildContext context,
    AttendanceRankingData ranking,
    int position,
  ) {
    final colors = [Color(0xFFFFD700), Color(0xFFC0C0C0), Color(0xFFCD7F32)];
    final badgeColor = position <= 3 ? colors[position - 1] : Color(0xFFE8E8E8);

    return GestureDetector(
      onTap: () {
        Get.to(
          () => IndividualAnalysisScreen(),
          arguments: {
            'playerId': ranking.player.id,
            'playerName': ranking.playerName,
            'playerImageUrl': ranking.player.imageUrl,
          },
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color.fromARGB(113, 47, 126, 166)),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF2F7FA6).withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: rank badge, name, overall score
            Row(
              children: [
                // Rank badge
                if (position <= 3)
                  Image.asset(
                    position == 1
                        ? 'assets/analytics/rank_1.png'
                        : position == 2
                        ? 'assets/analytics/rank_2.png'
                        : 'assets/analytics/rank_3.png',
                    width: 42,
                    height: 42,
                  )
                else
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: badgeColor.withOpacity(0.3),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$position',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ),
                  ),
                SizedBox(width: 12),
                // Player avatar and name
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Color(0xFF2F7FA6),
                  backgroundImage:
                      ranking.player.imageUrl != null &&
                          ranking.player.imageUrl!.isNotEmpty
                      ? NetworkImage(ranking.player.imageUrl!)
                      : null,
                  child:
                      ranking.player.imageUrl == null ||
                          ranking.player.imageUrl!.isEmpty
                      ? Text(
                          ranking.initials,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        )
                      : null,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ranking.playerName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E546E),
                        ),
                      ),
                    ],
                  ),
                ),
                // Overall percentage
                Column(
                  children: [
                    Text(
                      '${ranking.overallAttendance.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2F7FA6),
                      ),
                    ),
                    Text(
                      'Overall',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2F7FA6).withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            // Category badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (ranking.trainingAttendance != null)
                  _buildCategoryBadge(
                    'Training',
                    ranking.trainingAttendance!,
                    Color(0xFFE5D94D),
                  ),
                if (ranking.matchAttendance != null)
                  _buildCategoryBadge(
                    'Matches',
                    ranking.matchAttendance!,
                    Color(0xFFE5D94D),
                  ),
                if (ranking.gymAttendance != null)
                  _buildCategoryBadge(
                    'Gym',
                    ranking.gymAttendance!,
                    Color(0xFFE5D94D),
                  ),
                if (ranking.personalSessions > 0)
                  _buildPersonalBadge(
                    'Personal',
                    ranking.personalSessions,
                    Color(0xFFE5D94D),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String label, double percentage, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 6),
          Text(
            '$label ${percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalBadge(String label, int count, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 6),
          Text(
            '$label $count',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class FitnessAnalyticsTab extends StatefulWidget {
  final AnalyticsController controller;

  const FitnessAnalyticsTab({super.key, required this.controller});

  @override
  State<FitnessAnalyticsTab> createState() => _FitnessAnalyticsTabState();
}

class _FitnessAnalyticsTabState extends State<FitnessAnalyticsTab> {
  late int selectedTestIndex;

  @override
  void initState() {
    super.initState();
    selectedTestIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Obx(() {
        if (widget.controller.isLoadingFitness.value) {
          return Center(
            child: CircularProgressIndicator(color: Color(0xFF2F7FA6)),
          );
        }

        final tests = widget.controller.fitnessTests;

        if (tests.isEmpty) {
          return Center(child: Text('No fitness data available'));
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Test selection tabs
              SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(tests.length, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedTestIndex = index;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 8),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selectedTestIndex == index
                              ? Color(0xFF2F7FA6)
                              : Colors.transparent,
                          border: Border.all(
                            color: selectedTestIndex == index
                                ? Color(0xFF2F7FA6)
                                : Color(0xFFE0E0E0),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tests[index].testName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: selectedTestIndex == index
                                ? Colors.white
                                : Color(0xFF666666),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              SizedBox(height: 16),
              // Team average card
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color.fromARGB(113, 47, 126, 166),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF2F7FA6).withOpacity(0.1),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tests[selectedTestIndex].testName} - Team Average',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF666666),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tests[selectedTestIndex].average.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2F7FA6),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFF52C41A).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '+0.0',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF52C41A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Players list heading
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Player Performance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E546E),
                  ),
                ),
              ),
              SizedBox(height: 10),
              // Player performance cards
              if (tests[selectedTestIndex].playerResults.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: tests[selectedTestIndex].playerResults.length,
                    separatorBuilder: (context, index) => SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final playerResult =
                          tests[selectedTestIndex].playerResults[index];
                      return Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Color(0xFFE0E0E0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  playerResult.playerName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E546E),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  tests[selectedTestIndex].testName,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF999999),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  playerResult.score.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2F7FA6),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        (playerResult.score >=
                                            tests[selectedTestIndex].average)
                                        ? Color(0xFF52C41A).withOpacity(0.15)
                                        : Color(0xFFFF4D4F).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    (playerResult.score >=
                                            tests[selectedTestIndex].average)
                                        ? '+${(playerResult.score - tests[selectedTestIndex].average).toStringAsFixed(1)}'
                                        : '-${(tests[selectedTestIndex].average - playerResult.score).toStringAsFixed(1)}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          (playerResult.score >=
                                              tests[selectedTestIndex].average)
                                          ? Color(0xFF52C41A)
                                          : Color(0xFFFF4D4F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'No individual player data available',
                    style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
