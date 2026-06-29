import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/processing_provider.dart';
import 'numeric_slider_widget.dart';

class FilterControlsWidget extends StatefulWidget {
  final VoidCallback onApply;
  final VoidCallback onReset;

  const FilterControlsWidget({
    Key? key,
    required this.onApply,
    required this.onReset,
  }) : super(key: key);

  @override
  State<FilterControlsWidget> createState() => FilterControlsWidgetState();
}

class FilterControlsWidgetState extends State<FilterControlsWidget> {
  late FilterParams _params;

  @override
  void initState() {
    super.initState();
    _params = context.read<ProcessingProvider>().filterParams.copy();
  }

  void apply() {
    context.read<ProcessingProvider>().updateFilterParams(_params);
    widget.onApply();
  }

  void reset() {
    setState(() => _params = FilterParams());
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Параметры фильтров',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          NumericSlider(
            label: 'Контраст',
            value: _params.contrast,
            min: 0.1,
            max: 3.0,
            decimalPlaces: 2,
            onChanged: (value) {
              setState(() => _params.contrast = value);
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Яркость',
            value: _params.brightness,
            min: -100.0,
            max: 100.0,
            decimalPlaces: 2,
            onChanged: (value) {
              setState(() => _params.brightness = value);
            },
          ),
          const SizedBox(height: 15),
          _buildDropdown(
            label: 'Размытие',
            value: _params.blurType,
            items: const {
              0: 'Нет',
              1: 'Box Blur',
              2: 'Gaussian Blur',
              3: 'Bilateral Filter',
            },
            onChanged: (value) {
              setState(() => _params.blurType = value);
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Размер ядра размытия',
            value: _params.blurKernelSize.toDouble(),
            min: 1,
            max: 31,
            divisions: 15,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.blurKernelSize = value.toInt());
            },
          ),
          const SizedBox(height: 20),
          CheckboxListTile(
            title: const Text('Добавить шум'),
            value: _params.addNoise,
            onChanged: (value) {
              setState(() => _params.addNoise = value ?? false);
            },
            contentPadding: EdgeInsets.zero,
          ),
          if (_params.addNoise)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: NumericSlider(
                label: 'Интенсивность шума',
                value: _params.noiseStdDev,
                min: 1.0,
                max: 50.0,
                decimalPlaces: 2,
                onChanged: (value) {
                  setState(() => _params.noiseStdDev = value);
                },
              ),
            ),
          const SizedBox(height: 20),
          NumericSlider(
            label: 'Радиус морфологии',
            value: _params.morphRadius.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.morphRadius = value.toInt());
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Итерации морфологии',
            value: _params.morphIterations.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.morphIterations = value.toInt());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required int value,
    required Map<int, String> items,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        DropdownButton<int>(
          value: value,
          isExpanded: true,
          items: items.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value),
                  ))
              .toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ],
    );
  }
}
