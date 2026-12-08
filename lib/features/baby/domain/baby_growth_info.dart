/// Presentation guidance for the symbolic baby-growth illustration.
///
/// These stages are broad educational groupings, not clinical measurements.
class BabyGrowthInfo {
  const BabyGrowthInfo({
    required this.title,
    required this.description,
    required this.trimester,
    required this.illustrationStage,
  });

  final String title;
  final String description;
  final String trimester;
  final int illustrationStage;

  static BabyGrowthInfo forWeek(int week) {
    final safeWeek = week.clamp(1, 40);

    if (safeWeek <= 2) {
      return const BabyGrowthInfo(
        title: 'গর্ভধারণের প্রস্তুতির সময়',
        description: 'গর্ভকাল শেষ মাসিকের প্রথম দিন থেকে গণনা করা হয়। তাই প্রথম দুই সপ্তাহ সাধারণত ডিম্বস্ফোটনের আগের সময়; তখনও ভ্রূণ তৈরি হয় না।',
        trimester: 'প্রথম ত্রৈমাসিক',
        illustrationStage: 0,
      );
    }
    if (safeWeek <= 8) {
      return const BabyGrowthInfo(
        title: 'প্রাথমিক ভ্রূণীয় বিকাশ',
        description: 'নিষেকের পর কোষ বিভাজন ও প্রাথমিক গঠন তৈরি হতে থাকে। এই সময়ের বিকাশ দ্রুত হলেও আকারের তুলনা কেবল আনুমানিক।',
        trimester: 'প্রথম ত্রৈমাসিক',
        illustrationStage: 1,
      );
    }
    if (safeWeek <= 13) {
      return const BabyGrowthInfo(
        title: 'অঙ্গ-প্রত্যঙ্গের বিকাশ',
        description: 'এ পর্যায়ে ভ্রূণকে চিকিৎসাবিজ্ঞানে ফিটাস বলা হয়। শরীরের গঠন আরও স্পষ্ট হয় এবং অঙ্গ-প্রত্যঙ্গের বিকাশ চলতে থাকে।',
        trimester: 'প্রথম ত্রৈমাসিক',
        illustrationStage: 2,
      );
    }
    if (safeWeek <= 27) {
      return const BabyGrowthInfo(
        title: 'বৃদ্ধি ও নড়াচড়ার সময়',
        description: 'শিশুর শরীরের আকার ও ওজন বাড়ে, অঙ্গ-প্রত্যঙ্গ পরিণত হতে থাকে। নড়াচড়া অনুভবের সময় ব্যক্তি ভেদে আলাদা হতে পারে।',
        trimester: 'দ্বিতীয় ত্রৈমাসিক',
        illustrationStage: 3,
      );
    }
    return const BabyGrowthInfo(
      title: 'পরিপক্বতা ও জন্মের প্রস্তুতি',
      description: 'শিশুর মস্তিষ্ক, ফুসফুসসহ বিভিন্ন অঙ্গের পরিপক্বতা চলতে থাকে এবং শরীরে চর্বি জমে। জন্মের প্রস্তুতি ধীরে ধীরে এগোয়।',
      trimester: 'তৃতীয় ত্রৈমাসিক',
      illustrationStage: 4,
    );
  }
}
