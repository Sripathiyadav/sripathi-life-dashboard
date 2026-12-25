import '../models/content_item.dart';

const contentFormats = ['Reel', 'YT Short', 'Carousel', 'Story', 'Long video'];

/// Saved value -> what the menu shows.
const contentPlatforms = {'IG': 'Instagram', 'YT': 'YouTube', 'Both': 'Both'};

const contentPillars = [
  ContentPillar(
    id: 'tech',
    label: '💻 Tech',
    color: 0xFF7F77DD,
    examples: ['Flutter tip in 60s', 'How I built the job automator'],
  ),
  ContentPillar(
    id: 'life',
    label: '🇩🇪 Life in Germany',
    color: 0xFF1D9E75,
    examples: [
      'A day in my life: job + masters + side project',
      'Cooking Indian food with German ingredients',
      'German A2→B1: what actually worked',
    ],
  ),
  ContentPillar(
    id: 'career',
    label: '🚀 Career',
    color: 0xFFBA7517,
    examples: [
      'My CV before vs after',
      'Job rejection — what I learned',
      'How to apply for Werkstudent as intl student',
    ],
  ),
];

const contentIdeas = [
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
  'Career': '#Werkstudent #JobInGermany #TechCareer #DeveloperLife',
};
