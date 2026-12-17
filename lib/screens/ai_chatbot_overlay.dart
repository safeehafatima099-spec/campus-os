import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AIChatBotOverlay extends StatefulWidget {
  const AIChatBotOverlay({super.key});

  @override
  State<AIChatBotOverlay> createState() => _AIChatBotOverlayState();
}

class _AIChatBotOverlayState extends State<AIChatBotOverlay> {
  bool _isChatOpen = false;
  bool _isTyping = false;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hello! I am your CUI AI Assistant. Ask me anything about the campus.', 'isUser': false}
  ];

  final List<String> _suggestions = [
    'CS Block kahan hai?',
    'Library timings?',
    'Bus schedule?',
    'Fee challan?',
  ];

  // AI Response Logic
  String _getAIResponse(String query) {
    String q = query.toLowerCase().trim();

    if (q.contains('hello') || q.contains('hi') || q.contains('salam') || q.contains('hey')) {
      return "Walaikum Assalam! How can I help you with your campus needs?";
    }
    else if (q.contains('library') || q.contains('book')) {
      return "The Central Library is located near A Block. It is open from 8:00 AM to 8:00 PM.";
    }
    else if (q.contains('cs') || q.contains('computer science') || q.contains('c block')) {
      return "The CS Department is in C Block. You can navigate there using the Explore Campus feature.";
    }
    else if (q.contains('cafe') || q.contains('food') || q.contains('khana') || q.contains('cafeteria')) {
      return "The Cafeteria is located near the main ground. They serve fresh food daily.";
    }
    else if (q.contains('bus') || q.contains('transport')) {
      return "You can track campus buses live using the Smart Transport feature in your dashboard.";
    }
    else if (q.contains('fee') || q.contains('admin') || q.contains('challan')) {
      return "For fee and administrative queries, please visit the Admin Block (A Block).";
    }
    else if (q.contains('time') || q.contains('timetable') || q.contains('class')) {
      return "You can check your class schedule by clicking on 'Class Timetable' in your dashboard.";
    }
    else if (q.contains('issue') || q.contains('report') || q.contains('complain')) {
      return "To report a problem, go to the Issue Reporting section in your dashboard.";
    }
    else {
      return "I'm sorry, I didn't understand that. Try asking about 'CS Block', 'Library', 'Cafeteria', or 'Fee'.";
    }
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    String userText = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add({'text': userText, 'isUser': true});
      _isTyping = true;
    });

    _scrollToBottom();
    await Future.delayed(const Duration(milliseconds: 1200));

    setState(() {
      _messages.add({'text': _getAIResponse(userText), 'isUser': false});
      _isTyping = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
    final screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // --- CHAT WINDOW OVERLAY ---
        if (_isChatOpen)
          Positioned(
            bottom: 180,
            right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(
                  width: screenWidth > 450 ? 380 : screenWidth * 0.85, // Responsive width
                  height: 500,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 5)],
                  ),
                  child: Column(
                    children: [
                      // Chat Header
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 35, width: 35,
                              decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
                              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('CUI AI Assistant', style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                  Text('Online', style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 10)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                              onPressed: () => setState(() => _isChatOpen = false),
                            ),
                          ],
                        ),
                      ),

                      // Chat Messages
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(15),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final msg = _messages[index];
                            return _buildMessageBubble(msg['text'], msg['isUser']);
                          },
                        ),
                      ),

                      // Typing Indicator
                      if (_isTyping)
                        Padding(
                          padding: const EdgeInsets.only(left: 15, bottom: 10),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text('AI is typing...', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11)),
                          ),
                        ),

                      // Suggestions (Agar pehla message hai)
                      if (_messages.length == 1)
                        SizedBox(
                          height: 40,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            itemCount: _suggestions.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  _messageController.text = _suggestions[index];
                                  _sendMessage();
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                  ),
                                  child: Text(_suggestions[index], style: GoogleFonts.poppins(color: Colors.white, fontSize: 10)),
                                ),
                              );
                            },
                          ),
                        ),

                      // Input Field
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: TextField(
                                  controller: _messageController,
                                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                                  decoration: InputDecoration(
                                    hintText: 'Ask me...',
                                    hintStyle: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _sendMessage,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
                                child: const Icon(Icons.send, color: Colors.white, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // --- FLOATING BUTTON ---
        Positioned(
          bottom: 120, // Bottom nav bar ke thoda upar
          right: 20,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isChatOpen = !_isChatOpen;
              });
            },
            child: Container(
              height: 60, width: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2B65EC), Color(0xFF4A90E2)]),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
            ),
          ),
        ),
      ],
    );
  }

  // Message Bubble Widget
  Widget _buildMessageBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF2563EB) : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: isUser ? const Radius.circular(15) : const Radius.circular(2),
            bottomRight: isUser ? const Radius.circular(2) : const Radius.circular(15),
          ),
          border: isUser ? null : Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Text(text, style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, height: 1.4)),
      ),
    );
  }
}