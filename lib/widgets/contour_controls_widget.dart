import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/processing_provider.dart';
import 'numeric_slider_widget.dart';

class ContourControlsWidget extends StatefulWidget {
  final VoidCallback onApply;
  final VoidCallback onReset;

  const ContourControlsWidget({
    Key? key,
    required this.onApply,
    required this.onReset,
  }) : super(key: key);

  @override
  State<ContourControlsWidget> createState() => ContourControlsWidgetState();
}

class ContourControlsWidgetState extends State<ContourControlsWidget> {
  late ContourParams _params;

  @override
  void initState() {
    super.initState();
    _params = context.read<ProcessingProvider>().contourParams.copy();
  }

  void apply() {
    context.read<ProcessingProvider>().updateContourParams(_params);
    widget.onApply();
  }

  void reset() {
    setState(() => _params = ContourParams());
    widget.onReset();
  }

  double _normalizeAdaptiveBlockSize(double value) {
    var newValue = value.round();
    if (newValue % 2 == 0) {
      newValue += 1;
    }
    return newValue.clamp(3, 31).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Параметры детектирования контуров',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          NumericSlider(
            label: 'Порог Canny 1',
            value: _params.cannyThreshold1.toDouble(),
            min: 0,
            max: 255,
            divisions: 50,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.cannyThreshold1 = value.toInt());
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Порог Canny 2',
            value: _params.cannyThreshold2.toDouble(),
            min: 0,
            max: 255,
            divisions: 50,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.cannyThreshold2 = value.toInt());
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Размер блока адаптивной пороговой обработки',
            value: _params.adaptiveBlockSize.toDouble(),
            min: 3,
            max: 31,
            divisions: 14,
            isInteger: true,
            normalize: _normalizeAdaptiveBlockSize,
            onChanged: (value) {
              setState(() => _params.adaptiveBlockSize = value.toInt());
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Константа адаптивной пороговой обработки',
            value: _params.adaptiveC,
            min: 0,
            max: 10.0,
            decimalPlaces: 2,
            onChanged: (value) {
              setState(() => _params.adaptiveC = value);
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Минимальная площадь контура',
            value: _params.minContourArea,
            min: 0,
            max: 5000,
            decimalPlaces: 0,
            onChanged: (value) {
              setState(() => _params.minContourArea = value);
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Максимальная площадь контура (0 = без ограничений)',
            value: _params.maxContourArea,
            min: 0,
            max: 50000,
            decimalPlaces: 0,
            onChanged: (value) {
              setState(() => _params.maxContourArea = value);
            },
          ),
          const SizedBox(height: 15),
          NumericSlider(
            label: 'Толщина линии контура',
            value: _params.drawThickness.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            isInteger: true,
            onChanged: (value) {
              setState(() => _params.drawThickness = value.toInt());
            },
          ),
        ],
      ),
    );
  }
}
