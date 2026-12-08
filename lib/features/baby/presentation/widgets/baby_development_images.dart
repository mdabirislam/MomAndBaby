import 'package:material_ui/material_ui.dart';

/// Original Medical Artist image paths. Source filenames are preserved.
class BabyDevelopmentImageAssets {
  const BabyDevelopmentImageAssets._();

  static int _safeWeek(int week) => week.clamp(1, 40).toInt();

  static String foetus(int week) {
    final safeWeek = _safeWeek(week);
    final suffix = safeWeek >= 3 && safeWeek <= 20 ? '-white' : '';
    return 'assets/images/baby/foetus/week-$safeWeek-pregnancy-foetus$suffix.png';
  }

  static String motherAndBaby(int week) {
    final safeWeek = _safeWeek(week);
    final filename = safeWeek <= 14
        ? 'week-$safeWeek-pregnancy-fetal-development.png'
        : safeWeek == 15
        ? 'week-15-pregnancy-fetal-development-1.png'
        : 'week-$safeWeek-pregnancy-foetal-development.png';
    return 'assets/images/baby/foetal_development/$filename';
  }

  static bool isEarlyDatingWeek(int week) => _safeWeek(week) <= 2;
}

class BabyDevelopmentImages extends StatefulWidget {
  const BabyDevelopmentImages({
    super.key,
    required this.week,
    this.compact = false,
  });

  final int week;
  final bool compact;

  @override
  State<BabyDevelopmentImages> createState() => _BabyDevelopmentImagesState();
}

class _BabyDevelopmentImagesState extends State<BabyDevelopmentImages> {
  bool _showMotherAndBaby = false;

  @override
  void didUpdateWidget(covariant BabyDevelopmentImages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.week != widget.week) _showMotherAndBaby = false;
  }

  @override
  Widget build(BuildContext context) {
    final week = widget.week.clamp(1, 40).toInt();
    final title = _showMotherAndBaby ? 'মায়ের গর্ভে' : 'শিশুর ছবি';
    final asset = _showMotherAndBaby
        ? BabyDevelopmentImageAssets.motherAndBaby(week)
        : BabyDevelopmentImageAssets.foetus(week);
    final imageHeight = widget.compact ? 280.0 : 330.0;
    final heroTag = 'baby-${_showMotherAndBaby ? 'womb' : 'foetus'}-week-$week';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF5EDF1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _viewChoice('শিশুর ছবি', false),
              _viewChoice('মায়ের গর্ভে', true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: const Color(0xFFFFF8FA),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _showFullscreen(context, asset, title, heroTag, week),
            child: Container(
              height: imageHeight,
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF0E5EA)),
              ),
              child: Hero(
                tag: heroTag,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Image.asset(
                    asset,
                    key: ValueKey(asset),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) =>
                        const _ImageFallback(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.zoom_in_rounded, size: 15, color: Color(0xFF8A7180)),
            SizedBox(width: 4),
            Text(
              'ছবিতে চাপ দিয়ে বড় করে দেখুন',
              style: TextStyle(color: Color(0xFF8A7180), fontSize: 11),
            ),
          ],
        ),
        if (BabyDevelopmentImageAssets.isEarlyDatingWeek(week)) ...[
          const SizedBox(height: 8),
          const Text(
            'গর্ভকাল শেষ মাসিকের প্রথম দিন থেকে গণনা করা হয়। প্রথম দুই সপ্তাহে সাধারণত নিষেক হয়নি; ছবিটি কেবল প্রাথমিক বিকাশের ধারাবাহিকতা বোঝাতে ব্যবহৃত।',
            style: TextStyle(
              color: Color(0xFF777486),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  Widget _viewChoice(String label, bool motherAndBaby) {
    final selected = _showMotherAndBaby == motherAndBaby;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _showMotherAndBaby = motherAndBaby),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF70465E)
                    : const Color(0xFF777486),
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullscreen(
    BuildContext context,
    String asset,
    String title,
    String heroTag,
    int week,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: const Color(0xFFFFF8FA),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$title · সপ্তাহ $week',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF343044),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'বন্ধ করুন',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 5,
                    child: Hero(
                      tag: heroTag,
                      child: Image.asset(
                        asset,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        errorBuilder: (context, error, stack) =>
                            const _ImageFallback(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();
  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    color: const Color(0xFFF5EDF0),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFF9A8790),
          size: 30,
        ),
        SizedBox(height: 6),
        Text(
          'ছবিটি পাওয়া যায়নি',
          style: TextStyle(color: Color(0xFF777486), fontSize: 11),
        ),
      ],
    ),
  );
}
