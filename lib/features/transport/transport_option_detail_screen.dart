import 'package:material_ui/material_ui.dart';

import 'models/transport_option.dart';
import 'transport_option_card.dart';

class TransportOptionDetailScreen extends StatelessWidget {
  const TransportOptionDetailScreen({required this.option, super.key});

  final TransportOption option;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${option.origin} → ${option.destination}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: TransportOptionCard(option: option),
            ),
          ),
        ),
      ),
    );
  }
}
