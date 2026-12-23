import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/icon/prayer_bg.png',
              fit: BoxFit.cover,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Iconsax.arrow_left_2, color: Colors.white),
                      const Text(
                        'Prayer',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white30),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: const [
                            Icon(Iconsax.location, size: 16, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Mosques',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Arc + Info
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // ✅ Background Circular Image Only
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Image.asset(
                        'assets/icon/prayer_w.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    // ✅ Prayer Text and Time - Ensure NO white background here
                    Column(
                      children: const [
                        Text(
                          'Next Prayer Will Start At',
                          style: TextStyle(color: Colors.black87, fontSize: 14),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '01:30:00 PM',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PrayerDetailItem(
                              icon: Iconsax.clock,
                              label: 'Dhuhr',
                              time: '01:30 PM',
                              color: Colors.black,
                            ),
                            SizedBox(width: 40),
                            PrayerDetailItem(
                              icon: Iconsax.lamp,
                              label: 'Iftar',
                              time: '07:16 PM',
                              color: Colors.black,
                            ),
                          ],
                        ),
                      ],
                    ),

                  ],
                ),


                const SizedBox(height: 30),

                // Rounded White Panel
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/icon/prayerw.png'), // ✅ Your background image
                        fit: BoxFit.cover,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Container(
                       decoration: const BoxDecoration(

                         borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Center(
                              child: Column(
                                children: const [
                                  Text(
                                    '6 Sha’ban 1446 AH',
                                    style: TextStyle(color: Colors.black87, fontSize: 16),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '12:35 PM',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '@Indore, India',
                                    style: TextStyle(color: Colors.black54, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Prayer Times List
                            const PrayerTimeTile(name: 'Fajr', time: '05:10 AM'),
                            PrayerTimeTile(name: 'Dhuhr', time: '01:30 PM'),
                            PrayerTimeTile(name: 'Asr', time: '04:55 PM'),
                            PrayerTimeTile(name: 'Maghrib', time: '06:10 PM'),
                            PrayerTimeTile(name: 'Isha', time: '06:50 AM'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrayerDetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;
  final Color color;

  const PrayerDetailItem({
    super.key,
    required this.icon,
    required this.label,
    required this.time,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
        Text(time, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class PrayerTimeTile extends StatelessWidget {
  final String name;
  final String time;

  const PrayerTimeTile({
    super.key,
    required this.name,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF7F9FB),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Iconsax.notification_bing, color: Colors.blueGrey),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text(
          time,
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
