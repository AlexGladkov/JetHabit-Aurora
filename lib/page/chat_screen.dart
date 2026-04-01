// Chat screen — AI chat interface (stub, requires API key).
// Mirrors ChatScreen.kt / ChatView.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../scopedmodel/chat_model.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<ChatScopedModel>(
      builder: (context, child, model) {
        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: Column(
              children: [
                // API key field
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    theme.shape.padding,
                    theme.shape.padding,
                    theme.shape.padding,
                    0,
                  ),
                  child: TextField(
                    onChanged: model.setApiKey,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'API key',
                      labelStyle: TextStyle(color: theme.colors.secondaryText),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colors.secondaryText),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colors.tintColor),
                      ),
                    ),
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Messages list
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.shape.padding,
                      vertical: 8,
                    ),
                    itemCount: model.messages.length,
                    itemBuilder: (context, index) {
                      final msg = model.messages[index];
                      return _ChatBubble(
                        message: msg,
                        theme: theme,
                      );
                    },
                  ),
                ),

                // Input row
                Container(
                  padding: EdgeInsets.all(theme.shape.padding),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: model.setCurrentMessage,
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: TextStyle(color: theme.colors.secondaryText),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: theme.colors.secondaryText),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: theme.colors.tintColor),
                            ),
                          ),
                          style: theme.typography.body.copyWith(
                            color: theme.colors.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colors.tintColor,
                          minimumSize: const Size(64, 48),
                        ),
                        onPressed: model.isSending ? null : model.sendMessage,
                        child: model.isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Send',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final JetHabitTheme theme;

  const _ChatBubble({required this.message, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: message.isUser
              ? theme.colors.tintColor
              : theme.colors.secondaryBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message.text,
          style: theme.typography.body.copyWith(
            color: message.isUser ? Colors.white : theme.colors.primaryText,
          ),
        ),
      ),
    );
  }
}
