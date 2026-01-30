import 'package:get/get.dart';

class TermsOfServiceController extends GetxController {
  final isLoading = false.obs;
  
  // HTML content for the terms of service
  final htmlContent = """
    <h3>Last updated: 01/01/2026</h3>
    <p>These Terms of Service (“Terms”) govern your access to and use of the Strive website, mobile applications, and related services (the “Application”). The Terms apply between you (“You”, “User”) and Strive (“we”, “us”, “our”).</p>
    <p>By creating an account, starting a free trial, or using the Application, you confirm that you have read, understood, and agree to be legally bound by these Terms. If you do not agree, you must not use the Application.</p>

    <h2>1. Definitions</h2>
    <p><strong>Application</strong> – the Strive website, mobile applications, and services.</p>
    <p><strong>Information</strong> – all content, data, messages, images, videos, and materials uploaded or generated through use of the Application.</p>
    <p><strong>Group</strong> – a team, club, school, or organisation created within the Application.</p>
    <p><strong>Admin</strong> – a User with authority to create and manage a Group.</p>

    <h2>2. Registration and Accounts</h2>
    <h3>2.1 Eligibility</h3>
    <p>You confirm that you are legally capable of entering into a binding agreement, or that valid parental or guardian consent has been obtained where required.</p>
    <h3>2.2 Organisational Accounts</h3>
    <p>If you register on behalf of a club, school, or organisation, you confirm that you are authorised to accept these Terms on its behalf.</p>
    <h3>2.3 Account Security</h3>
    <p>You are responsible for maintaining the confidentiality of your login credentials and for all activity carried out under your account.</p>

    <h2>3. User Roles and Groups</h2>
    <h3>3.1 User Types</h3>
    <p>The Application supports multiple user roles, including Admins, coaches, managers, players, parents/guardians, and other members.</p>
    <h3>3.2 Admin Responsibilities</h3>
    <p>Admins are responsible for creating, managing, and maintaining Groups, assigning roles, and controlling permissions within their Group.</p>
    <h3>3.3 Authority and Responsibility</h3>
    <p>Users may act within the scope of their assigned roles. Strive is not responsible for actions taken by Users who have been granted access by an Admin.</p>
    <h3>3.4 Disputed Control</h3>
    <p>Where Admin access is found to be unauthorised, Strive reserves the right to revoke or reassign control to an authorised representative.</p>

    <h2>4. Intellectual Property</h2>
    <h3>4.1 Strive Property</h3>
    <p>All software, branding, trademarks, designs, and systems remain the exclusive property of Strive or its licensors.</p>
    <h3>4.2 User Content</h3>
    <p>You confirm that you have the necessary rights to upload or share Information. You must not upload content that is unlawful, misleading, offensive, infringing, or harmful.</p>
    <h3>4.3 Licence to Strive</h3>
    <p>By uploading Information, you grant Strive a worldwide, royalty-free, non-exclusive licence to use, store, process, and display such Information for the purpose of operating and improving the Application.</p>

    <h2>5. Acceptable Use</h2>
    <ul>
      <li>Do not harass, abuse, or harm other Users</li>
      <li>Do not upload unlawful or infringing content</li>
      <li>Do not interfere with security or functionality</li>
      <li>Use the Application only in compliance with applicable law</li>
    </ul>

    <h2>6. Youth Users and Parental Consent</h2>
    <p>The Application may be used by minors (“Youth Users”) where access is approved by a parent, legal guardian, or authorised adult.</p>
    <p>Parents or guardians confirm that they have legal authority to provide consent and accept responsibility for the Youth User’s activity. Admins and organisations are responsible for ensuring that appropriate consent has been obtained.</p>

    <h2>7. Subscriptions, Free Trial, Billing and Cancellation</h2>
    <h3>7.1 Paid Features</h3>
    <p>All features of the Application are available only through a paid subscription, except during an active free trial.</p>
    <h3>7.2 Free Trial</h3>
    <p>Strive may offer a one-time fourteen (14) day free trial with full access to paid features. Unless cancelled before the trial ends, the subscription will automatically convert into a paid subscription.</p>
    <h3>7.3 Billing</h3>
    <p>Subscriptions are billed in advance on a recurring basis. Charges begin immediately after the free trial ends unless cancelled beforehand.</p>
    <h3>7.4 EU Consumer Rights</h3>
    <p>By continuing into a paid subscription, you expressly request immediate access to digital services and acknowledge that your statutory right of withdrawal may no longer apply under EU consumer law.</p>
    <h3>7.5 Cancellation</h3>
    <p>You may cancel at any time via your account or the platform used to subscribe. If cancelled during the free trial, no charges apply.</p>

    <h2>8. Dormant Accounts</h2>
    <p>If your subscription account remains inactive for a continuous period of six (6) months, your account will be considered dormant and may be permanently deleted, including any associated data, unless retention is required by law.</p>
    <p>Where reasonably possible, Admins will be notified prior to deletion. Deleted data cannot be recovered.</p>

    <h2>9. Limitation of Liability</h2>
    <p>To the maximum extent permitted by law, Strive shall not be liable for indirect, incidental, or consequential damages. Total liability shall not exceed the amount paid by you in the twelve (12) months preceding the claim.</p>

    <h2>10. No Warranties</h2>
    <p>The Application is provided “as is” and “as available” without warranties of any kind. Use of the Application is at your own risk.</p>

    <h2>11. Termination</h2>
    <p>Strive may suspend or terminate accounts that breach these Terms or pose a risk to the Application or other Users.</p>

    <h2>12. Privacy</h2>
    <p>Use of the Application is subject to Strive’s Privacy Policy, which explains how personal data is processed.</p>

    <h2>13. Governing Law and Jurisdiction</h2>
    <p>These Terms are governed by the laws of Ireland.</p>
  """;

  // final RxList<TermsItem> termsItems = <TermsItem>[].obs;
  //
  // @override
  // void onInit() {
  //   super.onInit();
  //   loadTermsData();
  // }
  //
  // void loadTermsData() {
  //   isLoading.value = true;
  //
  //   // Fallback structured data if HTML rendering is not used
  //   termsItems.value = [
  //     TermsItem(number: '1.', title: 'Definitions', text: 'Application – the Strive website, mobile applications, and services.\nInformation – all content, data, messages, images, videos, and materials uploaded or generated through use of the Application.\nGroup – a team, club, school, or organisation created within the Application.\nAdmin – a User with authority to create and manage a Group.'),
  //     TermsItem(number: '2.', title: 'Registration and Accounts', text: '2.1 Eligibility: You confirm that you are legally capable of entering into a binding agreement, or that valid parental or guardian consent has been obtained where required.\n\n2.2 Organisational Accounts: If you register on behalf of a club, school, or organisation, you confirm that you are authorised to accept these Terms on its behalf.\n\n2.3 Account Security: You are responsible for maintaining the confidentiality of your login credentials and for all activity carried out under your account.'),
  //     TermsItem(number: '3.', title: 'User Roles and Groups', text: '3.1 User Types: The Application supports multiple user roles, including Admins, coaches, managers, players, parents/guardians, and other members.\n\n3.2 Admin Responsibilities: Admins are responsible for creating, managing, and maintaining Groups, assigning roles, and controlling permissions within their Group.\n\n3.3 Authority and Responsibility: Users may act within the scope of their assigned roles. Strive is not responsible for actions taken by Users who have been granted access by an Admin.\n\n3.4 Disputed Control: Where Admin access is found to be unauthorised, Strive reserves the right to revoke or reassign control to an authorised representative.'),
  //     TermsItem(number: '4.', title: 'Intellectual Property', text: '4.1 Strive Property: All software, branding, trademarks, designs, and systems remain the exclusive property of Strive or its licensors.\n\n4.2 User Content: You confirm that you have the necessary rights to upload or share Information. You must not upload content that is unlawful, misleading, offensive, infringing, or harmful.\n\n4.3 Licence to Strive: By uploading Information, you grant Strive a worldwide, royalty-free, non-exclusive licence to use, store, process, and display such Information for the purpose of operating and improving the Application.'),
  //     TermsItem(number: '5.', title: 'Acceptable Use', text: '• Do not harass, abuse, or harm other Users\n• Do not upload unlawful or infringing content\n• Do not interfere with security or functionality\n• Use the Application only in compliance with applicable law'),
  //     TermsItem(number: '6.', title: 'Youth Users and Parental Consent', text: 'The Application may be used by minors (“Youth Users”) where access is approved by a parent, legal guardian, or authorised adult.\n\nParents or guardians confirm that they have legal authority to provide consent and accept responsibility for the Youth User’s activity. Admins and organisations are responsible for ensuring that appropriate consent has been obtained.'),
  //     TermsItem(number: '7.', title: 'Subscriptions, Free Trial, Billing and Cancellation', text: '7.1 Paid Features: All features of the Application are available only through a paid subscription, except during an active free trial.\n\n7.2 Free Trial: Strive may offer a one-time fourteen (14) day free trial with full access to paid features.\n\n7.3 Billing: Subscriptions are billed in advance on a recurring basis.\n\n7.4 EU Consumer Rights: By continuing into a paid subscription, you acknowledge that your statutory right of withdrawal may no longer apply.\n\n7.5 Cancellation: You may cancel at any time via your account.'),
  //     TermsItem(number: '8.', title: 'Dormant Accounts', text: 'If your subscription account remains inactive for a continuous period of six (6) months, your account may be permanently deleted.'),
  //     TermsItem(number: '9.', title: 'Limitation of Liability', text: 'To the maximum extent permitted by law, Strive shall not be liable for indirect, incidental, or consequential damages.'),
  //     TermsItem(number: '10.', title: 'No Warranties', text: 'The Application is provided “as is” and “as available” without warranties of any kind.'),
  //     TermsItem(number: '11.', title: 'Termination', text: 'Strive may suspend or terminate accounts that breach these Terms.'),
  //     TermsItem(number: '12.', title: 'Privacy', text: 'Use of the Application is subject to Strive’s Privacy Policy.'),
  //     TermsItem(number: '13.', title: 'Governing Law and Jurisdiction', text: 'These Terms are governed by the laws of Ireland.'),
  //   ];
  //
  //   isLoading.value = false;
  // }
}

// class TermsItem {
//   final String number;
//   final String title;
//   final String text;
//
//   TermsItem({
//     required this.number,
//     required this.title,
//     required this.text,
//   });
// }
