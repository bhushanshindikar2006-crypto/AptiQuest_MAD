import '../models/question_model.dart';

class QuestionBank {
  static List<QuestionModel> getAllQuestions() {
    return [
      ..._quantitativeQuestions,
      ..._logicalReasoningQuestions,
      ..._verbalAbilityQuestions,
      ..._dataInterpretationQuestions,
    ];
  }

  static List<QuestionModel> getByTopic(String topic) =>
      getAllQuestions().where((q) => q.topic == topic).toList();

  static List<QuestionModel> getBySubtopic(String subtopic) =>
      getAllQuestions().where((q) => q.subtopic == subtopic).toList();

  static List<QuestionModel> getByDifficulty(String difficulty) =>
      getAllQuestions().where((q) => q.difficulty == difficulty).toList();

  static List<QuestionModel> getDailyChallenge() {
    final all = getAllQuestions();
    all.shuffle();
    return all.take(10).toList();
  }

  // ─── QUANTITATIVE APTITUDE ───────────────────────────────────────────────
  static final List<QuestionModel> _quantitativeQuestions = [
    QuestionModel(id: 'q001', topic: 'Quantitative Aptitude', subtopic: 'Percentages',
      questionText: 'A number is increased by 20% and then decreased by 20%. What is the net change?',
      options: ['No change', '4% decrease', '4% increase', '2% decrease'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Let number = 100. After 20% increase = 120. After 20% decrease = 120 × 0.8 = 96. Net change = 4% decrease.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'q002', topic: 'Quantitative Aptitude', subtopic: 'Percentages',
      questionText: 'If 30% of a number is 90, what is 60% of that number?',
      options: ['150', '180', '160', '200'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: '30% = 90, so number = 300. 60% of 300 = 180.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'q003', topic: 'Quantitative Aptitude', subtopic: 'Percentages',
      questionText: 'A shopkeeper marks his goods 40% above cost price and gives 25% discount. His profit %?',
      options: ['5%', '10%', '15%', '20%'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'CP=100, MP=140, SP=140×0.75=105. Profit = 5%.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'q004', topic: 'Quantitative Aptitude', subtopic: 'Time & Work',
      questionText: 'A can do a job in 12 days and B in 18 days. How long will they take together?',
      options: ['6 days', '7.2 days', '8 days', '9 days'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'A\'s 1 day work = 1/12, B\'s = 1/18. Together = 1/12+1/18 = 5/36. Days = 36/5 = 7.2 days.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'q005', topic: 'Quantitative Aptitude', subtopic: 'Time & Work',
      questionText: 'If 6 men can do a job in 10 days, how many men are needed to do it in 4 days?',
      options: ['12', '15', '18', '20'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Men × Days = constant. 6×10 = x×4. x = 60/4 = 15 men.',
      tags: ['campus']),

    QuestionModel(id: 'q006', topic: 'Quantitative Aptitude', subtopic: 'Time & Distance',
      questionText: 'A train 150m long passes a pole in 15 seconds. Its speed in km/h?',
      options: ['36 km/h', '40 km/h', '45 km/h', '54 km/h'],
      correctAnswerIndex: 0, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Speed = 150/15 = 10 m/s = 10 × 18/5 = 36 km/h.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'q007', topic: 'Quantitative Aptitude', subtopic: 'Time & Distance',
      questionText: 'Two trains 100m and 120m long run in opposite directions at 40 and 50 km/h. Time to cross?',
      options: ['8.8 seconds', '8 seconds', '9 seconds', '10 seconds'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Relative speed = 40+50 = 90 km/h = 25 m/s. Total distance = 100+120 = 220m. Time = 220/25 = 8.8 seconds.',
      tags: ['banking', 'railway']),

    QuestionModel(id: 'q008', topic: 'Quantitative Aptitude', subtopic: 'Profit & Loss',
      questionText: 'A man buys an article for ₹1200 and sells at 25% profit. Selling price?',
      options: ['₹1400', '₹1500', '₹1600', '₹1800'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'SP = CP × (1 + P%) = 1200 × 1.25 = ₹1500.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'q009', topic: 'Quantitative Aptitude', subtopic: 'Profit & Loss',
      questionText: 'By selling 33 mangoes, a vendor gains the SP of 11 mangoes. Gain %?',
      options: ['25%', '33.33%', '50%', '40%'],
      correctAnswerIndex: 2, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'Gain = SP of 11 mangoes. SP of 33 = CP of 33 + SP of 11. Let SP=1 each. 33=CP+11, CP=22. Gain%=11/22×100=50%.',
      tags: ['CAT', 'banking']),

    QuestionModel(id: 'q010', topic: 'Quantitative Aptitude', subtopic: 'Simple Interest',
      questionText: 'SI on ₹5000 at 8% per annum for 3 years?',
      options: ['₹1000', '₹1200', '₹1400', '₹1600'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'SI = P×R×T/100 = 5000×8×3/100 = ₹1200.',
      tags: ['banking', 'campus']),

    QuestionModel(id: 'q011', topic: 'Quantitative Aptitude', subtopic: 'Compound Interest',
      questionText: 'CI on ₹10000 at 10% per annum for 2 years?',
      options: ['₹1900', '₹2000', '₹2100', '₹2200'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'A = 10000×(1.1)² = 12100. CI = 12100-10000 = ₹2100.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'q012', topic: 'Quantitative Aptitude', subtopic: 'Ratio & Proportion',
      questionText: 'Ratio of A:B = 3:4 and B:C = 2:3. Find A:B:C.',
      options: ['3:4:6', '6:8:12', '3:4:3', '6:4:3'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'A:B=3:4, B:C=2:3=4:6. So A:B:C=3:4:6.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'q013', topic: 'Quantitative Aptitude', subtopic: 'Averages',
      questionText: 'Average of 5 numbers is 40. If one number 20 is replaced by 60, new average?',
      options: ['44', '46', '48', '50'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Original sum=200. New sum=200-20+60=240. New avg=240/5=48.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'q014', topic: 'Quantitative Aptitude', subtopic: 'Averages',
      questionText: 'The average age of a class of 30 students is 15. If teacher (46) is included, new average?',
      options: ['15.5', '16', '16.5', '17'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Total age = 30×15 = 450. With teacher = 450+46 = 496. New average = 496/31 = 16.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'q015', topic: 'Quantitative Aptitude', subtopic: 'Probability',
      questionText: 'A card is drawn from a pack of 52. Probability of getting a king?',
      options: ['1/52', '1/26', '1/13', '4/52'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'There are 4 kings. P = 4/52 = 1/13.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'q016', topic: 'Quantitative Aptitude', subtopic: 'Probability',
      questionText: 'Two dice thrown simultaneously. Probability of sum = 8?',
      options: ['5/36', '6/36', '7/36', '8/36'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Pairs: (2,6)(3,5)(4,4)(5,3)(6,2) = 5 pairs. P=5/36.',
      tags: ['CAT', 'placement']),

    QuestionModel(id: 'q017', topic: 'Quantitative Aptitude', subtopic: 'Number Systems',
      questionText: 'What is the remainder when 17^25 is divided by 16?',
      options: ['0', '1', '2', '15'],
      correctAnswerIndex: 1, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: '17 = 16+1. So 17^25 = (16+1)^25. By binomial theorem, remainder = 1^25 = 1.',
      tags: ['CAT', 'GATE']),

    QuestionModel(id: 'q018', topic: 'Quantitative Aptitude', subtopic: 'HCF & LCM',
      questionText: 'HCF of 36, 84 and 120?',
      options: ['6', '12', '18', '24'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: '36=4×9, 84=4×21, 120=4×30. HCF=12.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'q019', topic: 'Quantitative Aptitude', subtopic: 'Permutation & Combination',
      questionText: 'In how many ways can 5 people be arranged in a row?',
      options: ['60', '100', '120', '150'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: '5! = 5×4×3×2×1 = 120.',
      tags: ['placement', 'CAT']),

    QuestionModel(id: 'q020', topic: 'Quantitative Aptitude', subtopic: 'Permutation & Combination',
      questionText: 'From 6 men and 4 women, a committee of 3 men and 2 women. How many ways?',
      options: ['100', '120', '180', '240'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'C(6,3)×C(4,2) = 20×6 = 120.',
      tags: ['CAT', 'placement']),

    QuestionModel(id: 'q021', topic: 'Quantitative Aptitude', subtopic: 'Mixtures & Allegations',
      questionText: 'Milk and water in ratio 5:1. How much water to be added to 60L to make ratio 5:2?',
      options: ['10L', '12L', '15L', '20L'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Milk = 50L, Water = 10L. For ratio 5:2, water = 50×(2/5) = 20L. Water to add = 20 - 10 = 10L.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'q022', topic: 'Quantitative Aptitude', subtopic: 'Time & Work',
      questionText: 'A, B and C can do a work in 6, 8 and 12 days. All work together. In how many days?',
      options: ['2.67 days', '3 days', '3.5 days', '4 days'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: '1/6+1/8+1/12 = 4/24+3/24+2/24 = 9/24 = 3/8. Days = 8/3 ≈ 2.67.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'q023', topic: 'Quantitative Aptitude', subtopic: 'Pipes & Cisterns',
      questionText: 'Pipe A fills a tank in 10 hours, pipe B empties in 15 hours. Both open together, time to fill?',
      options: ['20 hours', '25 hours', '30 hours', '35 hours'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Net rate = 1/10 - 1/15 = 1/30. Time = 30 hours.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'q024', topic: 'Quantitative Aptitude', subtopic: 'Profit & Loss',
      questionText: 'Cost price of 20 articles = SP of 25 articles. Profit or loss %?',
      options: ['20% loss', '25% loss', '20% profit', '25% profit'],
      correctAnswerIndex: 0, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'CP of 20 = SP of 25 → SP/CP = 20/25 = 4/5. Loss% = (5-4)/5 × 100 = 20% loss.',
      tags: ['CAT', 'placement']),

    QuestionModel(id: 'q025', topic: 'Quantitative Aptitude', subtopic: 'Ages',
      questionText: 'Ratio of ages of A and B is 3:5. After 10 years, ratio becomes 2:3. Current age of A?',
      options: ['20', '25', '30', '35'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: '3x+10/5x+10=2/3. 9x+30=10x+20. x=10. A=30.',
      tags: ['campus', 'placement']),

    // More Quant questions
    QuestionModel(id: 'q026', topic: 'Quantitative Aptitude', subtopic: 'Number Systems',
      questionText: 'What is the sum of first 50 natural numbers?',
      options: ['1225', '1275', '1325', '1375'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Sum = n(n+1)/2 = 50×51/2 = 1275.',
      tags: ['campus']),

    QuestionModel(id: 'q027', topic: 'Quantitative Aptitude', subtopic: 'Geometry',
      questionText: 'Area of a circle with radius 7cm? (π = 22/7)',
      options: ['144 cm²', '154 cm²', '164 cm²', '174 cm²'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Area = πr² = 22/7 × 49 = 154 cm².',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'q028', topic: 'Quantitative Aptitude', subtopic: 'Speed & Distance',
      questionText: 'A person walks at 5 km/h and reaches 10 min late. At 6 km/h reaches 5 min early. Distance?',
      options: ['5 km', '7.5 km', '10 km', '12.5 km'],
      correctAnswerIndex: 1, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'Let distance=d. d/5 - d/6 = 15/60. d/30=1/4. d=7.5 km.',
      tags: ['CAT', 'placement']),

    QuestionModel(id: 'q029', topic: 'Quantitative Aptitude', subtopic: 'Simple Interest',
      questionText: 'At what rate will ₹8000 amount to ₹10000 in 5 years (SI)?',
      options: ['4%', '5%', '6%', '8%'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'SI=2000. R=SI×100/(P×T)=2000×100/(8000×5)=5%.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'q030', topic: 'Quantitative Aptitude', subtopic: 'Compound Interest',
      questionText: 'What sum at 10% CI doubles in approximately how many years?',
      options: ['5 years', '6 years', '7 years', '8 years'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Rule of 72: 72/10 ≈ 7.2 years. So ≈ 7 years.',
      tags: ['banking']),
  ];

  // ─── LOGICAL REASONING ───────────────────────────────────────────────────
  static final List<QuestionModel> _logicalReasoningQuestions = [
    QuestionModel(id: 'l001', topic: 'Logical Reasoning', subtopic: 'Blood Relations',
      questionText: 'A is B\'s sister. C is B\'s mother. D is C\'s father. E is D\'s mother. How is A related to D?',
      options: ['Granddaughter', 'Daughter', 'Great-granddaughter', 'Sister'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'A is B\'s sister → both are C\'s children. C is D\'s daughter. So A is D\'s granddaughter.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'l002', topic: 'Logical Reasoning', subtopic: 'Blood Relations',
      questionText: 'Pointing to a woman, Sanjay said "She is the daughter of the only son of my grandfather." How is the woman related to Sanjay?',
      options: ['Mother', 'Sister', 'Aunt', 'Niece'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Only son of grandfather = Sanjay\'s father. Daughter of father = Sister.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l003', topic: 'Logical Reasoning', subtopic: 'Coding-Decoding',
      questionText: 'If MANGO = 13-1-14-7-15, what is APPLE?',
      options: ['1-16-16-12-5', '2-17-17-13-6', '1-15-15-11-4', '3-18-18-14-7'],
      correctAnswerIndex: 0, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Each letter = its position in alphabet. A=1, P=16, P=16, L=12, E=5.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l004', topic: 'Logical Reasoning', subtopic: 'Coding-Decoding',
      questionText: 'If COMPUTER = RFUVQNPC (reversed alphabet coding), what is MOUSE?',
      options: ['NLFHV', 'NLFIV', 'NLHFV', 'MLFHV'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Each letter replaced by (27-position) letter. M=13→N=14... Using reverse: M→N, O→L, U→F, S→H, E→V = NLFHV.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'l005', topic: 'Logical Reasoning', subtopic: 'Direction Sense',
      questionText: 'Rohan walks 20m North, turns right and walks 30m, turns right again and walks 35m. In which direction is he from start?',
      options: ['East', 'West', 'South-East', 'South-West'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Start → N 20m → East 30m → South 35m. Final position is 15m South and 30m East of start, which is South-East.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l006', topic: 'Logical Reasoning', subtopic: 'Direction Sense',
      questionText: 'A man walks 5km North, then 3km East, then 5km South. How far from start?',
      options: ['3 km', '5 km', '8 km', '13 km'],
      correctAnswerIndex: 0, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'N 5km → E 3km → S 5km. N and S cancel. Only 3km East remains. Distance = 3km.',
      tags: ['campus']),

    QuestionModel(id: 'l007', topic: 'Logical Reasoning', subtopic: 'Syllogisms',
      questionText: 'All cats are animals. All animals are living beings. Conclusion: All cats are living beings?',
      options: ['True', 'False', 'Uncertain', 'Partially true'],
      correctAnswerIndex: 0, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'By transitive property: Cats→Animals→Living beings. So All cats are living beings. TRUE.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'l008', topic: 'Logical Reasoning', subtopic: 'Syllogisms',
      questionText: 'Some A are B. All B are C. Conclusion: Some A are C?',
      options: ['Definitely true', 'Definitely false', 'May be true', 'Cannot say'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Some A=B, All B=C → those A which are B are definitely C. So Some A are C is DEFINITELY TRUE.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'l009', topic: 'Logical Reasoning', subtopic: 'Seating Arrangement',
      questionText: '5 people A,B,C,D,E sit in a row. A is 2nd from left, E is 2nd from right, C is in middle. B is not adjacent to A. Where is B?',
      options: ['1st from left', '4th from left', '5th from left', '3rd from left'],
      correctAnswerIndex: 2, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'Positions: A=2, C=3, E=4. Remaining: B,D for positions 1,5. B not adjacent to A(pos 2), so B≠pos 1. B=pos 5.',
      tags: ['CAT', 'placement']),

    QuestionModel(id: 'l010', topic: 'Logical Reasoning', subtopic: 'Analogy',
      questionText: 'Doctor : Hospital :: Teacher : ?',
      options: ['Book', 'School', 'Student', 'Knowledge'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Doctor works in Hospital. Teacher works in School.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l011', topic: 'Logical Reasoning', subtopic: 'Analogy',
      questionText: 'ACEG : BDFH :: IKMO : ?',
      options: ['JLNP', 'JKLN', 'KLMN', 'JLMP'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 45,
      explanation: 'Each letter is the next letter (A→B, C→D, E→F, G→H). So I→J, K→L, M→N, O→P = JLNP.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l012', topic: 'Logical Reasoning', subtopic: 'Series',
      questionText: 'Find the next: 2, 6, 12, 20, 30, ?',
      options: ['40', '42', '44', '46'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 45,
      explanation: 'Differences: 4,6,8,10,12. Pattern n(n+1): 1×2, 2×3, 3×4, 4×5, 5×6, 6×7=42.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l013', topic: 'Logical Reasoning', subtopic: 'Series',
      questionText: '3, 9, 27, 81, ?',
      options: ['162', '243', '324', '405'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Each term = previous × 3. 81 × 3 = 243.',
      tags: ['campus']),

    QuestionModel(id: 'l014', topic: 'Logical Reasoning', subtopic: 'Data Sufficiency',
      questionText: 'Is x > 0? Statement 1: x² = 4. Statement 2: x³ = -8.',
      options: ['Statement 1 alone', 'Statement 2 alone', 'Both together', 'Neither sufficient'],
      correctAnswerIndex: 1, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'St.1: x=±2, not sufficient. St.2: x=-2, x<0, so x is NOT>0. Statement 2 alone sufficient.',
      tags: ['CAT', 'GMAT']),

    QuestionModel(id: 'l015', topic: 'Logical Reasoning', subtopic: 'Puzzles',
      questionText: 'I have a pet. It is not a dog. It is not a bird. It has four legs. It is not a cat. It lives on land. What is it?',
      options: ['Fish', 'Snake', 'Horse', 'Spider'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Not dog, not bird, 4 legs, not cat, lives on land = Horse.',
      tags: ['campus']),

    QuestionModel(id: 'l016', topic: 'Logical Reasoning', subtopic: 'Venn Diagrams',
      questionText: 'In a class, 30 like cricket, 25 like football, 10 like both. How many like at least one?',
      options: ['40', '45', '50', '55'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'n(A∪B) = n(A)+n(B)-n(A∩B) = 30+25-10 = 45.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'l017', topic: 'Logical Reasoning', subtopic: 'Classification',
      questionText: 'Find the odd one out: Rose, Lily, Jasmine, Mango, Lotus',
      options: ['Rose', 'Lily', 'Mango', 'Lotus'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'All others are flowers. Mango is a fruit.',
      tags: ['campus']),

    QuestionModel(id: 'l018', topic: 'Logical Reasoning', subtopic: 'Cubes & Dices',
      questionText: 'A cube is painted red on all faces and cut into 27 equal pieces. How many have exactly 2 faces painted?',
      options: ['8', '12', '16', '6'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Edge pieces (not corners) have 2 faces. A cube has 12 edges, each with 1 middle piece = 12.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'l019', topic: 'Logical Reasoning', subtopic: 'Input-Output',
      questionText: 'If RED = 27, BLUE = 40, GREEN = ?',
      options: ['45', '49', '52', '57'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'R+E+D = 18+5+4 = 27. B+L+U+E = 2+12+21+5 = 40. G+R+E+E+N = 7+18+5+5+14 = 49.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'l020', topic: 'Logical Reasoning', subtopic: 'Blood Relations',
      questionText: 'If P+Q means P is father of Q, P-Q means P is mother of Q, P×Q means P is brother of Q. What does A+B-C×D mean?',
      options: ['A is grandfather of D', 'A is father of D', 'D is nephew of A', 'C is son of A'],
      correctAnswerIndex: 0, difficulty: 'Hard', points: 30, timeLimitSeconds: 90,
      explanation: 'A+B: A is father of B. B-C: B is mother of C. C×D: C is brother of D. So A is grandfather of C and D.',
      tags: ['CAT', 'banking']),
  ];

  // ─── VERBAL ABILITY ──────────────────────────────────────────────────────
  static final List<QuestionModel> _verbalAbilityQuestions = [
    QuestionModel(id: 'v001', topic: 'Verbal Ability', subtopic: 'Synonyms',
      questionText: 'Choose the synonym of BENEVOLENT',
      options: ['Cruel', 'Kind', 'Greedy', 'Selfish'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Benevolent means well-meaning and kindly. Synonym = Kind.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'v002', topic: 'Verbal Ability', subtopic: 'Antonyms',
      questionText: 'Choose the antonym of FRUGAL',
      options: ['Thrifty', 'Economical', 'Extravagant', 'Careful'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Frugal means economical. Antonym = Extravagant (spending freely).',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'v003', topic: 'Verbal Ability', subtopic: 'Sentence Correction',
      questionText: 'Choose the correct sentence:',
      options: [
        'She don\'t know the answer.',
        'She doesn\'t know the answer.',
        'She not know the answer.',
        'She didn\'t knew the answer.'
      ],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: '"She" takes "doesn\'t" (3rd person singular present). Answer: She doesn\'t know the answer.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'v004', topic: 'Verbal Ability', subtopic: 'Para Jumbles',
      questionText: 'Arrange: P: He went to the market. Q: He bought vegetables. R: He came home. S: He cooked dinner.',
      options: ['PQRS', 'PRQS', 'SPQR', 'RSPQ'],
      correctAnswerIndex: 0, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Logical sequence: Went to market → bought vegetables → came home → cooked dinner. PQRS.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'v005', topic: 'Verbal Ability', subtopic: 'Idioms',
      questionText: '"Beat around the bush" means:',
      options: ['To discuss openly', 'To avoid the main topic', 'To work hard', 'To run fast'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 30,
      explanation: '"Beat around the bush" means to avoid coming to the main point.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'v006', topic: 'Verbal Ability', subtopic: 'Reading Comprehension',
      questionText: 'In the sentence "The industrious student always completes his work on time", "industrious" means:',
      options: ['Lazy', 'Hardworking', 'Intelligent', 'Creative'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Industrious means diligent, hardworking.',
      tags: ['campus', 'banking']),

    QuestionModel(id: 'v007', topic: 'Verbal Ability', subtopic: 'Spotting Errors',
      questionText: 'Find the error: "Neither the students nor (A) the teacher (B) were present (C) in the class (D)."',
      options: ['A', 'B', 'C', 'D'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 45,
      explanation: 'With "Neither...nor", verb agrees with the nearest subject (teacher - singular). Should be "was present".',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'v008', topic: 'Verbal Ability', subtopic: 'Fill in the Blanks',
      questionText: 'He has been working here _____ 2015.',
      options: ['from', 'since', 'for', 'by'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: '"Since" is used with a specific point in time. "For" is used with a duration.',
      tags: ['placement', 'campus']),

    QuestionModel(id: 'v009', topic: 'Verbal Ability', subtopic: 'Synonyms',
      questionText: 'Choose the synonym of EPHEMERAL',
      options: ['Permanent', 'Transient', 'Ancient', 'Rigid'],
      correctAnswerIndex: 1, difficulty: 'Hard', points: 30, timeLimitSeconds: 30,
      explanation: 'Ephemeral means lasting for a very short time. Synonym = Transient.',
      tags: ['CAT', 'GMAT']),

    QuestionModel(id: 'v010', topic: 'Verbal Ability', subtopic: 'Vocabulary',
      questionText: '"Ubiquitous" means:',
      options: ['Rare', 'Present everywhere', 'Unique', 'Ancient'],
      correctAnswerIndex: 1, difficulty: 'Hard', points: 30, timeLimitSeconds: 30,
      explanation: 'Ubiquitous means present, appearing, or found everywhere.',
      tags: ['CAT', 'GMAT', 'GRE']),

    QuestionModel(id: 'v011', topic: 'Verbal Ability', subtopic: 'Antonyms',
      questionText: 'Antonym of LOQUACIOUS:',
      options: ['Talkative', 'Verbose', 'Taciturn', 'Chatty'],
      correctAnswerIndex: 2, difficulty: 'Hard', points: 30, timeLimitSeconds: 30,
      explanation: 'Loquacious = very talkative. Antonym = Taciturn (reserved, saying little).',
      tags: ['CAT', 'GRE']),

    QuestionModel(id: 'v012', topic: 'Verbal Ability', subtopic: 'One Word Substitution',
      questionText: 'One who studies human cultures and societies:',
      options: ['Biologist', 'Archaeologist', 'Anthropologist', 'Sociologist'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 30,
      explanation: 'Anthropologist studies human cultures, societies and evolution.',
      tags: ['campus', 'banking']),

    QuestionModel(id: 'v013', topic: 'Verbal Ability', subtopic: 'Sentence Correction',
      questionText: 'Choose the grammatically correct sentence:',
      options: [
        'I am going to market yesterday.',
        'I have gone to market yesterday.',
        'I went to market yesterday.',
        'I was going to market yesterday.'
      ],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'With "yesterday" (specific past time), use Simple Past tense.',
      tags: ['campus', 'placement']),

    QuestionModel(id: 'v014', topic: 'Verbal Ability', subtopic: 'Idioms',
      questionText: '"A blessing in disguise" means:',
      options: ['A hidden curse', 'Something good that seemed bad at first', 'A surprise party', 'Hidden treasure'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 30,
      explanation: '"A blessing in disguise" = something that turns out to be good, though it seemed bad at first.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'v015', topic: 'Verbal Ability', subtopic: 'Reading Comprehension',
      questionText: 'Passage: "Climate change is one of the most pressing issues of our time. Rising temperatures, melting glaciers, and extreme weather events are all consequences." What is the main idea?',
      options: [
        'Weather is unpredictable',
        'Climate change causes various environmental problems',
        'Glaciers are melting slowly',
        'Temperatures are rising'
      ],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 60,
      explanation: 'The passage discusses multiple consequences of climate change, making option B the main idea.',
      tags: ['campus', 'banking']),
  ];

  // ─── DATA INTERPRETATION ─────────────────────────────────────────────────
  static final List<QuestionModel> _dataInterpretationQuestions = [
    QuestionModel(id: 'd001', topic: 'Data Interpretation', subtopic: 'Tables',
      questionText: 'Sales data: 2020=500, 2021=600, 2022=750, 2023=900. What is the percentage increase from 2020 to 2023?',
      options: ['60%', '70%', '80%', '90%'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Increase = 900-500 = 400. % = 400/500×100 = 80%.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'd002', topic: 'Data Interpretation', subtopic: 'Bar Graphs',
      questionText: 'A bar chart shows exports: 2019=200cr, 2020=150cr, 2021=250cr, 2022=300cr. Average exports?',
      options: ['₹200cr', '₹220cr', '₹225cr', '₹250cr'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 45,
      explanation: 'Average = (200+150+250+300)/4 = 900/4 = 225cr.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'd003', topic: 'Data Interpretation', subtopic: 'Pie Charts',
      questionText: 'Pie chart: Sector A=30%, B=25%, C=20%, D=15%, E=10%. Total = ₹5000. Value of sector B?',
      options: ['₹1000', '₹1250', '₹1500', '₹2000'],
      correctAnswerIndex: 1, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'B = 25% of 5000 = ₹1250.',
      tags: ['banking', 'campus']),

    QuestionModel(id: 'd004', topic: 'Data Interpretation', subtopic: 'Line Graphs',
      questionText: 'Line graph shows profit: Q1=10L, Q2=15L, Q3=12L, Q4=18L. Which quarter showed highest growth over previous?',
      options: ['Q2', 'Q3', 'Q4', 'Q1'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Q2 growth=50%, Q3=-20%, Q4=50%. Q2 and Q4 both 50%. Q4 is from 12 to 18 = 50%, Q2 from 10 to 15 = 50%. Tie, but Q4 absolute value higher.',
      tags: ['banking', 'placement']),

    QuestionModel(id: 'd005', topic: 'Data Interpretation', subtopic: 'Tables',
      questionText: 'Table: Company A profit margin Q1=10%, Q2=12%, Q3=8%, Q4=15%. Revenue Q3=₹50cr. Profit in Q3?',
      options: ['₹3cr', '₹4cr', '₹5cr', '₹6cr'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Profit = 8% of 50cr = ₹4cr.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'd006', topic: 'Data Interpretation', subtopic: 'Caselet DI',
      questionText: 'A school has 500 students. 40% are in science, 35% in commerce, rest in arts. How many in arts?',
      options: ['100', '115', '125', '135'],
      correctAnswerIndex: 2, difficulty: 'Easy', points: 10, timeLimitSeconds: 30,
      explanation: 'Arts = 100-(40+35)=25%. 25% of 500 = 125.',
      tags: ['campus', 'banking']),

    QuestionModel(id: 'd007', topic: 'Data Interpretation', subtopic: 'Mixed Graphs',
      questionText: 'Production 2022=1000 units, 2023=1200 units. Sales 2022=900, 2023=1150. Inventory decrease?',
      options: ['50 units', '100 units', '150 units', '200 units'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Inventory 2022: 1000-900 = 100. Inventory 2023: 1200-1150 = 50. Decrease = 100 - 50 = 50 units.',
      tags: ['placement', 'banking']),

    QuestionModel(id: 'd008', topic: 'Data Interpretation', subtopic: 'Tables',
      questionText: 'Run rates: Over 1-5: 6.2, Over 6-10: 8.4, Over 11-15: 7.8, Over 16-20: 10.2. Total runs in 20 overs?',
      options: ['163', '164', '166', '168'],
      correctAnswerIndex: 0, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: '(6.2 + 8.4 + 7.8 + 10.2) × 5 = 32.6 × 5 = 163 runs.',
      tags: ['campus']),

    QuestionModel(id: 'd009', topic: 'Data Interpretation', subtopic: 'Pie Charts',
      questionText: 'Budget allocation: Education=20%, Health=15%, Defense=25%, Infrastructure=30%, Others=10%. If total=₹10000cr, how much more is Infrastructure vs Education?',
      options: ['₹500cr', '₹750cr', '₹1000cr', '₹1250cr'],
      correctAnswerIndex: 2, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'Infrastructure=3000cr, Education=2000cr. Difference=1000cr.',
      tags: ['banking', 'SSC']),

    QuestionModel(id: 'd010', topic: 'Data Interpretation', subtopic: 'Bar Graphs',
      questionText: 'Male employees: Dept A=120, B=80, C=100. Female: A=80, B=120, C=50. Which dept has highest female %?',
      options: ['Dept A', 'Dept B', 'Dept C', 'Equal in A and B'],
      correctAnswerIndex: 1, difficulty: 'Medium', points: 20, timeLimitSeconds: 60,
      explanation: 'A: 80/200=40%, B: 120/200=60%, C: 50/150=33%. Dept B highest.',
      tags: ['placement', 'campus']),
  ];
}
