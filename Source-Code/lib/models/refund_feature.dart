import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class RefundFeature {
  const RefundFeature({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.overview,
    required this.keyPoints,
    required this.reminder,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String overview;
  final List<String> keyPoints;
  final String reminder;
}

const List<RefundFeature> refundFeatures = [
  RefundFeature(
    id: 'refund-basics',
    title: 'Refund Basics',
    subtitle: 'Learn how refunds move from request to money back.',
    icon: Icons.receipt_long_rounded,
    accentColor: AppColors.seed,
    overview:
        'A refund is the return of money you paid for a product or service. '
        'Timelines depend on the seller, payment method, and return policy, so '
        'keep proof of purchase and written confirmation of the promised date.',
    keyPoints: [
      'Check the return window and product condition rules before buying.',
      'Save the invoice, order ID, payment receipt, and delivery proof.',
      'Ask for the refund timeline in writing and note the reference number.',
      'Prefer a refund to the original payment method when it is available.',
    ],
    reminder:
        'Keep your invoice and order ID until the refund actually reaches your account.',
  ),
  RefundFeature(
    id: 'know-your-rights',
    title: 'Know Your Rights',
    subtitle: 'Understand what to ask for and how to raise a complaint.',
    icon: Icons.balance_rounded,
    accentColor: AppColors.warning,
    overview:
        'Consumer rules vary by location and purchase type. A clear, factual '
        'complaint with supporting documents is the best first step. If the '
        'seller does not respond, escalate through official grievance channels '
        'or the appropriate consumer forum.',
    keyPoints: [
      'Ask for the written return, refund, or replacement policy.',
      'Record dates, names, and reference numbers for every conversation.',
      'Do not accept vague promises that do not include a timeline.',
      'Use official complaint channels and keep copies of everything you send.',
    ],
    reminder:
        'Put every complaint in writing and always keep the complaint reference number.',
  ),
  RefundFeature(
    id: 'spot-refund-scams',
    title: 'Spot Refund Scams',
    subtitle: 'Recognise pressure tactics, fake links, and OTP tricks.',
    icon: Icons.gpp_maybe_rounded,
    accentColor: AppColors.danger,
    overview:
        'Scammers pretend to process a refund so they can steal money or '
        'personal data. A genuine refund never requires you to share an OTP, '
        'PIN, password, or card details, and it never asks you to pay a fee to '
        'release your money.',
    keyPoints: [
      'Never share OTPs, CVV, PINs, passwords, or remote screen access.',
      'Open the official app or website yourself instead of using a link.',
      'Treat "refund approved, pay a processing fee" messages as a red flag.',
      'Slow down whenever someone creates urgency, fear, or secrecy.',
    ],
    reminder:
        'A genuine refund never asks for an OTP, PIN, password, or release fee.',
  ),
  RefundFeature(
    id: 'request-checklist',
    title: 'Request Checklist',
    subtitle: 'Prepare a clear refund request with the right details.',
    icon: Icons.checklist_rounded,
    accentColor: AppColors.success,
    overview:
        'A complete request helps support teams act faster. Gather your proof, '
        'describe the problem simply, and clearly state the resolution you '
        'want: replacement, repair, or refund.',
    keyPoints: [
      'Have the order ID, invoice, and payment proof ready.',
      'Attach photos or video if the item is damaged or incorrect.',
      'Write a short timeline of what happened and when.',
      'State your preferred resolution and a reasonable response date.',
    ],
    reminder:
        'A short, factual request with proof is easier for support teams to resolve.',
  ),
];
