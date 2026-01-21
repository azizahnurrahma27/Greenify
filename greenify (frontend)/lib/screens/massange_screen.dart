import 'package:flutter/material.dart';
import '../services/massange_service.dart';
import '../utils/secure_storage.dart';

class MassangeScreen extends StatefulWidget {
  final int pesananId;
  final int receiverId;

  const MassangeScreen({
    Key? key,
    required this.pesananId,
    required this.receiverId,
  }) : super(key: key);

  @override
  State<MassangeScreen> createState() => _MassangeScreenState();
}

class _MassangeScreenState extends State<MassangeScreen> {
  final _messageController = TextEditingController();
  final _massangeService = MassangeService();
  List<dynamic> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await _massangeService.getMessages(widget.pesananId);
      setState(() {
        _messages = messages;
        _isLoading = false;
      });

      // Tandai pesan yang diterima user dan belum dibaca sebagai read
      final userId = await SecureStorage.getUserId();
      for (var msg in messages) {
        if (msg['receiver_id'] == userId && msg['read_at'] == null) {
          await _massangeService.markAsRead(msg['id']);
        }
      }
    } catch (e) {
      print('Error loading messages: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    try {
      final message = await _massangeService.sendMessage(
        widget.pesananId,
        widget.receiverId,
        _messageController.text,
      );
      setState(() {
        _messages.add(message);
        _messageController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to send message: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        final isSender =
                            message['sender_id'] == widget.receiverId;

                        return Align(
                          alignment:
                              isSender
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  isSender
                                      ? Colors.grey[300]
                                      : const Color(0xFF8BC34A),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              message['message'],
                              style: TextStyle(
                                color: isSender ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                  color: const Color(0xFF8BC34A),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
