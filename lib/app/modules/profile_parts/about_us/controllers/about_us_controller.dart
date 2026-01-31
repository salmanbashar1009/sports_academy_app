import 'package:get/get.dart';

class AboutUsController extends GetxController {
  // Observable for loading state
  final isLoading = false.obs;

  // HTML content for the about us page
  final htmlContent = """
    <h2>Built for Teams Who Want to Win — On and Off the Field</h2>
    <p>Strive was created with one goal: to make team management simpler, smarter, and more accountable. From youth teams to senior squads, coaches were relying on scattered WhatsApp groups, messy spreadsheets, and guesswork to track who was training, who was performing, and who was slipping behind. We built Strive to change that.</p>

    <h2>Our Mission</h2>
    <p>To empower every team — no matter the sport or level — with the tools to communicate clearly, train consistently, and perform at their best.</p>
    <p>We believe accountability drives improvement. Transparency builds trust. And when a team is aligned, everything becomes possible.</p>
  """;

  // List of about us items (fallback)
  // final RxList<AboutUsItem> aboutItems = <AboutUsItem>[].obs;

  // @override
  // void onInit() {
  //   super.onInit();
  //   loadAboutUsData();
  // }

  // Load about us data
  // void loadAboutUsData() {
  //   isLoading.value = true;
  //
  //   // Fallback data for consistency with previous item structure if needed
  //   // aboutItems.value = [
  //   //   // AboutUsItem(
  //   //   //   number: '1.',
  //   //   //   text: 'Built for Teams Who Want to Win — On and Off the Field',
  //   //   // ),
  //   // ];
  //
  //   isLoading.value = false;
  // }

}

// Model class for About Us items
// class AboutUsItem {
//   final String number;
//   final String text;
//
//   AboutUsItem({
//     required this.number,
//     required this.text,
//   });
// }
