import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LegalDocumentScreen(
      title: l10n.text('privacyPolicy'),
      icon: Icons.privacy_tip_outlined,
      summary:
          'How CAPIZ CONNECT handles your information, what stays on your '
          'device, and what this draft still needs before launch.',
      sections: _privacySections,
    );
  }
}

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LegalDocumentScreen(
      title: l10n.text('termsOfService'),
      icon: Icons.gavel_outlined,
      summary:
          'The proposed rules for using CAPIZ CONNECT, the limits of the '
          'information shown, and what this draft still needs before launch.',
      sections: _termsSections,
    );
  }
}

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({
    required this.title,
    required this.icon,
    required this.summary,
    required this.sections,
    super.key,
  });

  final String title;
  final IconData icon;
  final String summary;
  final List<LegalSection> sections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: AppTheme.heroGradient(
                            colors,
                            Theme.of(context).brightness,
                          ),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(icon, color: Colors.white, size: 38),
                            const SizedBox(height: 16),
                            Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              summary,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        color: colors.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.report_gmailerrorred_outlined,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.text('legalDraftBadge'),
                                      style: TextStyle(
                                        color: colors.onErrorContainer,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.text('legalDraftBanner'),
                                      style: TextStyle(
                                        color: colors.onErrorContainer,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        color: colors.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.text('legalEnglishNotice'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(l10n.text('legalUpdated')),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (var index = 0; index < sections.length; index++)
                        _LegalSectionCard(
                          index: index + 1,
                          section: sections[index],
                        ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.text('legalContactPending'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.text('legalNotAdvice'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LegalSection {
  const LegalSection({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
}

class _LegalSectionCard extends StatelessWidget {
  const _LegalSectionCard({required this.index, required this.section});

  final int index;
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    section.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            for (final paragraph in section.paragraphs) ...[
              const SizedBox(height: 12),
              Text(paragraph, style: const TextStyle(height: 1.55)),
            ],
            for (final bullet in section.bullets) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(bullet, style: const TextStyle(height: 1.5)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _privacySections = <LegalSection>[
  LegalSection(
    title: 'Scope of this draft',
    paragraphs: [
      'This Privacy Policy describes how CAPIZ CONNECT handles information '
          'in its current version. It is a working draft, not legal advice or '
          'a compliance certification, and it is not yet in effect.',
      'Final details such as the operator, privacy contact, retention '
          'periods, provider regions, and user-rights procedures will be '
          'completed before publication.',
    ],
  ),
  LegalSection(
    title: 'What the app currently does',
    paragraphs: [
      'CAPIZ CONNECT provides source-backed public contact, tourism, '
          'transport, geographic, and official-link information. Search and '
          'filters run on the device against bundled records and any reviewed '
          'updates published to the app.',
      'The app does not currently include advertising, remote product '
          'analytics, background location tracking, device-contact access, '
          'camera, microphone, payment processing, push notifications, or a '
          'live emergency-response service.',
    ],
  ),
  LegalSection(
    title: 'Information kept on your device',
    paragraphs: [
      'Theme, color palette, language, favorite contact IDs, suggestion '
          'drafts, suggestion status snapshots, and local usage counters are '
          'stored on your device. These records contain no advertising '
          'identifier and are not transmitted by the app in the current '
          'version.',
    ],
    bullets: [
      'Local usage counters measure app opens and direction-request taps on '
          'that device only. They are not total installs, unique users, or '
          'province-wide usage, and they are shown only to authorized '
          'administrators.',
      'The optional Near me feature asks for foreground, approximate location '
          'only after you tap it. The app compares that coordinate with '
          'bundled area centers on the device to suggest the nearest Capiz '
          'area. It does not save or transmit the coordinate, and it does not '
          'track you in the background.',
      'Clearing app data or uninstalling the app can remove local data '
          'without a recovery copy.',
      'Device storage is not an encrypted evidence store or a secure '
          'account vault.',
    ],
  ),
  LegalSection(
    title: 'Invited account access',
    paragraphs: [
      'Optional email one-time-code sign-in is limited to invited or existing '
          'accounts. The app does not offer public self-service registration. '
          'When a user requests and verifies a code, the selected hosted '
          'authentication provider processes the email address, security '
          'events, account identifier, and session metadata needed to '
          'authenticate the session.',
      'Signing in does not synchronize favorites, language, theme, or local '
          'suggestion drafts. Account deletion and server-side deletion are '
          'not available in this build.',
    ],
  ),
  LegalSection(
    title: 'Signed-in submissions and admin review',
    paragraphs: [
      'An invited signed-in user may intentionally submit a content '
          'suggestion for review. That submission includes the selected '
          'module and action, optional target ID, target name, entered '
          'details, optional HTTPS supporting link, submitter account '
          'identifier, status, and review metadata.',
      'A submission is not published automatically. Authorized '
          'administrators can read the review inbox and record rejection or '
          'publication decisions. Do not submit private personal information, '
          'sensitive data, or emergency reports.',
      'Guests can create, save, share, or delete local suggestion drafts, but '
          'guest drafts are not transmitted to the review service.',
    ],
  ),
  LegalSection(
    title: 'External actions and third-party services',
    paragraphs: [
      'Phone, email, directions, website, social-page, and sharing actions '
          'occur only after an intentional tap. The selected dialer, email '
          'app, map, website, social network, or other external service then '
          'processes information under its own terms and privacy notice.',
      'CAPIZ CONNECT does not control the availability, accuracy, or privacy '
          'practices of those external services. No personal data is sold.',
    ],
  ),
  LegalSection(
    title: 'Security',
    paragraphs: [
      'The design uses least-privilege server-side authorization for admin '
          'actions, encrypted transport for hosted services, public client '
          'configuration only, and restricted review access. No system can '
          'be guaranteed completely secure. The current version is not a '
          'production service and has not received a security certification.',
    ],
  ),
  LegalSection(
    title: 'Retention, deletion, and your choices',
    paragraphs: [
      'Retention periods and a production deletion process are still being '
          'finalized. In the current version, users can remove local '
          'favorites and delete permitted local drafts. Clearing app data or '
          'uninstalling may remove all local copies. Remotely submitted '
          'suggestions require a separately reviewed deletion process.',
      'Final privacy notices will explain applicable access, correction, '
          'deletion, restriction, objection, portability, consent-withdrawal, '
          'and complaint routes. No final request address or statutory '
          'response time is asserted here.',
    ],
  ),
  LegalSection(
    title: 'Children and vulnerable people',
    paragraphs: [
      'Age rules and whether any child-directed processing is permitted will '
          'be determined before launch. Features involving minors, vulnerable '
          'people, missing persons, incidents, or assistance require separate '
          'safeguarding, visibility, consent, and moderation rules before '
          'launch.',
    ],
  ),
  LegalSection(
    title: 'Changes and contact',
    paragraphs: [
      'Material changes require a dated revision and appropriate notice. '
          'The final policy will identify the verified operator, privacy '
          'contact, request method, provider and transfer details, retention '
          'schedule, and regulator or complaint information before it becomes '
          'active.',
    ],
  ),
];

const _termsSections = <LegalSection>[
  LegalSection(
    title: 'Draft status',
    paragraphs: [
      'These proposed Terms of Service describe the current version of '
          'CAPIZ CONNECT. They are a working draft, not legal advice or a '
          'claim of legal compliance, and they are not yet in effect.',
      'Final details such as the service operator, contact information, '
          'eligibility rules, governing law, consumer protections, liability '
          'terms, and dispute process will be completed before these terms '
          'become active.',
    ],
  ),
  LegalSection(
    title: 'The service CAPIZ CONNECT provides',
    paragraphs: [
      'CAPIZ CONNECT is an information and discovery guide for public '
          'services, tourism, transport, geography, and community resources '
          'in Capiz. It is not a government channel, professional adviser, '
          'emergency service, booking platform, or live tracking service.',
      'Essential public browsing is intended to remain free. No government, '
          'LGU, agency, business, destination, or sponsor endorsement should '
          'be inferred without formal authorization.',
    ],
  ),
  LegalSection(
    title: 'Accuracy, sources, and verification',
    paragraphs: [
      'Records show an identified source and a source-check date where '
          'available. Source checking is provenance information, not '
          'government certification, authorized administrator verification, '
          'or a guarantee that details are current.',
      'Fares, schedules, operating hours, contact details, access rules, and '
          'other information can change. Users should confirm important '
          'details through the linked official source or the relevant office '
          'before relying on them.',
    ],
  ),
  LegalSection(
    title: 'Emergencies',
    paragraphs: [
      'This app does not provide emergency response, dispatch, monitoring, '
          'rescue, medical care, or continuous availability. In an emergency, '
          'contact the appropriate official emergency service directly.',
      'Phone actions open the device dialer only after an intentional tap and '
          'never place a call automatically. Community or suggested content '
          'must not be treated as an official advisory.',
    ],
  ),
  LegalSection(
    title: 'Accounts and admin access',
    paragraphs: [
      'Email sign-in is invite-only in this build. There is no public '
          'self-service registration. Users must not impersonate another '
          'person, public office, business, or organization, or attempt to '
          'grant themselves an administrative role.',
      'Administrative review is authorized on the server. Hiding or showing '
          'a button in the app is not security, and unauthorized accounts do '
          'not receive admin access.',
    ],
  ),
  LegalSection(
    title: 'Acceptable use',
    bullets: [
      'Do not submit false, misleading, defamatory, harassing, exploitative, '
          'or unlawful content.',
      'Do not publish private contact details, precise private addresses, '
          'sensitive personal data, or another person’s image or story '
          'without an appropriate basis and permission where required.',
      'Do not submit false emergency reports or content disguised as an '
          'official advisory.',
      'Do not probe, disrupt, scrape contrary to applicable terms, evade '
          'rate limits, upload malicious files, or access another user’s or '
          'administrator’s data.',
      'Do not manipulate verification, review, sponsorship, or publication '
          'labels.',
    ],
  ),
  LegalSection(
    title: 'Community suggestions',
    paragraphs: [
      'Submitters must have the rights and permissions needed for the '
          'information they provide. A suggestion enters a review queue and '
          'does not automatically change app content. Reviewers may reject, '
          'edit, or publish a reviewed record.',
      'Supporting links help review but do not guarantee acceptance. A '
          'future reviewed process should provide correction, report, and '
          'removal routes for published information.',
    ],
  ),
  LegalSection(
    title: 'Transport, jobs, and external services',
    paragraphs: [
      'Transport information is informational only. It does not provide live '
          'arrivals, vehicle tracking, ticketing, booking, or a guarantee of '
          'fares and schedules. Job listings and links are not a promise of '
          'employment.',
      'Maps, directions, dialer, email, websites, social pages, and other '
          'linked services may be operated by third parties under their own '
          'terms. CAPIZ CONNECT does not promise their accuracy, '
          'availability, pricing, or safety without a valid basis.',
    ],
  ),
  LegalSection(
    title: 'Availability and changes',
    paragraphs: [
      'The current version may change, be suspended, or be unavailable. '
          'Bundled records may remain readable without a connection, but '
          'external links, maps, email, and updates may require connectivity '
          'or a compatible app.',
      'Do not rely on absolute uptime, uninterrupted access, permanent '
          'retention, or guaranteed accuracy. Material changes require a '
          'dated revision and appropriate notice.',
    ],
  ),
  LegalSection(
    title: 'Sections being completed',
    paragraphs: [
      'Before launch, qualified counsel must draft or approve warranty '
          'disclaimers, liability allocation, indemnity if any, consumer '
          'rights, dispute resolution, governing law and venue, severability, '
          'assignment, force majeure, and entire-agreement provisions.',
      'This draft intentionally does not invent a jurisdiction or attempt to '
          'exclude rights that cannot legally be excluded. Until final terms '
          'are published, this material is not yet in effect.',
    ],
  ),
];
