import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tracking_parameters_provider.dart';
import '../../widgets/add_tracking_parameter_dialog.dart';
import 'parameter_detail_screen.dart';

class TrackingParametersScreen extends ConsumerWidget {
  const TrackingParametersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parameters = ref.watch(trackingParametersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Tracking'),
      ),
      body: parameters.isEmpty
          ? _buildEmptyState(context)
          : _buildParametersList(context, parameters),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddParameterDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Metric'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 100,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'No Metrics Yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Add a metric to start tracking your data',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildParametersList(BuildContext context, List parameters) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: parameters.length,
      itemBuilder: (context, index) {
        final parameter = parameters[index];
        final latestValue = parameter.latestValue;
        final entryCount = parameter.entries.length;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ParameterDetailScreen(parameterId: parameter.id),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                    child: Icon(
                      Icons.analytics,
                      size: 30,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Parameter info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          parameter.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        if (latestValue != null)
                          Text(
                            '${latestValue.toStringAsFixed(1)} ${parameter.unit}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          )
                        else
                          Text(
                            'No data yet',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          '$entryCount ${entryCount == 1 ? 'entry' : 'entries'} • ${parameter.frequency.displayName}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddParameterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddTrackingParameterDialog(),
    );
  }
}

