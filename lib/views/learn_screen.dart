import 'package:flutter/material.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static const topics = [
    {
      'name': 'Quantitative Aptitude',
      'icon': '📊',
      'color': 0xFFEF4444,
      'formulas': [
        {'title': 'Percentage', 'formula': '% = (Part/Whole) × 100\nIncrease: New = Old × (1 + r/100)\nDecrease: New = Old × (1 - r/100)'},
        {'title': 'Simple Interest', 'formula': 'SI = (P × R × T) / 100\nA = P + SI'},
        {'title': 'Compound Interest', 'formula': 'A = P(1 + R/100)^T\nCI = A - P'},
        {'title': 'Profit & Loss', 'formula': 'Profit% = (Profit/CP) × 100\nSP = CP × (1 + P/100)\nDiscount% = (Discount/MP) × 100'},
        {'title': 'Time & Work', 'formula': 'If A does in N days, 1 day work = 1/N\nCombined: 1/A + 1/B = 1/Total'},
        {'title': 'Speed & Distance', 'formula': 'Speed = Distance/Time\nm/s to km/h: × 18/5\nTrain crossing pole: T = Length/Speed'},
      ],
    },
    {
      'name': 'Logical Reasoning',
      'icon': '🧩',
      'color': 0xFF3B82F6,
      'formulas': [
        {'title': 'Venn Diagrams', 'formula': 'n(A∪B) = n(A) + n(B) - n(A∩B)\nn(A∪B∪C) = n(A)+n(B)+n(C)-n(A∩B)-n(B∩C)-n(A∩C)+n(A∩B∩C)'},
        {'title': 'Coding-Decoding Tips', 'formula': 'Letter positions: A=1, B=2...Z=26\nOpposite letter: A↔Z, B↔Y (sum=27)\nNext/Previous letter substitution'},
        {'title': 'Blood Relations', 'formula': 'Father\'s/Mother\'s son = Brother\nFather\'s/Mother\'s daughter = Sister\nBrother\'s son = Nephew\nSister\'s son = Nephew'},
        {'title': 'Direction Sense', 'formula': 'N↑ S↓ E→ W←\nLeft turn from N = W\nRight turn from N = E\nSunrise in East, Sunset in West'},
      ],
    },
    {
      'name': 'Verbal Ability',
      'icon': '📝',
      'color': 0xFF10B981,
      'formulas': [
        {'title': 'Tense Rules', 'formula': 'Simple Present: V1/V1+s\nSimple Past: V2\nPresent Perfect: has/have + V3\nPast Perfect: had + V3'},
        {'title': 'Subject-Verb Agreement', 'formula': 'Singular subject → singular verb\nPlural subject → plural verb\nNeither/Either + singular noun → singular verb\nCollective nouns usually singular'},
        {'title': 'Common Idioms', 'formula': 'Beat around the bush = Avoid main point\nA blessing in disguise = Hidden benefit\nHit the nail on the head = Exactly right\nSpill the beans = Reveal a secret'},
      ],
    },
    {
      'name': 'Data Interpretation',
      'icon': '📈',
      'color': 0xFFF59E0B,
      'formulas': [
        {'title': 'Key Formulas', 'formula': '% Change = (New-Old)/Old × 100\nAverage = Sum/Count\nRatio comparison: cross multiply\nGrowth Rate = (Current-Previous)/Previous × 100'},
        {'title': 'Graph Reading Tips', 'formula': 'Bar Graph: Compare heights\nPie Chart: Angle = Value/Total × 360°\nLine Graph: Slope = rate of change\nTable: Read row-column carefully'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1E), elevation: 0,
        title: const Text('Learn', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Quick tips banner
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(children: [
              const Text('💡', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 14),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Tip of the Day', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                SizedBox(height: 4),
                Text('To find % of a number: multiply by the % and divide by 100. Example: 35% of 200 = 35×200/100 = 70',
                    style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
              ])),
            ]),
          ),
          // Topic cards
          ...topics.map((t) => _TopicLearnCard(topic: t)),
        ],
      ),
    );
  }
}

class _TopicLearnCard extends StatefulWidget {
  final Map<String, dynamic> topic;
  const _TopicLearnCard({required this.topic});

  @override
  State<_TopicLearnCard> createState() => _TopicLearnCardState();
}

class _TopicLearnCardState extends State<_TopicLearnCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.topic['color'] as int);
    final formulas = widget.topic['formulas'] as List;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text(widget.topic['icon'] as String, style: const TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.topic['name'] as String,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                Text('${formulas.length} formula sheets', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
              ])),
              Icon(_expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: Colors.white38),
            ]),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: formulas.map<Widget>((f) => _FormulaCard(formula: f, color: color)).toList(),
            ),
          ),
      ]),
    );
  }
}

class _FormulaCard extends StatelessWidget {
  final Map<String, dynamic> formula;
  final Color color;
  const _FormulaCard({required this.formula, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(formula['title'] as String,
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(formula['formula'] as String,
              style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6, fontFamily: 'monospace')),
        ),
      ]),
    );
  }
}
