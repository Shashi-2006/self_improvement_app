// CHAT — the Gym Crew habit chat, its own bottom tab.
//
// "Habit-only" is a rule, not a suggestion: the chat is for asking people
// doing the same habit how they do it. It is not a general chat and not a
// dating app. In v1 the data is local demo data; Firebase (groups +
// messages) replaces it later — see firebase_backend.dart.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Author name colours from the mockup.
const Map<String, Color> _authorNameColours = {
  'Priya': Color(0xFF2F8FD0),
  'Kabir': Color(0xFFC78F0E),
  'Aarav': Color(0xFF8F6FE8),
};

/// Avatar background colours from the mockup.
const Map<String, Color> _authorAvatarColours = {
  'Priya': Color(0xFF7CC4FF),
  'Kabir': Color(0xFFF2B33D),
  'Aarav': Color(0xFFC39BFF),
};

const _fallbackAvatarColours = [
  Color(0xFF7CC4FF),
  Color(0xFFF2B33D),
  Color(0xFFC39BFF),
  Color(0xFF7DDBA3),
  Color(0xFFF08A8A),
];

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Column(
      children: [
        // ── Chat head ────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.amberBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: p.amberStrong,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gym Crew · 4 PM Squad',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '5 members · everyone here does the same habit',
                      style: TextStyle(fontSize: 11.5, color: p.ink2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Chat rule ────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.surface2,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'This chat is only about the gym habit - timings, form, food, '
              'showing up. That focus is the point: no random forwards, no '
              'off-topic noise.',
              style: TextStyle(fontSize: 12.5, color: p.ink2, height: 1.55),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ── Messages ─────────────────────────────────────────────────────
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            itemCount: widget.state.chatMessages.length,
            itemBuilder: (context, i) {
              final message = widget.state.chatMessages[i];
              final isYou = message.isYou;
              final avatarColour = _authorAvatarColours[message.author] ??
                  _fallbackAvatarColours[
                      message.author.hashCode.abs() %
                          _fallbackAvatarColours.length];
              final nameColour = _authorNameColours[message.author] ?? p.accentText;
              final initial = message.author.isEmpty
                  ? '?'
                  : message.author.trim()[0].toUpperCase();
              final bubble = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isYou) ...[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: avatarColour,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isYou ? p.bubbleMe : p.surface2,
                        border: Border.all(
                          color: isYou ? p.accentLine : p.line,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isYou)
                            Text(
                              message.author,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: nameColour,
                              ),
                            ),
                          if (!isYou) const SizedBox(height: 3),
                          Text(
                            message.text,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: p.ink,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(message.at),
                            style: TextStyle(fontSize: 10.5, color: p.ink3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
              if (isYou) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(child: bubble),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: bubble,
              );
            },
          ),
        ),

        // ── Quick chips ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              _QuickChip(
                label: 'Ask: pre-workout food?',
                onTap: () {
                  _messageController.text =
                      'What do you eat before the session?';
                },
              ),
              const SizedBox(width: 8),
              _QuickChip(
                label: 'Ask: leg day tips?',
                onTap: () {
                  _messageController.text =
                      'Leg day today - any tips to not skip it?';
                },
              ),
            ],
          ),
        ),

        // ── Input + send ─────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    border: Border.all(color: p.lineStrong),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Message Gym Crew...',
                      hintStyle: TextStyle(color: p.ink3),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _send(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _send(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: p.accentShadow,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.send,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _send(BuildContext context) async {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;
    final sent = await widget.state.sendChatMessage(text);
    if (sent) {
      _messageController.clear();
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.state.demoBlockedMessage ?? 'Message not sent.',
          ),
        ),
      );
    }
  }

  /// "3:41 PM" — the mockup's message-time format.
  static String _formatTime(DateTime at) {
    final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final amPm = at.hour < 12 ? 'AM' : 'PM';
    return '$hour12:${at.minute.toString().padLeft(2, '0')} $amPm';
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: p.surface2,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
      ),
    );
  }
}
