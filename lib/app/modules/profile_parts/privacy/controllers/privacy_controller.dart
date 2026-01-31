import 'package:get/get.dart';

class PrivacyController extends GetxController {
  // Observable for loading state
  final isLoading = false.obs;

  // HTML content for the privacy policy
  final htmlContent = """
    <h3>Last updated: 01/01/2026</h3>
    <p>This Privacy Policy explains how Strive (“Strive”, “we”, “us”, or “our”) collects, uses, stores, shares, and protects personal data when you use the Strive application, website, and related services (the “Application”). This Privacy Policy complies with the General Data Protection Regulation (GDPR) and Irish data protection law.</p>
    <p>By using the Application, you acknowledge that you have read and understood this Privacy Policy.</p>

    <h2>1. Data Controller</h2>
    <p>Strive is the data controller responsible for the processing of personal data under this Privacy Policy.<br>
    Email: info@striveteamapp.com</p>

    <h2>2. Categories of Personal Data We Collect</h2>
    <ul>
      <li><strong>Account Information:</strong> name, email address, username, role</li>
      <li><strong>Profile Information:</strong> profile photo, team or organisation</li>
      <li><strong>Youth User Information:</strong> name, age group, team membership, participation or performance data</li>
      <li><strong>Usage Data:</strong> login activity, device information, in-app interactions</li>
      <li><strong>Payment Information:</strong> subscription status and transaction references (payments handled by third parties)</li>
      <li><strong>Communications:</strong> messages, notifications, and support requests</li>
    </ul>

    <h2>3. Youth Users and Children’s Data</h2>
    <h3>3.1 Youth Accounts</h3>
    <p>The Application may be used by children and young people under the age of 18 (“Youth Users”) where access is approved by a parent, legal guardian, coach, or authorised adult.</p>
    <h3>3.2 Lawful Basis for Processing</h3>
    <ul>
      <li>Parental consent under GDPR Article 8</li>
      <li>Performance of a contract with a club, team, or organisation</li>
      <li>Legitimate interests related to team management and safeguarding</li>
    </ul>
    <h3>3.3 Parental & Admin Responsibility</h3>
    <ul>
      <li>Parents/guardians confirm legal authority to provide consent</li>
      <li>Admins and organisations must ensure valid consent is obtained</li>
      <li>Parents accept responsibility for monitoring Youth User activity</li>
    </ul>
    <h3>3.4 Safeguards</h3>
    <ul>
      <li>Data minimisation</li>
      <li>Role-based access controls</li>
      <li>No behavioural advertising or profiling of children</li>
      <li>Appropriate technical and organisational security measures</li>
    </ul>

    <h2>4. How We Use Personal Data</h2>
    <ul>
      <li>Operate and maintain the Application</li>
      <li>Create and manage accounts, teams, and groups</li>
      <li>Enable communication and coordination</li>
      <li>Process subscriptions and payments</li>
      <li>Improve features and performance</li>
      <li>Provide customer support</li>
      <li>Comply with legal obligations</li>
    </ul>

    <h2>5. Legal Bases for Processing (GDPR)</h2>
    <ul>
      <li>Consent</li>
      <li>Performance of a contract</li>
      <li>Legal obligations</li>
      <li>Legitimate interests</li>
    </ul>

    <h2>6. Data Sharing and Third Parties</h2>
    <ul>
      <li>Payment processors and app stores</li>
      <li>Cloud hosting and infrastructure providers</li>
      <li>Analytics and performance tools</li>
      <li>Legal or regulatory authorities where required</li>
    </ul>
    <p>All third parties are required to comply with GDPR and applicable data protection laws.</p>

    <h2>7. Data Retention</h2>
    <p>Personal data is retained only for as long as necessary. Upon account deletion, data may be anonymised and retained for analytical or legal purposes.</p>

    <h2>8. Your Rights Under GDPR</h2>
    <ul>
      <li>Right of access</li>
      <li>Right to rectification</li>
      <li>Right to erasure</li>
      <li>Right to restrict or object to processing</li>
      <li>Right to data portability</li>
      <li>Right to withdraw consent</li>
    </ul>
    <p>Requests can be submitted to: info@striveteamapp.com</p>

    <h2>9. Security Measures</h2>
    <p>Strive uses appropriate technical and organisational measures to protect personal data.</p>

    <h2>10. International Data Transfers</h2>
    <p>Where data is transferred outside the EEA, appropriate GDPR safeguards are applied.</p>

    <h2>11. Changes to This Privacy Policy</h2>
    <p>We may update this Privacy Policy from time to time. Changes take effect upon publication.</p>

    <h2>12. Governing Law</h2>
    <p>This Privacy Policy is governed by the laws of Ireland.</p>
  """;

  // // List of privacy policy items (fallback)
  // final RxList<PrivacyItem> privacyItems = <PrivacyItem>[].obs;
  //
  // @override
  // void onInit() {
  //   super.onInit();
  //   loadPrivacyData();
  // }
  //
  // // Load privacy policy data
  // void loadPrivacyData() {
  //   isLoading.value = true;
  //
  //   // Fallback data for consistency with Terms item structure if needed
  //   privacyItems.value = [
  //      PrivacyItem(number: '1.', text: 'Strive is the data controller...'),
  //      // ... existing mock data can be replaced or kept as fallback
  //   ];
  //
  //   isLoading.value = false;
  // }
}

// Model class for Privacy items
// class PrivacyItem {
//   final String number;
//   final String text;
//
//   PrivacyItem({
//     required this.number,
//     required this.text,
//   });
// }
