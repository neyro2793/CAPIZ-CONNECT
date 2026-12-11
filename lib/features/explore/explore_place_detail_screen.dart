import 'package:material_ui/material_ui.dart';

import 'explore_place_card.dart';
import 'models/explore_place.dart';

class ExplorePlaceDetailScreen extends StatelessWidget {
  const ExplorePlaceDetailScreen({
    required this.place,
    required this.areaName,
    this.onDirectionRequest,
    super.key,
  });

  final ExplorePlace place;
  final String areaName;
  final Future<void> Function()? onDirectionRequest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ExplorePlaceCard(
                place: place,
                areaName: areaName,
                onDirectionRequest: onDirectionRequest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
