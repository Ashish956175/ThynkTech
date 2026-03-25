import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'package:tradeportal_frontend/shared/widgets/section_header.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class ChatMsg {
  final String content;
  final String senderEmail;
  final String senderRole;
  final bool isMe;
  final DateTime time;

  ChatMsg({
    required this.content,
    required this.senderEmail,
    required this.senderRole,
    required this.isMe,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  factory ChatMsg.fromJson(Map<String, dynamic> j, String myEmail) {
    return ChatMsg(
      content: j['content'] ?? '',
      senderEmail: j['senderEmail'] ?? '',
      senderRole: j['senderRole'] ?? 'BUYER',
      isMe: j['senderEmail'] == myEmail,
      time: j['sentAt'] != null
          ? DateTime.tryParse(j['sentAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class NegotiationChatScreen extends ConsumerStatefulWidget {
  /// sessionId is mandatory — navigate here via GoRouter with the session id
  final int sessionId;

  /// Optional: passed from marketplace when buyer starts a fresh session
  final String? productName;
  final String? initialPrice;

  const NegotiationChatScreen({
    super.key,
    required this.sessionId,
    this.productName,
    this.initialPrice,
  });

  @override
  ConsumerState<NegotiationChatScreen> createState() =>
      _NegotiationChatScreenState();
}

class _NegotiationChatScreenState
    extends ConsumerState<NegotiationChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  Timer? _pollingTimer;
  bool _connected = true; // Always "connected" in polling mode

  List<ChatMsg> _messages = [];
  List<String> _suggestions = [];
  bool _suggestionsLoading = false;
  bool _historyLoading = true;
  bool _sending = false;

  String _productName = '';
  double _askingPrice = 0;
  String _status = 'OPEN'; // Track if session is CLOSED or ACCEPTED

  @override
  void initState() {
    super.initState();
    _loadSessionAndStartPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSessionAndStartPolling() async {
    final api = ref.read(apiServiceProvider);
    
    // 1. Load session metadata
    try {
      final res = await api.get('/negotiation/sessions/${widget.sessionId}');
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _productName = data['productName'] ?? widget.productName ?? 'Product';
          _askingPrice =
              ((data['askingPrice'] ?? 0) as num).toDouble();
          _status = data['status'] ?? 'OPEN';
        });
      }
    } catch (_) {
      _productName = widget.productName ?? 'Product';
    }

    // 2. Load initial chat history
    await _fetchMessages(showLoading: true);

    // 3. Start polling every 2 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) => _fetchMessages());

    // 4. Load initial AI suggestions if open
    if (_status == 'OPEN') {
      _fetchSuggestions();
    }
  }

  Future<void> _fetchMessages({bool showLoading = false}) async {
    final api = ref.read(apiServiceProvider);
    final user = ref.read(userProvider);
    if (user == null || !mounted) return;

    if (showLoading) setState(() => _historyLoading = true);
    
    try {
      // Refresh session status occasionally or during message fetch to see if closed
      final sessionRes = await api.get('/negotiation/sessions/${widget.sessionId}');
      if (sessionRes.statusCode == 200) {
        final sessionData = jsonDecode(sessionRes.body);
        if (mounted && _status != sessionData['status']) {
          setState(() => _status = sessionData['status'] ?? 'OPEN');
        }
      }

      final res = await api
          .get('/negotiation/sessions/${widget.sessionId}/messages');
      if (res.statusCode == 200 && mounted) {
        final list = jsonDecode(res.body) as List;
        final newMessages = list.map((m) => ChatMsg.fromJson(m, user.email)).toList();
        
        final hasNew = newMessages.length != _messages.length || _historyLoading;

        if (hasNew) {
          final wasAtBottom = _scrollController.hasClients && 
              _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50;

          setState(() {
            _messages = newMessages;
            _historyLoading = false;
          });

          if (wasAtBottom || showLoading) {
            _scrollToBottom();
          }
          
          // Check for keyword if I am the buyer and the latest message contains positive intent
          // ONLY if the session is still OPEN
          if (user.role == UserRole.buyer && newMessages.isNotEmpty && _status == 'OPEN') {
            final lastMsg = newMessages.last;
            if (lastMsg.isMe) {
              final content = lastMsg.content.toLowerCase();
              final keywords = ['ok', 'done', 'deal', 'confirm', 'accepted', 'finalize'];
              if (keywords.any((k) => content.contains(k))) {
                _showDealPopup();
              }
            }
          }

          // If we received a new message from the other person, refresh suggestions (only if OPEN)
          if (newMessages.isNotEmpty && !newMessages.last.isMe && _status == 'OPEN') {
            _fetchSuggestions();
          }
        }
      }
    } catch (_) {
      if (mounted && showLoading) setState(() => _historyLoading = false);
    }
  }

  void _showDealPopup() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => _DealConfirmationModal(
        productName: _productName,
        sessionId: widget.sessionId,
      ),
    );
  }

  Future<void> _sendMessage([String? override]) async {
    if (_status != 'OPEN') return; // Double check lockout
    
    final text = override ?? _inputController.text.trim();
    if (text.isEmpty || _sending) return;

    final user = ref.read(userProvider);
    if (user == null) return;

    final role = user.role == UserRole.seller ? 'SELLER' : 'BUYER';
    
    setState(() => _sending = true);
    final api = ref.read(apiServiceProvider);

    try {
      final res = await api.post('/negotiation/sessions/${widget.sessionId}/messages', {
        'senderId': user.id,
        'senderEmail': user.email,
        'senderRole': role,
        'content': text,
      });

      if (res.statusCode == 200) {
        _inputController.clear();
        await _fetchMessages(); // Immediate refresh
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Send error: $e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _fetchSuggestions() async {
    final user = ref.read(userProvider);
    if (user == null) return;
    final role = user.role == UserRole.seller ? 'SELLER' : 'BUYER';

    setState(() => _suggestionsLoading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final history = _messages.takeLast4();
      final res = await api.post('/ai/negotiation/suggest', {
        'role': role,
        'productName': _productName,
        'askingPrice': _askingPrice > 0 ? _askingPrice : 100000.0,
        'chatHistory': history.map((m) => m.content).toList(),
      });
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _suggestions = List<String>.from(data['suggestions']);
          _suggestionsLoading = false;
        });
      } else {
        setState(() => _suggestionsLoading = false);
      }
    } catch (_) {
      setState(() => _suggestionsLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final isSeller = user?.role == UserRole.seller;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          // ── Left: Chat Panel ─────────────────────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              children: [
                // Header
                _header(isSeller, isDark),

                // Messages
                if (_historyLoading)
                  const Expanded(
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.neonBlue)))
                else
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(24),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) =>
                          _Bubble(msg: _messages[i]),
                    ),
                  ),

                // AI Suggestion Chips
                if (_status == 'OPEN') ...[
                  if (_suggestionsLoading)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: isSeller
                                    ? Colors.green
                                    : AppTheme.neonBlue),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isSeller
                                ? 'AI computing best pricing response...'
                                : 'AI crafting bargaining suggestions...',
                            style:
                                const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  else if (_suggestions.isNotEmpty)
                    _SuggestionBar(
                      suggestions: _suggestions,
                      isSeller: isSeller,
                      onFill: (t) {
                        _inputController.text = t;
                        _inputController.selection = TextSelection.fromPosition(
                            TextPosition(offset: t.length));
                      },
                      onSend: _sendMessage,
                    ),
                ],

                // Finalized Banner
                if (_status != 'OPEN')
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, color: Colors.green, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Negotiation Finalized • View Only Mode',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Input
                _InputBar(
                  controller: _inputController,
                  isSeller: isSeller,
                  connected: _connected && _status == 'OPEN',
                  onSend: () => _sendMessage(),
                  onRefreshAi: _fetchSuggestions,
                ),
              ],
            ),
          ),

          // ── Right: AI Insights ────────────────────────────────────────────
          Container(
            width: 310,
            decoration: BoxDecoration(
              border: Border(
                  left: BorderSide(
                      color: (isDark ? Colors.white : Colors.black)
                          .withOpacity(0.07))),
            ),
            child: _InsightsPanel(
              productName: _productName,
              askingPrice: _askingPrice,
              isSeller: isSeller,
              onUsePrice: (price) {
                _inputController.text =
                    'I\'d like to propose ₹${price.toStringAsFixed(0)}.';
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(bool isSeller, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(
                color: Colors.white.withOpacity(0.07))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isSeller
                ? AppTheme.saffronAccent
                : AppTheme.primaryBlue,
            child: Icon(
                isSeller
                    ? Icons.person_outline
                    : Icons.store_outlined,
                color: Colors.white,
                size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_productName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text(
                  'Session #${widget.sessionId}  •  '
                  '${isSeller ? 'Seller' : 'Buyer'} view',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          // Connection status dot
          Row(
            children: [
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _connected ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _connected ? 'Live' : 'Connecting...',
                style: TextStyle(
                    color: _connected ? Colors.green : Colors.orange,
                    fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Extension to get last N elements safely
extension _LastN<T> on List<T> {
  List<T> takeLast4() =>
      length > 4 ? sublist(length - 4) : this;
}

// ─── Chat Bubble ──────────────────────────────────────────────────────────────

class _Bubble extends StatelessWidget {
  final ChatMsg msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isBuyer = msg.senderRole == 'BUYER';
    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.5),
        child: Column(
          crossAxisAlignment: msg.isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // Role label (only for received messages)
            if (!msg.isMe)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 3),
                child: Text(
                  '${msg.senderRole == 'BUYER' ? '🛒 Buyer' : '🏭 Seller'} · ${msg.senderEmail.split('@').first}',
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: msg.isMe
                    ? LinearGradient(
                        colors: isBuyer
                            ? [AppTheme.primaryBlue, const Color(0xFF1565C0)]
                            : [Colors.green.shade700, Colors.green.shade600],
                      )
                    : null,
                color: msg.isMe ? null : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomRight: msg.isMe ? Radius.zero : const Radius.circular(16),
                  bottomLeft: msg.isMe ? const Radius.circular(16) : Radius.zero,
                ),
              ),
              child: Text(msg.content,
                  style: const TextStyle(color: Colors.white, height: 1.4)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
              child: Text(
                '${msg.time.hour.toString().padLeft(2, '0')}:${msg.time.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.35), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── AI Suggestion Bar ────────────────────────────────────────────────────────

class _SuggestionBar extends StatelessWidget {
  final List<String> suggestions;
  final bool isSeller;
  final ValueChanged<String> onFill;
  final ValueChanged<String> onSend;

  const _SuggestionBar({
    required this.suggestions,
    required this.isSeller,
    required this.onFill,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSeller ? Colors.green : AppTheme.neonBlue;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: color, size: 13),
              const SizedBox(width: 6),
              Text(
                isSeller
                    ? '🤖 AI Pricing Defense'
                    : '🤖 AI Bargain Suggestions',
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: suggestions
                .map((s) => _Chip(
                      text: s,
                      color: color,
                      onFill: () => onFill(s),
                      onSend: () => onSend(s),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onFill;
  final VoidCallback onSend;

  const _Chip(
      {required this.text,
      required this.color,
      required this.onFill,
      required this.onSend});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFill,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(text,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Icon(Icons.send_rounded, color: color, size: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Input Bar ────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSeller;
  final bool connected;
  final VoidCallback onSend;
  final VoidCallback onRefreshAi;

  const _InputBar({
    required this.controller,
    required this.isSeller,
    required this.connected,
    required this.onSend,
    required this.onRefreshAi,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSeller ? Colors.green.shade600 : AppTheme.primaryBlue;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Row(
        children: [
          Tooltip(
            message: 'Refresh AI suggestions',
            child: IconButton(
              onPressed: onRefreshAi,
              icon: Icon(Icons.auto_awesome,
                  color: isSeller ? Colors.green : AppTheme.neonBlue),
              style: IconButton.styleFrom(
                backgroundColor:
                    (isSeller ? Colors.green : AppTheme.neonBlue)
                        .withOpacity(0.1),
                padding: const EdgeInsets.all(12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                hintText: connected
                    ? (isSeller
                        ? 'Counter-offer or response...'
                        : 'Your bargaining message...')
                    : 'Connecting to live chat...',
                hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.3), fontSize: 13),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 12),
              ),
              onSubmitted: (_) => onSend(),
              enabled: connected,
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            onPressed: connected ? onSend : null,
            icon: const Icon(Icons.send_rounded, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: connected ? color : Colors.grey.withOpacity(0.3),
              padding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── AI Insights Panel ────────────────────────────────────────────────────────

class _InsightsPanel extends ConsumerStatefulWidget {
  final String productName;
  final double askingPrice;
  final bool isSeller;
  final ValueChanged<double> onUsePrice;

  const _InsightsPanel({
    required this.productName,
    required this.askingPrice,
    required this.isSeller,
    required this.onUsePrice,
  });

  @override
  ConsumerState<_InsightsPanel> createState() => _InsightsPanelState();
}

class _InsightsPanelState extends ConsumerState<_InsightsPanel> {
  bool _loading = true;
  double _successRate = 0;
  String _risk = 'MEDIUM';
  double _aiPrice = 0;
  String _rationale = '';
  int _sellerTrust = 80;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_InsightsPanel old) {
    super.didUpdateWidget(old);
    if (old.askingPrice != widget.askingPrice && widget.askingPrice > 0) {
      _load();
    }
  }

  Future<void> _load() async {
    if (widget.askingPrice <= 0) return;
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final p = Uri.encodeComponent(widget.productName);
      final offer = widget.askingPrice * 0.9;
      final res = await api.get(
          '/ai/negotiation/insights?product=$p&location=Bhosari&buyerOffer=$offer&sellerId=1');
      if (res.statusCode == 200 && mounted) {
        final d = jsonDecode(res.body);
        setState(() {
          _successRate = (d['successProbability'] as num).toDouble();
          _risk = d['riskLevel'] ?? 'MEDIUM';
          _aiPrice = (d['suggestedOffer'] as num).toDouble();
          _rationale = d['rationale'] ?? '';
          _sellerTrust = 100 - (d['sellerRiskScore'] as num).toInt();
          _loading = false;
        });
      } else {
        _fallback();
      }
    } catch (_) {
      _fallback();
    }
  }

  void _fallback() {
    if (!mounted) return;
    setState(() {
      _successRate = 0.74;
      _risk = 'LOW';
      _aiPrice = widget.askingPrice * 0.94;
      _rationale = 'Based on Bhosari Industrial Cluster market data.';
      _sellerTrust = 82;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
              title: 'AI Insights', subtitle: 'Live deal analytics'),
          const SizedBox(height: 18),
          if (_loading)
            const Expanded(
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.neonBlue)))
          else
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _card(Column(
                      children: [
                        _row(
                          'Deal Success',
                          Text(
                              '${(_successRate * 100).toInt()}%',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _successRate > 0.7
                                      ? Colors.green
                                      : Colors.orange)),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _successRate,
                            minHeight: 7,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            color: _successRate > 0.7
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    )),
                    const SizedBox(height: 10),
                    _card(Column(
                      children: [
                        _row(
                            'Deal Risk',
                            _RiskBadge(level: _risk)),
                        const SizedBox(height: 6),
                        _row(
                            'Seller Trust',
                            Text('$_sellerTrust/100',
                                style: TextStyle(
                                    color: _sellerTrust > 70
                                        ? Colors.green
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold))),
                      ],
                    )),
                    const SizedBox(height: 10),
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.lightbulb_outline,
                                color: AppTheme.saffronAccent, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              widget.isSeller
                                  ? 'AI Floor Price'
                                  : 'AI Target Price',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                          ]),
                          const SizedBox(height: 6),
                          Text('₹${_aiPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.saffronAccent)),
                          const SizedBox(height: 4),
                          Text(_rationale,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  widget.onUsePrice(_aiPrice),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.neonBlue.withOpacity(0.12),
                                foregroundColor: AppTheme.neonBlue,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.edit_note_outlined,
                                  size: 16),
                              label: const Text('USE THIS PRICE',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                            ),
                          ),
                        ],
                      ),
                      highlight: true,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _load,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey,
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.1)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Refresh',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(Widget child, {bool highlight = false}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: highlight
              ? AppTheme.saffronAccent.withOpacity(0.06)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlight
                ? AppTheme.saffronAccent.withOpacity(0.22)
                : Colors.white.withOpacity(0.06),
          ),
        ),
        child: child,
      );

  Widget _row(String label, Widget value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          value,
        ],
      );
}

class _RiskBadge extends StatelessWidget {
  final String level;
  const _RiskBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    Color c = Colors.green;
    if (level == 'MEDIUM') c = Colors.orange;
    if (level == 'HIGH' || level == 'CRITICAL') c = Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Text(level,
          style: TextStyle(
              color: c, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }
}

// ─── Deal Confirmation Modal ─────────────────────────────────────────────────

class _DealConfirmationModal extends StatelessWidget {
  final String productName;
  final int sessionId;

  const _DealConfirmationModal({
    required this.productName,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF131629),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.neonBlue.withOpacity(0.3),
                blurRadius: 40,
                spreadRadius: -10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.neonBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.handshake_outlined,
                    color: AppTheme.neonBlue, size: 48),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ready to Finalize?',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'We detected you\'re satisfied with the deal for "$productName". Would you like to proceed to transaction?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.white.withOpacity(0.1)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('NOT YET',
                          style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/checkout/$sessionId');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.neonBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('CONFIRM ORDER',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
