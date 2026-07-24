/// In-app legal documents (Privacy Policy, Terms of Service, Community
/// Guidelines). These are starting templates for the EventFlow marketplace —
/// they MUST be reviewed and customized by legal counsel before release
/// (company legal name, governing law/jurisdiction, data-processing details,
/// contact address, and effective date).
class LegalSection {
  const LegalSection(this.heading, this.body);
  final String heading;
  final String body;
}

class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.lastUpdated,
    required this.intro,
    required this.sections,
  });

  final String title;
  final String lastUpdated;
  final String intro;
  final List<LegalSection> sections;
}

const String _contactEmail = 'support@eventflow.app';

const LegalDocument privacyPolicy = LegalDocument(
  title: 'Privacy Policy',
  lastUpdated: 'Last updated: July 2026',
  intro:
      'EventFlow ("we", "us") helps people plan events and discover vendors. This policy explains what personal information we collect, how we use it, and the choices you have. By using the app you agree to this policy.',
  sections: [
    LegalSection(
      'Information We Collect',
      'Account details you provide (name, email, phone number). Event and planning data (event type, date, location, checklists, wishlists). Vendor listing content for vendor accounts (business details, services, packages, photos). Usage and device information (app interactions, device type, general location, and diagnostics) collected automatically to operate and improve the service.',
    ),
    LegalSection(
      'How We Use Information',
      'To provide and personalize the service, connect you with vendors, send service-related notifications, respond to support requests, keep the platform safe and secure, prevent fraud and abuse, and comply with legal obligations. We do not sell your personal information.',
    ),
    LegalSection(
      'How We Share Information',
      'With vendors you choose to contact, so they can respond to your inquiry. With service providers who process data on our behalf (e.g. hosting, analytics) under confidentiality obligations. When required by law or to protect the rights, safety, and property of our users or the public. In connection with a merger, acquisition, or sale of assets, subject to this policy.',
    ),
    LegalSection(
      'Data Retention',
      'We keep personal information for as long as your account is active and as needed to provide the service, then for a reasonable period to meet legal, accounting, or reporting requirements. You may request deletion of your account at any time.',
    ),
    LegalSection(
      'Your Rights',
      'Depending on your location, you may have the right to access, correct, export, or delete your personal information, and to object to or restrict certain processing. You can manage your profile in the app or contact us to exercise these rights.',
    ),
    LegalSection(
      'Security',
      'We use administrative, technical, and physical safeguards designed to protect your information. No method of transmission or storage is completely secure, so we cannot guarantee absolute security.',
    ),
    LegalSection(
      'Children',
      'EventFlow is not directed to children under 13 (or the minimum age required in your country). We do not knowingly collect personal information from children. If you believe a child has provided us information, contact us and we will delete it.',
    ),
    LegalSection(
      'International Transfers',
      'Your information may be processed in countries other than your own. Where required, we use appropriate safeguards for such transfers.',
    ),
    LegalSection(
      'Changes to This Policy',
      'We may update this policy from time to time. We will post the updated version in the app and revise the "Last updated" date. Material changes may be communicated through additional notice.',
    ),
    LegalSection(
      'Contact Us',
      'Questions about this policy or your data can be sent to $_contactEmail.',
    ),
  ],
);

const LegalDocument termsOfService = LegalDocument(
  title: 'Terms of Service',
  lastUpdated: 'Last updated: July 2026',
  intro:
      'These Terms govern your use of the EventFlow app and services. By creating an account or using the app, you agree to these Terms. If you do not agree, do not use the service.',
  sections: [
    LegalSection(
      'Eligibility',
      'You must be at least 18 years old, or the age of majority in your jurisdiction, to use EventFlow. By using the service you represent that you meet this requirement and that the information you provide is accurate.',
    ),
    LegalSection(
      'Accounts',
      'You are responsible for the activity on your account and for keeping your credentials secure. Notify us promptly of any unauthorized use. We may suspend or terminate accounts that violate these Terms.',
    ),
    LegalSection(
      'Vendor Accounts and Listings',
      'Vendors are solely responsible for their listings, including the accuracy of business details, pricing, availability, services, packages, and photos. Vendors must have the rights to any content they upload and must honor the offerings and prices they publish. EventFlow is a marketplace and is not a party to any agreement between a customer and a vendor.',
    ),
    LegalSection(
      'Acceptable Use',
      'You agree not to misuse the service, including by posting unlawful, misleading, or infringing content; harassing others; scraping or reverse engineering the app; interfering with its operation; or attempting to gain unauthorized access. See our Community Guidelines for content standards.',
    ),
    LegalSection(
      'Bookings and Payments',
      'Communications, bookings, and payments between customers and vendors are arranged directly between those parties unless stated otherwise in the app. You are responsible for reviewing a vendor\'s terms before booking. EventFlow is not responsible for the quality, safety, or legality of vendor services.',
    ),
    LegalSection(
      'Content and Intellectual Property',
      'You retain rights to content you submit, but grant EventFlow a non-exclusive, worldwide, royalty-free license to host, display, and distribute that content for the purpose of operating and promoting the service. You may not use EventFlow\'s branding or content without permission.',
    ),
    LegalSection(
      'Termination',
      'You may stop using the service at any time. We may suspend or terminate your access if you violate these Terms or the Community Guidelines, or to protect the service and its users.',
    ),
    LegalSection(
      'Disclaimers',
      'The service is provided "as is" and "as available" without warranties of any kind, to the fullest extent permitted by law. We do not warrant that the service will be uninterrupted, error-free, or that vendor content is accurate.',
    ),
    LegalSection(
      'Limitation of Liability',
      'To the maximum extent permitted by law, EventFlow will not be liable for indirect, incidental, special, or consequential damages, or for disputes between customers and vendors arising from use of the service.',
    ),
    LegalSection(
      'Governing Law',
      'These Terms are governed by the laws of the jurisdiction in which EventFlow is established, without regard to conflict-of-law rules. Disputes will be resolved in the competent courts of that jurisdiction.',
    ),
    LegalSection(
      'Changes to These Terms',
      'We may update these Terms from time to time. Continued use of the service after changes take effect constitutes acceptance of the updated Terms.',
    ),
    LegalSection(
      'Contact Us',
      'Questions about these Terms can be sent to $_contactEmail.',
    ),
  ],
);

const LegalDocument communityGuidelines = LegalDocument(
  title: 'Community Guidelines',
  lastUpdated: 'Last updated: July 2026',
  intro:
      'EventFlow connects customers with vendors who create listings, photos, and other content. These Guidelines keep the marketplace trustworthy and safe for everyone. They apply to all user- and vendor-generated content. Breaking them can lead to content removal or account suspension.',
  sections: [
    LegalSection(
      'Be Accurate and Honest',
      'Vendors must represent their business truthfully. Listings, prices, availability, and services must be accurate and kept up to date. Do not use misleading titles, fake discounts, or bait-and-switch offers.',
    ),
    LegalSection(
      'Photos and Media',
      'Only upload photos and media you own or have permission to use. Images should genuinely represent your business or work. Do not pass off stock, competitor, or unrelated images as your own, and do not post images that are watermarked without rights.',
    ),
    LegalSection(
      'Prohibited Content',
      'Do not post content that is illegal, hateful, harassing, sexually explicit, violent, or discriminatory; that infringes intellectual property or privacy; that is spam or deceptive; or that promotes unsafe or fraudulent activity.',
    ),
    LegalSection(
      'Reviews and Ratings Integrity',
      'Reviews must reflect genuine experiences. Do not post fake reviews, incentivize reviews in exchange for compensation, review your own business, or attempt to manipulate ratings.',
    ),
    LegalSection(
      'Respectful Conduct',
      'Treat customers, vendors, and staff with respect. No harassment, threats, or abusive language in messages, listings, or reviews.',
    ),
    LegalSection(
      'Reporting Violations',
      'If you see content that breaks these Guidelines, report it in the app or contact $_contactEmail. We review reports and act on content that violates these Guidelines or the law.',
    ),
    LegalSection(
      'Enforcement',
      'We may remove content, issue warnings, limit visibility, or suspend or terminate accounts that violate these Guidelines. Serious or repeated violations may result in permanent removal from the platform. We may also cooperate with authorities where required by law.',
    ),
  ],
);

/// All documents, for a generic "Legal" list if needed.
const List<LegalDocument> legalDocuments = [
  privacyPolicy,
  termsOfService,
  communityGuidelines,
];
