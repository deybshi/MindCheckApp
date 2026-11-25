import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';

part 'app/theme.dart';
part 'data/app_data.dart';
part 'app/app_shell.dart';
part 'widgets/common_widgets.dart';
part 'pages/today_page.dart';
part 'pages/assessment_page.dart';
part 'pages/sanctuary_page.dart';
part 'pages/reminders_page.dart';
part 'pages/profile_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MindCheckApp());
}
