import 'package:flutter/material.dart';

class DompetKosApp extends StatelessWidget {
  const DompetKosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetKos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const Scaffold(
        body: Center(child: Text('DompetKos')),
      ),
    );
  }
}
