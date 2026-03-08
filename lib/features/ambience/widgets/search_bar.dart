import 'package:flutter/material.dart';

class AmbienceSearchBar extends StatefulWidget {
  const AmbienceSearchBar({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<AmbienceSearchBar> createState() => _AmbienceSearchBarState();
}

class _AmbienceSearchBarState extends State<AmbienceSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant AmbienceSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
      _controller.selection =
          TextSelection.collapsed(offset: _controller.text.length);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: widget.onChanged,
      controller: _controller,
      decoration: const InputDecoration(
        hintText: 'Search ambience',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }
}
