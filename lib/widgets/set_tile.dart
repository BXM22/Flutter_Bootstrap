import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/workout_set.dart';
import '../theme/app_theme.dart';

/// Visual style for a set row (matches Performance workout mock).
enum SetRowVisual { completed, active, upcoming }

class SetTile extends StatelessWidget {
  const SetTile({
    super.key,
    required this.index,
    required this.set,
    required this.visual,
    required this.onChanged,
    this.onDelete,
    this.placeholderWeight,
  });

  final int index;
  final WorkoutSet set;
  final SetRowVisual visual;
  final void Function(WorkoutSet) onChanged;
  final VoidCallback? onDelete;
  final double? placeholderWeight;

  static const _outlineVariant = Color(0xFF424936);
  static const _surfaceLowest = Color(0xFF0B1006);

  static String _fmtWeight(double w) {
    if (w % 1 == 0) return w.toStringAsFixed(0);
    return w.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('set-$index-${set.weight}-${set.reps}-${set.completed}'),
      direction: onDelete != null
          ? DismissDirection.endToStart
          : DismissDirection.none,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white70),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: _buildRow(context),
      ),
    );
  }

  Widget _buildRow(BuildContext context) {
    switch (visual) {
      case SetRowVisual.completed:
        return _completedRow();
      case SetRowVisual.active:
        return _activeRow();
      case SetRowVisual.upcoming:
        return _upcomingRow();
    }
  }

  Widget _completedRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: kPerfPrimary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kPerfPrimary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: kPerfPrimary.withValues(alpha: 0.15),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: _gridRow(
        setIndexStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: kPerfPrimary,
        ),
        weightChild: _filledCell(_fmtWeight(set.weight)),
        repsChild: _filledCell(set.reps.toString()),
        action: Material(
          color: kPerfPrimary,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => onChanged(set.copyWith(completed: false)),
            borderRadius: BorderRadius.circular(8),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.check_circle, color: kPerfOnPrimary, size: 22),
            ),
          ),
        ),
      ),
    );
  }

  Widget _activeRow() {
    return _gridRow(
      setIndexStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: kPerfOnSurfaceVariant,
      ),
      weightChild: _ActiveNumField(
        value: set.weight,
        placeholder: placeholderWeight,
        onChanged: (v) => onChanged(set.copyWith(weight: v)),
      ),
      repsChild: _ActiveIntField(
        value: set.reps,
        onChanged: (v) => onChanged(set.copyWith(reps: v)),
      ),
      action: Material(
        color: kPerfSurfaceVariant,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => onChanged(set.copyWith(completed: true)),
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.radio_button_unchecked,
              color: kPerfOnSurfaceVariant,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  Widget _upcomingRow() {
    return Opacity(
      opacity: 0.5,
      child: _gridRow(
        setIndexStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: kPerfOnSurfaceVariant,
        ),
        weightChild: _mutedCell(_fmtWeight(set.weight)),
        repsChild: _mutedCell('${set.reps}'),
        action: Material(
          color: kPerfSurfaceVariant,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => onChanged(set.copyWith(completed: true)),
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.radio_button_unchecked,
                color: kPerfOnSurfaceVariant,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gridRow({
    required TextStyle setIndexStyle,
    required Widget weightChild,
    required Widget repsChild,
    required Widget action,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            '${index + 1}',
            textAlign: TextAlign.center,
            style: setIndexStyle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: weightChild),
        const SizedBox(width: 12),
        Expanded(child: repsChild),
        const SizedBox(width: 12),
        action,
      ],
    );
  }

  Widget _filledCell(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: kPerfSurfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: kPerfOnSurface,
        ),
      ),
    );
  }

  Widget _mutedCell(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: _surfaceLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: kPerfOnSurface,
        ),
      ),
    );
  }
}

class _ActiveNumField extends StatefulWidget {
  const _ActiveNumField({
    required this.value,
    required this.onChanged,
    this.placeholder,
  });

  final double value;
  final void Function(double) onChanged;
  final double? placeholder;

  @override
  State<_ActiveNumField> createState() => _ActiveNumFieldState();
}

class _ActiveNumFieldState extends State<_ActiveNumField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: _fmt(widget.value));
  }

  @override
  void didUpdateWidget(covariant _ActiveNumField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _fmt(widget.value);
    if (oldWidget.value != widget.value && _c.text != next) {
      _c.text = next;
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
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: kPerfOnSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: SetTile._surfaceLowest,
        hintText: widget.placeholder != null ? _fmt(widget.placeholder!) : null,
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: kPerfOnSurfaceVariant.withValues(alpha: 0.6),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SetTile._outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SetTile._outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: kPerfPrimary),
        ),
      ),
      onChanged: (s) {
        final p = double.tryParse(s);
        if (p != null) widget.onChanged(p);
      },
    );
  }
}

class _ActiveIntField extends StatefulWidget {
  const _ActiveIntField({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final void Function(int) onChanged;

  @override
  State<_ActiveIntField> createState() => _ActiveIntFieldState();
}

class _ActiveIntFieldState extends State<_ActiveIntField> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: '${widget.value}');
  }

  @override
  void didUpdateWidget(covariant _ActiveIntField oldWidget) {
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
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: kPerfOnSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: SetTile._surfaceLowest,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SetTile._outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SetTile._outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: kPerfPrimary),
        ),
      ),
      onChanged: (s) {
        final p = int.tryParse(s);
        if (p != null) widget.onChanged(p);
      },
    );
  }
}
