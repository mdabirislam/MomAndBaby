import 'package:material_ui/material_ui.dart';

/// Loads the original Medical Artist illustrations for the selected
/// LMP-based guide week. The source filenames are intentionally preserved.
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

class BabyDevelopmentImages extends StatelessWidget {
  const BabyDevelopmentImages({
    super.key,
    required this.week,
    this.compact = false,
  });

  final int week;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final safeWeek = week.clamp(1, 40).toInt();
    final imageHeight = compact ? 142.0 : 184.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _imageCard(
                context,
                title: 'শিশুর বিকাশ',
                subtitle: 'শুধু শিশুর ছবি',
                asset: BabyDevelopmentImageAssets.foetus(safeWeek),
                height: imageHeight,
                heroTag: 'baby-foetus-week-$safeWeek',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _imageCard(
                context,
                title: 'মায়ের গর্ভে',
                subtitle: 'মা ও শিশুর ছবি',
                asset: BabyDevelopmentImageAssets.motherAndBaby(safeWeek),
                height: imageHeight,
                heroTag: 'baby-womb-week-$safeWeek',
              ),
            ),
          ],
        ),
        if (BabyDevelopmentImageAssets.isEarlyDatingWeek(safeWeek)) ...[
          const SizedBox(height: 8),
          const Text(
            'বিশেষ দ্রষ্টব্য: প্রথম দুই সপ্তাহের ছবি প্রাথমিক নিষেক ও কোষবিভাজনের ধারাবাহিকতা বোঝায়। শেষ মাসিকের প্রথম দিন থেকে গর্ভকাল গণনায় এ সময়ে সাধারণত ভ্রূণ তৈরি হয়নি।',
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

  Widget _imageCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String asset,
    required double height,
    required String heroTag,
  }) {
    return Semantics(
      button: true,
      label: '$title, সপ্তাহ ${week.clamp(1, 40)}। বড় করে দেখতে চাপ দিন',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showImage(context, asset, title, heroTag),
        child: Container(
          padding: const EdgeInsets.fromLTRB(7, 9, 7, 9),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1E6EA)),
          ),
          child: Column(
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF343044),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF777486), fontSize: 10),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: height,
                width: double.infinity,
                child: Hero(
                  tag: heroTag,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const _ImageFallback(),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.zoom_in_rounded,
                    size: 13,
                    color: Color(0xFF8A7180),
                  ),
                  SizedBox(width: 3),
                  Text(
                    'বড় করে দেখুন',
                    style: TextStyle(color: Color(0xFF8A7180), fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImage(
    BuildContext context,
    String asset,
    String title,
    String heroTag,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFFFFF8FA),
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$title · সপ্তাহ ${week.clamp(1, 40)}',
                      style: const TextStyle(
                        color: Color(0xFF343044),
                        fontWeight: FontWeight.w800,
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
              Flexible(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: Hero(
                    tag: heroTag,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const _ImageFallback(),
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
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF5EDF0),
        borderRadius: BorderRadius.circular(10),
      ),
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
}
