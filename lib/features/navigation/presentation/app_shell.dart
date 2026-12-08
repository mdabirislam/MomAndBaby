import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/user_provider.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../daily_care/presentation/screens/kick_counter_screen.dart';
import '../../daily_care/presentation/screens/symptom_tracker_screen.dart';
import '../../daily_care/presentation/widgets/daily_summary_card.dart';
import '../../daily_care/presentation/widgets/water_tracker_widget.dart';
import '../../diary/presentation/screens/diary_list_screen.dart';
import '../../emergency/presentation/emergency_screen.dart';
import '../../medicines/presentation/screens/medicine_list_screen.dart';
import '../../weekly_guide/presentation/weekly_guide_screen.dart';
import '../../baby/domain/baby_growth_info.dart';
import '../../baby/presentation/widgets/baby_development_images.dart';
import '../../planner/presentation/screens/planner_screen.dart';
import '../../companion/presentation/screens/our_space_screen.dart';
import '../../knowledge_assistant/presentation/knowledge_assistant_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _pages = <Widget>[
    DashboardScreen(),
    _BabyTab(),
    _CareTab(),
    PlannerScreen(),
    _MoreTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'হোম',
          ),
          NavigationDestination(
            icon: Icon(Icons.child_friendly_outlined),
            selectedIcon: Icon(Icons.child_friendly),
            label: 'শিশু',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'যত্ন',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'পরিকল্পনা',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'আরও',
          ),
        ],
      ),
    );
  }
}

class _BabyTab extends ConsumerWidget {
  const _BabyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(pregnancyProgressProvider);
    final guideWeek = (progress['week'] ?? 1).clamp(1, 40).toInt();
    final completedWeeks = (progress['weeks'] ?? 0).clamp(0, 40).toInt();
    final day = (progress['day'] ?? 0).clamp(0, 6).toInt();
    final percentage = ((progress['progress'] as num?)?.toDouble() ?? 0)
        .clamp(0.0, 1.0)
        .toDouble();
    final growthInfo = BabyGrowthInfo.forWeek(guideWeek);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        title: const Text('আমার শিশু'),
        backgroundColor: const Color(0xFFFFF8FA),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFEAF0), Color(0xFFFFF1E8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'তোমার ছোট্ট সোনামণি',
                        style: TextStyle(
                          color: Color(0xFF343044),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        growthInfo.trimester,
                        style: const TextStyle(
                          color: Color(0xFF76566A),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'গর্ভকাল: $completedWeeks সপ্তাহ $day দিন',
                  style: const TextStyle(
                    color: Color(0xFF777486),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                BabyDevelopmentImages(week: guideWeek, compact: true),
                Text(
                  'সপ্তাহ $guideWeek · ${growthInfo.title}',
                  style: const TextStyle(
                    color: Color(0xFF343044),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  growthInfo.description,
                  style: const TextStyle(
                    color: Color(0xFF625D6D),
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: percentage,
                    minHeight: 8,
                    backgroundColor: Colors.white,
                    color: const Color(0xFFE982A5),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${(percentage * 100).round()}% গর্ভকাল অতিক্রান্ত (আনুমানিক)',
                  style: const TextStyle(
                    color: Color(0xFF777486),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WeeklyGuideScreen(week: guideWeek),
                      ),
                    ),
                    icon: const Icon(Icons.auto_stories_outlined),
                    label: const Text('এই সপ্তাহের বিস্তারিত দেখুন'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB96783),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _InfoPanel(
            title: 'চিত্রটি সম্পর্কে',
            message: 'এটি গর্ভাবস্থার ধাপ বোঝানোর জন্য তৈরি প্রতীকী চিত্র। শিশুর প্রকৃত আকার, অবস্থান বা শারীরিক গঠন নির্ণয়ের জন্য এটি ব্যবহার করবেন না। প্রকৃত বৃদ্ধি ব্যক্তি ও গর্ভাবস্থা ভেদে আলাদা হতে পারে।',
          ),
          const SizedBox(height: 16),
          const Text(
            'সপ্তাহভিত্তিক যাত্রা',
            style: TextStyle(
              color: Color(0xFF343044),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _BabyMilestoneTile(
            title: 'প্রথম ত্রৈমাসিক',
            weeks: 'সপ্তাহ ১–১৩',
            description: 'প্রাথমিক গঠন ও অঙ্গ-প্রত্যঙ্গের বিকাশ',
            icon: Icons.spa_outlined,
            onTap: () => _open(context, const WeeklyGuideScreen(week: 8)),
          ),
          _BabyMilestoneTile(
            title: 'দ্বিতীয় ত্রৈমাসিক',
            weeks: 'সপ্তাহ ১৪–২৭',
            description: 'শরীরের বৃদ্ধি ও নড়াচড়ার বিকাশ',
            icon: Icons.child_care_outlined,
            onTap: () => _open(context, const WeeklyGuideScreen(week: 20)),
          ),
          _BabyMilestoneTile(
            title: 'তৃতীয় ত্রৈমাসিক',
            weeks: 'সপ্তাহ ২৮–৪০',
            description: 'অঙ্গ-প্রত্যঙ্গের পরিপক্বতা ও জন্মের প্রস্তুতি',
            icon: Icons.favorite_outline,
            onTap: () => _open(context, const WeeklyGuideScreen(week: 32)),
          ),
        ],
      ),
    );
  }
}

class _BabyMilestoneTile extends StatelessWidget {
  const _BabyMilestoneTile({
    required this.title,
    required this.weeks,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String weeks;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFFFE9EF),
        child: Icon(icon, color: const Color(0xFF9D5D77)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('$weeks · $description'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _CareTab extends ConsumerWidget {
  const _CareTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('মায়ের যত্ন')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const DailySummaryCard(),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: WaterTrackerWidget(),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          icon: Icons.monitor_heart_outlined,
          title: 'উপসর্গের ডায়েরি',
          subtitle: 'আজকের অনুভূতি ও অস্বস্তি নথিভুক্ত করুন',
          onTap: () => _open(context, const SymptomTrackerScreen()),
        ),
        _SectionCard(
          icon: Icons.medication_outlined,
          title: 'ওষুধের তালিকা',
          subtitle: 'ওষুধ ও গ্রহণের লগ',
          onTap: () => _open(context, const MedicineListScreen()),
        ),
        _SectionCard(
          icon: Icons.child_friendly,
          title: 'কিক কাউন্টার',
          subtitle: 'শিশুর নড়াচড়ার সেশন নথিভুক্ত করুন',
          onTap: () => _open(context, const KickCounterScreen()),
        ),
        const SizedBox(height: 8),
        const _InfoPanel(
          title: 'স্বাস্থ্য সংক্রান্ত সতর্কতা',
          message: 'এই ট্র্যাকারগুলো ব্যক্তিগত তথ্য সংরক্ষণের জন্য। কোনো উপসর্গ গুরুতর বা হঠাৎ শুরু হলে অ্যাপের রেকর্ডের জন্য অপেক্ষা না করে চিকিৎসা নিন। কিক কাউন্ট শিশুর নড়াচড়া কমে যাওয়ার ক্ষেত্রে চিকিৎসা নেওয়া বিলম্বিত করার কারণ নয়।',
        ),
      ],
    ),
  );
}

class _MoreTab extends ConsumerWidget {
  const _MoreTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('আরও')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(profile?.name ?? 'ব্যবহারকারী'),
              subtitle: const Text('Mom & Baby প্রোফাইল'),
            ),
          ),
          _MenuTile(
            icon: Icons.auto_awesome_outlined,
            title: 'জ্ঞান সহায়ক',
            subtitle: 'অফলাইনে গর্ভাবস্থার তথ্য খুঁজুন',
            onTap: () => _open(context, const KnowledgeAssistantScreen()),
          ),
          _MenuTile(
            icon: Icons.menu_book_outlined,
            title: 'মেমোরি ডায়েরি',
            onTap: () => _open(context, const DiaryListScreen()),
          ),
          _MenuTile(
            icon: Icons.emergency_outlined,
            title: 'জরুরি যোগাযোগ',
            onTap: () => _open(context, const EmergencyScreen()),
          ),
          _MenuTile(
            icon: Icons.people_outline,
            title: 'Our Space',
            subtitle: 'একসাথে কথা, যত্ন ও ছোট পরিকল্পনা',
            onTap: () => _open(context, const OurSpaceScreen()),
          ),
          const _MenuTile(
            icon: Icons.settings_outlined,
            title: 'সেটিংস',
            subtitle: 'পরবর্তী ধাপে যুক্ত হবে',
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(icon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.title, required this.message});
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer
          .withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(message),
      ],
    ),
  );
}

void _open(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
