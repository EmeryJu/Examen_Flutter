import 'package:flutter/material.dart';

class NumPad extends StatelessWidget {
  final void Function(String value) onInput;

  const NumPad({super.key, required this.onInput});

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', 'DEL'],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _rows
            .map((row) => Row(
                  children: row
                      .map((k) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: _Key(label: k, onTap: () => onInput(k)),
                            ),
                          ))
                      .toList(),
                ))
            .toList(),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Key({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 56,
          child: Center(
            child: label == 'DEL'
                ? const Icon(Icons.backspace_outlined, size: 22)
                : Text(label,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }
}
