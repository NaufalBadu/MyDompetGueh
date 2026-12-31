import 'package:flutter/material.dart';

/// Isi formulir bisa digulir, tombol utamanya menempel di bawah.
class FormBody extends StatelessWidget {
  const FormBody({super.key, required this.children, required this.footer});

  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            // Bukan ListView, supaya semua kolom selalu ikut divalidasi.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(width: double.infinity, child: footer),
          ),
        ],
      ),
    );
  }
}
