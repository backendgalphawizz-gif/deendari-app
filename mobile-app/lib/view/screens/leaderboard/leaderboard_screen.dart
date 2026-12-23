// ui/leaderboard_screen.dart

import 'package:deenverse/util/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../controller/ledearboard_controller.dart';
import '../../../data/repository/ledearboard_repo.dart';

class LeaderboardScreen extends StatelessWidget {
  final LeaderboardController controller =
      Get.put(LeaderboardController(repo: LeaderboardRepo()));

  @override
  Widget build(BuildContext context) {
    controller.fetchLeaderboard();
    controller.fetchPersonalRank();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title:
            Text("leaderboard".tr, style: const TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/icon/appbarbackground.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        final users = controller.users;
        final totalCoins = users.fold(0, (sum, user) => sum + user.totalPoints);

        return Column(
          children: [
            _buildTopSection(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: const [
                  Text("Top Rankings",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount: users.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final user = users[index];
                  final isTop = index < 3;
                  final rankBadge = getRankBadge(index + 1);

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade300,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      leading: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.teal[100],
                            radius: 26,
                            backgroundImage: user.profilePic != null
                                ? NetworkImage(
                                    "${AppConstants.BASE_URL}/${user.profilePic}")
                                : null,
                            child: user.profilePic == null
                                ? Text(
                                    getInitials(user.name ?? ""),
                                    style: const TextStyle(
                                        color: Colors.teal,
                                        fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                          if (isTop)
                            Positioned(top: 0, right: -6, child: rankBadge),
                        ],
                      ),
                      title: Text(user.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on,
                              color: Colors.amber),
                          const SizedBox(width: 4),
                          Text('${user.totalPoints}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTopSection() {
    return Obx(() {
      final rankData = controller.personalRank.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: const BoxDecoration(
          gradient:
              LinearGradient(colors: [Color(0xFF1A5D2B), Color(0xFF1A5D2B)]),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        child: rankData == null
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Column(
                children: [
                  const Text('Your Total Coins',
                      style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.monetization_on,
                          color: Colors.amber, size: 28),
                      const SizedBox(width: 6),
                      Text(
                        '${rankData.totalPoints}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  rankData.rank == null || rankData.rank == " "
                      ? SizedBox()
                      : Text(
                          'Your Rank: #${rankData.rank ?? ''}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 16),
                        ),
                ],
              ),
      );
    });
  }

  String getInitials(String name) {
    List<String> parts = name.trim().split(' ');
    return parts.length > 1 ? parts[0][0] + parts[1][0] : parts[0][0];
  }

  Widget getRankBadge(int rank) {
    IconData icon;
    Color color;
    switch (rank) {
      case 1:
        icon = Icons.emoji_events;
        color = Colors.amber;
        break;
      case 2:
        icon = Icons.emoji_events;
        color = Colors.grey;
        break;
      case 3:
        icon = Icons.emoji_events;
        color = Colors.brown;
        break;
      default:
        icon = Icons.star;
        color = Colors.transparent;
    }
    return Icon(icon, color: color, size: 20);
  }
}
