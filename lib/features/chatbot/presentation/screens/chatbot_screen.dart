import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chatbot/domain/chat_message.dart';
import 'package:wanderly/features/chatbot/presentation/providers/chatbot_provider.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/widgets/place_details_sheet.dart';
import 'package:wanderly/shared/models/place_model.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _hasText = false);
    await ref.read(chatbotProvider.notifier).send(text);
  }

  void _openPlaceSheet(PlaceModel place) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (_) => PlaceDetailsSheet(place: place),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final messages = ref.watch(chatbotProvider);
    final places = ref.watch(rawPlacesProvider).valueOrNull ?? [];

    ref.listen<List<ChatMessage>>(chatbotProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        titleSpacing: WanderlySpacing.lg,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: WanderlyRadius.medium,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00C853).withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: WanderlyRadius.medium,
                child: Image.asset(
                  'assets/images/app_logo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: WanderlySpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.wanderlyAi,
                  style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5, fontSize: 16),
                ),
                Text(
                  l10n.premiumLocalCompanion,
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant.withOpacity(0.8), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // ── Beautiful ambient background glows ──
          Positioned(
            top: 40,
            left: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary.withOpacity(0.04),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            right: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFBC02D).withOpacity(0.03),
              ),
            ),
          ),

          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: WanderlySpacing.lg,
                    vertical: WanderlySpacing.md,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => _MessageBubble(
                    message: messages[i],
                    places: places,
                    onPlaceTapped: _openPlaceSheet,
                  ),
                ),
              ),
              _InputBar(
                controller: _controller,
                hasText: _hasText,
                onChanged: (v) => setState(() => _hasText = v.isNotEmpty),
                onSend: _send,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.places,
    required this.onPlaceTapped,
  });

  final ChatMessage message;
  final List<PlaceModel> places;
  final void Function(PlaceModel) onPlaceTapped;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: WanderlySpacing.md),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00C853).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/app_logo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: WanderlySpacing.sm),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.lg,
                vertical: WanderlySpacing.md,
              ),
              decoration: BoxDecoration(
                gradient: message.isUser
                    ? const LinearGradient(
                        colors: [Color(0xFF00C853), Color(0xFF00E676)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: message.isUser ? null : cs.surfaceContainerLow,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(WanderlyRadius.md),
                  topRight: const Radius.circular(WanderlyRadius.md),
                  bottomLeft: Radius.circular(
                    message.isUser ? WanderlyRadius.md : WanderlyRadius.xs,
                  ),
                  bottomRight: Radius.circular(
                    message.isUser ? WanderlyRadius.xs : WanderlyRadius.md,
                  ),
                ),
                boxShadow: [
                  if (message.isUser)
                    BoxShadow(
                      color: const Color(0xFF00C853).withOpacity(0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  else
                    BoxShadow(
                      color: cs.shadow.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                ],
                border: message.isUser
                    ? null
                    : Border.all(color: cs.outlineVariant.withOpacity(0.15)),
              ),
              child: message.isTyping
                  ? const _TypingIndicator()
                  : _MessageContent(
                      message: message,
                      places: places,
                      onPlaceTapped: onPlaceTapped,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageContent extends StatefulWidget {
  const _MessageContent({
    required this.message,
    required this.places,
    required this.onPlaceTapped,
  });

  final ChatMessage message;
  final List<PlaceModel> places;
  final void Function(PlaceModel) onPlaceTapped;

  @override
  State<_MessageContent> createState() => _MessageContentState();
}

class _MessageContentState extends State<_MessageContent> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  PlaceModel? _matchPlace(String name) {
    for (final p in widget.places) {
      if (p.name.toLowerCase() == name.toLowerCase()) return p;
    }
    return null;
  }

  List<InlineSpan> _buildSpans(
    TextStyle? baseStyle,
    TextStyle? linkStyle,
    TextStyle? boldStyle,
  ) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final spans = <InlineSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    final text = widget.message.text;
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: baseStyle,
        ));
      }

      final name = match.group(1)!;
      final place = _matchPlace(name);

      if (place != null) {
        final recognizer = TapGestureRecognizer()
          ..onTap = () => widget.onPlaceTapped(place);
        _recognizers.add(recognizer);
        spans.add(TextSpan(text: name, style: linkStyle, recognizer: recognizer));
      } else {
        spans.add(TextSpan(text: name, style: boldStyle));
      }

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd), style: baseStyle));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isUser = widget.message.isUser;

    final baseStyle = tt.bodyMedium?.copyWith(
      color: isUser ? Colors.white : cs.onSurface,
      fontWeight: FontWeight.w600,
      height: 1.45,
    );
    final linkStyle = baseStyle?.copyWith(
      color: isUser ? Colors.white : cs.primary,
      fontWeight: FontWeight.w900,
      decoration: TextDecoration.underline,
      decorationThickness: 1.5,
      decorationColor: isUser ? Colors.white : cs.primary,
    );
    final boldStyle = baseStyle?.copyWith(fontWeight: FontWeight.w800);

    return RichText(
      text: TextSpan(children: _buildSpans(baseStyle, linkStyle, boldStyle)),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _dotAnims;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _dotAnims = List.generate(3, (i) {
      final start = i * 0.25;
      final end = start + 0.50;
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 0.3, end: 1.0), weight: 50),
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.3), weight: 50),
      ]).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeInOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 20,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++)
            AnimatedBuilder(
              animation: _dotAnims[i],
              builder: (_, __) => Opacity(
                opacity: _dotAnims[i].value,
                child: Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: cs.onSurfaceVariant.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WanderlySpacing.lg,
          WanderlySpacing.xs,
          WanderlySpacing.lg,
          WanderlySpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: (_) => onSend(),
                textInputAction: TextInputAction.send,
                maxLines: 4,
                minLines: 1,
                style: const TextStyle(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: context.l10n.chatbotHint,
                  fillColor: cs.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(WanderlyRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(WanderlyRadius.md),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(WanderlyRadius.md),
                    borderSide: BorderSide(color: cs.primary.withOpacity(0.5), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: WanderlySpacing.lg,
                    vertical: WanderlySpacing.md,
                  ),
                ),
              ),
            ),
            const SizedBox(width: WanderlySpacing.sm),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                gradient: hasText
                    ? const LinearGradient(
                        colors: [Color(0xFF00C853), Color(0xFF00E676)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: hasText ? null : cs.surfaceContainerHigh,
                borderRadius: WanderlyRadius.medium,
                boxShadow: [
                  if (hasText)
                    BoxShadow(
                      color: const Color(0xFF00C853).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: hasText ? onSend : null,
                  borderRadius: WanderlyRadius.medium,
                  child: Padding(
                    padding: const EdgeInsets.all(WanderlySpacing.md),
                    child: Icon(
                      Icons.send_rounded,
                      size: 22,
                      color: hasText ? Colors.white : cs.onSurfaceVariant.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
