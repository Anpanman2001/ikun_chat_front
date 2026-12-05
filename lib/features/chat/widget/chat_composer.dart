import 'package:flutter/material.dart';

/// 聊天输入区的展示数据，由 Controller 生成。
class ChatComposerData {
  const ChatComposerData({required this.isUploading, required this.hint});

  final bool isUploading;
  final String hint;
}

/// 纯展示组件：自行管理输入控制器，只向外抛出文本与附件事件。
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.data,
    required this.onSubmit,
    required this.onAttach,
  });

  final ChatComposerData data;
  final ValueChanged<String> onSubmit;
  final VoidCallback onAttach;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _input = TextEditingController();

  void _submit() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _input.clear();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _Constants.composerHeight,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.image_outlined),
            onPressed: widget.data.isUploading ? null : widget.onAttach,
          ),
          Expanded(
            child: TextField(
              controller: _input,
              maxLines: 1,
              minLines: 1,
              decoration: InputDecoration(
                hintText: widget.data.hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: _Constants.inputPadding,
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ),
          IconButton(icon: const Icon(Icons.send), onPressed: _submit),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const double composerHeight = 50;
  static const double inputPadding = 8;
}
