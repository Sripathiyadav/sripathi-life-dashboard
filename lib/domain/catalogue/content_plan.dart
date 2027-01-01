import '../models/content_item.dart';

const contentFormats = ['Reel', 'YT Short', 'Carousel', 'Story', 'Long video'];

/// Saved value -> what the menu shows.
const contentPlatforms = {'IG': 'Instagram', 'YT': 'YouTube', 'Both': 'Both'};

/// The pillars whose pieces should stay in balance: IT on one side,
/// photography on the other.
const techSide = {'tech', 'career'};
const photoSide = {'photo'};

const contentPillars = [
  ContentPillar(
    id: 'tech',
    label: 'Tech',
    examples: [
      'Flutter tip in 60s',
      'How I built the job automator',
      'Starting out in IT: what to learn first',
    ],
  ),
  ContentPillar(
    id: 'photo',
    label: 'Photography',
    examples: [
      'One place, five photos',
      'Before and after the edit',
      'Phone or camera: can you tell?',
    ],
  ),
  ContentPillar(
    id: 'life',
    label: 'Life in Germany',
    examples: [
      'A day in my life: job + masters + side project',
      'Cooking Indian food with German ingredients',
      'German A2→B1: what actually worked',
    ],
  ),
  ContentPillar(
    id: 'career',
    label: 'Career',
    examples: [
      'My CV before vs after',
      'Job rejection — what I learned',
      'How to apply for Werkstudent as intl student',
    ],
  ),
];

/// The name of a saved pillar. One that is no longer listed keeps its own.
String pillarName(String id) =>
    contentPillars.where((pillar) => pillar.id == id).firstOrNull?.label ?? id;

/// Ideas with `slides` are finished carousels: the text is ready to copy.
const contentIdeas = [
  ContentIdea(
    pillar: 'tech',
    title: 'Starting in IT from zero: 5 steps',
    format: 'Carousel',
    slides: [
      'Want to get into IT, but no idea where to start?\nHere is a simple '
          'order. Save it.',
      'Pick ONE direction.\nApps, web, data, support or cloud. You can change '
          'later. You cannot learn all five at once.',
      'Learn one language properly.\nVariables, loops, functions, errors. The '
          'second language is much easier.',
      'Build something tiny that you need.\nA to-do list for your own week '
          'beats ten finished tutorials.',
      'Put it on GitHub.\nWrite in the README what it does, and what was '
          'hard.',
      'Apply before you feel ready.\nThe interview shows you what to learn '
          'next.',
      'Which step are you on?\nTell me in the comments.',
    ],
  ),
  ContentIdea(
    pillar: 'photo',
    title: '5 composition rules for better photos today',
    format: 'Carousel',
    slides: [
      'Your camera is fine.\nTry these 5 things first.',
      'Rule of thirds.\nTurn on the grid. Put your subject on a line, not in '
          'the middle.',
      'Leading lines.\nRoads, fences and stairs pull the eye to your '
          'subject.',
      'Frame in a frame.\nShoot through a window, a door or some branches.',
      'Leave empty space.\nA small subject and a big sky can say more.',
      'Change your height.\nKneel down, or hold the camera high. Eye level '
          'is what everybody has.',
      'Pick one and use it for a whole walk.\nSave this for your next one.',
    ],
  ),
  ContentIdea(
    pillar: 'tech',
    title: 'Your first IT project: what makes it good',
    format: 'Carousel',
    slides: [
      'A good first project is not a big one.\nIt is a finished one.',
      'It solves one real problem.\nYours counts. "I kept forgetting my '
          'habits" is a great reason.',
      'It works for someone else.\nLet one friend try it, and say nothing '
          'while they do.',
      'It has a clear README.\nWhat it is, a picture, and how to run it.',
      'You can explain every line.\nCopied code is fine to learn from. Know '
          'what it does.',
      'You can name one hard bug.\nHow did you find it? That story works in '
          'interviews.',
      'What was your first project?\nMine is next.',
    ],
  ),
  ContentIdea(
    pillar: 'photo',
    title: 'Light: the 4 times of day, compared',
    format: 'Carousel',
    slides: [
      'Same place, four times of day.\nLight changes everything.',
      'Early morning.\nSoft and low light, long shadows, empty streets.',
      'Noon.\nHard light and strong shadows. Good for buildings and black '
          'and white.',
      'Golden hour.\nThe hour before sunset. Warm light from the side, kind '
          'to faces.',
      'Blue hour.\nRight after sunset. City lights and a deep blue sky. Hold '
          'very still, or use a tripod.',
      'Your turn.\nPhotograph one corner of your street four times today.',
    ],
  ),
  ContentIdea(
    pillar: 'career',
    title: 'Entry-level IT jobs, explained simply',
    format: 'Carousel',
    slides: [
      '"IT job" can mean many things.\nHere are 5 ways in.',
      'IT support.\nYou solve problems for people. You learn how a company '
          'really works.',
      'Testing (QA).\nYou find bugs before the users do. A good start if you '
          'notice details.',
      'Junior developer.\nYou build and fix small parts, with help from '
          'others.',
      'Data analyst.\nYou turn numbers into answers. Start with '
          'spreadsheets and SQL.',
      'IT service management.\nYou keep services running and organise the '
          'work behind them.',
      'Which one sounds like you?',
    ],
  ),
  ContentIdea(
    pillar: 'photo',
    title: 'Edit a photo in 6 calm steps',
    format: 'Carousel',
    slides: [
      'Most edits fail because they do too much.\nTry this order.',
      '1: Straighten and crop.\nA level horizon already helps a lot.',
      '2: Exposure.\nBring the whole picture to the right brightness.',
      '3: Highlights and shadows.\nGet the sky back, and open the dark '
          'parts a little.',
      '4: White balance.\nWhite things should look white, unless you want '
          'the mood.',
      '5: A little contrast and colour.\nThen take back half of it.',
      '6: Look away for five minutes.\nStill good? Export it.',
      'Save this for your next edit.',
    ],
  ),
  ContentIdea(
    pillar: 'career',
    title: 'What an IT interview for beginners is really about',
    format: 'Carousel',
    slides: [
      'Nobody expects a beginner to know everything.\nThis is what they '
          'look for.',
      'Can you explain something simply?\nPractise with a friend who is not '
          'in IT.',
      'How do you think?\nSay your steps out loud, also the wrong ones.',
      'What do you do when you are stuck?\n"I search, I try, then I ask" is '
          'a good answer.',
      'Do you know what they do?\nRead their website the evening before.',
      'Do you have questions?\nAsk what a normal first month looks like.',
      'Good luck. You know more than you think.',
    ],
  ),
  ContentIdea(
    pillar: 'photo',
    title: 'What photography taught me about code',
    format: 'Carousel',
    slides: [
      'Two hobbies, one skill:\nlooking closely.',
      'Framing.\nA photo gets better when you remove things. So does a '
          'function.',
      'Light first, details later.\nGet the main thing right before you '
          'polish.',
      'Take many, keep few.\nThe first version is only the first version.',
      'Show your work.\nFeedback hurts for a minute and helps for years.',
      'Do you also have two worlds?\nTell me which.',
    ],
  ),
  ContentIdea(
    pillar: 'photo',
    title: 'One walk, one lens, five photos',
    format: 'Reel',
  ),
  ContentIdea(
    pillar: 'photo',
    title: 'Before and after: one edit in 20 seconds',
    format: 'YT Short',
  ),
  ContentIdea(
    pillar: 'tech',
    title: 'Flutter state management in 60 sec',
    format: 'Reel',
  ),
  ContentIdea(
    pillar: 'tech',
    title: 'How I built a job automator with Claude API',
    format: 'YT Short',
  ),
  ContentIdea(
    pillar: 'life',
    title: 'A day in my life: job + masters + side project',
    format: 'Reel',
  ),
  ContentIdea(
    pillar: 'life',
    title: 'Cooking Indian food with German ingredients',
    format: 'Reel',
  ),
  ContentIdea(
    pillar: 'life',
    title: 'German A2 → B1: what actually worked',
    format: 'YT Short',
  ),
  ContentIdea(
    pillar: 'career',
    title: 'My CV before vs after the audit',
    format: 'Carousel',
  ),
  ContentIdea(
    pillar: 'career',
    title: 'Job rejection — what I learned',
    format: 'YT Short',
  ),
  ContentIdea(
    pillar: 'career',
    title: 'How to apply for Werkstudent as intl student',
    format: 'Carousel',
  ),
];

const accountChecklist = [
  'Create new Instagram (@sripathi.dev or similar)',
  'Create YouTube channel — same name as IG',
  'Bio: Flutter dev | M.Eng in Germany 🇩🇪 | Indian dev abroad journey',
  'Profile photo: clean, well-lit (use your photography skills)',
  'Link in bio: portfolio site',
  'First 3 posts ready BEFORE going public',
];

const hashtags = {
  'Tech': '#FlutterDev #MobileDev #DartLang #TechInGermany #IndianDeveloper',
  'Life': '#IndianInGermany #StudentInGermany #LifeAbroad #GermanyLife',
  'Photo':
      '#PhotographyTips #StreetPhotography #PhotoCarousel #LearnPhotography',
  'Career': '#Werkstudent #JobInGermany #TechCareer #DeveloperLife',
};
