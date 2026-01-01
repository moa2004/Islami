import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/fiqh_service.dart';
class FiqhChatScreen extends StatefulWidget {
  const FiqhChatScreen({super.key});
  @override
  State<FiqhChatScreen> createState() => _FiqhChatScreenState();
}
class _FiqhChatScreenState extends State<FiqhChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FiqhApiService _apiService = FiqhApiService();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    _messages.add(ChatMessage(
      text: "👋 أهلاً بك في المساعد الفقهي الذكي.\n\n"
          "⚠️ **تنبيه:** هذا النظام يعتمد على المصادر الشرعية ولكنه **ليس بديلاً عن المفتي**.\n"
          "يمكنك سؤالي عن الفتاوى، الأحكام، أو صحة الأحاديث.",
      isUser: false,
    ));
  }
  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    final question = _controller.text;
    setState(() {
      _messages.add(ChatMessage(text: question, isUser: true));
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();
    try {
      final result = await _apiService.askQuestion(question);
      String botResponse = result.answerText;
      if (result.citations.isNotEmpty) {
        botResponse += "\n\n---\n**📚 المصادر:**\n";
        for (var c in result.citations) {
          botResponse += "- $c\n";
        }
      }
      setState(() {
        _messages.add(ChatMessage(
          text: botResponse,
          isUser: false,
          isTrap: result.isTrap,
          isWarning: result.confidence == 'low',
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: "❌ حدث خطأ: ${e.toString().replaceAll('Exception:', '')}",
          isUser: false,
          isError: true,
        ));
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("المساعد الفقهي"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: Colors.teal),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }
  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;
    final color = isUser
        ? Colors.teal
        : (message.isTrap ? Colors.red.shade50 : Colors.grey.shade100);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isUser ? const Radius.circular(12) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(12),
          ),
          border:
              message.isTrap ? Border.all(color: Colors.red, width: 1) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isTrap)
              const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.red, size: 20),
                  SizedBox(width: 5),
                  Text("تحذير أمني",
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),
            if (message.isTrap) const SizedBox(height: 5),
            isUser
                ? Text(message.text,
                    style: const TextStyle(color: Colors.white, fontSize: 16))
                : MarkdownBody(
                    data: message.text,
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(
                          color: Colors.black87, fontSize: 16, height: 1.5),
                      strong: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.teal),
                      h1: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                      blockquote: TextStyle(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic),
                      blockquoteDecoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                        border: const Border(
                            right: BorderSide(
                                color: Colors.teal,
                                width: 4)), 
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: "اكتب سؤالك الشرعي هنا...",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.teal,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isTrap;
  final bool isWarning;
  final bool isError;
  ChatMessage({
    required this.text,
    required this.isUser,
    this.isTrap = false,
    this.isWarning = false,
    this.isError = false,
  });
}