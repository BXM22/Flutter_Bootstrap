import 'package:flutter/material.dart';

import '../models/workout_set.dart';

class SetTile extends StatelessWidget {
  const SetTile({
    super.key,
    required this.index,
    required this.set,
    required this.onChanged,
    this.onDelete,
    this.suggestedWeight,
  });

  final int index;
  final WorkoutSet set;
  final void Function(WorkoutSet) onChanged;
  final VoidCallback? onDelete;
  final double? suggestedWeight;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('set-${set.hashCode}-$index'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withValues(alpha: 0.35),
        child: const Icon(Icons.check),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Text(
                '${index + 1}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumField(
                  label: 'kg',
                  value: set.weight,
                  onChanged: (v) => onChanged(set.copyWith(weight: v)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _IntField(
                  label: 'reps',
                  value: set.reps,
                  onChanged: (v) => onChanged(set.copyWith(reps: v)),
                ),
              ),
              const SizedBox(width: 4),
              FilterChip(
                label: const Text('Done'),
                selected: set.completed,
                onSelected: (c) => onChanged(set.copyWith(completed: c)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumField extends StatefulWidget {
  const _NumField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final void Function(double) onChanged;

  @override
  State<_NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<_NumField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: _fmt(widget.value));
  }

  @override
  void didUpdateWidget(covariant _NumField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _c.text != _fmt(widget.value)) {
      _c.text = _fmt(widget.value);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      onChanged: (s) {
        final p = double.tryParse(s);
        if (p != null) widget.onChanged(p);
      },
    );
  }
}

class _IntField extends StatefulWidget {
  const _IntField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final void Function(int) onChanged;

  @override
  State<_IntField> createState() => _IntFieldState();
}

class _IntFieldState extends State<_IntField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: '${widget.value}');
  }

  @override
  void didUpdateWidget(covariant _IntField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _c.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: widget.label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      onChanged: (s) {
        final p = int.tryParse(s);
        if (p != null) widget.onChanged(p);
      },
    );
  }
}
