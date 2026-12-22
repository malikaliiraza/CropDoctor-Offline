import '../../core/models.dart';

/// Rule-based symptom checker.
///
/// Deterministic rules map a crop plus the symptoms a farmer ticked to a
/// likely issue, a severity, and general first steps (cultural/organic
/// measures first). There is no AI model. The engine never prescribes a
/// chemical brand or dose; the UI adds a standing caution to confirm with
/// the local agriculture office and follow any product label.

enum Severity { low, medium, high }

class SymptomResult {
  const SymptomResult({
    required this.issueEn,
    required this.issueUr,
    required this.severity,
    required this.stepsEn,
    required this.stepsUr,
  });

  final String issueEn;
  final String issueUr;
  final Severity severity;
  final List<String> stepsEn;
  final List<String> stepsUr;

  String issue(bool urdu) => urdu ? issueUr : issueEn;
  List<String> steps(bool urdu) => urdu ? stepsUr : stepsEn;
}

class _Rule {
  const _Rule({
    required this.required,
    required this.issueEn,
    required this.issueUr,
    required this.severity,
    required this.stepsEn,
    required this.stepsUr,
    this.crops,
  });

  /// All of these symptoms must be present.
  final Set<Symptom> required;

  /// If set, the rule only applies to these crops.
  final Set<Crop>? crops;

  final String issueEn;
  final String issueUr;
  final Severity severity;
  final List<String> stepsEn;
  final List<String> stepsUr;
}

/// Rules are checked in order; specific crop rules come before general
/// ones so, for example, curled yellowing cotton is read as cotton leaf
/// curl rather than a generic nutrient problem.
const _rules = <_Rule>[
  _Rule(
    crops: {Crop.cotton},
    required: {Symptom.curledLeaves, Symptom.yellowLeaves},
    issueEn: 'Cotton leaf curl virus (likely)',
    issueUr: 'کپاس کا پتہ مڑنا وائرس (ممکنہ)',
    severity: Severity.high,
    stepsEn: [
      'Remove and bury badly curled plants so the virus does not spread.',
      'Control whitefly, which carries this virus: keep field edges free of weeds and use yellow sticky traps if available.',
      'Do not save seed from affected plants; ask the agriculture office about resistant varieties for next sowing.',
    ],
    stepsUr: [
      'بری طرح مڑے ہوئے پودے اکھاڑ کر دبا دیں تاکہ وائرس نہ پھیلے۔',
      'سفید مکھی پر قابو پائیں جو یہ وائرس پھیلاتی ہے: کھیت کے کنارے جڑی بوٹیوں سے صاف رکھیں اور ممکن ہو تو پیلے چپکنے والے پھندے لگائیں۔',
      'متاثرہ پودوں کا بیج نہ رکھیں؛ اگلی بوائی کے لیے مزاحم اقسام کے بارے میں زرعی دفتر سے پوچھیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.potato, Crop.tomato},
    required: {Symptom.darkPatches, Symptom.wilting},
    issueEn: 'Late blight type disease (likely)',
    issueUr: 'جھلساؤ (لیٹ بلائٹ) قسم کی بیماری (ممکنہ)',
    severity: Severity.high,
    stepsEn: [
      'Remove affected leaves and plants and bury them away from the field; do not compost them.',
      'Avoid overhead watering and improve air flow between rows; blight spreads fast in wet, cool weather.',
      'Visit the agriculture office the same day with a sample leaf — this disease can destroy a crop within days.',
    ],
    stepsUr: [
      'متاثرہ پتے اور پودے ہٹا کر کھیت سے دور دبا دیں؛ انہیں کھاد میں نہ ملائیں۔',
      'اوپر سے پانی دینے سے بچیں اور قطاروں کے درمیان ہوا کا گزر بہتر کریں؛ یہ بیماری گیلی ٹھنڈی ہوا میں تیزی سے پھیلتی ہے۔',
      'اسی دن نمونہ پتا لے کر زرعی دفتر جائیں — یہ بیماری چند دن میں فصل تباہ کر سکتی ہے۔',
    ],
  ),
  _Rule(
    crops: {Crop.rice},
    required: {Symptom.yellowLeaves, Symptom.stuntedGrowth},
    issueEn: 'Rice yellowing: nutrient shortage or virus (check)',
    issueUr: 'چاول کی پیلاہٹ: خوراک کی کمی یا وائرس (جانچیں)',
    severity: Severity.medium,
    stepsEn: [
      'Check whether yellowing is even across the field (often nitrogen shortage) or in patches (more likely disease).',
      'Make sure the field is not staying flooded too deep for too long.',
      'If patches are spreading, take a sample to the agriculture office before applying more fertiliser.',
    ],
    stepsUr: [
      'دیکھیں کہ پیلاہٹ پورے کھیت میں برابر ہے (اکثر نائٹروجن کی کمی) یا دھبوں میں ہے (زیادہ امکان بیماری کا)۔',
      'یقینی بنائیں کہ کھیت میں زیادہ دیر تک گہرا پانی کھڑا نہ رہے۔',
      'اگر دھبے پھیل رہے ہوں تو مزید کھاد ڈالنے سے پہلے نمونہ زرعی دفتر لے جائیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.wheat},
    required: {Symptom.brownSpots},
    issueEn: 'Wheat leaf rust / leaf spot (likely)',
    issueUr: 'گندم کی کنگی / پتوں کے دھبے (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Check the underside of leaves for orange-brown powdery pustules, the sign of rust.',
      'Avoid late heavy nitrogen, which makes rust worse, and keep the field free of volunteer wheat plants.',
      'If spots are on the flag leaf, ask the agriculture office quickly — the flag leaf fills the grain.',
    ],
    stepsUr: [
      'پتوں کے نیچے نارنجی بھورا سفوف دیکھیں، یہ کنگی کی علامت ہے۔',
      'دیر سے زیادہ نائٹروجن دینے سے بچیں، اس سے کنگی بڑھتی ہے، اور کھیت میں خود اگی گندم صاف رکھیں۔',
      'اگر دھبے اوپر والے پتے پر ہوں تو جلد زرعی دفتر سے پوچھیں — یہی پتا دانہ بھرتا ہے۔',
    ],
  ),
  _Rule(
    crops: {Crop.sugarcane},
    required: {Symptom.yellowLeaves, Symptom.wilting},
    issueEn: 'Sugarcane red rot or root trouble (check the stalk)',
    issueUr: 'گنے کی سرخ سڑن یا جڑ کا مسئلہ (تنے کی جانچ کریں)',
    severity: Severity.high,
    stepsEn: [
      'Split one affected cane lengthwise: red tissue inside, sometimes with white patches, points to red rot.',
      'Remove badly affected clumps and do not use cane from them as seed for the next planting.',
      'Clean cutting tools before moving to healthy cane, and show a cut sample to the agriculture office quickly.',
    ],
    stepsUr: [
      'ایک متاثرہ گنا لمبائی میں چیریں: اندر سرخ حصہ، کبھی سفید دھبوں کے ساتھ، سرخ سڑن کی طرف اشارہ کرتا ہے۔',
      'بری طرح متاثرہ گچھے ہٹا دیں اور ان کا گنا اگلی بوائی کے بیج کے طور پر استعمال نہ کریں۔',
      'صحت مند گنے کی طرف جانے سے پہلے کاٹنے کے اوزار صاف کریں، اور کٹا ہوا نمونہ جلد زرعی دفتر کو دکھائیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.sugarcane},
    required: {Symptom.holesInsects, Symptom.stuntedGrowth},
    issueEn: 'Sugarcane borer damage (likely)',
    issueUr: 'گنے کے بورر کیڑے کا نقصان (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Look for a dried central shoot, called dead heart, and small holes with chewed matter near the base.',
      'Cut out and destroy dead hearts and badly bored shoots so larvae inside do not spread.',
      'Keep field edges and trash piles from sheltering pests, and ask the agriculture office before buying any spray.',
    ],
    stepsUr: [
      'سوکھی ہوئی درمیانی کونپل دیکھیں، جسے ڈیڈ ہارٹ کہتے ہیں، اور بنیاد کے قریب چھوٹے سوراخ اور چبایا ہوا مادہ تلاش کریں۔',
      'ڈیڈ ہارٹ اور بری طرح سوراخ شدہ کونپلیں کاٹ کر تلف کریں تاکہ اندر کی سنڈیاں نہ پھیلیں۔',
      'کھیت کے کناروں اور کچرے کے ڈھیروں کو کیڑوں کی پناہ گاہ نہ بننے دیں، اور کوئی اسپرے خریدنے سے پہلے زرعی دفتر سے پوچھیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.sugarcane},
    required: {Symptom.darkPatches, Symptom.stuntedGrowth},
    issueEn: 'Sugarcane smut type disease (check for a black whip)',
    issueUr: 'گنے کی کالک قسم کی بیماری (کالا چابک دیکھیں)',
    severity: Severity.high,
    stepsEn: [
      'Look at the top of stunted canes for a long black whip like growth, the clear sign of smut.',
      'Cover the black whip with a bag before cutting the whole clump out, so black spores do not scatter.',
      'Do not plant seed cane from an affected field, and tell the agriculture office if many clumps show it.',
    ],
    stepsUr: [
      'رکے ہوئے گنوں کے اوپر لمبی کالی چابک جیسی بڑھوتری دیکھیں، یہ کالک کی واضح علامت ہے۔',
      'پورا گچھا کاٹنے سے پہلے کالے چابک کو تھیلے سے ڈھانپیں تاکہ کالے ذرات نہ بکھریں۔',
      'متاثرہ کھیت کا گنا بیج کے طور پر نہ بوئیں، اور اگر بہت سے گچھوں میں یہ نظر آئے تو زرعی دفتر کو بتائیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.onion},
    required: {Symptom.brownSpots, Symptom.yellowLeaves},
    issueEn: 'Onion purple blotch type disease (likely)',
    issueUr: 'پیاز کے جامنی دھبوں قسم کی بیماری (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Check for purple brown patches with yellow edges on the leaves, often starting on older leaves.',
      'Remove badly spotted leaves and avoid wetting the leaves when watering.',
      'Keep spacing open for air flow, and do not store bulbs from badly affected plants with healthy bulbs.',
    ],
    stepsUr: [
      'پتوں پر پیلے کناروں والے جامنی بھورے دھبے دیکھیں، جو اکثر پرانے پتوں سے شروع ہوتے ہیں۔',
      'بری طرح دھبوں والے پتے ہٹا دیں اور پانی دیتے وقت پتے گیلے نہ کریں۔',
      'ہوا کے گزر کے لیے فاصلہ کھلا رکھیں، اور بری طرح متاثرہ پودوں کے پیاز صحت مند پیاز کے ساتھ ذخیرہ نہ کریں۔',
    ],
  ),
  _Rule(
    crops: {Crop.onion},
    required: {Symptom.wilting, Symptom.yellowLeaves},
    issueEn: 'Onion basal rot or root stress (check the bulb base)',
    issueUr: 'پیاز کی بنیاد کی سڑن یا جڑ کا دباؤ (پیاز کی بنیاد دیکھیں)',
    severity: Severity.high,
    stepsEn: [
      'Pull one affected plant: a soft bulb base with white mould or rotten roots points to basal rot.',
      'Remove affected plants with the soil around them, and do not throw them back into the field or compost.',
      'Avoid standing water, rotate onion away from this spot next season, and keep soft bulbs out of storage.',
    ],
    stepsUr: [
      'ایک متاثرہ پودا اکھاڑیں: سفید پھپھوندی والی نرم بنیاد یا سڑی جڑیں بنیاد کی سڑن کی طرف اشارہ کرتی ہیں۔',
      'متاثرہ پودے اردگرد کی مٹی سمیت ہٹا دیں، اور انہیں کھیت یا کھاد میں واپس نہ پھینکیں۔',
      'کھڑے پانی سے بچیں، اگلے موسم میں پیاز اس جگہ نہ لگائیں، اور نرم پیاز ذخیرے میں نہ رکھیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.onion},
    required: {Symptom.curledLeaves, Symptom.stuntedGrowth},
    issueEn: 'Onion thrips feeding (likely)',
    issueUr: 'پیاز پر تھرپس کیڑے کا کھانا (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Open the leaf folds and look for tiny fast insects, with silvery scratched patches on the leaves.',
      'Remove weeds around the bed where thrips shelter, and keep plants watered in dry weather.',
      'Ask the agriculture office before spraying, because thrips hide inside the leaf folds and timing matters.',
    ],
    stepsUr: [
      'پتوں کی تہیں کھول کر چھوٹے تیز کیڑے دیکھیں، پتوں پر چاندی جیسے خراش والے دھبے بھی دیکھیں۔',
      'کیاری کے اردگرد جڑی بوٹیاں ہٹا دیں جہاں تھرپس چھپتے ہیں، اور خشک موسم میں پودوں کو پانی دیتے رہیں۔',
      'اسپرے سے پہلے زرعی دفتر سے پوچھیں، کیونکہ تھرپس پتوں کی تہوں میں چھپتے ہیں اور وقت اہم ہوتا ہے۔',
    ],
  ),
  _Rule(
    crops: {Crop.mustard},
    required: {Symptom.brownSpots, Symptom.yellowLeaves},
    issueEn: 'Mustard Alternaria blight type disease (likely)',
    issueUr: 'سرسوں کے کالے دھبوں (الٹرنیریا) قسم کی بیماری (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Check for dark round spots with rings inside them on leaves and pods, often with yellow edges.',
      'Remove badly spotted leaves and bury them away from the field; do not leave them between the rows.',
      'Avoid wetting the leaves when watering, and do not save seed from badly affected pods.',
    ],
    stepsUr: [
      'پتوں اور پھلیوں پر گول کالے دھبے دیکھیں جن کے اندر حلقے ہوں، اکثر پیلے کناروں کے ساتھ۔',
      'بری طرح دھبوں والے پتے ہٹا کر کھیت سے دور دبا دیں؛ انہیں قطاروں کے درمیان نہ چھوڑیں۔',
      'پانی دیتے وقت پتے گیلے نہ کریں، اور بری طرح متاثرہ پھلیوں کا بیج نہ رکھیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.mustard},
    required: {Symptom.whitePowder},
    issueEn: 'Mustard white rust type disease (check leaf undersides)',
    issueUr: 'سرسوں کی سفید کنگی قسم کی بیماری (پتوں کے نیچے دیکھیں)',
    severity: Severity.medium,
    stepsEn: [
      'Turn leaves over: raised white blisters on the underside, with pale patches on top, point to white rust.',
      'Remove badly affected leaves and any thick, twisted flower heads, and bury them away from the field.',
      'Keep spacing open for air flow and avoid late heavy watering that keeps leaves wet for long.',
    ],
    stepsUr: [
      'پتے الٹ کر دیکھیں: نیچے ابھرے ہوئے سفید چھالے اور اوپر ہلکے دھبے سفید کنگی کی طرف اشارہ کرتے ہیں۔',
      'بری طرح متاثرہ پتے اور موٹے مڑے ہوئے پھول ہٹا کر کھیت سے دور دبا دیں۔',
      'ہوا کے گزر کے لیے فاصلہ کھلا رکھیں اور دیر سے زیادہ پانی دینے سے بچیں جس سے پتے دیر تک گیلے رہیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.mustard},
    required: {Symptom.holesInsects, Symptom.curledLeaves},
    issueEn: 'Mustard aphid feeding (likely)',
    issueUr: 'سرسوں پر تیلے کا کھانا (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Look closely at flower heads and young pods for clusters of small soft insects, with sticky leaves below them.',
      'On a small plot, cut off and destroy the worst infested tips; keep ladybirds and other friendly insects safe.',
      'Ask the agriculture office before spraying, because mustard flowers also feed bees and timing matters.',
    ],
    stepsUr: [
      'پھولوں اور نئی پھلیوں کو غور سے دیکھیں: چھوٹے نرم کیڑوں کے گچھے اور ان کے نیچے چپکنے والے پتے تلاش کریں۔',
      'چھوٹے رقبے پر سب سے زیادہ متاثرہ سرے کاٹ کر تلف کریں؛ لیڈی برڈ اور دوسرے دوست کیڑوں کی حفاظت کریں۔',
      'اسپرے سے پہلے زرعی دفتر سے پوچھیں، کیونکہ سرسوں کے پھول شہد کی مکھیوں کی خوراک بھی ہیں اور وقت اہم ہوتا ہے۔',
    ],
  ),
  _Rule(
    crops: {Crop.gram},
    required: {Symptom.wilting, Symptom.yellowLeaves},
    issueEn: 'Gram wilt type disease (check the stem inside)',
    issueUr: 'چنے کے مرجھاؤ قسم کی بیماری (تنے کے اندر دیکھیں)',
    severity: Severity.high,
    stepsEn: [
      'Split the stem of one wilting plant lengthwise: brown lines inside the stem point to wilt disease, not thirst.',
      'Pull out wilting plants with their roots and bury them away from the field; do not compost them.',
      'Do not sow gram in this spot next season, and ask the agriculture office about wilt resistant seed.',
    ],
    stepsUr: [
      'ایک مرجھاتے پودے کا تنا لمبائی میں چیریں: تنے کے اندر بھوری لکیریں مرجھاؤ بیماری کی طرف اشارہ کرتی ہیں، پیاس کی طرف نہیں۔',
      'مرجھاتے پودے جڑوں سمیت اکھاڑ کر کھیت سے دور دبا دیں؛ انہیں کھاد میں نہ ملائیں۔',
      'اگلے موسم میں اس جگہ چنا نہ بوئیں، اور مرجھاؤ سے مزاحم بیج کے بارے میں زرعی دفتر سے پوچھیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.gram},
    required: {Symptom.brownSpots, Symptom.darkPatches},
    issueEn: 'Gram Ascochyta blight type disease (likely)',
    issueUr: 'چنے کے جھلساؤ (اسکوکائٹا) قسم کی بیماری (ممکنہ)',
    severity: Severity.high,
    stepsEn: [
      'Check leaves, stems and pods for round spots with dark edges, spreading fast in cool wet weather.',
      'Remove badly affected plants and bury them; do not walk through the wet crop, as you can carry the disease.',
      'Do not save seed from an affected crop, and show a sample to the agriculture office quickly.',
    ],
    stepsUr: [
      'پتوں، تنوں اور پھلیوں پر کالے کناروں والے گول دھبے دیکھیں، جو ٹھنڈی گیلی ہوا میں تیزی سے پھیلتے ہیں۔',
      'بری طرح متاثرہ پودے ہٹا کر دبا دیں؛ گیلی فصل میں نہ چلیں، کیونکہ آپ بیماری ساتھ لے جا سکتے ہیں۔',
      'متاثرہ فصل کا بیج نہ رکھیں، اور نمونہ جلد زرعی دفتر کو دکھائیں۔',
    ],
  ),
  _Rule(
    crops: {Crop.gram},
    required: {Symptom.holesInsects},
    issueEn: 'Gram pod borer damage (check the pods)',
    issueUr: 'چنے کی پھلی کے بورر کا نقصان (پھلیاں دیکھیں)',
    severity: Severity.medium,
    stepsEn: [
      'Look for round holes in pods with chewed matter, and caterpillars feeding inside on the grain.',
      'On a small plot, hand pick caterpillars in the morning and destroy bored pods away from the field.',
      'Put up bird perches in the field if you can, and ask the agriculture office before buying any spray.',
    ],
    stepsUr: [
      'پھلیوں میں گول سوراخ اور چبایا ہوا مادہ دیکھیں، اور اندر دانہ کھاتی سنڈیاں تلاش کریں۔',
      'چھوٹے رقبے پر صبح سنڈیاں ہاتھ سے چنیں اور سوراخ شدہ پھلیاں کھیت سے دور تلف کریں۔',
      'ممکن ہو تو کھیت میں پرندوں کے بیٹھنے کی جگہ بنائیں، اور کوئی اسپرے خریدنے سے پہلے زرعی دفتر سے پوچھیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.whitePowder},
    issueEn: 'Powdery mildew (likely)',
    issueUr: 'سفوفی پھپھوندی (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Remove the worst affected leaves and improve air flow; mildew thrives in still, humid air.',
      'Water at the base of plants, not over the leaves, and water in the morning.',
      'A milk-and-water or baking-soda spray is a common home remedy, but confirm with the agriculture office for your crop first.',
    ],
    stepsUr: [
      'سب سے زیادہ متاثرہ پتے ہٹائیں اور ہوا کا گزر بہتر کریں؛ یہ پھپھوندی بند مرطوب ہوا میں بڑھتی ہے۔',
      'پانی پودوں کی جڑ میں دیں، پتوں کے اوپر نہیں، اور صبح کے وقت دیں۔',
      'دودھ پانی یا میٹھا سوڈا کا اسپرے عام گھریلو علاج ہے، مگر پہلے اپنی فصل کے لیے زرعی دفتر سے تصدیق کریں۔',
    ],
  ),
  _Rule(
    required: {Symptom.holesInsects},
    issueEn: 'Insect feeding damage',
    issueUr: 'کیڑوں کے کھانے کا نقصان',
    severity: Severity.medium,
    stepsEn: [
      'Look under leaves in the morning to find caterpillars or beetles; hand-pick and destroy them on small plots.',
      'Neem leaf extract is a traditional first step for many chewing insects.',
      'Protect friendly insects (ladybirds, spiders) — broad sprays kill them and pests return worse.',
    ],
    stepsUr: [
      'صبح پتوں کے نیچے سنڈیاں یا بھونرے تلاش کریں؛ چھوٹے رقبے پر ہاتھ سے چن کر تلف کریں۔',
      'نیم کے پتوں کا عرق کئی چبانے والے کیڑوں کے لیے روایتی پہلا قدم ہے۔',
      'دوست کیڑوں (لیڈی برڈ، مکڑی) کی حفاظت کریں — وسیع اسپرے انہیں مار دیتا ہے اور کیڑے بدتر واپس آتے ہیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.curledLeaves, Symptom.stuntedGrowth},
    issueEn: 'Virus or sap-sucking insects (likely)',
    issueUr: 'وائرس یا رس چوسنے والے کیڑے (ممکنہ)',
    severity: Severity.high,
    stepsEn: [
      'Check leaf undersides for aphids or whitefly, which spread viruses.',
      'Remove badly stunted plants so they do not infect neighbours.',
      'Take a sample plant to the agriculture office; virus problems cannot be cured, only contained.',
    ],
    stepsUr: [
      'پتوں کے نیچے تیلا یا سفید مکھی دیکھیں، جو وائرس پھیلاتی ہیں۔',
      'بری طرح رکے ہوئے پودے ہٹا دیں تاکہ پڑوسی پودے متاثر نہ ہوں۔',
      'نمونہ پودا زرعی دفتر لے جائیں؛ وائرس کا علاج نہیں ہوتا، صرف روک تھام ہوتی ہے۔',
    ],
  ),
  _Rule(
    required: {Symptom.brownSpots, Symptom.yellowLeaves},
    issueEn: 'Leaf spot / blight disease (likely)',
    issueUr: 'پتوں کے دھبے / جھلساؤ بیماری (ممکنہ)',
    severity: Severity.medium,
    stepsEn: [
      'Remove spotted leaves and bury them; do not leave them in the field.',
      'Avoid wetting leaves when watering and space plants for air flow.',
      'Rotate crops next season — do not plant the same family in this spot.',
    ],
    stepsUr: [
      'دھبوں والے پتے ہٹا کر دبا دیں؛ انہیں کھیت میں نہ چھوڑیں۔',
      'پانی دیتے وقت پتے گیلے نہ کریں اور ہوا کے گزر کے لیے پودوں میں فاصلہ رکھیں۔',
      'اگلے موسم میں فصل بدلیں — اس جگہ اسی خاندان کی فصل نہ لگائیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.darkPatches},
    issueEn: 'Dark patch disease (check urgently)',
    issueUr: 'کالے دھبوں کی بیماری (فوری جانچیں)',
    severity: Severity.high,
    stepsEn: [
      'Remove affected leaves and plants and bury them away from the field.',
      'Do not work in the field while plants are wet; you can carry the disease on hands and tools.',
      'Show a sample to the agriculture office before buying any spray.',
    ],
    stepsUr: [
      'متاثرہ پتے اور پودے ہٹا کر کھیت سے دور دبا دیں۔',
      'گیلے پودوں میں کام نہ کریں؛ بیماری ہاتھوں اور اوزاروں سے پھیل سکتی ہے۔',
      'کوئی اسپرے خریدنے سے پہلے نمونہ زرعی دفتر کو دکھائیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.wilting, Symptom.yellowLeaves},
    issueEn: 'Root or water stress, or wilt disease',
    issueUr: 'جڑ یا پانی کا دباؤ، یا مرجھاؤ بیماری',
    severity: Severity.medium,
    stepsEn: [
      'Dig a little near one plant: dry soil means water shortage, sour-smelling wet soil means roots are drowning.',
      'Check the stem base for rot or boring insects.',
      'If soil moisture is fine but wilting spreads plant to plant, suspect wilt disease and ask the agriculture office.',
    ],
    stepsUr: [
      'ایک پودے کے پاس تھوڑا کھودیں: خشک مٹی یعنی پانی کی کمی، بدبودار گیلی مٹی یعنی جڑیں ڈوب رہی ہیں۔',
      'تنے کی بنیاد پر سڑن یا سوراخ کرنے والے کیڑے دیکھیں۔',
      'اگر مٹی کی نمی ٹھیک ہے مگر مرجھانا پودے سے پودے پھیل رہا ہے تو مرجھاؤ بیماری کا شبہ کریں اور زرعی دفتر سے پوچھیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.yellowLeaves},
    issueEn: 'Nutrient shortage, often nitrogen (likely)',
    issueUr: 'خوراک کی کمی، اکثر نائٹروجن (ممکنہ)',
    severity: Severity.low,
    stepsEn: [
      'Yellowing starting on older, lower leaves usually means the plant is short of nitrogen.',
      'Check watering first — both drought and standing water yellow the leaves.',
      'Apply fertiliser in split doses as advised for your crop, not all at once.',
    ],
    stepsUr: [
      'پرانے نچلے پتوں سے شروع ہونے والی پیلاہٹ کا مطلب عام طور پر نائٹروجن کی کمی ہے۔',
      'پہلے پانی دیکھیں — خشک سالی اور کھڑا پانی دونوں پتے پیلے کرتے ہیں۔',
      'کھاد اپنی فصل کی ہدایت کے مطابق قسطوں میں دیں، ایک ساتھ نہیں۔',
    ],
  ),
  _Rule(
    required: {Symptom.stuntedGrowth},
    issueEn: 'Poor growth: soil, seed or feeding (check)',
    issueUr: 'کمزور نشوونما: مٹی، بیج یا خوراک (جانچیں)',
    severity: Severity.low,
    stepsEn: [
      'Compare with a healthy part of the field: is the soil harder, wetter or poorer here?',
      'Check roots for nematode knots or rot on one pulled plant.',
      'A soil test from the agriculture office is cheap and tells you exactly what is missing.',
    ],
    stepsUr: [
      'کھیت کے صحت مند حصے سے موازنہ کریں: کیا یہاں مٹی سخت، گیلی یا کمزور ہے؟',
      'ایک اکھاڑے پودے کی جڑوں پر گرہیں یا سڑن دیکھیں۔',
      'زرعی دفتر سے مٹی کا ٹیسٹ سستا ہے اور بالکل بتا دیتا ہے کہ کیا کمی ہے۔',
    ],
  ),
  _Rule(
    required: {Symptom.wilting},
    issueEn: 'Water stress (likely)',
    issueUr: 'پانی کا دباؤ (ممکنہ)',
    severity: Severity.low,
    stepsEn: [
      'Check soil moisture a finger deep before watering more.',
      'Water early morning or evening, not in midday heat.',
      'Mulch or keep soil covered where possible to hold moisture.',
    ],
    stepsUr: [
      'مزید پانی دینے سے پہلے انگلی کی گہرائی تک مٹی کی نمی دیکھیں۔',
      'پانی صبح سویرے یا شام کو دیں، دوپہر کی گرمی میں نہیں۔',
      'جہاں ممکن ہو مٹی ڈھانپ کر رکھیں تاکہ نمی برقرار رہے۔',
    ],
  ),
];

/// Runs the rules for [crop] and the ticked [symptoms].
///
/// Always returns a result: if no rule matches, an honest general-stress
/// fallback is returned instead of pretending to know.
SymptomResult checkSymptoms(Crop crop, Set<Symptom> symptoms) {
  for (final rule in _rules) {
    if (rule.crops != null && !rule.crops!.contains(crop)) continue;
    if (!symptoms.containsAll(rule.required)) continue;
    return SymptomResult(
      issueEn: rule.issueEn,
      issueUr: rule.issueUr,
      severity: _escalate(rule.severity, symptoms.length),
      stepsEn: rule.stepsEn,
      stepsUr: rule.stepsUr,
    );
  }

  return SymptomResult(
    issueEn: 'General crop stress (no clear match)',
    issueUr: 'عمومی فصل کا دباؤ (واضح میل نہیں)',
    severity: _escalate(Severity.low, symptoms.length),
    stepsEn: const [
      'These symptoms together do not match one common problem in this app.',
      'Check water, feeding and insect damage one by one, starting with soil moisture.',
      'Take photos and a sample leaf to your local agriculture office for a proper look.',
    ],
    stepsUr: const [
      'یہ علامات مل کر اس ایپ میں کسی ایک عام مسئلے سے میل نہیں کھاتیں۔',
      'پانی، خوراک اور کیڑوں کا نقصان ایک ایک کر کے دیکھیں، مٹی کی نمی سے شروع کریں۔',
      'تصاویر اور نمونہ پتا لے کر اپنے مقامی زرعی دفتر جائیں تاکہ درست جانچ ہو سکے۔',
    ],
  );
}

/// Many symptoms at once usually means a worse problem than the base rule.
Severity _escalate(Severity base, int symptomCount) {
  if (symptomCount >= 4 && base == Severity.low) return Severity.medium;
  if (symptomCount >= 5 && base == Severity.medium) return Severity.high;
  return base;
}
