import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/chat_message.dart';
import '../models/ai_personality.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../service/gemini_service.dart';
import 'personality_selection_screen.dart';

class ChatScreen extends StatefulWidget {
  final AIPersonality initialPersonality;
  
  const ChatScreen({
    super.key,
    required this.initialPersonality,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> msesages = [];
  final ScrollController scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void addMessage(String text, String role) {
    setState(() {
      messages.add(ChatMessage(
        text: text,
        role: role,  // "user" or "model"
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Handle sending a message with the current personality
  Future<void> handleSend(String text) async {
    // Add user message
    addMessage(text, "user");

    setState(() => _isLoading = true);

    try {
      // Send the message with the current personality
      final aiResponse = await GeminiService.sendMultiTurnMessage(
        messages,
        personality: widget.initialPersonality,
      );

      // Add AI response
      addMessage(aiResponse, "model");  // ← role: "model"
    } catch (e) {
      addMessage('❌ Error: $e', "model");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Get the gradient colors based on personality
  List<Color> _getGradientColors() {
    switch (widget.initialPersonality.id) {
      case 'travel_guide':
        return [const Color(0xFFFF9A9E), const Color(0xFFFAD0C4)];
      case 'driving_instructor':
        return [const Color(0xFFA1C4FD), const Color(0xFFC2E9FB)];
      case 'home_chef':
        return [const Color(0xFFFFD1FF), const Color(0xFFFAD0C4)];
      case 'tech_guru':
        return [const Color(0xFFA6C1EE), const Color(0xFFFBC2EB)];
      case 'digital_artist':
        return [const Color(0xFFFFDEE9), const Color(0xFFFFE0FE)];
      default:
        return [Colors.blue.shade100, Colors.blue.shade200];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getGradientColors();
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${widget.initialPersonality.icon} ${widget.initialPersonality.name}',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.black87),
            tooltip: 'Change Personality',
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const PersonalitySelectionScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors[0].withOpacity(0.1), colors[1].withOpacity(0.1)],
          ),
        ),
        child: Column(
          children: [
            // Messages
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: colors[0].withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                widget.initialPersonality.icon,
                                style: const TextStyle(fontSize: 50),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            widget.initialPersonality.name,
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32.0),
                            child: Text(
                              widget.initialPersonality.description,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.black87.withOpacity(0.7),
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      controller: scrollController,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        return MessageBubble(
                          message: msg,
                          color: colors[0], // Use the primary color for user messages
                        );
                      },
                    ),
            ),

            // Loading indicator
            if (_isLoading)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: colors[0].withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(colors[0]),
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${widget.initialPersonality.icon} Thinking...',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // Input bar with some padding
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: InputBar(
                onSendMessage: handleSend,
                backgroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}