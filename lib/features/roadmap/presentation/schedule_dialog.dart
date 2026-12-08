import 'package:flutter/material.dart';

import '../data/program.dart';
import '../data/roadmap_schedule.dart';

class ScheduleDialog extends StatefulWidget {
  const ScheduleDialog({super.key, required this.schedule});

  final RoadmapSchedule schedule;

  @override
  State<ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends State<ScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weeks = TextEditingController(
    text: '${widget.schedule.weeks}',
  );
  late DateTime _startDate =
      widget.schedule.startDate ?? RoadmapSchedule.dateOnly(DateTime.now());
  late final List<int> _weekdays = List.of(widget.schedule.weekdays);
  late DateTimeRange? _break = widget.schedule.breakStart == null
      ? null
      : DateTimeRange(
          start: widget.schedule.breakStart!,
          end: widget.schedule.breakEnd!,
        );

  @override
  void dispose() {
    _weeks.dispose();
    super.dispose();
  }

  Future<void> _selectStart() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (selected != null && mounted) setState(() => _startDate = selected);
  }

  Future<void> _selectBreak() async {
    final selected = await showDateRangePicker(
      context: context,
      initialDateRange: _break,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (selected != null && mounted) setState(() => _break = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      RoadmapSchedule(
        startDate: _startDate,
        weeks: int.parse(_weeks.text.trim()),
        weekdays: _weekdays,
        breakStart: _break?.start,
        breakEnd: _break?.end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    String date(DateTime value) => localizations.formatMediumDate(value);
    return AlertDialog(
      title: const Text('Your schedule'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Changing your schedule resets your workout progress.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _selectStart,
                  icon: const Icon(Icons.calendar_today),
                  label: Text('Start: ${date(_startDate)}'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _weeks,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Program length (weeks)',
                  ),
                  validator: (value) {
                    final weeks = int.tryParse(value?.trim() ?? '');
                    if (weeks == null || weeks < 1 || weeks > 52) {
                      return 'Enter a number from 1 to 52.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'WORKOUT DAYS',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                for (var index = 0; index < Program.workouts.length; index++)
                  DropdownButtonFormField<int>(
                    initialValue: _weekdays[index],
                    decoration: InputDecoration(
                      labelText: Program.workouts[index].title,
                    ),
                    items: [
                      for (var day = 1; day <= 7; day++)
                        DropdownMenuItem(
                          value: day,
                          child: Text(
                            const [
                              'Monday',
                              'Tuesday',
                              'Wednesday',
                              'Thursday',
                              'Friday',
                              'Saturday',
                              'Sunday',
                            ][day - 1],
                          ),
                        ),
                    ],
                    onChanged: (day) {
                      if (day != null) setState(() => _weekdays[index] = day);
                    },
                    validator: (day) =>
                        _weekdays.where((value) => value == day).length > 1
                        ? 'Choose a different weekday.'
                        : null,
                  ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _selectBreak,
                  icon: const Icon(Icons.event_busy),
                  label: Text(
                    _break == null
                        ? 'Choose optional gym break'
                        : '${date(_break!.start)} - ${date(_break!.end)}',
                  ),
                ),
                if (_break != null)
                  TextButton(
                    onPressed: () => setState(() => _break = null),
                    child: const Text('Remove break'),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Workouts pause during your break and resume on their selected weekdays.',
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save schedule')),
      ],
    );
  }
}
