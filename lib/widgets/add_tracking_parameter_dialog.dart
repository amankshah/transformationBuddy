import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tracking_parameters_provider.dart';
import '../models/tracking_parameter.dart';

class AddTrackingParameterDialog extends ConsumerStatefulWidget {
  const AddTrackingParameterDialog({super.key});

  @override
  ConsumerState<AddTrackingParameterDialog> createState() => _AddTrackingParameterDialogState();
}

class _AddTrackingParameterDialogState extends ConsumerState<AddTrackingParameterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _unitController = TextEditingController();
  TrackingFrequency _selectedFrequency = TrackingFrequency.daily;

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Tracking Parameter'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g., Weight, Body Fat %',
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                  hintText: 'e.g., kg, lbs, %',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a unit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TrackingFrequency>(
                value: _selectedFrequency,
                decoration: const InputDecoration(
                  labelText: 'Tracking Frequency',
                ),
                items: TrackingFrequency.values.map((frequency) {
                  return DropdownMenuItem(
                    value: frequency,
                    child: Text(frequency.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedFrequency = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Suggested metrics: Weight, Body Fat %, Muscle Mass, Chest Size, Waist Size, Workout Duration, Calories',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ref.read(trackingParametersProvider.notifier).addTrackingParameter(
            name: _nameController.text.trim(),
            unit: _unitController.text.trim(),
            frequency: _selectedFrequency,
          );
      Navigator.pop(context);
    }
  }
}

