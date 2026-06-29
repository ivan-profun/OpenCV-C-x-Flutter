import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:provider/provider.dart';
import '../providers/processing_provider.dart';
import '../widgets/filter_controls_widget.dart';
import '../widgets/contour_controls_widget.dart';
import '../widgets/image_preview_widget.dart';

class ImageProcessingScreen extends StatefulWidget {
  const ImageProcessingScreen({Key? key}) : super(key: key);

  @override
  State<ImageProcessingScreen> createState() => _ImageProcessingScreenState();
}

class _ImageProcessingScreenState extends State<ImageProcessingScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final _filterKey = GlobalKey<FilterControlsWidgetState>();
  final _contourKey = GlobalKey<ContourControlsWidgetState>();
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProcessingProvider>(
      builder: (context, provider, _) {
        final hasImage = provider.originalImage != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(hasImage ? 'OpenCV' : 'OpenCV Image Processing'),
            elevation: 0,
            actions: hasImage
                ? [
                    IconButton(
                      icon: const Icon(Icons.image_outlined),
                      tooltip: 'Выбрать другое',
                      onPressed: _loadImage,
                    ),
                    IconButton(
                      icon: const Icon(Icons.save_outlined),
                      tooltip: 'Сохранить',
                      onPressed: _saveImage,
                    ),
                  ]
                : null,
          ),
          body: hasImage ? _buildImageView(provider) : _buildStartScreen(),
        );
      },
    );
  }

  Widget _buildStartScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Загрузите изображение для начала',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _loadImage,
            icon: const Icon(Icons.image),
            label: const Text('Выбрать из галереи'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 15,
              ),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: _capturePhoto,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Сделать фото'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageView(ProcessingProvider provider) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ImagePreviewWidget(
            originalImage: provider.originalImage,
            processedImage: provider.processedImage,
            isProcessing: provider.isProcessing,
          ),
          if (provider.errorMessage.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      provider.errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _selectedTab == 0
                        ? () => _filterKey.currentState?.apply()
                        : () => _contourKey.currentState?.apply(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      _selectedTab == 0
                          ? 'Применить фильтры'
                          : 'Детектировать контуры',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _selectedTab == 0
                      ? () => _filterKey.currentState?.reset()
                      : () => _contourKey.currentState?.reset(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Сброс'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<int>(
                    segments: const <ButtonSegment<int>>[
                      ButtonSegment<int>(
                        value: 0,
                        label: Text('Фильтры'),
                      ),
                      ButtonSegment<int>(
                        value: 1,
                        label: Text('Контуры'),
                      ),
                    ],
                    selected: <int>{_selectedTab},
                    onSelectionChanged: (Set<int> newSelection) {
                      setState(() {
                        _selectedTab = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          if (_selectedTab == 0)
            FilterControlsWidget(
              key: _filterKey,
              onApply: () => provider.applyFilters(),
              onReset: () => provider.resetProcessing(),
            ),
          if (_selectedTab == 1)
            ContourControlsWidget(
              key: _contourKey,
              onApply: () => provider.detectContours(),
              onReset: () => provider.resetProcessing(),
            ),
        ],
      ),
    );
  }

  Future<void> _loadImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final image = img.decodeImage(bytes);
        if (image != null && mounted) {
          context.read<ProcessingProvider>().setOriginalImage(image);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при загрузке изображения: $e')),
        );
      }
    }
  }

  Future<void> _capturePhoto() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final image = img.decodeImage(bytes);
        if (image != null && mounted) {
          context.read<ProcessingProvider>().setOriginalImage(image);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при съёмке фото: $e')),
        );
      }
    }
  }

  Future<void> _saveImage() async {
    final provider = context.read<ProcessingProvider>();
    final imageToSave = provider.processedImage ?? provider.originalImage;

    if (imageToSave == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нечего сохранять')),
      );
      return;
    }

    try {
      final png = img.encodePng(imageToSave);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'processed_$timestamp.png';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Изображение сохранено как $filename')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при сохранении: $e')),
      );
    }
  }
}
