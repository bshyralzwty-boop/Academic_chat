
import 'package:flutter/material.dart';
import 'dart:async';

import 'services/ai_service.dart';

void main() {
  runApp(const AboudiAI());
}

class AboudiAI extends StatelessWidget {
  const AboudiAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aboudi AI',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BFA5),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const ChatHomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF073B3A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 85,
            ),
            SizedBox(height: 25),
            Text(
              'عبودي AI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 35),
            Text(
              'إعداد المهندس\nعبد الفتاح محمد الزوطي',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 19,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({
    required this.text,
    required this.isUser,
  });
}

class ChatHomeScreen extends StatefulWidget {
  const ChatHomeScreen({super.key});

  @override
  State<ChatHomeScreen> createState() => _ChatHomeScreenState();
}

class _ChatHomeScreenState extends State<ChatHomeScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<ChatMessage> messages = [
    ChatMessage(
      text: 'مرحباً بك! أنا عبودي AI 🤖\n'
          'اسألني أي سؤال، وسأحاول مساعدتك.',
      isUser: false,
    ),
  ];

  bool isLoading = false;

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add(
        ChatMessage(text: text, isUser: true),
      );
      isLoading = true;
      controller.clear();
    });

    scrollToBottom();

    try {
      final answer = await AIService.sendMessage(text);

      if (!mounted) return;

      setState(() {
        messages.add(
          ChatMessage(
            text: answer,
            isUser: false,
          ),
        );
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        messages.add(
          ChatMessage(
            text: 'حدث خطأ، حاول مرة أخرى.',
            isUser: false,
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        scrollToBottom();
      }
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FAF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF008F83),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Column(
          children: [
            Text(
              'عبودي AI',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'مساعدك الذكي 🤖',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: messages.length + (isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'عبودي يفكر... 🤔',
                        style: TextStyle(
                          color: Color(0xFF008F83),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }

                final message = messages[index];

                return Align(
                  alignment: message.isUser
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth:
                          MediaQuery.of(context).size.width * 0.82,
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? const Color(0xFF008F83)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(12),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      message.text,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: message.isUser
                            ? Colors.white
                            : const Color(0xFF183B38),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 15),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  onPressed: isLoading ? null : sendMessage,
                  icon: const Icon(
                    Icons.send_rounded,
                    color: Color(0xFF008F83),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textDirection: TextDirection.rtl,
                    minLines: 1,
                    maxLines: 4,
                    enabled: !isLoading,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      filled: true,
                      fillColor: const Color(0xFFF0FAF8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
