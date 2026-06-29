import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NumericSlider extends StatelessWidget {
  const NumericSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    this.isInteger = false,
    this.decimalPlaces,
    this.normalize,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final bool isInteger;
  final int? decimalPlaces;
  final double Function(double value)? normalize;
  final ValueChanged<double> onChanged;

  String formatValue(double v) {
    if (isInteger) {
      return v.round().toString();
    }
    final places = decimalPlaces ?? (v.abs() > 10 ? 0 : 2);
    return v.toStringAsFixed(places);
  }

  double _applyConstraints(double raw) {
    var result = raw.clamp(min, max);
    if (normalize != null) {
      result = normalize!(result);
    }
    if (isInteger) {
      result = result.roundToDouble();
    }
    return result;
  }

  Future<void> _showInputDialog(BuildContext context) async {
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return _NumericInputDialog(
          label: label,
          min: min,
          max: max,
          initialValue: formatValue(value),
          formatValue: formatValue,
          applyConstraints: _applyConstraints,
        );
      },
    );

    if (result != null) {
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                softWrap: true,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _showInputDialog(context),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  formatValue(value),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: (newValue) => onChanged(_applyConstraints(newValue)),
        ),
      ],
    );
  }
}

class _NumericInputDialog extends StatefulWidget {
  const _NumericInputDialog({
    required this.label,
    required this.min,
    required this.max,
    required this.initialValue,
    required this.formatValue,
    required this.applyConstraints,
  });

  final String label;
  final double min;
  final double max;
  final String initialValue;
  final String Function(double value) formatValue;
  final double Function(double raw) applyConstraints;

  @override
  State<_NumericInputDialog> createState() => _NumericInputDialogState();
}

class _NumericInputDialogState extends State<_NumericInputDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(text);

    if (parsed == null) {
      setState(() => _errorText = 'Введите корректное число');
      return;
    }

    Navigator.of(context).pop(widget.applyConstraints(parsed));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.label),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Минимум: ${widget.formatValue(widget.min)}'
            '\nМаксимум: ${widget.formatValue(widget.max)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
            ],
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Значение',
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('OK'),
        ),
      ],
    );
  }
}
