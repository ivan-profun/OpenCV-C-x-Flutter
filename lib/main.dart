import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/image_processing_screen.dart';
import 'providers/processing_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OpenCV Native Processing',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: ChangeNotifierProvider(
        create: (_) => ProcessingProvider(),
        child: const ImageProcessingScreen(),
      ),
    );
  }
}
