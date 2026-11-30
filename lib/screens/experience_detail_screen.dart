import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});
  final Experience experience;

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(experience.title)),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (experience.thumbnail.isNotEmpty)
            Image.network(
              experience.thumbnail,
              errorBuilder: (_, __, ___) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Thumbnail tidak dapat dimuat.'),
              ),
            ),
          Text(experience.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text('Category: ${experience.category}'),
          const SizedBox(height: 8),
          Text('Periode: ${_date(experience.startedAt)} - ${experience.isCurrent ? 'Sekarang' : _date(experience.endedAt!)}'),
          const SizedBox(height: 12),
          Text(experience.description),
          const SizedBox(height: 12),
          Text('Stars: ${experience.starCount}'),
          if (experience.starredByNames.isNotEmpty)
            Text('Starred by: ${experience.starredByNames}'),
        ],
      ),
    ),
  );
}
