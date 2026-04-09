import 'dart:async';

import 'package:flutter/material.dart';

final class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.controller,
    this.debounce = const Duration(milliseconds: 200),
  });

  final String hintText;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final Duration debounce;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

final class _SearchFieldState extends State<SearchField> {
  Timer? _timer;
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  bool get _ownsController => widget.controller == null;

  @override
  void dispose() {
    _timer?.cancel();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final hasText = value.text.isNotEmpty;
            if (!hasText) return const SizedBox.shrink();
            return IconButton(
              tooltip: 'Clear',
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
              },
              icon: const Icon(Icons.close),
            );
          },
        ),
      ),
      onChanged: (value) {
        _timer?.cancel();
        _timer = Timer(widget.debounce, () => widget.onChanged(value));
      },
    );
  }
}

