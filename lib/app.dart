import 'package:flutter/material.dart';

class CasaApp extends StatelessWidget {
  const CasaApp({super.key, required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Casa',
      home: Scaffold(
        appBar: AppBar(title: const Text('Casa')),
        body: Center(
          child: Text(
            supabaseConfigured
                ? 'Supabase configurato ✅'
                : 'Supabase non configurato',
          ),
        ),
      ),
    );
  }
}
