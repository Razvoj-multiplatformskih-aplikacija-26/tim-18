import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../text/location_messages.dart';

/// The marshal's position on the report form. A report goes without it when
/// the phone cannot tell (no capability, no permission, location off): the
/// form says why and never blocks the report.
class PositionField extends StatelessWidget {
  const PositionField({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        final (icon, text, canRetry) = switch (state) {
          LocationIdle() || LocationLocating() => (Icons.my_location, 'Određujem poziciju…', false),
          LocationKnown(:final result) => (
            result is LocationFound ? Icons.location_on : Icons.location_off,
            locationMessage(result),
            result is! LocationFound && result is! LocationUnavailable,
          ),
        };
        return InputDecorator(
          decoration: const InputDecoration(labelText: 'Pozicija marshala', border: OutlineInputBorder()),
          child: Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(text, key: const Key('position-text'))),
              if (state is LocationLocating)
                const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              else if (canRetry || state is LocationKnown && state.result is LocationFound)
                IconButton(
                  key: const Key('position-retry'),
                  tooltip: 'Odredi ponovo',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => context.read<LocationBloc>().add(const LocationRequested()),
                ),
            ],
          ),
        );
      },
    );
  }
}
