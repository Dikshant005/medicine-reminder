import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repository/medicine_repository.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'state/medicine_provider.dart';

void main() async {
	WidgetsFlutterBinding.ensureInitialized();

	final repo = await MedicineRepository.init();
	await NotificationService().init();

	runApp(MultiProvider(
		providers: [
			ChangeNotifierProvider(create: (_) => MedicineProvider(repo)),
		],
		child: const MedicineReminderApp(),
	));
}

class MedicineReminderApp extends StatelessWidget {
	const MedicineReminderApp({super.key});

	@override
	Widget build(BuildContext context) {
		final teal = Colors.teal;
		final orange = Colors.orange;

		final colorScheme = ColorScheme.fromSeed(seedColor: teal).copyWith(secondary: orange);
		return MaterialApp(
			title: 'Medicine Reminder',
			theme: ThemeData(
				colorScheme: colorScheme,
				primaryColor: teal,
				useMaterial3: true,
				appBarTheme: AppBarTheme(backgroundColor: teal, foregroundColor: Colors.white),
				floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: orange, foregroundColor: Colors.white),
				elevatedButtonTheme: ElevatedButtonThemeData(
					style: ElevatedButton.styleFrom(backgroundColor: orange, foregroundColor: Colors.white),
				),
			),
			home: const HomeScreen(),
		);
	}
}

