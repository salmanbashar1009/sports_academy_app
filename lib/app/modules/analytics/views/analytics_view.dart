import 'package:bikelog_strive_app/app/modules/analytics/bindings/individual_analysis_binding.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/individual_analysis.dart';
import 'package:bikelog_strive_app/app/modules/analytics/views/widget/toggle_button.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/data/models/analytics/fitness_analytics_model_v2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/analytics_controller.dart';
import 'package:bikelog_strive_app/app/modules/analytics/controllers/individual_analysis_controller.dart';

class AnalyticsView extends GetView<AnalyticsController> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnalyticsController());
    return Scaffold(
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
                  bottom: BorderSide(color: Color(0xff1E546E), width: 2),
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
          AnalyticTab(controller: controller),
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
                    Text(
                      'Attendance Rankings',
                      style: context.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E546E),
                      ),
                    ),
                    SizedBox(height: 12),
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
              if (controller.playerList.isEmpty &&
                  !controller.isLoadingPlayers.value) {
                controller.fetchPlayerList();
              }

              return Expanded(
                child: Obx(() {
                  if (controller.isLoadingPlayers.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2F7FA6),
                      ),
                    );
                  }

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
                              Get.delete<IndividualAnalysisController>();
                              Get.to(
                                () => IndividualAnalysisScreen(),
                                binding: IndividualAnalysisBinding(),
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
        Get.delete<IndividualAnalysisController>();
        Get.to(
          () => IndividualAnalysisScreen(),
          binding: IndividualAnalysisBinding(),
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
            Row(
              children: [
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

        final fitnessData = widget.controller.fitnessAnalytics.value;

        if (fitnessData == null || fitnessData.data.isEmpty) {
          return Center(child: Text('No fitness data available'));
        }

        final testNames = fitnessData.data.keys.toList();

        if (selectedTestIndex >= testNames.length) {
          selectedTestIndex = 0;
        }

        final currentTestName = testNames[selectedTestIndex];
        final currentTestScores = fitnessData.data[currentTestName] ?? [];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(testNames.length, (index) {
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
                          testNames[index],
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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentTestName,
                      style: context.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E546E),
                      ),
                    ),
                    SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: currentTestScores.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final score = currentTestScores[index];
                        return _buildFitnessScoreCard(context, score);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFitnessScoreCard(
    BuildContext context,
    PlayerFitnessScore score,
  ) {
    final medalColor = score.medal.toLowerCase() == 'gold'
        ? Colors.amber
        : score.medal.toLowerCase() == 'silver'
        ? Color(0xFFC0C0C0)
        : Color(0xFFCD7F32);

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: medalColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Center(
              child: Text(
                score.rank.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: medalColor,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score.fullName,
                  style: context.textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  score.date.toString().split(' ')[0],
                  style: context.textTheme.bodySmall!.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                score.score.toStringAsFixed(2),
                style: context.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2F7FA6),
                ),
              ),
              if (score.change != null)
                Text(
                  '${score.change! > 0 ? '+' : ''}${score.change!.toStringAsFixed(2)}%',
                  style: context.textTheme.bodySmall!.copyWith(
                    color: score.change! > 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
