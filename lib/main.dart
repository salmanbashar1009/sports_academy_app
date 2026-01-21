import 'package:bikelog_strive_app/my_app.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await StorageService().init();
  runApp(const MyApp());
} 




