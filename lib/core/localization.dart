import '../features/leaf/leaf_analyzer.dart';
import '../features/symptom/symptom_engine.dart';

/// All user-facing strings in English and Urdu.
///
/// Urdu is written in Urdu script. The app switches the whole layout to
/// right-to-left when Urdu is selected.
class S {
  const S(this.urdu);

  final bool urdu;

  String _t(String en, String ur) => urdu ? ur : en;

  String get appName => 'CropDoctor Offline';
  String get tagline => _t(
    'Offline crop help for Pakistani farmers — no internet, no account.',
    'پاکستانی کسانوں کے لیے آف لائن فصل کی مدد — انٹرنیٹ اور اکاؤنٹ کے بغیر۔',
  );
  String get honestNote => _t(
    'Honest note: this app does not use AI and cannot diagnose a '
        'disease. It checks leaf colours and symptoms with simple '
        'rules, on your phone only, to give an indication.',
    'ایماندارانہ نوٹ: یہ ایپ مصنوعی ذہانت استعمال نہیں کرتی اور بیماری '
        'کی تشخیص نہیں کر سکتی۔ یہ صرف آپ کے فون پر سادہ اصولوں سے پتوں '
        'کے رنگ اور علامات جانچ کر ایک اشارہ دیتی ہے۔',
  );

  // Home
  String get leafCheck => _t('Leaf colour check', 'پتے کے رنگ کی جانچ');
  String get leafCheckSub => _t(
    'Pick a leaf photo; colours are measured on this device.',
    'پتے کی تصویر منتخب کریں؛ رنگ اسی فون پر ناپے جاتے ہیں۔',
  );
  String get symptomCheck => _t('Symptom checker', 'علامات کی جانچ');
  String get symptomCheckSub => _t(
    'Tick what you see on the crop and get likely causes.',
    'فصل پر جو نظر آئے اسے منتخب کریں اور ممکنہ وجوہات جانیں۔',
  );
  String get mandiDiary => _t('Mandi price diary', 'منڈی قیمت ڈائری');
  String get mandiDiarySub => _t(
    'Write down prices you saw; see the trend of your own entries.',
    'جو قیمتیں دیکھیں وہ لکھیں؛ اپنی اندراجات کا رجحان دیکھیں۔',
  );
  String get fieldLog => _t('Field log', 'کھیت کا ریکارڈ');
  String get fieldLogSub => _t(
    'Record watering, fertilizer, spray and other field work with its cost.',
    'پانی، کھاد، اسپرے اور دیگر کھیت کا کام اس کی لاگت کے ساتھ لکھیں۔',
  );
  String get history => _t('History', 'تاریخچہ');
  String get historySub => _t(
    'Your past leaf and symptom checks, saved on this device.',
    'آپ کی پچھلی جانچیں، اسی فون پر محفوظ۔',
  );
  String get language => _t('Language', 'زبان');
  String get versionLabel => _t('Version 0.4.0', 'ورژن 0.4.0');

  // Leaf check
  String get pickPhoto => _t('Pick a leaf photo', 'پتے کی تصویر منتخب کریں');
  String get pickPhotoHint => _t(
    'JPG or PNG. For a better reading, fill the photo with one leaf '
        'on a plain, light background.',
    'JPG یا PNG۔ بہتر نتیجے کے لیے سادہ ہلکے پس منظر پر ایک پتا '
        'تصویر میں پورا دکھائیں۔',
  );
  String get trySample =>
      _t('No photo? Try a sample leaf', 'تصویر نہیں؟ نمونہ پتا آزمائیں');
  String get sampleHealthy => _t('Sample: healthy', 'نمونہ: صحت مند');
  String get sampleYellowing => _t('Sample: yellowing', 'نمونہ: پیلا');
  String get sampleBrown => _t('Sample: brown spots', 'نمونہ: بھورے دھبے');
  String get sampleLabel =>
      _t('Sample leaf (made by the app)', 'نمونہ پتا (ایپ کا بنایا ہوا)');
  String get yourPhoto => _t('Your photo', 'آپ کی تصویر');
  String get healthScore => _t('Leaf colour score', 'پتے کے رنگ کا اسکور');
  String get outOf100 => _t('out of 100', '100 میں سے');
  String get colourBreakdown =>
      _t('Colours measured in the photo', 'تصویر میں ناپے گئے رنگ');
  String get ratioGreen => _t('Healthy green', 'صحت مند سبز');
  String get ratioYellow => _t('Yellowing', 'پیلاہٹ');
  String get ratioBrown => _t('Brown / dry', 'بھورا / خشک');
  String get ratioDark => _t('Dark spots', 'کالے دھبے');
  String get ratioOther => _t('Other colours', 'دیگر رنگ');
  String get whatToDo => _t('What to do', 'کیا کریں');
  String get indicationOnly => _t(
    'This is an indication from colours only, not a diagnosis. '
        'Confirm with your local agriculture office before spending '
        'money on treatment.',
    'یہ صرف رنگوں سے ایک اشارہ ہے، تشخیص نہیں۔ علاج پر پیسے خرچ کرنے '
        'سے پہلے اپنے مقامی زرعی دفتر سے تصدیق کریں۔',
  );
  String get photoError => _t(
    'That file could not be read as an image. Try a JPG or PNG photo.',
    'وہ فائل تصویر کے طور پر نہیں پڑھی جا سکی۔ JPG یا PNG تصویر آزمائیں۔',
  );
  String get analysing => _t('Measuring colours…', 'رنگ ناپے جا رہے ہیں…');

  String leafCategoryTitle(LeafCategory category) => switch (category) {
    LeafCategory.healthy => _t('Looks healthy', 'صحت مند لگتا ہے'),
    LeafCategory.yellowingStress => _t('Yellowing stress', 'پیلاہٹ کا دباؤ'),
    LeafCategory.brownSpotStress => _t(
      'Brown-spot stress',
      'بھورے دھبوں کا دباؤ',
    ),
    LeafCategory.darkSpotStress => _t('Dark-spot stress', 'کالے دھبوں کا دباؤ'),
    LeafCategory.unclear => _t('Unclear photo', 'تصویر واضح نہیں'),
  };

  String leafCategoryAdvice(LeafCategory category) => switch (category) {
    LeafCategory.healthy => _t(
      'Most of the leaf is a healthy green. Keep your normal '
          'watering and feeding routine, and check again in a '
          'few days.',
      'پتے کا زیادہ حصہ صحت مند سبز ہے۔ پانی اور کھاد کا معمول '
          'جاری رکھیں اور چند دن بعد دوبارہ جانچیں۔',
    ),
    LeafCategory.yellowingStress => _t(
      'A large part of the leaf is yellowing. Common causes are '
          'nitrogen shortage, too much or too little water, or '
          'roots sitting in water. Check soil moisture first, '
          'then feeding.',
      'پتے کا بڑا حصہ پیلا ہو رہا ہے۔ عام وجوہات نائٹروجن کی کمی، '
          'پانی کی زیادتی یا کمی، یا جڑوں کا پانی میں کھڑا ہونا ہیں۔ '
          'پہلے مٹی کی نمی دیکھیں، پھر کھاد۔',
    ),
    LeafCategory.brownSpotStress => _t(
      'Brown, dry areas cover much of the leaf. This can come '
          'from leaf-spot disease, sun scorch, or missed watering. '
          'Remove badly affected leaves and avoid wetting the '
          'leaves when watering.',
      'بھورے خشک حصے پتے کے بڑے حصے پر ہیں۔ یہ دھبے والی بیماری، '
          'دھوپ کی جلن یا پانی کی کمی سے ہو سکتا ہے۔ بری طرح متاثرہ '
          'پتے ہٹا دیں اور پانی دیتے وقت پتے گیلے نہ کریں۔',
    ),
    LeafCategory.darkSpotStress => _t(
      'Many dark spots were measured. Dark patches can signal a '
          'serious leaf disease. Isolate the worst plants if you '
          'can, remove affected leaves, and ask the agriculture '
          'office before spraying anything.',
      'بہت سے کالے دھبے ناپے گئے۔ کالے دھبے سنگین پتوں کی بیماری '
          'کی علامت ہو سکتے ہیں۔ ممکن ہو تو بدترین پودے الگ کریں، '
          'متاثرہ پتے ہٹائیں، اور اسپرے سے پہلے زرعی دفتر سے پوچھیں۔',
    ),
    LeafCategory.unclear => _t(
      'The photo did not contain enough clear leaf colour to '
          'read. Take a closer photo of one leaf on a plain, '
          'light background, in daylight.',
      'تصویر میں پتے کا واضح رنگ کافی نہیں تھا۔ دن کی روشنی میں '
          'سادہ ہلکے پس منظر پر ایک پتے کی قریبی تصویر لیں۔',
    ),
  };

  // Symptom checker
  String get chooseCrop => _t('Choose your crop', 'اپنی فصل منتخب کریں');
  String get tickSymptoms =>
      _t('Tick everything you can see', 'جو کچھ نظر آئے سب منتخب کریں');
  String get checkSymptoms => _t('Check symptoms', 'علامات جانچیں');
  String get pickAtLeastOne => _t(
    'Tick at least one symptom first.',
    'پہلے کم از کم ایک علامت منتخب کریں۔',
  );
  String get likelyIssue => _t('Likely issue', 'ممکنہ مسئلہ');
  String get severity => _t('Severity', 'شدت');
  String severityLabel(Severity s) => switch (s) {
    Severity.low => _t('Low', 'کم'),
    Severity.medium => _t('Medium', 'درمیانی'),
    Severity.high => _t('High', 'زیادہ'),
  };
  String get doNow => _t('What to do now', 'اب کیا کریں');
  String get chemicalCaution => _t(
    'Chemical caution: this app does not prescribe sprays or doses. '
        'If a spray is needed, use only a product registered for your '
        'crop, follow the label exactly, and confirm with your local '
        'agriculture office first.',
    'کیمیائی احتیاط: یہ ایپ اسپرے یا خوراک تجویز نہیں کرتی۔ اگر اسپرے '
        'ضروری ہو تو صرف اپنی فصل کے لیے رجسٹرڈ پروڈکٹ استعمال کریں، '
        'لیبل کی ہدایات پر عمل کریں، اور پہلے مقامی زرعی دفتر سے تصدیق کریں۔',
  );

  // Mandi diary
  String get addEntry => _t('Add a price you saw', 'دیکھی ہوئی قیمت شامل کریں');
  String get crop => _t('Crop', 'فصل');
  String get marketName => _t('Market (mandi) name', 'منڈی کا نام');
  String get marketHint => _t('e.g. Sahiwal', 'مثلاً ساہیوال');
  String get pricePerMaund =>
      _t('Price (Rs. per 40 kg maund)', 'قیمت (روپے فی 40 کلو من)');
  String get date => _t('Date', 'تاریخ');
  String get add => _t('Add entry', 'اندراج شامل کریں');
  String get fillAllFields => _t(
    'Fill the market name and a valid price first.',
    'پہلے منڈی کا نام اور درست قیمت لکھیں۔',
  );
  String get yourEntries => _t('Your entries', 'آپ کے اندراجات');
  String get mandiEmpty => _t(
    'No prices yet. This diary only shows prices you enter yourself — '
        'the app never invents or downloads market prices. Add the '
        'price you saw at the mandi today.',
    'ابھی کوئی قیمت نہیں۔ یہ ڈائری صرف وہ قیمتیں دکھاتی ہے جو آپ خود '
        'لکھیں — ایپ کبھی قیمتیں خود نہیں بناتی اور نہ ڈاؤن لوڈ کرتی ہے۔ '
        'آج منڈی میں دیکھی قیمت شامل کریں۔',
  );
  String get loadSamples => _t(
    'Load sample entries (for trying)',
    'نمونہ اندراجات شامل کریں (آزمانے کے لیے)',
  );
  String get sampleChip => _t('Sample', 'نمونہ');
  String get trendTitle =>
      _t('Trend from your entries', 'آپ کے اندراجات کا رجحان');
  String get latestPrice => _t('Latest', 'تازہ ترین');
  String get changeVsPrevious =>
      _t('vs previous entry', 'پچھلے اندراج کے مقابلے');
  String estimateIn7Days(String price) => _t(
    'Estimate in 7 days: Rs. $price (from your own entries only)',
    '7 دن بعد کا اندازہ: $price روپے (صرف آپ کے اندراجات سے)',
  );
  String get needMoreEntries => _t(
    'Add at least 3 entries for this crop to see a 7-day estimate.',
    '7 دن کا اندازہ دیکھنے کے لیے اس فصل کے کم از کم 3 اندراجات شامل کریں۔',
  );
  String get estimateNote => _t(
    'The estimate is a straight-line trend of the prices you typed. '
        'It is not a market forecast.',
    'یہ اندازہ آپ کی لکھی قیمتوں کے سیدھے رجحان سے ہے۔ یہ منڈی کی '
        'پیش گوئی نہیں ہے۔',
  );
  String get delete => _t('Delete', 'حذف کریں');
  String get rs => _t('Rs.', 'روپے');
  String get perMaund => _t('per 40 kg maund', 'فی 40 کلو من');

  // Field log
  String get addActivity => _t('Record field work', 'کھیت کا کام لکھیں');
  String get activityType => _t('Work done', 'کیا کام کیا');
  String get costOptional =>
      _t('Cost (Rs., optional)', 'لاگت (روپے، اختیاری)');
  String get noteOptional => _t('Note (optional)', 'نوٹ (اختیاری)');
  String get noteHint => _t(
    'e.g. second watering, urea one bag',
    'مثلاً دوسرا پانی، یوریا ایک بوری',
  );
  String get addActivityButton => _t('Save to field log', 'ریکارڈ میں محفوظ کریں');
  String get costInvalid => _t(
    'Cost must be a number of zero or more, or left blank.',
    'لاگت صفر یا اس سے زیادہ عدد ہو، یا خالی چھوڑ دیں۔',
  );
  String get fieldEmpty => _t(
    'No field work recorded yet. Write down watering, fertilizer, '
        'spray or other work here and the app will keep the dates '
        'and costs on this device.',
    'ابھی کوئی کھیت کا کام درج نہیں۔ پانی، کھاد، اسپرے یا دیگر کام '
        'یہاں لکھیں، ایپ تاریخیں اور لاگت اسی فون پر رکھے گی۔',
  );
  String get fieldSummary => _t('Your field log so far', 'آپ کا ریکارڈ اب تک');
  String totalCostLabel(String amount) =>
      _t('Total cost recorded: Rs. $amount', 'کل درج لاگت: $amount روپے');
  String entriesCountLabel(int count) =>
      _t('$count entries', '$count اندراجات');
  String lastWateringLabel(int days) => days == 0
      ? _t('Last watering: today', 'آخری پانی: آج')
      : _t('Last watering: $days days ago', 'آخری پانی: $days دن پہلے');
  String get noWateringYet =>
      _t('No watering recorded yet.', 'ابھی پانی کا اندراج نہیں۔');
  String costForCropLabel(String crop, String amount) =>
      _t('$crop: Rs. $amount', '$crop: $amount روپے');
  String get fieldLogNote => _t(
    'This log only records what you did. It does not tell you when '
        'to water, feed or spray.',
    'یہ ریکارڈ صرف آپ کا کیا ہوا کام لکھتا ہے۔ یہ نہیں بتاتا کہ '
        'پانی، کھاد یا اسپرے کب کریں۔',
  );

  // History
  String get historyEmpty => _t(
    'No checks saved yet. Leaf and symptom checks you run will '
        'appear here.',
    'ابھی کوئی جانچ محفوظ نہیں۔ آپ کی پتوں اور علامات کی جانچیں یہاں '
        'نظر آئیں گی۔',
  );
  String get clearHistory => _t('Clear history', 'تاریخچہ صاف کریں');
  String get clearHistoryConfirm => _t(
    'Delete all saved checks from this device?',
    'اس فون سے تمام محفوظ جانچیں حذف کر دیں؟',
  );
  String get cancel => _t('Cancel', 'منسوخ کریں');
  String get leafCheckShort => _t('Leaf check', 'پتے کی جانچ');
  String get symptomCheckShort => _t('Symptom check', 'علامات کی جانچ');
  String scoreLabel(int score) => _t('Score $score/100', 'اسکور $score/100');
}
