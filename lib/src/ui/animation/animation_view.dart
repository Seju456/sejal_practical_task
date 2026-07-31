import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class OnboardingCard {
  final String question;
  final String highlight;
  final String answer;
  final Color color;

  const OnboardingCard({
    required this.question,
    required this.highlight,
    required this.answer,
    required this.color,
  });
}

final List<OnboardingCard> onboardingCards = [
  const OnboardingCard(
    question: 'How much\nof my earnings\ndo I get to keep?',
    highlight: '100%.',
    answer: 'We charge zero\ncommission on\nyour sales.',
    color: Color(0xFF2FA766),
  ),
  const OnboardingCard(
    question: 'Will I get paid\non time,\nand is it safe?',
    highlight: 'Always.',
    answer: 'Payments are\nsecure and\non-time,\nevery time.',
    color: Color(0xFF2E86C1),
  ),
  const OnboardingCard(
    question: 'Can I reach more\ncustomers beyond\nmy area?',
    highlight: 'Yes!',
    answer: 'We deliver to\n20,000+ pin codes\nacross India.',
    color: Color(0xFF884EA0),
  ),
  const OnboardingCard(
    question: 'What if most of my\nsales happen offline?',
    highlight: 'No worries',
    answer: 'offline exposure is\npart of the plan.',
    color: Color(0xFFE07B24),
  ),
  const OnboardingCard(
    question: 'How do I minimize\nreturns and losses?',
    highlight: 'With us,',
    answer: 'you get fewer\nreturns and\nmore profit.',
    color: Color(0xFFE5473C),
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static Widget builder(BuildContext builderContext) {
    return OnboardingScreen();
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Timer? _timer;
  int _index = 0;
  int _prevIndex = 0;

  static const _cardDuration = Duration(seconds: 3);
  static const _wipeDuration = Duration(milliseconds: 600);

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(_cardDuration, (_) => _advance());
  }

  void _advance() {
    if (_index == onboardingCards.length - 1) {
      _timer?.cancel();

      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;

        setState(() {
          _prevIndex = 0;
          _index = 0;
        });

        _startAutoPlay();
      });

      return;
    }

    setState(() {
      _prevIndex = _index;
      _index++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = onboardingCards[_index];
    final prevCard = onboardingCards[_prevIndex];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            ColorWipeTransition(
              key: ValueKey(_index),
              fromCard: prevCard,
              toCard: card,
              duration: _wipeDuration,
            ),
            if (_index != 0)
              Positioned(
                top: MediaQuery.of(context).viewPadding.top + 16,
                right: 20,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white24,
                    shape: RoundedRectangleBorder(borderRadius: .circular(20)),
                    padding: const .symmetric(horizontal: 16, vertical: 8),
                  ),
                  onPressed: () {
                    _timer?.cancel();
                    Navigator.of(context).maybePop();
                  },
                  child: const Text(
                    'SKIP',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: .bold,
                      fontSize: 16,
                      fontFamily: "Baloo2",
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

class ColorWipeTransition extends StatefulWidget {
  final OnboardingCard fromCard;
  final OnboardingCard toCard;
  final Duration duration;

  const ColorWipeTransition({
    super.key,
    required this.fromCard,
    required this.toCard,
    this.duration = const Duration(milliseconds: 200),
  });

  @override
  State<ColorWipeTransition> createState() => _ColorWipeTransitionState();
}

class _ColorWipeTransitionState extends State<ColorWipeTransition>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wipe;
  late final AnimationController _answerController;

  static const double _textTravel = 500;
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);

    _wipe = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _answerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startAnimation();
  }

  void _startAnimation() {
    _showAnswer = false;

    _controller.reset();
    _answerController.reset();

    _controller.forward().then((_) async {
      await Future.delayed(const Duration(milliseconds: 200));

      if (!mounted) return;

      setState(() {
        _showAnswer = true;
      });

      _answerController.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ColorWipeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);

    _startAnimation();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          Container(color: widget.fromCard.color),

          AnimatedBuilder(
            animation: _wipe,
            builder: (context, child) {
              return ClipRect(
                clipper: _BottomUpClipper(_wipe.value),
                child: child,
              );
            },
            child: Container(color: widget.toCard.color),
          ),

          AnimatedBuilder(
            animation: _wipe,
            builder: (context, child) {
              final dy = (1 - _wipe.value) * _textTravel;
              return Opacity(
                opacity: _wipe.value > 0 ? 1 : 0,
                child: Transform.translate(offset: Offset(0, dy), child: child),
              );
            },
            child: Align(
              alignment: Alignment.centerLeft,
              child: OnboardingCardContent(
                data: widget.toCard,
                animation: _answerController,
                showAnswer: _showAnswer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomUpClipper extends CustomClipper<Rect> {
  final double t;

  _BottomUpClipper(this.t);

  @override
  Rect getClip(Size size) {
    final visibleHeight = size.height * t;
    return Rect.fromLTWH(
      0,
      size.height - visibleHeight,
      size.width,
      visibleHeight,
    );
  }

  @override
  bool shouldReclip(covariant _BottomUpClipper oldClipper) => oldClipper.t != t;
}

class OnboardingCardContent extends StatelessWidget {
  final OnboardingCard data;
  final Animation<double> animation;
  final bool showAnswer;

  const OnboardingCardContent({
    super.key,
    required this.data,
    required this.animation,
    this.showAnswer = false,
  });

  @override
  Widget build(BuildContext context) {
    final slideAnimation = Tween<Offset>(
      begin: const Offset(1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

    return Padding(
      padding: const .all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: .start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            margin: .only(top: showAnswer ? 0 : 80),
            child: Text(
              data.question,
              style: TextStyle(
                fontSize: showAnswer ? 20 : 25,
                fontWeight: .w600,
                color: showAnswer ? Colors.black87 : Colors.white,
                fontFamily: "Baloo2",
              ),
            ),
          ),
          Gap(12),
          AnimatedOpacity(
            opacity: showAnswer ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: SlideTransition(
              position: slideAnimation,

              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 35,
                    fontWeight: .bold,
                    color: Colors.white,
                    height: 1.3,
                    fontFamily: "Baloo2",
                  ),
                  children: [
                    TextSpan(text: '${data.highlight}\n'),
                    TextSpan(
                      text: data.answer,
                      style: const TextStyle(fontWeight: .bold, fontSize: 25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
